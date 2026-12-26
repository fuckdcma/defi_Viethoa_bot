extends Node

# DefiladeSE — Defilade Script Extender Core Runtime (v1.3.0)
# Mounted at /root/DefiladeSE by the native GDExtension bootstrap.

const SE_VERSION := "1.3.0"
const API_VERSION := 4
const CONFIG_PATH := "user://defiladese_config.json"
const BATTLE_MSG := 100
const MAX_BATTLE_QUEUE := 128

# Curated verified two-process compatibility table: mod_id -> { version: "works" | "one" }
const TESTED_MODS := {}
const _LOOPBACK_ADDRS := [
	"127.0.0.1",
	"::1",
	"localhost",
	"::ffff:127.0.0.1",
	"0:0:0:0:0:ffff:127.0.0.1",
	"::ffff:7f00:1",
	"0:0:0:0:0:ffff:7f00:1",
	"0:0:0:0:0:0:0:1",
]
const _AUTO_ONE_TOAST := {
	"en": "Solo battle running in one process due to: %s%s",
	"zh": "单人战斗正以单进程运行，原因模组: %s%s",
	"ko": "다음 모드로 인해 솔로 전투가 단일 프로세스로 실행됩니다: %s%s",
	"tr": "Solo savaş şu modlar nedeniyle tek süreçte çalışıyor: %s%s",
}

var exe_dir: String = ""
var se_dir: String = ""
var mod_search_dirs: Array = []

var _api_script: GDScript = null
var _unit_kit_script: GDScript = null
var _unit_kit: Object = null
var _ui_script: GDScript = null
var _mod_menu: CanvasLayer = null
var _shutting_down: bool = false
var _lang_script: Script = null
var _lang_checked: bool = false
var _lang_base_md5: String = ""
var _lang_synced_md5: String = ""

var config: Dictionary = {
	"menu_hotkey": KEY_F9,
	"ui_language": "auto",
	"show_corner_badge": true,
	"dock_pos": [260.0, 12.0],
	"dock_auto_fade": true,
	"show_toasts": true,
	"battle_process": "auto",
	"battle_process_mods": {},
	"single_process_sp": true,
	"disabled_mods": [],
	"mod_settings": {},
}

# Discovered & loaded mods
# id -> { manifest, dir, status ("loaded"|"disabled"|"error"), error, script, instance, api, nodes }
var mods: Dictionary = {}
var mod_order: Array = []

# Event Bus: event_name -> Array[{ mod_id, callable }]
var _events: Dictionary = {}
# Node watchers: Array[{ mod_id, pattern, callable }]
var _watchers: Array = []
# MCM Settings: mod_id -> Array[Dictionary]
var registered_settings: Dictionary = {}
# Hotkeys: Array[{ mod_id, action_id, keycode, description, callable }]
var registered_hotkeys: Array = []
# Centralized Mod Dock Quick Buttons: Array[{ mod_id, action_id, label, hotkey, callable, order }]
var registered_quick_buttons: Array = []

# Battle-process action registry (API v4): mod_id -> { action_name -> Callable }
var battle_actions: Dictionary = {}

# Ring-buffer runtime log
var log_lines: Array = []
const MAX_LOG_LINES := 400
var _log_file_path: String = ""

# Live game tracking state (for automatic high-level events)
var _was_in_match: bool = false
var _was_match_over: bool = false
var _seen_soldiers: Dictionary = {}
var _seen_squads: Dictionary = {}
var _seen_vehicles: Dictionary = {}
var _poll_accum: float = 0.0
var _link_steady_accum: float = 0.0
var _solo_split_script: Script = null
var _solo_split_checked: bool = false
var _mp_split_script: Script = null
var _mp_split_checked: bool = false
var _net_script_cache: Script = null
var _net_script_checked: bool = false
var _game_split_default: Variant = null
var _to_battle: Array = []
var _listening_session_id: int = 0
var _steady_link_id: int = 0
var _steady_client_ids: Dictionary = {}
var _ended_battle_pid: int = 0
var _was_ss_joined: bool = false
var _setting_depth: Dictionary = {}

signal log_added(entry: String)
signal mods_changed()
signal dock_changed()
signal toast_requested(source: String, message: String, kind: String, duration: float)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	exe_dir = OS.get_executable_path().get_base_dir()
	se_dir = _locate_se_dir()
	var log_name: String = "defiladese_battle.log" if DisplayServer.get_name() == "headless" else "defiladese_runtime.log"
	_log_file_path = se_dir.path_join(log_name)
	_truncate_log_file()

	var user_mods: String = OS.get_user_data_dir().path_join("mods")
	if OS.get_name() == "macOS":
		var app_parent_mods: String = ""
		var app_idx: int = exe_dir.find(".app/Contents/MacOS")
		if app_idx != -1:
			app_parent_mods = exe_dir.substr(0, app_idx).get_base_dir().path_join("mods")
		mod_search_dirs = [user_mods]
		if app_parent_mods != "" and not (app_parent_mods in mod_search_dirs):
			mod_search_dirs.append(app_parent_mods)
		# Never create folders inside signed Defilade.app/Contents/MacOS on macOS
		DirAccess.make_dir_recursive_absolute(user_mods)
	else:
		mod_search_dirs = [
			exe_dir.path_join("mods"),
			user_mods,
		]
		for d in mod_search_dirs:
			DirAccess.make_dir_recursive_absolute(d)

	_load_config()
	# Snapshot Defilade's untouched native SoloSplit platform default before any mod loads
	get_game_split_default()
	if get_battle_process_mode() != "auto":
		_apply_solo_split_policy()
	log_msg("INFO", "DefiladeSE", "Initialized v%s on Godot %s" % [SE_VERSION, Engine.get_version_info().get("string", "?")])

	# Compile sibling core scripts
	_api_script = compile_script_file(se_dir.path_join("core/DefiladeAPI.gd"))
	if _api_script == null:
		log_msg("ERROR", "DefiladeSE", "Failed to compile DefiladeAPI.gd — mods cannot load.")
		return

	var uk_path: String = se_dir.path_join("core/UnitKit.gd")
	if FileAccess.file_exists(uk_path):
		_unit_kit_script = compile_script_file(uk_path)
		if _unit_kit_script != null:
			_unit_kit = _unit_kit_script.new()
			if _unit_kit != null and _unit_kit.has_method("setup"):
				_unit_kit.call("setup", self)
		else:
			log_msg("WARN", "DefiladeSE", "UnitKit.gd failed to compile — unit/camo/weapon helper APIs unavailable.")

	# Hook SceneTree node lifecycle
	var tree := get_tree()
	tree.node_added.connect(_on_tree_node_added)
	tree.node_removed.connect(_on_tree_node_removed)

	# Snapshot vanilla game language table before mods load so we can detect pack overrides
	_lang_base_md5 = _get_game_lang_md5()
	_lang_synced_md5 = _lang_base_md5

	# Discover and load user mods
	discover_and_load_mods()

	# Re-evaluate SoloSplit battle process policy now that loaded mods are known
	_apply_solo_split_policy()

	# Auto-reload Defilade's Language table if any mod overrode res://Assets/lang/zh_CN.json
	# during _mod_init or _mod_ready (even if it bypassed api.mount_pack)
	_sync_language_if_overridden()
	call_deferred("_sync_language_if_overridden")

	# Mount In-Game Mod Menu UI (unless headless)
	if DisplayServer.get_name() != "headless":
		_mount_mod_menu()
	else:
		log_msg("INFO", "DefiladeSE", "Headless mode detected — Mod Menu UI skipped.")

	# Optional CLI verification flag for automated testing
	var uargs := OS.get_cmdline_user_args()
	if "--defiladese-self-test" in uargs:
		call_deferred("_run_self_test")

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		_shutdown_all_mods()

func _exit_tree() -> void:
	_shutdown_all_mods()

func _shutdown_all_mods() -> void:
	if _shutting_down:
		return
	_shutting_down = true
	_cleanup_battle_link()
	log_msg("INFO", "DefiladeSE", "Game exiting — unloading %d mods cleanly..." % mod_order.size())
	var rev: Array = mod_order.duplicate()
	rev.reverse()
	for mid_v in rev:
		unload_mod(str(mid_v))

func _process(delta: float) -> void:
	# Maintain window <-> battle process message link (SoloSplit only; never Online MP)
	_run_battle_link()

	# Keep local 127.0.0.1 SoloSplit ENet link from throttling during heavy battles (~2 Hz)
	_link_steady_accum += delta
	if _link_steady_accum >= 0.5:
		_link_steady_accum = 0.0
		_keep_link_steady()

	# Per-frame tick event
	if _events.has("tick"):
		emit_event("tick", delta)

	# Poll Defilade Main state ~5x/sec for match & entity spawn events
	_poll_accum += delta
	if _poll_accum >= 0.2:
		_poll_accum = 0.0
		_poll_game_state()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		if kc == int(config.get("menu_hotkey", KEY_F9)):
			toggle_mod_menu()
			get_viewport().set_input_as_handled()
			return

		# Don't trigger gameplay mod hotkeys while typing inside a UI text field
		var focus := get_viewport().gui_get_focus_owner()
		if focus is LineEdit or focus is TextEdit:
			return

		for hk in registered_hotkeys:
			if int(hk["keycode"]) == kc:
				var cb: Callable = hk["callable"]
				if cb.is_valid():
					cb.call()
					get_viewport().set_input_as_handled()
					return

# ---------------------------------------------------------------------------
# Path & Config Helpers
# ---------------------------------------------------------------------------

func _locate_se_dir() -> String:
	var user_cand := OS.get_user_data_dir().path_join("mods/DefiladeSE")
	if OS.get_name() == "macOS":
		if FileAccess.file_exists(user_cand.path_join("core/DefiladeSE.gd")):
			return user_cand
		var app_idx: int = exe_dir.find(".app/Contents/MacOS")
		if app_idx != -1:
			var beside_cand: String = exe_dir.substr(0, app_idx).get_base_dir().path_join("mods/DefiladeSE")
			if FileAccess.file_exists(beside_cand.path_join("core/DefiladeSE.gd")):
				return beside_cand
	var candidate := exe_dir.path_join("mods/DefiladeSE")
	if FileAccess.file_exists(candidate.path_join("core/DefiladeSE.gd")):
		return candidate
	if FileAccess.file_exists(user_cand.path_join("core/DefiladeSE.gd")):
		return user_cand
	return user_cand if OS.get_name() == "macOS" else candidate

func _load_config() -> void:
	if not FileAccess.file_exists(CONFIG_PATH):
		return
	var txt := FileAccess.get_file_as_string(CONFIG_PATH)
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		var pd: Dictionary = parsed as Dictionary
		for k in pd.keys():
			config[k] = pd[k]
		# Preserve explicit v1.2.x single_process_sp=false opt-in when upgrading without battle_process key
		if not pd.has("battle_process") and pd.has("single_process_sp") and not bool(pd["single_process_sp"]):
			config["battle_process"] = "two"

func save_config() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var f := FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(config, "\t"))
		f.close()

func _truncate_log_file() -> void:
	DirAccess.make_dir_recursive_absolute(_log_file_path.get_base_dir())
	var f := FileAccess.open(_log_file_path, FileAccess.WRITE)
	if f:
		f.close()
	else:
		# Fallback if game installation directory is read-only / UAC-protected on Windows 10
		_log_file_path = "user://" + _log_file_path.get_file()
		var f2 := FileAccess.open(_log_file_path, FileAccess.WRITE)
		if f2:
			f2.close()

func log_msg(level: String, source: String, msg: String) -> void:
	var ts := Time.get_time_string_from_system()
	var line := "[%s] [%s] [%s] %s" % [ts, level, source, msg]
	log_lines.append(line)
	if log_lines.size() > MAX_LOG_LINES:
		log_lines.pop_front()
	print(line)
	if _log_file_path != "":
		var f := FileAccess.open(_log_file_path, FileAccess.READ_WRITE)
		if f:
			f.seek_end()
			f.store_line(line)
			f.close()
	if not _shutting_down:
		log_added.emit(line)

# ---------------------------------------------------------------------------
# Dynamic GDScript Compiler
# ---------------------------------------------------------------------------

func _strip_utf8_bom(s: String) -> String:
	if s.length() > 0 and s.unicode_at(0) == 0xFEFF:
		return s.substr(1)
	return s

func compile_script_file(abs_path: String) -> GDScript:
	if not FileAccess.file_exists(abs_path):
		log_msg("ERROR", "DefiladeSE", "Script file not found: " + abs_path)
		return null
	var f := FileAccess.open(abs_path, FileAccess.READ)
	if f == null:
		log_msg("ERROR", "DefiladeSE", "Unable to open script: " + abs_path)
		return null
	var src := _strip_utf8_bom(f.get_as_text())
	f.close()

	var scr := GDScript.new()
	scr.source_code = src
	var err := scr.reload(false)
	if err != OK:
		log_msg("ERROR", "DefiladeSE", "Compile error (%d) in: %s" % [err, abs_path])
		return null
	return scr

# ---------------------------------------------------------------------------
# Mod Discovery, Loading & Hot-Reload
# ---------------------------------------------------------------------------

func _scan_mod_dir(base_dir: String, depth: int, discovered: Array, seen_ids: Dictionary) -> void:
	if not DirAccess.dir_exists_absolute(base_dir):
		return
	var dir := DirAccess.open(base_dir)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with(".") and entry != "DefiladeSE" and entry != "dumps" and entry != "__MACOSX":
			var mod_dir: String = base_dir.path_join(entry)
			var manifest_path: String = mod_dir.path_join("mod.json")
			if FileAccess.file_exists(manifest_path):
				var m_txt := _strip_utf8_bom(FileAccess.get_file_as_string(manifest_path))
				var m = JSON.parse_string(m_txt)
				if m is Dictionary:
					var mid := str(m.get("id", entry))
					if not seen_ids.has(mid):
						seen_ids[mid] = true
						m["id"] = mid
						if not m.has("name"): m["name"] = mid
						if not m.has("version"): m["version"] = "0.1.0"
						if not m.has("author"): m["author"] = "Unknown"
						if not m.has("description"): m["description"] = ""
						if not m.has("priority"): m["priority"] = 100
						if not m.has("depends"): m["depends"] = []
						if not m.has("entry"): m["entry"] = "main.gd"
						if depth > 0:
							log_msg("INFO", "DefiladeSE", "Found nested mod folder (%s) -> %s" % [mid, mod_dir])
						discovered.append({ "id": mid, "dir": mod_dir, "manifest": m })
				else:
					log_msg("ERROR", "DefiladeSE", "Invalid JSON in: " + manifest_path)
			elif depth < 2:
				# Support mods accidentally extracted into an extra wrapper folder (e.g. mods/ModZip/my_mod/mod.json)
				_scan_mod_dir(mod_dir, depth + 1, discovered, seen_ids)
		entry = dir.get_next()
	dir.list_dir_end()

func discover_and_load_mods() -> void:
	var discovered := []
	var seen_ids := {}

	for base_dir_v in mod_search_dirs:
		_scan_mod_dir(str(base_dir_v), 0, discovered, seen_ids)

	# Sort by priority ascending, then id
	discovered.sort_custom(func(a, b):
		var pa := int(a["manifest"].get("priority", 100))
		var pb := int(b["manifest"].get("priority", 100))
		if pa != pb:
			return pa < pb
		return str(a["id"]) < str(b["id"])
	)

	# Topological dependency pass
	var ordered := _sort_by_dependencies(discovered)
	mod_order.clear()
	mods.clear()

	var disabled_v = config.get("disabled_mods", [])
	var disabled_list: Array = disabled_v if disabled_v is Array else []

	for item in ordered:
		var mid: String = item["id"]
		var mdir: String = item["dir"]
		var m: Dictionary = item["manifest"]
		mod_order.append(mid)

		var rec := {
			"id": mid,
			"dir": mdir,
			"manifest": m,
			"status": "disabled" if (mid in disabled_list) else "pending",
			"error": "",
			"script": null,
			"instance": null,
			"api": null,
			"nodes": [],
		}
		mods[mid] = rec

	# Apply SoloSplit policy once all manifests are registered so _mod_init() sees accurate state
	_apply_solo_split_policy()

	for mid_v in mod_order:
		var mid: String = str(mid_v)
		var rec: Dictionary = mods[mid]
		var m: Dictionary = rec["manifest"]
		if str(rec["status"]) == "disabled":
			log_msg("INFO", "DefiladeSE", "Skipping disabled mod: %s (%s)" % [m["name"], mid])
			continue
		_load_single_mod(rec)

	mods_changed.emit()

func _sort_by_dependencies(items: Array) -> Array:
	var by_id := {}
	for it in items:
		by_id[it["id"]] = it
	var visited := {}
	var result := []

	var visit := func(it: Dictionary, self_fn: Callable) -> void:
		var mid: String = it["id"]
		if visited.has(mid):
			return
		visited[mid] = true
		for dep in it["manifest"].get("depends", []):
			var ds := str(dep)
			if by_id.has(ds):
				self_fn.call(by_id[ds], self_fn)
		result.append(it)

	for it in items:
		visit.call(it, visit)
	return result

func _load_single_mod(rec: Dictionary) -> void:
	var mid: String = rec["id"]
	var mdir: String = rec["dir"]
	var m: Dictionary = rec["manifest"]

	# Check dependencies
	for dep in m.get("depends", []):
		var ds := str(dep)
		if not mods.has(ds) or mods[ds]["status"] != "loaded":
			rec["status"] = "error"
			rec["error"] = "Missing or inactive dependency: " + ds
			log_msg("ERROR", mid, rec["error"])
			return

	var api = _api_script.new(self, mid, mdir, m)
	rec["api"] = api

	# 1. Mount any declared .pck / .zip resource packs
	for pack_rel in m.get("packs", []):
		var ok: bool = api.mount_pack(str(pack_rel), true)
		if not ok:
			rec["status"] = "error"
			rec["error"] = "Failed to mount pack: " + str(pack_rel)
			return

	# 2. Apply any declarative JSON property patches (if present)
	var patches_rel := str(m.get("patches", ""))
	if patches_rel != "":
		_apply_declarative_patches(api, patches_rel)

	# 3. Compile & instantiate GDScript entry point if present
	var entry_rel := str(m.get("entry", "main.gd"))
	var entry_abs := mdir.path_join(entry_rel)
	if entry_rel != "" and FileAccess.file_exists(entry_abs):
		var scr := compile_script_file(entry_abs)
		if scr == null:
			rec["status"] = "error"
			rec["error"] = "Failed to compile " + entry_rel
			return
		rec["script"] = scr
		var inst = scr.new()
		if inst == null:
			rec["status"] = "error"
			rec["error"] = "Failed to instantiate " + entry_rel
			return
		rec["instance"] = inst
		if inst is Node:
			inst.name = "Mod_" + mid
			add_child(inst)
			rec["nodes"].append(inst)
		if inst.has_method("_mod_init"):
			inst.call("_mod_init", api)
		if inst.has_method("_mod_ready"):
			inst.call_deferred("_mod_ready", api)

	rec["status"] = "loaded"
	rec["error"] = ""
	log_msg("INFO", "DefiladeSE", "Loaded mod: %s v%s by %s" % [m["name"], m["version"], m["author"]])

func _apply_declarative_patches(api: Object, patches_rel: String) -> void:
	var data = api.load_json(patches_rel, null)
	if not (data is Dictionary):
		return
	var game_patches = data.get("game_properties", {})
	if game_patches is Dictionary and not game_patches.is_empty():
		var apply_fn := func(_g):
			for k in game_patches.keys():
				api.set_game_prop(str(k), game_patches[k])
		apply_fn.call(get_game())
		api.on("match_started", apply_fn)
		api.log_info("Applied %d declarative game_properties patches." % game_patches.size())

func unload_mod(mid: String) -> void:
	if not mods.has(mid):
		return
	var rec: Dictionary = mods[mid]
	var inst = rec.get("instance")
	var had_nodes: bool = not (rec.get("nodes", []) as Array).is_empty()
	if inst != null and is_instance_valid(inst) and inst.has_method("_mod_unload"):
		inst.call("_mod_unload")
	for n in rec.get("nodes", []):
		if is_instance_valid(n):
			if _shutting_down and n is Node and not (n as Node).is_inside_tree():
				(n as Node).free()
			else:
				n.queue_free()
	rec["nodes"] = []
	rec["instance"] = null
	rec["script"] = null
	if _shutting_down and (inst != null or had_nodes):
		rec["status"] = "unloaded"

	# Remove event listeners, watchers, settings, hotkeys, and UnitKit modifications owned by this mod
	if _unit_kit != null and _unit_kit.has_method("cleanup_mod"):
		_unit_kit.call("cleanup_mod", mid)
	for ev_name in _events.keys():
		_events[ev_name] = _events[ev_name].filter(func(e): return e["mod_id"] != mid)
	_watchers = _watchers.filter(func(w): return w["mod_id"] != mid)
	registered_settings.erase(mid)
	battle_actions.erase(mid)
	_to_battle = _to_battle.filter(func(msg): return not (msg is Array) or (msg as Array).size() < 2 or str((msg as Array)[1]) != mid)
	registered_hotkeys = registered_hotkeys.filter(func(h): return h["mod_id"] != mid)
	var prev_qb: int = registered_quick_buttons.size()
	registered_quick_buttons = registered_quick_buttons.filter(func(b): return b["mod_id"] != mid)
	if registered_quick_buttons.size() != prev_qb and not _shutting_down:
		dock_changed.emit()

func reload_all_mods() -> void:
	log_msg("INFO", "DefiladeSE", "Hot-reloading all mods...")
	var rev: Array = mod_order.duplicate()
	rev.reverse()
	for mid_v in rev:
		unload_mod(str(mid_v))
	discover_and_load_mods()
	_apply_solo_split_policy()
	if _mod_menu and _mod_menu.has_method("refresh_all"):
		_mod_menu.call("refresh_all")

func set_mod_enabled(mid: String, enabled: bool) -> void:
	var disabled_v = config.get("disabled_mods", [])
	var disabled_list: Array = disabled_v if disabled_v is Array else []
	if enabled:
		disabled_list.erase(mid)
	else:
		if not (mid in disabled_list):
			disabled_list.append(mid)
	config["disabled_mods"] = disabled_list

	if mods.has(mid):
		if enabled:
			_load_single_mod(mods[mid])
		else:
			unload_mod(mid)
			mods[mid]["status"] = "disabled"
			mods[mid]["error"] = ""
			log_msg("INFO", "DefiladeSE", "Disabled mod: " + mid)
	_apply_solo_split_policy()
	save_config()
	mods_changed.emit()

func get_unit_kit() -> Object:
	return _unit_kit

# ---------------------------------------------------------------------------
# Defilade Game Language Sync & ModMenu UI Localization (v1.2.1)
# ---------------------------------------------------------------------------

func _get_language_script() -> Script:
	if not _lang_checked:
		_lang_checked = true
		if ResourceLoader.exists("res://scripts/ui/language.gd"):
			var sc: Variant = ResourceLoader.load("res://scripts/ui/language.gd")
			if sc is Script:
				_lang_script = sc as Script
	return _lang_script

func get_game_language() -> String:
	var lsc: Script = _get_language_script()
	if lsc != null:
		var cur: Variant = lsc.get("current")
		if cur is String and not (cur as String).is_empty():
			return cur as String
	return TranslationServer.get_locale()

func set_game_language(lang_id: String) -> bool:
	var lsc: Script = _get_language_script()
	if lsc == null or not lsc.has_method("use"):
		return false
	if lsc.has_method("_off"):
		lsc.call("_off")
	lsc.call("use", lang_id)
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null:
		tree.root.propagate_notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
	if _mod_menu != null and is_instance_valid(_mod_menu) and _mod_menu.has_method("apply_language"):
		_mod_menu.call("apply_language")
	return true

func _get_game_lang_md5() -> String:
	var zh_path := "res://Assets/lang/zh_CN.json"
	if FileAccess.file_exists(zh_path):
		return FileAccess.get_md5(zh_path)
	return ""

func _sync_language_if_overridden() -> void:
	if _shutting_down:
		return
	var cur_md5: String = _get_game_lang_md5()
	if cur_md5 != "" and cur_md5 != _lang_base_md5 and cur_md5 != _lang_synced_md5:
		_lang_synced_md5 = cur_md5
		log_msg("INFO", "DefiladeSE", "Detected mod override on res://Assets/lang/zh_CN.json — reloading Defilade Language table...")
		reload_game_language(true)

func reload_game_language(auto_activate_override: bool = false) -> bool:
	var lsc: Script = _get_language_script()
	if lsc == null or not lsc.has_method("use"):
		return false
	var cur: String = str(lsc.get("current"))
	var has_override: bool = (_lang_base_md5 != "" and _get_game_lang_md5() != _lang_base_md5)
	if cur.is_empty() or cur == "en":
		if not auto_activate_override and not has_override:
			return true
		cur = "zh_CN"
	if lsc.has_method("_off"):
		lsc.call("_off")
	lsc.call("use", cur)
	_lang_synced_md5 = _get_game_lang_md5()
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null:
		tree.root.propagate_notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
	log_msg("INFO", "DefiladeSE", "Reloaded active game language: %s" % cur)
	if _mod_menu != null and is_instance_valid(_mod_menu) and _mod_menu.has_method("apply_language"):
		_mod_menu.call("apply_language")
	return true

func mount_pack_with_lang_sync(mid: String, abs_path: String, replace_files: bool = true) -> bool:
	if not FileAccess.file_exists(abs_path):
		log_msg("ERROR", mid, "Pack not found: " + abs_path)
		return false
	var md5_before: String = _get_game_lang_md5()
	var ok: bool = ProjectSettings.load_resource_pack(abs_path, replace_files)
	if not ok:
		log_msg("ERROR", mid, "Failed to mount resource pack: " + abs_path)
		return false
	log_msg("INFO", mid, "Mounted resource pack: " + abs_path.get_file())
	var md5_after: String = _get_game_lang_md5()
	if md5_before != md5_after:
		_lang_synced_md5 = md5_after
		log_msg("INFO", "DefiladeSE", "Language pack override detected on res://Assets/lang/zh_CN.json — reloading Defilade Language table...")
		reload_game_language(true)
	return true

func _detect_override_pack_lang() -> String:
	var zh_path := "res://Assets/lang/zh_CN.json"
	if not FileAccess.file_exists(zh_path):
		return ""
	var f := FileAccess.open(zh_path, FileAccess.READ)
	if f == null:
		return ""
	var head: String = _strip_utf8_bom(f.get_buffer(512).get_string_from_utf8()).to_lower()
	f.close()
	if "\"ko" in head or "한국" in head or "korean" in head:
		return "ko"
	if "\"tr" in head or "türk" in head or "turkish" in head:
		return "tr"
	if "\"zh" in head or "中文" in head or "chinese" in head:
		return "zh"
	return ""

func get_effective_ui_language() -> String:
	var pref: String = str(config.get("ui_language", "auto")).to_lower().strip_edges()
	if pref in ["en", "zh", "ko", "tr"]:
		return pref
	var osl: String = OS.get_locale().to_lower()
	if osl.begins_with("ko"):
		return "ko"
	if osl.begins_with("tr"):
		return "tr"
	if osl.begins_with("zh"):
		return "zh"
	var gl: String = get_game_language().to_lower()
	if gl.begins_with("zh"):
		var ov: String = _detect_override_pack_lang()
		if ov != "":
			return ov
		return "zh"
	return "en"

func set_ui_language(code: String) -> void:
	var c: String = code.to_lower().strip_edges()
	if not (c in ["auto", "en", "zh", "ko", "tr"]):
		c = "auto"
	config["ui_language"] = c
	save_config()
	if _mod_menu != null and is_instance_valid(_mod_menu) and _mod_menu.has_method("apply_language"):
		_mod_menu.call("apply_language")

func add_mod_node(mid: String, node: Node) -> void:
	add_child(node)
	if mods.has(mid):
		mods[mid]["nodes"].append(node)

# ---------------------------------------------------------------------------
# Event Bus & Node Watchers
# ---------------------------------------------------------------------------

func subscribe_event(mid: String, event_name: String, callback: Callable) -> void:
	if not _events.has(event_name):
		_events[event_name] = []
	_events[event_name].append({ "mod_id": mid, "callable": callback })

func emit_event(event_name: String, payload: Variant = null) -> void:
	if not _events.has(event_name):
		return
	for entry in _events[event_name]:
		var cb: Callable = entry["callable"]
		if cb.is_valid():
			if payload == null and cb.get_argument_count() == 0:
				cb.call()
			else:
				cb.call(payload)

func register_node_watcher(mid: String, pattern: String, callback: Callable) -> void:
	_watchers.append({ "mod_id": mid, "pattern": pattern.to_lower(), "callable": callback })

func _on_tree_node_added(node: Node) -> void:
	if _events.has("node_added"):
		emit_event("node_added", node)
	if _watchers.is_empty():
		return
	var cls := node.get_class().to_lower()
	var nm := str(node.name).to_lower()
	var scr: Script = node.get_script()
	var sp := scr.resource_path.to_lower() if scr != null else ""
	for w in _watchers:
		var pat: String = w["pattern"]
		if pat in cls or pat in nm or (sp != "" and pat in sp):
			var cb: Callable = w["callable"]
			if cb.is_valid():
				cb.call(node)

func _on_tree_node_removed(node: Node) -> void:
	if _events.has("node_removed"):
		emit_event("node_removed", node)

# ---------------------------------------------------------------------------
# Live Defilade Game Tracking
# ---------------------------------------------------------------------------

func get_game() -> Node:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return null
	if tree.root.has_node("Main"):
		return tree.root.get_node("Main")
	return tree.current_scene

func is_in_match() -> bool:
	var g := get_game()
	if g == null or not is_instance_valid(g):
		return false
	if bool(g.get("_menu_backdrop")):
		return false
	var cfg = g.get("cfg")
	if cfg is Object and is_instance_valid(cfg) and bool(cfg.get("backdrop")):
		return false
	if bool(g.get("_menu_in_match")):
		return true
	return g.get("arena") != null

func _get_solo_split_script() -> Script:
	if not _solo_split_checked:
		_solo_split_checked = true
		if ResourceLoader.exists("res://scripts/core/solo_split.gd"):
			var sc = ResourceLoader.load("res://scripts/core/solo_split.gd")
			if sc is Script:
				_solo_split_script = sc
	return _solo_split_script

func _get_mp_split_script() -> Script:
	if not _mp_split_checked:
		_mp_split_checked = true
		if ResourceLoader.exists("res://scripts/core/mp_split.gd"):
			var sc = ResourceLoader.load("res://scripts/core/mp_split.gd")
			if sc is Script:
				_mp_split_script = sc
	return _mp_split_script

func _get_net_script() -> Script:
	if not _net_script_checked:
		_net_script_checked = true
		if ResourceLoader.exists("res://scripts/core/net.gd"):
			var sc = ResourceLoader.load("res://scripts/core/net.gd")
			if sc is Script:
				_net_script_cache = sc
	return _net_script_cache

func _get_solo_split_instance() -> Object:
	var g := get_game()
	if g != null and is_instance_valid(g) and g is Node:
		var ss = g.get_node_or_null("SoloSplit")
		if ss is Object and is_instance_valid(ss):
			return ss as Object
	var ss_scr := _get_solo_split_script()
	if ss_scr != null:
		var ssi = ss_scr.get("i")
		if ssi is Object and is_instance_valid(ssi):
			return ssi as Object
	return null

func _get_net_session() -> Object:
	var net_scr := _get_net_script()
	if net_scr != null:
		var sess = net_scr.get("session")
		if sess is Object and is_instance_valid(sess):
			return sess as Object
	var g := get_game()
	if g != null and is_instance_valid(g):
		var ng = g.get("net_game")
		if ng is Node and is_instance_valid(ng):
			var ns = ng.get_node_or_null("NetSession")
			if ns is Object and is_instance_valid(ns):
				return ns as Object
	return null

func get_battle_process_mode() -> String:
	var mode: String = str(config.get("battle_process", "auto")).strip_edges().to_lower()
	if mode in ["auto", "one", "two"]:
		return mode
	return "auto"

func set_battle_process_mode(mode: String) -> void:
	var clean: String = mode.strip_edges().to_lower()
	if not (clean in ["auto", "one", "two"]):
		clean = "auto"
	config["battle_process"] = clean
	_apply_solo_split_policy()
	save_config()

func get_mod_battle_process_override(mid: String) -> String:
	var map_v = config.get("battle_process_mods", {})
	if map_v is Dictionary and (map_v as Dictionary).has(mid):
		var v: String = str((map_v as Dictionary)[mid]).strip_edges().to_lower()
		if v in ["works", "one"]:
			return v
	return ""

func set_mod_battle_process_override(mid: String, mode: String) -> void:
	var map_v = config.get("battle_process_mods", {})
	var map: Dictionary = (map_v as Dictionary) if map_v is Dictionary else {}
	var clean: String = mode.strip_edges().to_lower()
	if clean in ["works", "one"]:
		map[mid] = clean
	else:
		map.erase(mid)
	config["battle_process_mods"] = map
	_apply_solo_split_policy()
	save_config()

func get_mod_default_battle_mode(mid: String) -> String:
	if not mods.has(mid):
		return "one"
	var manifest: Dictionary = mods[mid].get("manifest", {})
	var m_mode = manifest.get("battle_process", null)
	if m_mode != null:
		var ms: String = str(m_mode).strip_edges().to_lower()
		if ms in ["works", "one"]:
			return ms
	var tested_entry = TESTED_MODS.get(mid, null)
	if tested_entry is Dictionary:
		var ver_mode = (tested_entry as Dictionary).get(str(manifest.get("version", "")), null)
		if ver_mode != null:
			var vs: String = str(ver_mode).strip_edges().to_lower()
			if vs in ["works", "one"]:
				return vs
	return "one"

func get_mod_battle_mode(mid: String) -> String:
	if not mods.has(mid):
		return "one"
	var ov: String = get_mod_battle_process_override(mid)
	if ov != "":
		return ov
	return get_mod_default_battle_mode(mid)

func get_mods_needing_one_process() -> Array:
	var out: Array = []
	for mid_v in mod_order:
		var mid: String = str(mid_v)
		if mods.has(mid):
			var st: String = str(mods[mid].get("status", ""))
			if (st == "loaded" or st == "pending") and get_mod_battle_mode(mid) == "one":
				out.append(mid)
	return out

func get_game_split_default() -> bool:
	if _game_split_default == null:
		var ss_scr := _get_solo_split_script()
		if ss_scr != null:
			_game_split_default = bool(ss_scr.get("on"))
		else:
			return false
	return bool(_game_split_default)

func will_next_solo_use_two_processes() -> bool:
	if not get_game_split_default():
		return false
	var choice: String = get_battle_process_mode()
	if choice == "two":
		return true
	if choice == "one":
		return false
	return get_mods_needing_one_process().is_empty()

func _apply_solo_split_policy() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ss_scr := _get_solo_split_script()
	if ss_scr == null:
		return
	if bool(ss_scr.get("is_child")):
		return
	if _game_split_default == null:
		_game_split_default = bool(ss_scr.get("on"))
	var two: bool = will_next_solo_use_two_processes()
	# Keep legacy in-memory mirror aligned so older mods checking config["single_process_sp"]
	# do not fight the user's explicit battle_process selection.
	config["single_process_sp"] = not two
	if bool(ss_scr.get("on")) != two:
		ss_scr.set("on", two)
		log_msg("INFO", "DefiladeSE", "Next solo battle process mode: %s (policy=%s)." % [
			"two processes (SoloSplit)" if two else "one process",
			get_battle_process_mode(),
		])

func _is_mp_split_active() -> bool:
	var mp_scr := _get_mp_split_script()
	if mp_scr == null:
		return false
	if bool(mp_scr.get("child")) or bool(mp_scr.get("owner_joining")):
		return true
	var mps_inst = mp_scr.get("i")
	if mps_inst is Object and is_instance_valid(mps_inst):
		if bool(mps_inst.get("active")) or int(mps_inst.get("child_pid")) > 0:
			return true
	return false

func _track_solo_split_lifecycle() -> void:
	var ss := _get_solo_split_instance()
	if ss == null:
		_was_ss_joined = false
		_ended_battle_pid = 0
		return
	var cur_pid: int = int(ss.get("child_pid"))
	var is_joined: bool = ss.has_method("joined") and bool(ss.call("joined"))
	if cur_pid <= 0:
		_ended_battle_pid = 0
	elif _ended_battle_pid > 0 and cur_pid != _ended_battle_pid:
		_ended_battle_pid = 0
	if is_joined:
		_was_ss_joined = true
		_ended_battle_pid = 0
	elif _was_ss_joined:
		_was_ss_joined = false
		if cur_pid > 0:
			_ended_battle_pid = cur_pid
		_to_battle.clear()
		_steady_link_id = 0

func _is_net_session_off(g: Object) -> bool:
	var ng = g.get("net_game") if (g != null and is_instance_valid(g)) else null
	if ng is Object and is_instance_valid(ng):
		if bool(ng.get("_in_net_match")) and not bool(ng.get("_solo_started")):
			return false
	var net_sess: Object = null
	if ng is Node and is_instance_valid(ng):
		var ns_node = (ng as Node).get_node_or_null("NetSession")
		if ns_node is Object and is_instance_valid(ns_node):
			net_sess = ns_node as Object
	if net_sess == null:
		net_sess = _get_net_session()
	if net_sess != null:
		var net_scr = net_sess.get_script()
		if net_scr is Script:
			var scr_role = (net_scr as Script).get("role")
			if scr_role != null and int(scr_role) != 0:
				return false
		var inst_role = net_sess.get("role")
		if inst_role != null and int(inst_role) != 0:
			return false
		if net_sess.has_method("is_client") and bool(net_sess.call("is_client")):
			return false
		if net_sess.has_method("is_host") and bool(net_sess.call("is_host")):
			return false
		if int(net_sess.get("stage")) > 0:
			return false
		if net_sess.get("_peer") != null:
			return false
	var tree := get_tree()
	if tree != null:
		var mp := tree.get_multiplayer()
		if mp != null and mp.has_multiplayer_peer() and mp.multiplayer_peer != null:
			if mp.multiplayer_peer.get_class() != "OfflineMultiplayerPeer":
				if mp.get_peers().size() > 0:
					return false
	return true

func is_solo_split_active() -> bool:
	if _is_mp_split_active():
		return false
	var ss_scr := _get_solo_split_script()
	if ss_scr != null and bool(ss_scr.get("is_child")):
		return true
	var g := get_game()
	if g != null and is_instance_valid(g):
		var ss := _get_solo_split_instance()
		if ss != null:
			# Active SoloSplit link (true from just before connecting to the local battle until disconnect).
			if ss.has_method("joined") and bool(ss.call("joined")):
				return true
			# Cover the brief startup window before joined() turns true, while excluding a lingering
			# END_GRACE_S (~5s) shutdown PID and refusing to mask any active Net connection.
			# Never trust stale leftovers (SoloSplit.port/nonce or NetSession._address/_port).
			var pid: int = int(ss.get("child_pid"))
			if pid > 0 and pid != _ended_battle_pid and _is_net_session_off(g):
				return true
	return false

func is_online_mp() -> bool:
	var g := get_game()
	if g != null and is_instance_valid(g):
		# 1. Explicit Early Access Multiplayer Split check (MP_SPLIT host/child)
		if _is_mp_split_active():
			return true

		# 2. Explicit Early Access Single-Player SoloSplit check (local 127.0.0.1 split is NEVER Online MP)
		if is_solo_split_active():
			return false

		# 3. Direct Online / LAN / Steam Multiplayer check via NetGame / NetSession
		var ng = g.get("net_game")
		var net_sess: Object = null
		if ng is Node and is_instance_valid(ng):
			var ns_node = (ng as Node).get_node_or_null("NetSession")
			if ns_node is Object and is_instance_valid(ns_node):
				net_sess = ns_node as Object
		if net_sess == null:
			net_sess = _get_net_session()
		if net_sess != null:
			if net_sess.has_method("is_client") and bool(net_sess.call("is_client")):
				return true
			if net_sess.has_method("puppet") and bool(net_sess.call("puppet")):
				return true
			if net_sess.has_method("has_live_clients") and bool(net_sess.call("has_live_clients")):
				return true
			var cl = net_sess.get("clients")
			if cl is Dictionary and not (cl as Dictionary).is_empty():
				return true
			if net_sess.get("_peer") != null and int(net_sess.get("stage")) > 0:
				return true
		if ng is Object and is_instance_valid(ng):
			if bool(ng.get("_in_net_match")) and not bool(ng.get("_solo_started")):
				if net_sess == null:
					return true
				if int(net_sess.get("stage")) > 0:
					return true
	var tree := get_tree()
	if tree != null:
		var mp := tree.get_multiplayer()
		if mp != null and mp.has_multiplayer_peer() and mp.multiplayer_peer != null:
			if mp.multiplayer_peer.get_class() != "OfflineMultiplayerPeer":
				if mp.get_peers().size() > 0:
					return true
	return false

func _poll_game_state() -> void:
	_track_solo_split_lifecycle()
	var g := get_game()
	if g == null or not is_instance_valid(g):
		return

	var in_match := is_in_match()
	var match_over := bool(g.get("match_over"))

	if in_match and not _was_in_match:
		_was_in_match = true
		_was_match_over = false
		_seen_soldiers.clear()
		_seen_squads.clear()
		_seen_vehicles.clear()
		log_msg("INFO", "DefiladeSE", "Match started — notifying mods.")
		emit_event("match_started", g)
		if DisplayServer.get_name() != "headless" and get_battle_process_mode() == "auto" and get_game_split_default() and not is_online_mp() and not _battle_is_elsewhere():
			var blockers: Array = get_mods_needing_one_process()
			if not blockers.is_empty():
				var shown: Array = blockers.slice(0, 3)
				var suffix: String = (" (+%d)" % (blockers.size() - 3)) if blockers.size() > 3 else ""
				var lc: String = get_effective_ui_language()
				var fmt: String = str(_AUTO_ONE_TOAST.get(lc, _AUTO_ONE_TOAST["en"]))
				show_toast("DefiladeSE", fmt % [", ".join(shown), suffix], "info", 5.5)
	elif (not in_match and _was_in_match) or (match_over and not _was_match_over):
		_was_in_match = in_match
		_was_match_over = match_over
		var ss_end := _get_solo_split_instance()
		if ss_end != null:
			var end_pid: int = int(ss_end.get("child_pid"))
			if end_pid > 0 and not (ss_end.has_method("joined") and bool(ss_end.call("joined"))):
				_ended_battle_pid = end_pid
		_to_battle.clear()
		_steady_link_id = 0
		_steady_client_ids.clear()
		if _unit_kit != null and _unit_kit.has_method("on_match_ended"):
			_unit_kit.call("on_match_ended")
		emit_event("match_ended", g)

	if not in_match:
		_apply_solo_split_policy()
		return

	if _events.has("soldier_spawned"):
		_track_entities(g.get("soldiers"), _seen_soldiers, "soldier_spawned")
	if _events.has("squad_spawned"):
		_track_entities(g.get("squads"), _seen_squads, "squad_spawned")
	if _events.has("vehicle_spawned"):
		_track_entities(g.get("vehicles"), _seen_vehicles, "vehicle_spawned")

func _track_entities(arr: Variant, seen: Dictionary, event_name: String) -> void:
	if not (arr is Array):
		return
	for item in arr:
		if item is Object and is_instance_valid(item):
			var iid: int = (item as Object).get_instance_id()
			if not seen.has(iid):
				seen[iid] = true
				emit_event(event_name, item)

# ---------------------------------------------------------------------------
# Two-Process SoloSplit Bridge, Battle Actions (API v4) & ENet Steady Link
# Strictly scoped to local SoloSplit single-player battles (never Online MP).
# ---------------------------------------------------------------------------

func _in_battle_process() -> bool:
	if _is_mp_split_active():
		return false
	var ss_scr := _get_solo_split_script()
	return DisplayServer.get_name() == "headless" and ss_scr != null and bool(ss_scr.get("is_child"))

func _battle_is_elsewhere() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	if _is_mp_split_active() or is_online_mp():
		return false
	var ss_scr := _get_solo_split_script()
	if ss_scr == null or bool(ss_scr.get("is_child")):
		return false
	var ss := _get_solo_split_instance()
	if ss == null:
		return false
	if ss.has_method("joined") and bool(ss.call("joined")):
		return true
	var pid: int = int(ss.get("child_pid"))
	var g := get_game()
	return pid > 0 and pid != _ended_battle_pid and (g == null or _is_net_session_off(g))

func _get_live_stage_value() -> int:
	var net_scr := _get_net_script()
	if net_scr != null:
		var stage_map = net_scr.get_script_constant_map().get("Stage", {})
		if stage_map is Dictionary:
			return int((stage_map as Dictionary).get("LIVE", 4))
	return 4

func _is_loopback_addr(addr: String) -> bool:
	var a: String = addr.strip_edges().to_lower()
	if a in _LOOPBACK_ADDRS:
		return true
	if a.is_valid_ip_address() and (a.begins_with("127.") or a.begins_with("::ffff:127.")):
		return true
	return false

func _is_loopback_peer(session: Object, peer_id: int) -> bool:
	if session == null or not is_instance_valid(session) or peer_id <= 0:
		return false
	var peer = session.get("_peer")
	if not (peer is ENetMultiplayerPeer):
		return false
	var enet_peer: ENetMultiplayerPeer = peer as ENetMultiplayerPeer
	if enet_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return false
	if enet_peer.get_unique_id() == peer_id:
		return false
	var link: ENetPacketPeer = enet_peer.get_peer(peer_id)
	if link == null:
		return false
	return _is_loopback_addr(str(link.get_remote_address()))

func _clone_plain(v: Variant) -> Variant:
	if v is Array:
		return (v as Array).duplicate(true)
	if v is Dictionary:
		return (v as Dictionary).duplicate(true)
	return v

func where() -> String:
	if _in_battle_process():
		return "battle"
	return "window" if _battle_is_elsewhere() else "both"

func _is_plain_value(v: Variant, depth: int = 0) -> bool:
	if depth > 10:
		return false
	match typeof(v):
		TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME, \
		TYPE_VECTOR2, TYPE_VECTOR2I, TYPE_VECTOR3, TYPE_VECTOR3I, TYPE_VECTOR4, TYPE_VECTOR4I, \
		TYPE_RECT2, TYPE_RECT2I, TYPE_COLOR, TYPE_QUATERNION, TYPE_BASIS, TYPE_TRANSFORM3D, \
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, \
		TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_STRING_ARRAY, \
		TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_VECTOR3_ARRAY, TYPE_PACKED_COLOR_ARRAY:
			return true
		TYPE_ARRAY:
			for elem in (v as Array):
				if not _is_plain_value(elem, depth + 1):
					return false
			return true
		TYPE_DICTIONARY:
			var d: Dictionary = v as Dictionary
			for k in d.keys():
				if not _is_plain_value(k, depth + 1) or not _is_plain_value(d[k], depth + 1):
					return false
			return true
		_:
			return false

func register_battle_action(mid: String, action: String, callback: Callable) -> void:
	if mid == "" or action == "" or not callback.is_valid():
		return
	if not battle_actions.has(mid):
		battle_actions[mid] = {}
	var actions_map: Dictionary = battle_actions[mid]
	actions_map[action] = callback

func in_battle(mid: String, action: String, values: Dictionary = {}) -> bool:
	if is_online_mp() or action == "":
		return false
	if not mods.has(mid) or str(mods[mid].get("status", "")) != "loaded":
		return false
	if not _is_plain_value(values):
		log_msg("WARN", mid, "in_battle('%s') rejected: payload must contain only plain values (no Objects/Nodes)." % action)
		return false
	if _battle_is_elsewhere():
		_tell_battle("action", mid, action, values.duplicate(true))
		return true
	if not battle_actions.has(mid) or not (battle_actions[mid] as Dictionary).has(action):
		log_msg("WARN", mid, "in_battle('%s') skipped: action is not registered." % action)
		return false
	return _run_battle_action(mid, action, values)

func _run_battle_action(mid: String, action: String, values: Variant) -> bool:
	if is_online_mp() or not (values is Dictionary):
		return false
	if not mods.has(mid) or str(mods[mid].get("status", "")) != "loaded":
		return false
	if not battle_actions.has(mid):
		return false
	var actions_map: Dictionary = battle_actions[mid]
	var cb = actions_map.get(action, Callable())
	if not (cb is Callable) or not (cb as Callable).is_valid():
		return false
	(cb as Callable).call(values)
	return true

func _tell_battle(kind: String, mid: String, what: String, value: Variant) -> void:
	if not _battle_is_elsewhere():
		return
	if not _is_plain_value(value):
		return
	var safe_val: Variant = _clone_plain(value)
	if kind == "setting":
		for i in range(_to_battle.size() - 1, -1, -1):
			var prev: Array = _to_battle[i]
			if prev[0] == "setting" and prev[1] == mid and prev[2] == what:
				_to_battle.remove_at(i)
	if _to_battle.size() >= MAX_BATTLE_QUEUE:
		_to_battle.pop_front()
	_to_battle.append([kind, mid, what, safe_val])

func _run_battle_link() -> void:
	_track_solo_split_lifecycle()
	if _in_battle_process():
		if is_online_mp():
			return
		var own := _get_net_session()
		if own != null:
			var handlers = own.get("handlers")
			if handlers is Dictionary:
				var hdict: Dictionary = handlers as Dictionary
				if own.get_instance_id() != _listening_session_id or not hdict.has(BATTLE_MSG):
					_listening_session_id = own.get_instance_id()
					hdict[BATTLE_MSG] = _on_battle_message
		return

	if _to_battle.is_empty():
		return
	if not _battle_is_elsewhere():
		_to_battle.clear()
		return
	var ss := _get_solo_split_instance()
	if ss == null or not ss.has_method("joined") or not bool(ss.call("joined")):
		return
	var net_scr := _get_net_script()
	var session := _get_net_session()
	if net_scr == null or session == null:
		return
	if int(session.get("stage")) != _get_live_stage_value():
		return
	if not _is_loopback_peer(session, 1):
		return
	if not net_scr.has_method("packet") or not session.has_method("send"):
		return
	for msg in _to_battle:
		var pkt = net_scr.call("packet", BATTLE_MSG)
		if pkt is StreamPeerBuffer:
			(pkt as StreamPeerBuffer).put_var(msg, false)
			session.call("send", pkt, 1)
	_to_battle.clear()

func _on_battle_message(from_id: int, packet: StreamPeerBuffer) -> void:
	if not _in_battle_process() or is_online_mp() or packet == null:
		return
	if packet.get_available_bytes() < 4:
		return
	var own := _get_net_session()
	if own == null or int(own.get("stage")) != _get_live_stage_value():
		return
	if not _is_loopback_peer(own, from_id):
		return
	var m = packet.get_var(false)
	if not (m is Array) or (m as Array).size() != 4:
		return
	var arr: Array = m as Array
	if not (arr[0] is String) or not (arr[1] is String) or not (arr[2] is String):
		return
	var kind: String = arr[0] as String
	var mid: String = arr[1] as String
	var what: String = arr[2] as String
	var payload: Variant = arr[3]
	if not mods.has(mid) or str(mods[mid].get("status", "")) != "loaded":
		return
	if not _is_plain_value(payload):
		return
	match kind:
		"setting":
			set_setting(mid, what, payload)
		"action":
			_run_battle_action(mid, what, payload)

func _keep_link_steady() -> void:
	# 1. Headless SoloSplit battle server -> disable outgoing throttle on loopback client peer(s)
	if _in_battle_process():
		if is_online_mp():
			_steady_client_ids.clear()
			return
		var own := _get_net_session()
		if own == null:
			_steady_client_ids.clear()
			return
		var s_peer = own.get("_peer")
		if not (s_peer is ENetMultiplayerPeer):
			_steady_client_ids.clear()
			return
		var enet_srv: ENetMultiplayerPeer = s_peer as ENetMultiplayerPeer
		if enet_srv.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
			_steady_client_ids.clear()
			return
		var own_uid: int = enet_srv.get_unique_id()
		var clients_v = own.get("clients")
		if clients_v is Dictionary:
			for cid_v in (clients_v as Dictionary).keys():
				var cid: int = int(cid_v)
				if cid <= 0 or cid == own_uid:
					continue
				var clink: ENetPacketPeer = enet_srv.get_peer(cid)
				if clink == null:
					continue
				var clid: int = clink.get_instance_id()
				if int(_steady_client_ids.get(cid, 0)) == clid:
					continue
				if _is_loopback_addr(str(clink.get_remote_address())):
					clink.throttle_configure(5000, 2, 0)
					_steady_client_ids[cid] = clid
					log_msg("INFO", "DefiladeSE", "Configured steady local SoloSplit ENet server link (peer %d)." % cid)
		return

	# 2. Main display window -> disable outgoing throttle on loopback server peer (1)
	if not _battle_is_elsewhere():
		_steady_link_id = 0
		return
	var ss := _get_solo_split_instance()
	if ss == null or not ss.has_method("joined") or not bool(ss.call("joined")):
		_steady_link_id = 0
		return
	var session := _get_net_session()
	if session == null:
		return
	var peer = session.get("_peer")
	if not (peer is ENetMultiplayerPeer):
		return
	var enet_peer: ENetMultiplayerPeer = peer as ENetMultiplayerPeer
	if enet_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		_steady_link_id = 0
		return
	if enet_peer.get_unique_id() == 1:
		return
	var link: ENetPacketPeer = enet_peer.get_peer(1)
	if link == null:
		return
	var lid: int = link.get_instance_id()
	if lid == _steady_link_id:
		return
	if _is_loopback_addr(str(link.get_remote_address())):
		link.throttle_configure(5000, 2, 0)
		_steady_link_id = lid
		log_msg("INFO", "DefiladeSE", "Configured steady local SoloSplit ENet link (loopback anti-throttle active).")

func _cleanup_battle_link() -> void:
	_to_battle.clear()
	_steady_link_id = 0
	_steady_client_ids.clear()
	_ended_battle_pid = 0
	_was_ss_joined = false
	if _listening_session_id != 0:
		var own: Object = null
		if is_instance_id_valid(_listening_session_id):
			own = instance_from_id(_listening_session_id)
		if own == null:
			own = _get_net_session()
		if own != null and is_instance_valid(own) and own.get_instance_id() == _listening_session_id:
			var handlers = own.get("handlers")
			if handlers is Dictionary:
				(handlers as Dictionary).erase(BATTLE_MSG)
		_listening_session_id = 0

# ---------------------------------------------------------------------------
# MCM Settings & Hotkeys
# ---------------------------------------------------------------------------

func register_setting(mid: String, key: String, spec: Dictionary) -> Variant:
	if not registered_settings.has(mid):
		registered_settings[mid] = []
	var s := spec.duplicate(true)
	s["key"] = key
	if not s.has("label"): s["label"] = key
	if not s.has("type"): s["type"] = "bool"
	if not s.has("default"): s["default"] = false
	registered_settings[mid].append(s)

	var all_saved_v = config.get("mod_settings", {})
	var all_saved: Dictionary = (all_saved_v as Dictionary) if all_saved_v is Dictionary else {}
	if not all_saved.has(mid) or not (all_saved[mid] is Dictionary):
		all_saved[mid] = {}
	if not (all_saved[mid] as Dictionary).has(key):
		(all_saved[mid] as Dictionary)[key] = s["default"]
		config["mod_settings"] = all_saved
	return (all_saved[mid] as Dictionary)[key]

func get_setting(mid: String, key: String, default_val: Variant = null) -> Variant:
	var all_saved_v = config.get("mod_settings", {})
	if all_saved_v is Dictionary:
		var all_saved: Dictionary = all_saved_v as Dictionary
		if all_saved.has(mid) and all_saved[mid] is Dictionary:
			var md: Dictionary = all_saved[mid] as Dictionary
			if md.has(key):
				return md[key]
	return default_val

func set_setting(mid: String, key: String, value: Variant) -> void:
	var sk: String = "%s::%s" % [mid, key]
	var depth: int = int(_setting_depth.get(sk, 0))
	if depth >= 2:
		return
	var all_saved_v = config.get("mod_settings", {})
	var all_saved: Dictionary = (all_saved_v as Dictionary) if all_saved_v is Dictionary else {}
	if not all_saved.has(mid) or not (all_saved[mid] is Dictionary):
		all_saved[mid] = {}
	var md: Dictionary = all_saved[mid] as Dictionary
	if depth > 0 and md.has(key) and md[key] == value:
		return
	md[key] = value
	config["mod_settings"] = all_saved
	save_config()

	# Relay before invoking callbacks so any api.in_battle() inside callbacks observes the new value
	# and clamping callbacks coalesce cleanly instead of being overwritten by the outer call.
	_tell_battle("setting", mid, key, value)

	_setting_depth[sk] = depth + 1
	# Invoke registered setting callback if any
	if registered_settings.has(mid):
		for s in registered_settings[mid]:
			if s["key"] == key and s.has("callback"):
				var cb = s["callback"]
				if cb is Callable and cb.is_valid():
					cb.call(value)
	emit_event("setting_changed", { "mod_id": mid, "key": key, "value": value })
	if depth <= 0:
		_setting_depth.erase(sk)
	else:
		_setting_depth[sk] = depth

func register_hotkey(mid: String, action_id: String, keycode: int, description: String, callback: Callable) -> void:
	registered_hotkeys.append({
		"mod_id": mid,
		"action_id": action_id,
		"keycode": keycode,
		"description": description,
		"callable": callback,
	})

func register_quick_button(mid: String, action_id: String, label: String, hotkey_text: String, callback: Callable, order: int = 100) -> void:
	registered_quick_buttons = registered_quick_buttons.filter(func(b):
		return not (str(b.get("mod_id", "")) == mid and str(b.get("action_id", "")) == action_id)
	)
	registered_quick_buttons.append({
		"mod_id": mid,
		"action_id": action_id,
		"label": label,
		"hotkey": hotkey_text,
		"callable": callback,
		"order": order,
	})
	registered_quick_buttons.sort_custom(func(a, b):
		var oa: int = int(a.get("order", 100))
		var ob: int = int(b.get("order", 100))
		if oa != ob:
			return oa < ob
		return str(a.get("label", "")) < str(b.get("label", ""))
	)
	dock_changed.emit()

func unregister_quick_button(mid: String, action_id: String) -> void:
	var prev_sz: int = registered_quick_buttons.size()
	registered_quick_buttons = registered_quick_buttons.filter(func(b):
		return not (str(b.get("mod_id", "")) == mid and str(b.get("action_id", "")) == action_id)
	)
	if registered_quick_buttons.size() != prev_sz:
		dock_changed.emit()

func show_toast(source: String, message: String, kind: String = "info", duration: float = 3.0) -> void:
	if not bool(config.get("show_toasts", true)):
		return
	var clean_msg: String = message.strip_edges()
	if clean_msg.is_empty():
		return
	toast_requested.emit(source, clean_msg, kind, clampf(duration, 1.0, 12.0))

# ---------------------------------------------------------------------------
# Node Search & API Dumper
# ---------------------------------------------------------------------------

func find_nodes(name_pattern: String = "*", class_filter: String = "") -> Array:
	var out := []
	_walk_nodes(get_tree().root, name_pattern, class_filter, out)
	return out

func _walk_nodes(node: Node, name_pattern: String, class_filter: String, out: Array) -> void:
	if node.name.matchn(name_pattern):
		if class_filter == "" or node.is_class(class_filter):
			out.append(node)
	for c in node.get_children():
		_walk_nodes(c, name_pattern, class_filter, out)

func find_nodes_by_script(fragment: String) -> Array:
	var out := []
	var frag := fragment.to_lower()
	_walk_script_nodes(get_tree().root, frag, out)
	return out

func _walk_script_nodes(node: Node, frag: String, out: Array) -> void:
	var scr: Script = node.get_script()
	if scr != null and frag in scr.resource_path.to_lower():
		out.append(node)
	for c in node.get_children():
		_walk_script_nodes(c, frag, out)

func dump_game_api(filename: String = "defilade_api_dump.json") -> String:
	var dump_dir := se_dir.path_join("dumps")
	DirAccess.make_dir_recursive_absolute(dump_dir)
	var out_path := dump_dir.path_join(filename)

	var dump := {
		"defiladese_version": SE_VERSION,
		"godot_version": Engine.get_version_info(),
		"dumped_at": Time.get_datetime_string_from_system(),
		"singletons": Array(Engine.get_singleton_list()),
		"loaded_mods": mod_order,
		"scene_tree": [],
	}
	for child in get_tree().root.get_children():
		dump["scene_tree"].append(_serialize_node_api(child, 4))

	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(dump, "\t"))
		f.close()
		log_msg("INFO", "DefiladeSE", "Dumped live Game API to: " + out_path)
		return out_path
	log_msg("ERROR", "DefiladeSE", "Failed to write dump: " + out_path)
	return ""

func _serialize_node_api(node: Node, max_depth: int, depth: int = 0) -> Dictionary:
	var info := {
		"name": str(node.name),
		"class": node.get_class(),
		"path": str(node.get_path()),
		"script": "",
		"properties": [],
		"methods": [],
		"signals": [],
		"children": [],
	}
	var scr: Script = node.get_script()
	if scr != null:
		info["script"] = scr.resource_path
		for p in scr.get_script_property_list():
			var pn := str(p.get("name", ""))
			if pn == "" or pn.ends_with(".gd") or pn.ends_with(".gdc"):
				continue
			var v = node.get(pn)
			var vstr := "<%s>" % v.get_class() if v is Object else (
				"Array[%d]" % v.size() if v is Array else (
					"Dict[%d]" % v.size() if v is Dictionary else str(v).substr(0, 80)
				)
			)
			info["properties"].append({ "name": pn, "type": int(p.get("type", 0)), "sample": vstr })
		for m in scr.get_script_method_list():
			var args := []
			for a in m.get("args", []):
				args.append(str(a.get("name", "")))
			info["methods"].append("%s(%s)" % [str(m.get("name", "")), ", ".join(args)])
		for s in scr.get_script_signal_list():
			info["signals"].append(str(s.get("name", "")))

	if depth < max_depth:
		var count := 0
		for c in node.get_children():
			if count >= 50:
				info["children"].append({ "truncated": node.get_child_count() - count })
				break
			info["children"].append(_serialize_node_api(c, max_depth, depth + 1))
			count += 1
	else:
		info["child_count"] = node.get_child_count()
	return info

# ---------------------------------------------------------------------------
# Console Expression Evaluator (for Mod Menu Console Tab)
# ---------------------------------------------------------------------------

func eval_expression(code: String, selected_node: Node = null) -> Dictionary:
	var expr := Expression.new()
	var names := PackedStringArray(["se", "game", "root", "tree", "selected", "engine"])
	var values := [self, get_game(), get_tree().root, get_tree(), selected_node, Engine]
	var parse_err := expr.parse(code, names)
	if parse_err != OK:
		return { "ok": false, "text": "Parse error: " + expr.get_error_text() }
	var res = expr.execute(values, self, false)
	if expr.has_execute_failed():
		return { "ok": false, "text": "Eval error: " + expr.get_error_text() }
	return { "ok": true, "text": str(res), "value": res }

# ---------------------------------------------------------------------------
# In-Game Mod Menu Lifecycle
# ---------------------------------------------------------------------------

func _mount_mod_menu() -> void:
	var ui_path := se_dir.path_join("ui/ModMenu.gd")
	_ui_script = compile_script_file(ui_path)
	if _ui_script == null:
		log_msg("WARN", "DefiladeSE", "ModMenu.gd could not be loaded from: " + ui_path)
		return
	var ui_node = _ui_script.new()
	if ui_node is CanvasLayer:
		ui_node.name = "DefiladeSE_ModMenu"
		add_child(ui_node)
		_mod_menu = ui_node
		if _mod_menu.has_method("setup"):
			_mod_menu.call("setup", self)
		log_msg("INFO", "DefiladeSE", "In-Game Mod Menu mounted (Press F9 to toggle).")

func toggle_mod_menu() -> void:
	if _mod_menu and _mod_menu.has_method("toggle_menu"):
		_mod_menu.call("toggle_menu")

# ---------------------------------------------------------------------------
# Automated Self-Test (triggered only via -- --defiladese-self-test)
# ---------------------------------------------------------------------------

func _run_self_test() -> void:
	await get_tree().create_timer(0.5).timeout
	var ui_opened := false
	if _mod_menu != null and _mod_menu.has_method("set_menu_open"):
		_mod_menu.call("set_menu_open", true)
		await get_tree().process_frame
		await get_tree().process_frame
		var g := get_game()
		if g and _mod_menu.has_method("_inspect_node"):
			_mod_menu.call("_inspect_node", g)
			await get_tree().process_frame
			await get_tree().process_frame
		var vp_tex := get_viewport().get_texture()
		if vp_tex != null:
			var img := vp_tex.get_image()
			if img != null and not img.is_empty():
				DirAccess.make_dir_recursive_absolute(se_dir.path_join("dumps"))
				img.save_png(se_dir.path_join("dumps/modmenu_preview.png"))
		ui_opened = true
	var report := {
		"se_version": SE_VERSION,
		"game_found": get_game() != null,
		"game_name": get_game().name if get_game() else "",
		"mods_discovered": mod_order.size(),
		"mods_status": {},
		"settings_count": 0,
		"hotkeys_count": registered_hotkeys.size(),
		"console_test": eval_expression("game.name + ':' + str(game.cam_pitch)"),
		"dump_path": dump_game_api("selftest_api_dump.json"),
		"ui_mounted": _mod_menu != null,
		"ui_menu_opened": ui_opened,
	}
	for mid in mod_order:
		report["mods_status"][mid] = { "status": mods[mid]["status"], "error": mods[mid]["error"] }
	for mid in registered_settings.keys():
		report["settings_count"] += registered_settings[mid].size()

	var out_path := se_dir.path_join("dumps/selftest_report.json")
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report, "\t"))
		f.close()
	log_msg("INFO", "DefiladeSE", "Self-test completed -> " + out_path)
	get_tree().quit(0)
