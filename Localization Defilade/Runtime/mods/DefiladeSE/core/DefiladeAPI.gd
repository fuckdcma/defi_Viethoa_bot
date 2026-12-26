extends RefCounted

# DefiladeSE Public Modder API (v1.3.0)
# Passed to each mod's _mod_init(api) / _mod_ready(api).

const API_VERSION := 4
const SE_VERSION := "1.3.0"

var _se: Node = null
var mod_id: String = ""
var mod_dir: String = ""
var manifest: Dictionary = {}

func _init(se_node: Node, p_mod_id: String, p_mod_dir: String, p_manifest: Dictionary) -> void:
	_se = se_node
	mod_id = p_mod_id
	mod_dir = p_mod_dir
	manifest = p_manifest

# ---------------------------------------------------------------------------
# Logging
# ---------------------------------------------------------------------------

func log_info(msg: String) -> void:
	_se.call("log_msg", "INFO", mod_id, msg)

func log_warn(msg: String) -> void:
	_se.call("log_msg", "WARN", mod_id, msg)

func log_error(msg: String) -> void:
	_se.call("log_msg", "ERROR", mod_id, msg)

# ---------------------------------------------------------------------------
# Core Engine & Defilade Live Accessors
# ---------------------------------------------------------------------------

func get_se() -> Node:
	return _se

func get_tree() -> SceneTree:
	return _se.get_tree()

func get_root() -> Window:
	return _se.get_tree().root

func get_game() -> Node:
	return _se.call("get_game")

func get_camera() -> Camera3D:
	var g := get_game()
	if g and g.get("camera") is Camera3D:
		return g.get("camera")
	return get_root().get_camera_3d()

func is_in_match() -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("is_in_match"):
		return bool(_se.call("is_in_match"))
	var g := get_game()
	if g == null:
		return false
	return bool(g.get("_menu_in_match")) or g.get("arena") != null

func is_online_mp() -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("is_online_mp"):
		return bool(_se.call("is_online_mp"))
	return false

func is_solo_split_active() -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("is_solo_split_active"):
		return bool(_se.call("is_solo_split_active"))
	return false

# ---------------------------------------------------------------------------
# Two-Process SoloSplit Battle Bridge (DefiladeSE v1.3.0+, API v4)
# ---------------------------------------------------------------------------

func where() -> String:
	if _se != null and is_instance_valid(_se) and _se.has_method("where"):
		return str(_se.call("where"))
	return "both"

func register_battle_action(action: String, callback: Callable) -> void:
	if _se != null and is_instance_valid(_se) and _se.has_method("register_battle_action"):
		_se.call("register_battle_action", mod_id, action, callback)

func in_battle(action: String, values: Dictionary = {}) -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("in_battle"):
		return bool(_se.call("in_battle", mod_id, action, values))
	return false

func get_battle_process_mode() -> String:
	if _se != null and is_instance_valid(_se) and _se.has_method("get_battle_process_mode"):
		return str(_se.call("get_battle_process_mode"))
	return "auto"

func get_soldiers() -> Array:
	var g := get_game()
	if g == null:
		return []
	var arr = g.get("soldiers")
	return arr if arr is Array else []

func get_squads() -> Array:
	var g := get_game()
	if g == null:
		return []
	var arr = g.get("squads")
	return arr if arr is Array else []

func get_vehicles() -> Array:
	var g := get_game()
	if g == null:
		return []
	var arr = g.get("vehicles")
	return arr if arr is Array else []

func get_player_team() -> int:
	var g := get_game()
	if g == null:
		return 0
	return int(g.get("player_team"))

func get_team_faction(team: int) -> int:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("get_team_faction"):
		return int(uk.call("get_team_faction", team))
	return clampi(team, 0, 2)

func get_game_prop(prop_name: String, default_val: Variant = null) -> Variant:
	var g := get_game()
	if g == null:
		return default_val
	return get_prop(g, prop_name, default_val)

func set_game_prop(prop_name: String, value: Variant) -> bool:
	var g := get_game()
	if g == null:
		return false
	return set_prop(g, prop_name, value)

# ---------------------------------------------------------------------------
# Safe Reflection & Node Query Helpers
# ---------------------------------------------------------------------------

func has_prop(obj: Object, prop_name: String) -> bool:
	if obj == null or not is_instance_valid(obj):
		return false
	for p in obj.get_property_list():
		if str(p.get("name", "")) == prop_name:
			return true
	return false

func get_prop(obj: Object, prop_name: String, default_val: Variant = null) -> Variant:
	if obj == null or not is_instance_valid(obj):
		return default_val
	if not has_prop(obj, prop_name):
		return default_val
	var v = obj.get(prop_name)
	return default_val if v == null else v

func set_prop(obj: Object, prop_name: String, value: Variant) -> bool:
	if obj == null or not is_instance_valid(obj):
		return false
	if not has_prop(obj, prop_name):
		return false
	obj.set(prop_name, value)
	return true

func scale_prop(obj: Object, prop_name: String, multiplier: float) -> bool:
	if not has_prop(obj, prop_name):
		return false
	var cur = obj.get(prop_name)
	if cur is int:
		obj.set(prop_name, int(round(float(cur) * multiplier)))
		return true
	elif cur is float:
		obj.set(prop_name, cur * multiplier)
		return true
	return false

func find_nodes(name_pattern: String = "*", class_filter: String = "") -> Array:
	return _se.call("find_nodes", name_pattern, class_filter)

func find_nodes_by_script(path_fragment: String) -> Array:
	return _se.call("find_nodes_by_script", path_fragment)

func add_overlay(node: Node) -> void:
	_se.call("add_mod_node", mod_id, node)

# ---------------------------------------------------------------------------
# Event Bus & Node Watchers
# Built-in events:
#   "match_started"    (game: Node)
#   "match_ended"      (game: Node)
#   "soldier_spawned"  (soldier: Object)
#   "squad_spawned"    (squad: Object)
#   "vehicle_spawned"  (vehicle: Object)
#   "node_added"       (node: Node)
#   "node_removed"     (node: Node)
#   "tick"             (delta: float)
#   "setting_changed"  (mod_id: String, key: String, value: Variant)
# ---------------------------------------------------------------------------

func on(event_name: String, callback: Callable) -> void:
	_se.call("subscribe_event", mod_id, event_name, callback)

func emit(event_name: String, payload: Variant = null) -> void:
	_se.call("emit_event", event_name, payload)

func watch_nodes(class_or_script_match: String, callback: Callable) -> void:
	_se.call("register_node_watcher", mod_id, class_or_script_match, callback)

# ---------------------------------------------------------------------------
# MCM — Mod Configuration Menu (Auto-rendered inside F9 Mod Menu)
# spec keys:
#   type: "bool" | "float" | "int" | "choice" | "string" | "action"
#   label: String
#   description: String (optional)
#   default: Variant
#   min / max / step (for float/int)
#   options: Array[String] (for choice)
#   callback: Callable (called when value changes or action button pressed)
# ---------------------------------------------------------------------------

func register_setting(key: String, spec: Dictionary) -> Variant:
	return _se.call("register_setting", mod_id, key, spec)

func get_setting(key: String, default_val: Variant = null) -> Variant:
	return _se.call("get_setting", mod_id, key, default_val)

func set_setting(key: String, value: Variant) -> void:
	_se.call("set_setting", mod_id, key, value)

# ---------------------------------------------------------------------------
# Hotkeys
# ---------------------------------------------------------------------------

func register_hotkey(action_id: String, keycode: int, description: String, callback: Callable) -> void:
	_se.call("register_hotkey", mod_id, action_id, keycode, description, callback)

# ---------------------------------------------------------------------------
# Centralized Mod Dock & Toast Notifications (DefiladeSE v1.1.0+)
# Register quick-access buttons in the single collapsible Mod Dock instead
# of stacking separate corner overlays, and emit clean top-center toasts.
# ---------------------------------------------------------------------------

func register_quick_button(action_id: String, label: String, hotkey_text: String, callback: Callable, order: int = 100) -> void:
	_se.call("register_quick_button", mod_id, action_id, label, hotkey_text, callback, order)

func unregister_quick_button(action_id: String) -> void:
	_se.call("unregister_quick_button", mod_id, action_id)

func notify(message: String, kind: String = "info", duration: float = 3.0) -> void:
	var src: String = str(manifest.get("short_name", manifest.get("name", mod_id)))
	_se.call("show_toast", src, message, kind, duration)

func show_toast(message: String, kind: String = "info", duration: float = 3.0) -> void:
	notify(message, kind, duration)

# ---------------------------------------------------------------------------
# Runtime Script & External Asset Loading (relative to mod_dir or absolute)
# ---------------------------------------------------------------------------

func resolve_path(rel_or_abs: String) -> String:
	if rel_or_abs.begins_with("res://") or rel_or_abs.begins_with("user://") or rel_or_abs.contains(":"):
		return rel_or_abs
	return mod_dir.path_join(rel_or_abs)

func load_script(rel_or_abs_path: String) -> GDScript:
	return _se.call("compile_script_file", resolve_path(rel_or_abs_path))

func load_json(rel_or_abs_path: String, default_val: Variant = {}) -> Variant:
	var p := resolve_path(rel_or_abs_path)
	if not FileAccess.file_exists(p):
		return default_val
	var txt := FileAccess.get_file_as_string(p)
	if txt.length() > 0 and txt.unicode_at(0) == 0xFEFF:
		txt = txt.substr(1)
	var parsed = JSON.parse_string(txt)
	return default_val if parsed == null else parsed

func save_json(rel_or_abs_path: String, data: Variant) -> bool:
	var p := resolve_path(rel_or_abs_path)
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return true

func load_texture(rel_or_abs_path: String) -> Texture2D:
	var p := resolve_path(rel_or_abs_path)
	var img := Image.load_from_file(p)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)

func load_audio(rel_or_abs_path: String) -> AudioStream:
	var p := resolve_path(rel_or_abs_path)
	match p.get_extension().to_lower():
		"ogg":
			return AudioStreamOggVorbis.load_from_file(p)
		"wav":
			return AudioStreamWAV.load_from_file(p)
		"mp3":
			return AudioStreamMP3.load_from_file(p)
	return null

func load_gltf(rel_or_abs_path: String) -> Node3D:
	var p := resolve_path(rel_or_abs_path)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(p, state) != OK:
		return null
	return doc.generate_scene(state) as Node3D

func get_gltf_cached(rel_or_abs_path: String) -> Node3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("get_gltf_cached"):
		return uk.call("get_gltf_cached", mod_id, resolve_path(rel_or_abs_path)) as Node3D
	return load_gltf(rel_or_abs_path)

func get_texture_cached(rel_or_abs_path: String) -> Texture2D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("get_texture_cached"):
		return uk.call("get_texture_cached", mod_id, resolve_path(rel_or_abs_path)) as Texture2D
	return load_texture(rel_or_abs_path)

# ---------------------------------------------------------------------------
# Safe Unit, Uniform/Camo & Weapon Modding Helpers (DefiladeSE v1.2.0+, API v3)
# Non-destructive, multi-rig safe, and 100% auto-reverted on unload/hot-reload.
# ---------------------------------------------------------------------------

func _get_unit_kit() -> Object:
	if _se != null and is_instance_valid(_se) and _se.has_method("get_unit_kit"):
		var uk: Variant = _se.call("get_unit_kit")
		if uk is Object and is_instance_valid(uk):
			return uk as Object
	return null

func get_soldier_info(soldier: Object) -> Dictionary:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("get_soldier_info"):
		return uk.call("get_soldier_info", soldier) as Dictionary
	return { "valid": false }

func find_soldier_skeleton(soldier: Object) -> Skeleton3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("find_soldier_skeleton"):
		return uk.call("find_soldier_skeleton", soldier) as Skeleton3D
	return null

func find_soldier_weapon_node(soldier: Object, slot: String = "primary") -> Node3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("find_soldier_weapon_node"):
		return uk.call("find_soldier_weapon_node", soldier, slot) as Node3D
	return null

func set_uniform_camo(soldier: Object, spec: Dictionary) -> int:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("set_uniform_camo"):
		return int(uk.call("set_uniform_camo", mod_id, soldier, spec, Callable(self, "resolve_path")))
	return 0

func set_node_material(node: Node3D, spec: Dictionary) -> int:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("set_node_material"):
		return int(uk.call("set_node_material", mod_id, node, spec, Callable(self, "resolve_path")))
	return 0

func swap_soldier_model(soldier: Object, glb_rel_or_abs_path: String, opts: Dictionary = {}) -> MeshInstance3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("swap_soldier_model"):
		return uk.call("swap_soldier_model", mod_id, soldier, resolve_path(glb_rel_or_abs_path), opts, Callable(self, "resolve_path")) as MeshInstance3D
	return null

func attach_to_bone(soldier: Object, bone_name: String, glb_rel_or_abs_path: String, opts: Dictionary = {}) -> BoneAttachment3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("attach_to_bone"):
		return uk.call("attach_to_bone", mod_id, soldier, bone_name, resolve_path(glb_rel_or_abs_path), opts, Callable(self, "resolve_path")) as BoneAttachment3D
	return null

func swap_soldier_weapon(soldier: Object, glb_rel_or_abs_path: String, opts: Dictionary = {}) -> Node3D:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("swap_soldier_weapon"):
		return uk.call("swap_soldier_weapon", mod_id, soldier, resolve_path(glb_rel_or_abs_path), opts, Callable(self, "resolve_path")) as Node3D
	return null

func customize_soldier_weapon(soldier: Object, overrides: Dictionary, opts: Dictionary = {}) -> Object:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("customize_soldier_weapon"):
		return uk.call("customize_soldier_weapon", mod_id, soldier, overrides, opts) as Object
	return null

func get_weapon_class_props(soldier_or_kind: Variant) -> Dictionary:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("get_weapon_class_props"):
		return uk.call("get_weapon_class_props", soldier_or_kind) as Dictionary
	return {}

func restore_soldier(soldier: Object) -> void:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("restore_soldier"):
		uk.call("restore_soldier", mod_id, soldier)

func restore_all_unit_modifications() -> void:
	var uk: Object = _get_unit_kit()
	if uk != null and uk.has_method("restore_all_for_mod"):
		uk.call("restore_all_for_mod", mod_id)

func mount_pack(rel_or_abs_path: String, replace_files: bool = true) -> bool:
	var p := resolve_path(rel_or_abs_path)
	if _se != null and is_instance_valid(_se) and _se.has_method("mount_pack_with_lang_sync"):
		return bool(_se.call("mount_pack_with_lang_sync", mod_id, p, replace_files))
	if not FileAccess.file_exists(p):
		log_error("Pack not found: " + p)
		return false
	var ok := ProjectSettings.load_resource_pack(p, replace_files)
	if ok:
		log_info("Mounted resource pack: " + p.get_file())
	else:
		log_error("Failed to mount resource pack: " + p)
	return ok

# ---------------------------------------------------------------------------
# Localization & Game Language Helpers (DefiladeSE v1.2.1+)
# ---------------------------------------------------------------------------

func get_game_language() -> String:
	if _se != null and is_instance_valid(_se) and _se.has_method("get_game_language"):
		return str(_se.call("get_game_language"))
	return TranslationServer.get_locale()

func set_game_language(lang_id: String) -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("set_game_language"):
		return bool(_se.call("set_game_language", lang_id))
	return false

func reload_game_language() -> bool:
	if _se != null and is_instance_valid(_se) and _se.has_method("reload_game_language"):
		return bool(_se.call("reload_game_language", false))
	return false

func get_ui_language() -> String:
	if _se != null and is_instance_valid(_se) and _se.has_method("get_effective_ui_language"):
		return str(_se.call("get_effective_ui_language"))
	return "en"

# ---------------------------------------------------------------------------
# Diagnostics & Modder API Dump
# ---------------------------------------------------------------------------

func dump_game_api(filename: String = "defilade_api_dump.json") -> String:
	return _se.call("dump_game_api", filename)
