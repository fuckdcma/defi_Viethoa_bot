extends RefCounted

# DefiladeSE — Safe Unit, Uniform/Camo & Weapon Modding Toolkit (v1.2.0, API v3)
# Owned by /root/DefiladeSE and exposed through mod-scoped DefiladeAPI methods.
#
# Invariants:
#   - Zero class_name declarations; explicit static types (zero := on Variant)
#   - Never frees vanilla Skeleton3D, Body, Rifle, RPG, or shared materials/classes
#   - All mutations are tracked per-mod and 100% lossless-reverted on restore / unload / hot-reload
#   - Online MP safety guard on gameplay stat overrides unless explicitly opted in

const NODE_PREFIX := "DSE_Mod_"

const VISUAL_ONLY_CLS_PROPS := {
	"tracer_color": true,
	"tracer_every": true,
	"tracer_len": true,
	"tracer_width": true,
	"tracer_burns": true,
	"muzzle_scale": true,
}

const SHADER_TINT_UNIFORMS := [
	"tint", "albedo_color", "albedo_tint", "base_color", "color", "col",
	"uniform_tint", "camo_tint", "cloth_tint", "modulate",
]

const SHADER_TEX_UNIFORMS := [
	"albedo_texture", "tex_albedo", "texture_albedo", "albedo_tex", "main_tex", "camo_tex",
]

var _se: Node = null
var _sc_soldier_class: Script = null
var _sc_soldier_class_checked: bool = false

# Per-mod caches (cleared on unload_mod)
# mid -> { abs_path -> Node3D }
var _gltf_cache: Dictionary = {}
# mid -> { abs_path -> Texture2D }
var _tex_cache: Dictionary = {}
# mid -> { sig_key -> Material }
var _mat_cache: Dictionary = {}
# mid -> { sig_key -> Skin }
var _skin_cache: Dictionary = {}
# mid -> { sig_key -> Object (cloned SoldierClass) }
var _cls_cache: Dictionary = {}

# Per-mod live state tracking (reverted on restore / unload_mod; cleared on match_ended)
# mid -> { soldier_iid -> Dictionary }
var _soldier_state: Dictionary = {}
# mid -> { mesh_iid -> { "mi": MeshInstance3D, "orig_overrides": Dictionary(surf_idx -> Material|null) } }
var _node_mat_state: Dictionary = {}


func setup(se_node: Node) -> void:
	_se = se_node


func _log(level: String, mid: String, msg: String) -> void:
	if _se != null and is_instance_valid(_se) and _se.has_method("log_msg"):
		_se.call("log_msg", level, mid, msg)


func _get_soldier_class_script() -> Script:
	if not _sc_soldier_class_checked:
		_sc_soldier_class_checked = true
		if ResourceLoader.exists("res://scripts/units/soldier_class.gd"):
			var res: Variant = ResourceLoader.load("res://scripts/units/soldier_class.gd")
			if res is Script:
				_sc_soldier_class = res as Script
	return _sc_soldier_class


func _has_prop(obj: Object, prop_name: String) -> bool:
	if obj == null or not is_instance_valid(obj):
		return false
	for p in obj.get_property_list():
		if str((p as Dictionary).get("name", "")) == prop_name:
			return true
	return false


# ---------------------------------------------------------------------------
# 1. Asset Prototype & Texture Caches (Zero Per-Unit Reparse)
# ---------------------------------------------------------------------------

func get_gltf_cached(mid: String, abs_path: String) -> Node3D:
	if abs_path.is_empty():
		return null
	if not _gltf_cache.has(mid):
		_gltf_cache[mid] = {}
	var mcache: Dictionary = _gltf_cache[mid] as Dictionary
	if mcache.has(abs_path):
		var cached: Variant = mcache[abs_path]
		if is_instance_valid(cached) and cached is Node3D:
			return cached as Node3D
		mcache.erase(abs_path)
	if not FileAccess.file_exists(abs_path):
		_log("ERROR", mid, "[UnitKit] GLTF/GLB not found: " + abs_path)
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err: int = doc.append_from_file(abs_path, state)
	if err != OK:
		_log("ERROR", mid, "[UnitKit] Failed to parse GLTF/GLB (%d): %s" % [err, abs_path])
		return null
	var scene: Node = doc.generate_scene(state)
	if not (scene is Node3D):
		if is_instance_valid(scene):
			scene.free()
		_log("ERROR", mid, "[UnitKit] GLTF root is not Node3D: " + abs_path)
		return null
	mcache[abs_path] = scene
	return scene as Node3D


func get_texture_cached(mid: String, abs_path: String) -> Texture2D:
	if abs_path.is_empty():
		return null
	if not _tex_cache.has(mid):
		_tex_cache[mid] = {}
	var mcache: Dictionary = _tex_cache[mid] as Dictionary
	if mcache.has(abs_path):
		var cached: Variant = mcache[abs_path]
		if cached is Texture2D:
			return cached as Texture2D
		mcache.erase(abs_path)
	if not FileAccess.file_exists(abs_path):
		_log("ERROR", mid, "[UnitKit] Texture not found: " + abs_path)
		return null
	var img: Image = Image.load_from_file(abs_path)
	if img == null or img.is_empty():
		_log("ERROR", mid, "[UnitKit] Failed to decode image: " + abs_path)
		return null
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	mcache[abs_path] = tex
	return tex


# ---------------------------------------------------------------------------
# 2. Safe Faction, Soldier, Skeleton & Weapon Discovery
# ---------------------------------------------------------------------------

func get_team_faction(team: int) -> int:
	if _se != null and is_instance_valid(_se) and _se.has_method("get_game"):
		var g: Variant = _se.call("get_game")
		if g is Object and is_instance_valid(g):
			var go: Object = g as Object
			if go.has_method("faction_of"):
				var fo: Variant = go.call("faction_of", team)
				if fo is int:
					return int(fo)
			var facs: Variant = go.get("factions")
			if (facs is Array or facs is PackedInt32Array) and team >= 0 and team < facs.size():
				return int(facs[team])
	return clampi(team, 0, 2)


func find_soldier_skeleton(soldier: Object) -> Skeleton3D:
	if soldier == null or not is_instance_valid(soldier) or not (soldier is Node):
		return null
	var sn: Node = soldier as Node
	var fall_n: Node = sn.get_node_or_null("Fall")
	if fall_n != null and is_instance_valid(fall_n):
		var sk: Skeleton3D = _find_skeleton_recursive(fall_n)
		if sk != null:
			return sk
	return _find_skeleton_recursive(sn)


func _find_skeleton_recursive(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for ch in root.get_children():
		var found: Skeleton3D = _find_skeleton_recursive(ch)
		if found != null:
			return found
	return null


func _find_first_skinned_mesh(root: Node) -> MeshInstance3D:
	if root is MeshInstance3D:
		var mi: MeshInstance3D = root as MeshInstance3D
		if mi.mesh != null and mi.skin != null:
			return mi
	for ch in root.get_children():
		var found: MeshInstance3D = _find_first_skinned_mesh(ch)
		if found != null:
			return found
	return null


func _is_mod_node_name(nm: String) -> bool:
	return nm.begins_with(NODE_PREFIX) or nm.begins_with("WH_")


func find_soldier_weapon_node(soldier: Object, slot: String = "primary") -> Node3D:
	if soldier == null or not is_instance_valid(soldier) or not (soldier is Node):
		return null
	var low_slot: String = slot.to_lower().strip_edges()
	var sn: Node = soldier as Node
	var fall_n: Node = sn.get_node_or_null("Fall")
	var search_root: Node = fall_n if (fall_n != null and is_instance_valid(fall_n)) else sn

	if low_slot == "launcher" or low_slot == "rpg" or low_slot == "at":
		for pname in ["_rpg", "rpg", "_launcher", "launcher"]:
			if _has_prop(soldier, pname):
				var rv: Variant = soldier.get(pname)
				if is_instance_valid(rv) and rv is Node3D:
					return rv as Node3D
		return _find_named_node_recursive(search_root, ["rpg", "launcher", "at4", "javelin"])

	if low_slot == "sidearm" or low_slot == "pistol":
		for pname in ["_pistol", "pistol", "_sidearm"]:
			if _has_prop(soldier, pname):
				var pv: Variant = soldier.get(pname)
				if is_instance_valid(pv) and pv is Node3D:
					return pv as Node3D
		return _find_named_node_recursive(search_root, ["pistol", "sidearm"])

	# Default: "primary"
	for pname in ["_rifle", "rifle", "_gun", "gun", "_weapon", "weapon"]:
		if _has_prop(soldier, pname):
			var wv: Variant = soldier.get(pname)
			if is_instance_valid(wv) and wv is Node3D:
				return wv as Node3D
	return _find_named_node_recursive(search_root, ["rifle", "pkm", "sniper", "carbine", "lmg"])


func _find_named_node_recursive(node: Node, tokens: Array) -> Node3D:
	for ch in node.get_children():
		var cname: String = str(ch.name)
		if _is_mod_node_name(cname):
			continue
		var nl: String = cname.to_lower()
		if ch is Node3D:
			for tok in tokens:
				var ts: String = str(tok)
				if nl == ts or nl.contains(ts):
					return ch as Node3D
		var sub: Node3D = _find_named_node_recursive(ch, tokens)
		if sub != null:
			return sub
	return null


func _collect_body_meshes(soldier: Object, include_gear: bool = true) -> Array:
	var out: Array = []
	var skel: Skeleton3D = find_soldier_skeleton(soldier)
	if skel == null:
		return out
	var skip_nodes: Dictionary = {}
	for slot_k in ["primary", "launcher", "sidearm"]:
		var wn: Node3D = find_soldier_weapon_node(soldier, slot_k)
		if wn != null:
			skip_nodes[wn.get_instance_id()] = true

	var q: Array = [skel]
	while not q.is_empty():
		var cur: Node = q.pop_back() as Node
		if not is_instance_valid(cur):
			continue
		if skip_nodes.has(cur.get_instance_id()):
			continue
		var cname: String = str(cur.name)
		if cname == "Rifle" or cname == "Pistol" or cname == "Pose" or cname == "WhiteRag":
			continue
		var cl: String = cname.to_lower()
		if cl.contains("ring") or cl.contains("shadow") or cl.contains("decal") or cl.contains("muzzle"):
			continue
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null:
				if include_gear or mi.skin != null or cl.contains("body") or cl.contains("uniform") or cl.contains("torso"):
					out.append(mi)
		for ch in cur.get_children():
			q.append(ch)
	return out


func get_soldier_info(soldier: Object) -> Dictionary:
	if soldier == null or not is_instance_valid(soldier):
		return { "valid": false }
	var team: int = int(soldier.get("team")) if _has_prop(soldier, "team") else 0
	var fac: int = get_team_faction(team)
	var cls_obj: Variant = soldier.get("cls") if _has_prop(soldier, "cls") else null
	var ckind: int = -1
	var cname: String = ""
	if cls_obj is Object and is_instance_valid(cls_obj):
		var co: Object = cls_obj as Object
		if _has_prop(co, "kind"):
			ckind = int(co.get("kind"))
		for nk in ["name", "title", "label", "role"]:
			if _has_prop(co, nk):
				var nv: Variant = co.get(nk)
				if nv is String and not (nv as String).is_empty():
					cname = nv as String
					break
	var hp_val: float = float(soldier.get("hp")) if _has_prop(soldier, "hp") else 0.0
	var is_dead: bool = bool(soldier.get("dead")) if _has_prop(soldier, "dead") else false
	var sq_id: int = -1
	if _has_prop(soldier, "squad"):
		var sq: Variant = soldier.get("squad")
		if sq is Object and is_instance_valid(sq):
			sq_id = (sq as Object).get_instance_id()
	return {
		"valid": true,
		"id": soldier.get_instance_id(),
		"team": team,
		"faction": fac,
		"class_kind": ckind,
		"class_name": cname,
		"hp": hp_val,
		"is_dead": is_dead,
		"squad_id": sq_id,
		"skeleton": find_soldier_skeleton(soldier),
		"rifle_node": find_soldier_weapon_node(soldier, "primary"),
		"rpg_node": find_soldier_weapon_node(soldier, "launcher"),
		"body_meshes": _collect_body_meshes(soldier, true),
	}


# ---------------------------------------------------------------------------
# 3. Non-Destructive Material / Uniform Camo Swapper (Lossless Restore)
# ---------------------------------------------------------------------------

func _ensure_soldier_state(mid: String, soldier: Object) -> Dictionary:
	if not _soldier_state.has(mid):
		_soldier_state[mid] = {}
	var mdict: Dictionary = _soldier_state[mid] as Dictionary
	var sid: int = soldier.get_instance_id()
	if not mdict.has(sid):
		mdict[sid] = {
			"obj": soldier,
			"attachments": [],
			"hidden": [],
			"mat_meshes": [],
			"fall_node": null,
			"fall_orig_scale": Vector3.ONE,
			"fall_scaled": false,
			"orig_sole_drop": -1.0,
			"orig_contact_str": -1.0,
			"orig_cls": null,
			"cls_swapped": false,
		}
	return mdict[sid] as Dictionary


func _resolve_spec_texture(mid: String, val: Variant, resolve_fn: Callable) -> Texture2D:
	if val is Texture2D:
		return val as Texture2D
	if val is String and not (val as String).is_empty():
		var p: String = str(resolve_fn.call(val as String)) if resolve_fn.is_valid() else (val as String)
		return get_texture_cached(mid, p)
	return null


func _build_override_material(mid: String, base_mat: Material, spec: Dictionary, resolve_fn: Callable) -> Material:
	if spec.has("material") and spec["material"] is Material:
		return spec["material"] as Material

	var tex: Texture2D = _resolve_spec_texture(mid, spec.get("texture", null), resolve_fn)
	var ntex: Texture2D = _resolve_spec_texture(mid, spec.get("normal_texture", null), resolve_fn)
	var has_tint: bool = spec.has("tint") and spec["tint"] is Color
	var has_albedo: bool = spec.has("albedo_color") and spec["albedo_color"] is Color
	var has_rough: bool = spec.has("roughness") and (spec["roughness"] is float or spec["roughness"] is int)
	var has_metal: bool = spec.has("metallic") and (spec["metallic"] is float or spec["metallic"] is int)
	var has_uv: bool = spec.has("uv_scale")
	var has_trip: bool = spec.has("triplanar")
	var force_std: bool = bool(spec.get("force_standard", false))

	var base_id: int = base_mat.get_instance_id() if base_mat != null else 0
	var tex_id: int = tex.get_instance_id() if tex != null else 0
	var ntex_id: int = ntex.get_instance_id() if ntex != null else 0
	var sig: String = "%d|%d|%d|%s|%s|%s|%s|%s|%s|%s" % [
		base_id, tex_id, ntex_id,
		str(spec.get("tint", "")), str(spec.get("albedo_color", "")),
		str(spec.get("roughness", "")), str(spec.get("metallic", "")),
		str(spec.get("uv_scale", "")), str(spec.get("triplanar", "")), str(force_std)
	]
	if not _mat_cache.has(mid):
		_mat_cache[mid] = {}
	var mcache: Dictionary = _mat_cache[mid] as Dictionary
	if mcache.has(sig):
		return mcache[sig] as Material

	var out_mat: Material = null

	if not force_std and base_mat is ShaderMaterial:
		var sm: ShaderMaterial = (base_mat.duplicate() as ShaderMaterial)
		var sh: Shader = sm.shader
		var matched_any: bool = false
		if sh != null:
			var ulist: Array = sh.get_shader_uniform_list()
			var unames: Dictionary = {}
			for u in ulist:
				unames[str((u as Dictionary).get("name", ""))] = true
			if tex != null:
				for tk in SHADER_TEX_UNIFORMS:
					if unames.has(tk):
						sm.set_shader_parameter(tk, tex)
						matched_any = true
						break
			if has_tint or has_albedo:
				var col: Color = (spec["albedo_color"] as Color) if has_albedo else (spec["tint"] as Color)
				for ck in SHADER_TINT_UNIFORMS:
					if unames.has(ck):
						if has_tint and not has_albedo:
							var prev: Variant = sm.get_shader_parameter(ck)
							if prev is Color:
								sm.set_shader_parameter(ck, (prev as Color) * col)
							else:
								sm.set_shader_parameter(ck, col)
						else:
							sm.set_shader_parameter(ck, col)
						matched_any = true
						break
			if has_rough and unames.has("roughness"):
				sm.set_shader_parameter("roughness", float(spec["roughness"]))
				matched_any = true
			if has_metal and unames.has("metallic"):
				sm.set_shader_parameter("metallic", float(spec["metallic"]))
				matched_any = true
		if matched_any or (tex == null and not force_std):
			out_mat = sm

	if out_mat == null:
		var std: BaseMaterial3D = null
		if base_mat is BaseMaterial3D and not force_std:
			std = (base_mat.duplicate() as BaseMaterial3D)
		else:
			std = StandardMaterial3D.new()
			std.roughness = 0.82
		if tex != null:
			std.albedo_texture = tex
		if has_albedo:
			std.albedo_color = spec["albedo_color"] as Color
		elif has_tint:
			std.albedo_color = std.albedo_color * (spec["tint"] as Color)
		if has_rough:
			std.roughness = clampf(float(spec["roughness"]), 0.0, 1.0)
		if has_metal:
			std.metallic = clampf(float(spec["metallic"]), 0.0, 1.0)
		if ntex != null:
			std.normal_enabled = true
			std.normal_texture = ntex
		if has_uv:
			var uv_v: Variant = spec["uv_scale"]
			if uv_v is Vector3:
				std.uv1_scale = uv_v as Vector3
			elif uv_v is Vector2:
				var v2: Vector2 = uv_v as Vector2
				std.uv1_scale = Vector3(v2.x, v2.y, 1.0)
			elif uv_v is float or uv_v is int:
				var uf: float = float(uv_v)
				std.uv1_scale = Vector3(uf, uf, uf)
		if has_trip:
			std.uv1_triplanar = bool(spec["triplanar"])
		out_mat = std

	mcache[sig] = out_mat
	return out_mat


func _apply_spec_to_mesh(mid: String, mi: MeshInstance3D, spec: Dictionary, resolve_fn: Callable, surf_filter: String = "") -> int:
	if mi == null or not is_instance_valid(mi) or mi.mesh == null:
		return 0
	var sc: int = mi.mesh.get_surface_count()
	if sc <= 0:
		return 0
	var mname_l: String = str(mi.name).to_lower()
	var filter_l: String = surf_filter.to_lower().strip_edges()

	if not _node_mat_state.has(mid):
		_node_mat_state[mid] = {}
	var nstate: Dictionary = _node_mat_state[mid] as Dictionary
	var iid: int = mi.get_instance_id()
	var rec: Dictionary = {}
	if nstate.has(iid):
		rec = nstate[iid] as Dictionary
	else:
		rec = { "mi": mi, "orig_overrides": {} }

	var orig_map: Dictionary = rec["orig_overrides"] as Dictionary
	var applied: int = 0

	for i in range(sc):
		var active_m: Material = mi.get_surface_override_material(i)
		var base_m: Material = active_m if active_m != null else mi.mesh.surface_get_material(i)
		if not filter_l.is_empty():
			var mat_n: String = str(base_m.resource_name).to_lower() if base_m != null else ""
			if not mname_l.contains(filter_l) and not mat_n.contains(filter_l):
				continue
		if not orig_map.has(i):
			orig_map[i] = active_m
		var new_m: Material = _build_override_material(mid, base_m, spec, resolve_fn)
		if new_m != null:
			mi.set_surface_override_material(i, new_m)
			applied += 1

	if applied > 0:
		nstate[iid] = rec
	return applied


func set_node_material(mid: String, node: Node3D, spec: Dictionary, resolve_fn: Callable) -> int:
	if node == null or not is_instance_valid(node):
		return 0
	var filt: String = str(spec.get("surface_filter", ""))
	var total: int = 0
	var q: Array = [node]
	while not q.is_empty():
		var cur: Node = q.pop_back() as Node
		if not is_instance_valid(cur):
			continue
		if cur is MeshInstance3D:
			total += _apply_spec_to_mesh(mid, cur as MeshInstance3D, spec, resolve_fn, filt)
		for ch in cur.get_children():
			q.append(ch)
	return total


func set_uniform_camo(mid: String, soldier: Object, spec: Dictionary, resolve_fn: Callable) -> int:
	if soldier == null or not is_instance_valid(soldier):
		return 0
	var include_gear: bool = bool(spec.get("include_gear", true))
	var filt: String = str(spec.get("surface_filter", ""))
	var meshes: Array = _collect_body_meshes(soldier, include_gear)
	if meshes.is_empty():
		return 0
	var st: Dictionary = _ensure_soldier_state(mid, soldier)
	var tracked: Array = st["mat_meshes"] as Array
	var total: int = 0
	for mi_v in meshes:
		var mi: MeshInstance3D = mi_v as MeshInstance3D
		var cnt: int = _apply_spec_to_mesh(mid, mi, spec, resolve_fn, filt)
		if cnt > 0:
			total += cnt
			var mi_id: int = mi.get_instance_id()
			if not tracked.has(mi_id):
				tracked.append(mi_id)
	return total


# ---------------------------------------------------------------------------
# 4. Rigged Character Model Swapper (Exact Multi-Rig Body.skin Rebinding!)
# ---------------------------------------------------------------------------

func _find_vanilla_body_skin(live_skel: Skeleton3D) -> Skin:
	for ch in live_skel.get_children():
		if ch is MeshInstance3D and not _is_mod_node_name(str(ch.name)):
			var sk: Skin = (ch as MeshInstance3D).skin
			if sk != null and sk.get_bind_count() >= 18:
				return sk
	return null


func _get_rebound_skin(mid: String, cache_key: String, proto_skel: Skeleton3D, proto_skin: Skin, live_skel: Skeleton3D) -> Skin:
	var vskin: Skin = _find_vanilla_body_skin(live_skel)
	var vbind_inv_map: Dictionary = {}
	var foot_sig: Vector3 = Vector3.ZERO
	var sh_sig: Vector3 = Vector3.ZERO
	if vskin != null:
		for vi in range(vskin.get_bind_count()):
			var vbn: String = str(vskin.get_bind_name(vi))
			var vbi: int = vskin.get_bind_bone(vi)
			if vbn.is_empty() and vbi >= 0 and vbi < live_skel.get_bone_count():
				vbn = live_skel.get_bone_name(vbi)
			if not vbn.is_empty():
				var inv_t: Transform3D = vskin.get_bind_pose(vi).affine_inverse()
				vbind_inv_map[vbn] = inv_t
				if vbn == "LeftFoot":
					foot_sig = inv_t.basis.get_euler()
				elif vbn == "LeftShoulder":
					sh_sig = inv_t.basis.get_euler()

	var h_idx: int = live_skel.find_bone("Head")
	var h_orig: Vector3 = live_skel.get_bone_global_rest(h_idx).origin if h_idx >= 0 else Vector3.ZERO
	var sig: String = "%s|%d|%d|%.3f,%.3f|%.3f,%.3f|%.3f" % [
		cache_key, live_skel.get_bone_count(), vbind_inv_map.size(),
		h_orig.y, h_orig.z, foot_sig.x, foot_sig.y, sh_sig.x
	]
	if not _skin_cache.has(mid):
		_skin_cache[mid] = {}
	var mcache: Dictionary = _skin_cache[mid] as Dictionary
	if mcache.has(sig):
		return mcache[sig] as Skin

	var new_skin := Skin.new()
	var bcount: int = proto_skin.get_bind_count()
	var fallback_idx: int = maxi(0, live_skel.find_bone("Hips"))
	var fallback_name: String = live_skel.get_bone_name(fallback_idx) if live_skel.get_bone_count() > 0 else "Hips"
	var p_hips_idx: int = proto_skel.find_bone("Hips") if proto_skel != null else -1
	var p_hips_orig: Vector3 = proto_skel.get_bone_global_rest(p_hips_idx).origin if p_hips_idx >= 0 else (live_skel.get_bone_global_rest(fallback_idx).origin if live_skel.get_bone_count() > 0 else Vector3.ZERO)
	var fb_basis: Basis = (vbind_inv_map[fallback_name] as Transform3D).basis if vbind_inv_map.has(fallback_name) else (live_skel.get_bone_global_rest(fallback_idx).basis if live_skel.get_bone_count() > 0 else Basis.IDENTITY)
	var fallback_inv: Transform3D = Transform3D(fb_basis, p_hips_orig).affine_inverse()

	for i in range(bcount):
		var bname: String = str(proto_skin.get_bind_name(i))
		var pb: int = proto_skin.get_bind_bone(i)
		if bname.is_empty() and proto_skel != null and pb >= 0 and pb < proto_skel.get_bone_count():
			bname = proto_skel.get_bone_name(pb)
		var live_idx: int = live_skel.find_bone(bname)
		if live_idx >= 0:
			if vbind_inv_map.has(bname):
				var inv_bind_exact: Transform3D = (vbind_inv_map[bname] as Transform3D).affine_inverse()
				new_skin.add_named_bind(bname, inv_bind_exact)
			else:
				var bind_basis: Basis = live_skel.get_bone_global_rest(live_idx).basis
				var proto_orig: Vector3 = live_skel.get_bone_global_rest(live_idx).origin
				if proto_skel != null:
					var p_idx: int = proto_skel.find_bone(bname)
					if p_idx >= 0:
						proto_orig = proto_skel.get_bone_global_rest(p_idx).origin
				new_skin.add_named_bind(bname, Transform3D(bind_basis, proto_orig).affine_inverse())
		else:
			new_skin.add_named_bind(fallback_name, fallback_inv)

	mcache[sig] = new_skin
	return new_skin


func _hide_vanilla_meshes_under(node: Node, hidden_out: Array) -> void:
	for ch in node.get_children():
		var cname: String = str(ch.name)
		if _is_mod_node_name(cname):
			continue
		if ch is MeshInstance3D and (ch as MeshInstance3D).visible:
			(ch as MeshInstance3D).visible = false
			hidden_out.append(ch)
		_hide_vanilla_meshes_under(ch, hidden_out)


func swap_soldier_model(mid: String, soldier: Object, abs_glb_path: String, opts: Dictionary, resolve_fn: Callable) -> MeshInstance3D:
	if soldier == null or not is_instance_valid(soldier) or not (soldier is Node3D):
		return null
	var proto: Node3D = get_gltf_cached(mid, abs_glb_path)
	if proto == null:
		return null
	var proto_skel: Skeleton3D = _find_skeleton_recursive(proto)
	var proto_mi: MeshInstance3D = _find_first_skinned_mesh(proto)
	if proto_mi == null or proto_mi.mesh == null or proto_mi.skin == null:
		_log("ERROR", mid, "[UnitKit] swap_soldier_model: GLB has no rigged skinned MeshInstance3D: " + abs_glb_path)
		return null
	var live_skel: Skeleton3D = find_soldier_skeleton(soldier)
	if live_skel == null:
		return null

	var st: Dictionary = _ensure_soldier_state(mid, soldier)
	var hidden: Array = st["hidden"] as Array
	var attachments: Array = st["attachments"] as Array
	var hide_gear: bool = bool(opts.get("hide_gear", true))

	# Remove any previous body swap placed by THIS mod on this soldier
	var body_node_name: String = NODE_PREFIX + mid + "_Body"
	var prev_body: Node = live_skel.get_node_or_null(body_node_name)
	if prev_body != null and is_instance_valid(prev_body):
		prev_body.name = NODE_PREFIX + "Freed"
		prev_body.queue_free()

	# Hide vanilla meshes safely (NEVER free!)
	for ch in live_skel.get_children():
		var cname: String = str(ch.name)
		if _is_mod_node_name(cname) or cname == "Rifle" or cname == "Pistol" or cname == "Pose" or cname == "WhiteRag":
			continue
		if ch is MeshInstance3D and (ch as MeshInstance3D).visible:
			(ch as MeshInstance3D).visible = false
			hidden.append(ch)
		elif hide_gear and ch is Node3D:
			_hide_vanilla_meshes_under(ch, hidden)

	if hide_gear:
		var q: Array = [soldier as Node]
		while not q.is_empty():
			var gn: Node = q.pop_back() as Node
			if not is_instance_valid(gn):
				continue
			var gname: String = str(gn.name)
			if _is_mod_node_name(gname) or gname == "Rifle" or gname == "Pistol" or gname == "Pose" or gname == "WhiteRag":
				continue
			if gn is MeshInstance3D and (gn as MeshInstance3D).visible:
				var gl: String = gname.to_lower()
				if gl.contains("whip") or gl.contains("radio") or gl.contains("antenna") or gl.contains("pack") or gl.contains("bag") or gl.contains("helmet") or gl.contains("vest"):
					(gn as MeshInstance3D).visible = false
					hidden.append(gn)
			for gch in gn.get_children():
				q.append(gch)

	# Mount rebound skinned mesh directly under live Skeleton3D
	var mi := MeshInstance3D.new()
	mi.name = body_node_name
	mi.mesh = proto_mi.mesh
	mi.skin = _get_rebound_skin(mid, abs_glb_path, proto_skel, proto_mi.skin, live_skel)
	mi.skeleton = NodePath("..")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(opts.get("cast_shadow", true)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	if opts.has("tint") or opts.has("albedo_color") or opts.has("texture") or opts.has("roughness") or opts.has("material"):
		if _apply_spec_to_mesh(mid, mi, opts, resolve_fn) > 0:
			(st["mat_meshes"] as Array).append(mi.get_instance_id())

	live_skel.add_child(mi)
	attachments.append(mi)

	# Optional uniform height scale (safely scaling Fall + _sole_drop)
	var h_scale: float = float(opts.get("scale", 1.0))
	if absf(h_scale - 1.0) > 0.005:
		var fn: Node = (soldier as Node).get_node_or_null("Fall")
		if fn is Node3D and is_instance_valid(fn):
			var fn3: Node3D = fn as Node3D
			if not bool(st["fall_scaled"]):
				st["fall_node"] = fn3
				st["fall_orig_scale"] = fn3.scale
				st["fall_scaled"] = true
			fn3.scale = (st["fall_orig_scale"] as Vector3) * Vector3(h_scale, h_scale, h_scale)
			if _has_prop(soldier, "_sole_drop"):
				var sd: Variant = soldier.get("_sole_drop")
				if sd is float and float(sd) > 0.02 and float(st["orig_sole_drop"]) < 0.0:
					st["orig_sole_drop"] = float(sd)
					soldier.set("_sole_drop", float(sd) * h_scale)

	return mi


func attach_to_bone(mid: String, soldier: Object, bone_name: String, abs_glb_path: String, opts: Dictionary, resolve_fn: Callable) -> BoneAttachment3D:
	if soldier == null or not is_instance_valid(soldier) or bone_name.is_empty():
		return null
	var live_skel: Skeleton3D = find_soldier_skeleton(soldier)
	if live_skel == null:
		return null
	if live_skel.find_bone(bone_name) < 0:
		_log("WARN", mid, "[UnitKit] Bone '%s' not found on soldier skeleton." % bone_name)
		return null
	var proto: Node3D = get_gltf_cached(mid, abs_glb_path)
	if proto == null:
		return null

	var st: Dictionary = _ensure_soldier_state(mid, soldier)
	var attachments: Array = st["attachments"] as Array
	var tag: String = str(opts.get("tag", bone_name))
	var att_name: String = "%s%s_Bone_%s" % [NODE_PREFIX, mid, tag]
	var prev: Node = live_skel.get_node_or_null(att_name)
	if prev != null and is_instance_valid(prev):
		prev.name = NODE_PREFIX + "Freed"
		prev.queue_free()

	var ba := BoneAttachment3D.new()
	ba.name = att_name
	ba.bone_name = bone_name

	var holder := Node3D.new()
	holder.name = "MeshHolder"
	if opts.has("offset") and opts["offset"] is Vector3:
		holder.position = opts["offset"] as Vector3
	if opts.has("rotation_deg") and opts["rotation_deg"] is Vector3:
		var rd: Vector3 = opts["rotation_deg"] as Vector3
		holder.rotation = Vector3(deg_to_rad(rd.x), deg_to_rad(rd.y), deg_to_rad(rd.z))
	if opts.has("scale"):
		var sv: Variant = opts["scale"]
		if sv is Vector3:
			holder.scale = sv as Vector3
		elif sv is float or sv is int:
			var sf: float = float(sv)
			holder.scale = Vector3(sf, sf, sf)

	var cast_sh: bool = bool(opts.get("cast_shadow", false))
	for ch in proto.get_children():
		if ch is Node3D:
			var dup: Node3D = (ch as Node3D).duplicate() as Node3D
			_set_subtree_perf(dup, cast_sh)
			holder.add_child(dup)

	if opts.has("tint") or opts.has("albedo_color") or opts.has("texture") or opts.has("roughness") or opts.has("material"):
		set_node_material(mid, holder, opts, resolve_fn)

	ba.add_child(holder)
	live_skel.add_child(ba)
	attachments.append(ba)
	return ba


# ---------------------------------------------------------------------------
# 5. Weapon Visual Swap & Safe SoldierClass Stat/Ballistic Cloning
# ---------------------------------------------------------------------------

func _set_subtree_perf(node: Node, cast_shadow: bool) -> void:
	if node is GeometryInstance3D:
		var gi: GeometryInstance3D = node as GeometryInstance3D
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for ch in node.get_children():
		_set_subtree_perf(ch, cast_shadow)


func swap_soldier_weapon(mid: String, soldier: Object, abs_glb_path: String, opts: Dictionary, resolve_fn: Callable) -> Node3D:
	if soldier == null or not is_instance_valid(soldier):
		return null
	var slot: String = str(opts.get("slot", "primary"))
	var target_node: Node3D = find_soldier_weapon_node(soldier, slot)
	if target_node == null:
		return null
	var proto: Node3D = get_gltf_cached(mid, abs_glb_path)
	if proto == null:
		return null

	var st: Dictionary = _ensure_soldier_state(mid, soldier)
	var hidden: Array = st["hidden"] as Array
	var attachments: Array = st["attachments"] as Array

	var holder_name: String = "%s%s_Wpn_%s" % [NODE_PREFIX, mid, slot]
	var prev: Node = target_node.get_node_or_null(holder_name)
	if prev != null and is_instance_valid(prev):
		prev.name = NODE_PREFIX + "Freed"
		prev.queue_free()

	_hide_vanilla_meshes_under(target_node, hidden)

	var holder := Node3D.new()
	holder.name = holder_name
	if opts.has("offset") and opts["offset"] is Vector3:
		holder.position = opts["offset"] as Vector3
	if opts.has("rotation_deg") and opts["rotation_deg"] is Vector3:
		var rd: Vector3 = opts["rotation_deg"] as Vector3
		holder.rotation = Vector3(deg_to_rad(rd.x), deg_to_rad(rd.y), deg_to_rad(rd.z))
	if opts.has("scale"):
		var sv: Variant = opts["scale"]
		if sv is Vector3:
			holder.scale = sv as Vector3
		elif sv is float or sv is int:
			var sf: float = float(sv)
			holder.scale = Vector3(sf, sf, sf)

	var cast_sh: bool = bool(opts.get("cast_shadow", false))
	for ch in proto.get_children():
		if ch is Node3D:
			var dup: Node3D = (ch as Node3D).duplicate() as Node3D
			_set_subtree_perf(dup, cast_sh)
			holder.add_child(dup)

	if opts.has("tint") or opts.has("albedo_color") or opts.has("texture") or opts.has("roughness") or opts.has("material"):
		set_node_material(mid, holder, opts, resolve_fn)

	target_node.add_child(holder)
	attachments.append(holder)
	return holder


func get_weapon_class_props(soldier_or_kind: Variant) -> Dictionary:
	var cls_obj: Object = null
	if soldier_or_kind is int:
		var sc: Script = _get_soldier_class_script()
		if sc != null and sc.has_method("make"):
			var made: Variant = sc.call("make", int(soldier_or_kind))
			if made is Object and is_instance_valid(made):
				cls_obj = made as Object
	elif soldier_or_kind is Object and is_instance_valid(soldier_or_kind):
		var obj: Object = soldier_or_kind as Object
		if _has_prop(obj, "cls"):
			var c: Variant = obj.get("cls")
			if c is Object and is_instance_valid(c):
				cls_obj = c as Object
		else:
			cls_obj = obj
	if cls_obj == null:
		return {}
	var out: Dictionary = {}
	var scr: Script = cls_obj.get_script()
	if scr != null:
		for p in scr.get_script_property_list():
			var pn: String = str((p as Dictionary).get("name", ""))
			if pn.is_empty() or pn.ends_with(".gd") or pn.ends_with(".gdc"):
				continue
			out[pn] = cls_obj.get(pn)
	return out


func customize_soldier_weapon(mid: String, soldier: Object, overrides: Dictionary, opts: Dictionary = {}) -> Object:
	if soldier == null or not is_instance_valid(soldier) or overrides.is_empty():
		return null
	if not _has_prop(soldier, "cls"):
		return null
	var orig_cls: Variant = soldier.get("cls")
	if not (orig_cls is Object) or not is_instance_valid(orig_cls):
		return null
	var orig_o: Object = orig_cls as Object
	if not _has_prop(orig_o, "kind"):
		return null

	var mp_now: bool = (_se != null and _se.has_method("is_online_mp") and bool(_se.call("is_online_mp")))
	var allow_mp: bool = bool(opts.get("allow_mp", false))
	var filtered: Dictionary = {}
	for k in overrides.keys():
		var ks: String = str(k)
		if mp_now and not allow_mp and not VISUAL_ONLY_CLS_PROPS.has(ks):
			continue
		if _has_prop(orig_o, ks):
			filtered[ks] = overrides[k]
		else:
			_log("WARN", mid, "[UnitKit] Unknown SoldierClass property skipped: '%s'" % ks)

	if filtered.is_empty():
		return null

	var ckind: int = int(orig_o.get("kind"))
	var st: Dictionary = _ensure_soldier_state(mid, soldier)
	if not bool(st["cls_swapped"]):
		st["orig_cls"] = orig_o
		st["cls_swapped"] = true

	var base_cls: Object = (st["orig_cls"] as Object) if is_instance_valid(st["orig_cls"]) else orig_o

	# Build deterministic cache key from kind + sorted override keys/values
	var keys_sorted: Array = filtered.keys()
	keys_sorted.sort()
	var parts: Array = [str(ckind), str(base_cls.get_instance_id())]
	for ks in keys_sorted:
		parts.append("%s=%s" % [str(ks), str(filtered[ks])])
	var sig: String = "|".join(PackedStringArray(parts))

	if not _cls_cache.has(mid):
		_cls_cache[mid] = {}
	var mcache: Dictionary = _cls_cache[mid] as Dictionary
	var cloned: Object = null
	if mcache.has(sig) and is_instance_valid(mcache[sig]):
		cloned = mcache[sig] as Object
	else:
		var sc: Script = _get_soldier_class_script()
		if sc == null or not sc.has_method("make"):
			_log("ERROR", mid, "[UnitKit] SoldierClass script unavailable; cannot clone cls safely.")
			return null
		var made: Variant = sc.call("make", ckind)
		if not (made is Object) or not is_instance_valid(made):
			return null
		cloned = made as Object
		# Preserve all script properties from base_cls before applying mod overrides!
		var bscr: Script = base_cls.get_script()
		if bscr != null:
			for p in bscr.get_script_property_list():
				var pn: String = str((p as Dictionary).get("name", ""))
				if pn.is_empty() or pn.ends_with(".gd") or pn.ends_with(".gdc"):
					continue
				if _has_prop(cloned, pn):
					cloned.set(pn, base_cls.get(pn))
		for ks in keys_sorted:
			cloned.set(str(ks), filtered[ks])
		mcache[sig] = cloned

	soldier.set("cls", cloned)
	return cloned


# ---------------------------------------------------------------------------
# 6. Lossless Restore & Automatic Lifecycle Cleanup
# ---------------------------------------------------------------------------

func _restore_mesh_overrides(mid: String, mi_id: int) -> void:
	if not _node_mat_state.has(mid):
		return
	var nstate: Dictionary = _node_mat_state[mid] as Dictionary
	if not nstate.has(mi_id):
		return
	var rec: Dictionary = nstate[mi_id] as Dictionary
	nstate.erase(mi_id)
	var mi: Variant = rec.get("mi")
	if is_instance_valid(mi) and mi is MeshInstance3D:
		var m3: MeshInstance3D = mi as MeshInstance3D
		var orig_map: Dictionary = rec.get("orig_overrides", {}) as Dictionary
		for sidx_v in orig_map.keys():
			var sidx: int = int(sidx_v)
			if m3.mesh != null and sidx >= 0 and sidx < m3.mesh.get_surface_count():
				var om: Variant = orig_map[sidx_v]
				m3.set_surface_override_material(sidx, om as Material if om is Material else null)


func _restore_dropped_weapon(drp: Node, mid: String) -> void:
	var tag_pref: String = NODE_PREFIX + mid + "_"
	var q: Array = [drp]
	while not q.is_empty():
		var cur: Node = q.pop_back() as Node
		if not is_instance_valid(cur):
			continue
		if str(cur.name).begins_with(tag_pref):
			cur.name = NODE_PREFIX + "Freed"
			cur.queue_free()
			continue
		if cur is MeshInstance3D:
			(cur as MeshInstance3D).visible = true
		for ch in cur.get_children():
			q.append(ch)


func restore_soldier(mid: String, soldier: Object) -> void:
	if soldier == null or not is_instance_valid(soldier):
		return
	if not _soldier_state.has(mid):
		return
	var mdict: Dictionary = _soldier_state[mid] as Dictionary
	var sid: int = soldier.get_instance_id()
	if not mdict.has(sid):
		return
	var st: Dictionary = mdict[sid] as Dictionary
	mdict.erase(sid)
	_revert_soldier_record(mid, st)


func _revert_soldier_record(mid: String, st: Dictionary) -> void:
	for att in (st.get("attachments", []) as Array):
		if is_instance_valid(att) and att is Node:
			var an: Node = att as Node
			an.name = NODE_PREFIX + "Freed"
			if an.is_inside_tree():
				an.queue_free()
			else:
				an.free()
	for hn in (st.get("hidden", []) as Array):
		if is_instance_valid(hn) and hn is Node3D:
			(hn as Node3D).visible = true
	for mi_id_v in (st.get("mat_meshes", []) as Array):
		_restore_mesh_overrides(mid, int(mi_id_v))
	if bool(st.get("fall_scaled", false)):
		var fn: Variant = st.get("fall_node")
		if is_instance_valid(fn) and fn is Node3D:
			(fn as Node3D).scale = st.get("fall_orig_scale", Vector3.ONE) as Vector3
	var s: Variant = st.get("obj")
	if is_instance_valid(s) and s is Object:
		var so: Object = s as Object
		var osd: float = float(st.get("orig_sole_drop", -1.0))
		if osd > 0.0 and _has_prop(so, "_sole_drop"):
			so.set("_sole_drop", osd)
		if bool(st.get("cls_swapped", false)):
			var ocls: Variant = st.get("orig_cls")
			if is_instance_valid(ocls) and ocls is Object and _has_prop(so, "cls"):
				so.set("cls", ocls)
		if _has_prop(so, "_dropped"):
			var drp: Variant = so.get("_dropped")
			if is_instance_valid(drp) and drp is Node:
				_restore_dropped_weapon(drp as Node, mid)


func restore_all_for_mod(mid: String) -> void:
	if _soldier_state.has(mid):
		var mdict: Dictionary = _soldier_state[mid] as Dictionary
		var recs: Array = mdict.values()
		mdict.clear()
		for st_v in recs:
			if st_v is Dictionary:
				_revert_soldier_record(mid, st_v as Dictionary)
	if _node_mat_state.has(mid):
		var nstate: Dictionary = _node_mat_state[mid] as Dictionary
		var ids: Array = nstate.keys()
		for iid_v in ids:
			_restore_mesh_overrides(mid, int(iid_v))
		nstate.clear()


func on_match_ended() -> void:
	# Drop per-match live soldier/node tracking cleanly while retaining reusable prototype/texture caches
	_soldier_state.clear()
	_node_mat_state.clear()


func cleanup_mod(mid: String) -> void:
	restore_all_for_mod(mid)
	_soldier_state.erase(mid)
	_node_mat_state.erase(mid)
	if _gltf_cache.has(mid):
		var gcache: Dictionary = _gltf_cache[mid] as Dictionary
		for n_v in gcache.values():
			if is_instance_valid(n_v) and n_v is Node:
				(n_v as Node).free()
		_gltf_cache.erase(mid)
	_tex_cache.erase(mid)
	_mat_cache.erase(mid)
	_skin_cache.erase(mid)
	_cls_cache.erase(mid)
