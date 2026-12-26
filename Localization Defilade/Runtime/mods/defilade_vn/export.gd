extends RefCounted
var paths := PackedStringArray()
var dest: String
var errors := []
var scripts := {}
var assets := {}
var fonts := {}
var interfaces := {}
var scenes := {}
var versions := {}
var font_dir: String

func walk(dir: String):
    for p in DirAccess.get_files_at(dir):
        paths.append(dir.path_join(p))
    for d in DirAccess.get_directories_at(dir):
        walk(dir.path_join(d))

func save(where: String, data):
    var f = FileAccess.open(where,FileAccess.WRITE)
    if not f:
        errors.append(where)
        return
    if data is PackedByteArray:
        f.store_buffer(data)
    elif data is String:
        f.store_string(data)
    else:
        var json = JSON.stringify(data, "  ", true, true)
        # The game uses U+0001 as an internal table delimiter.
        for code in [1,2,3,4,5,6,7,11,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31]:
            if json.contains(String.chr(code)):
                json=json.replace(String.chr(code),"\\u%04x" % code)
        f.store_string(json)
    f.close()

func read_constants(p: String):
    var b := FileAccess.get_file_as_bytes(p)
    if b.size() < 28 or b.slice(0,4).get_string_from_ascii() != "GDSC":
        errors.append([p,"header",b.slice(0,12).hex_encode()])
        return
    var v := str(b.decode_u32(4))
    versions[v] = versions.get(v,0)+1
    var n := b.decode_u32(8)
    if n > 64000000:
        errors.append([p,"size"])
        return
    b = b.slice(12)
    if n > 0:
        b = b.decompress(n,FileAccess.COMPRESSION_ZSTD)
    if b.size() < 16:
        errors.append([p,"data"])
        return
    var pos := 16
    var strings := {}
    for i in b.decode_u32(0):
        if pos+4 > b.size():
            errors.append([p,"index",i])
            return
        pos += 4+4*b.decode_u32(pos)
    for i in b.decode_u32(4):
        if pos >= b.size():
            errors.append([p,"offset",pos])
            return
        var length := b.decode_var_size(pos,false)
        if length < 1:
            errors.append([p,"variant",pos])
            return
        var val = b.decode_var(pos,false)
        if typeof(val) in [TYPE_STRING,TYPE_STRING_NAME,TYPE_NODE_PATH]:
            strings[str(i)] = [type_string(typeof(val)),str(val)]
        pos += length
    scripts[p]=strings

func gather_json(x, path: String, out: Dictionary):
    if x is Dictionary:
        for k in x:
            var ptr = str(k).replace("~","~0").replace("/","~1")
            if " " in str(k):
                out[path+"/"+ptr+"#key"] = str(k)
            gather_json(x[k],path+"/"+ptr,out)
    elif x is Array:
        for i in x.size():
            gather_json(x[i],path+"/"+str(i),out)
    elif x is String:
        out[path] = x

func read_scene(p: String):
    var s = load(p)
    if not s is PackedScene:
        errors.append([p,"scene"])
        return
    var state = s.get_state()
    var out = {}
    for i in state.get_node_count():
        for j in state.get_node_property_count(i):
            var k = str(state.get_node_property_name(i,j))
            var val = state.get_node_property_value(i,j)
            if val is String and (k.contains("text") or k.contains("title") or k.contains("description")):
                out[str(state.get_node_path(i))+"@"+k] = val
    scenes[p] = out

func run(base: String, api):
    dest = base.path_join("Evidence")
    font_dir = base.path_join("Fonts/Original")
    DirAccess.make_dir_recursive_absolute(dest)
    DirAccess.make_dir_recursive_absolute(font_dir)
    walk("res://")
    save(dest+"/paths.txt","\n".join(paths))
    var config = {}
    for key in ProjectSettings.get_property_list():
        if key.name.begins_with("internationalization/") or key.name.begins_with("autoload/") or key.name in ["application/config/name", "application/run/main_scene", "gui/theme/custom_font"]:
            config[key.name] = ProjectSettings.get_setting(key.name)
    save(dest+"/probe.json",{"godot": Engine.get_version_info(), "settings": config, "dirs": DirAccess.get_directories_at("res://"), "root": DirAccess.get_files_at("res://"), "user": OS.get_user_data_dir()})
    var builtin = ThemeDB.fallback_font
    if builtin is FontVariation: builtin=builtin.base_font
    if builtin is FontFile and builtin.data.size()>0:
        var bytes=builtin.data
        var fallback="OpenSans-SemiBold.woff2" if bytes.slice(0,4).hex_encode()=="774f4632" else "ThemeDB.ttf"
        save(font_dir+"/"+fallback,bytes)
        fonts[fallback]={"family":builtin.get_font_name(),"size":bytes.size(),"file":"ThemeDB.fallback_font","header":bytes.slice(0,4).hex_encode(),"style":builtin.get_font_style_name()}
    for p in paths:
        if p.ends_with(".fontdata"):
            var font = load(p)
            if not font is FontFile:
                errors.append([p,"font"])
                continue
            var name = p.get_file().rsplit("-",true,1)[0]
            var raw = font.data
            save(font_dir+"/"+name,raw)
            fonts[name] = {"imported":p,"family":font.get_font_name(),"size":raw.size(),"file":font.resource_path,"header":raw.slice(0,4).hex_encode(),"style":font.get_font_style_name()}
    save(dest+"/fonts-game.json",fonts)
    for p in paths:
        if p.ends_with(".gdc"):
            read_constants(p)
        if p.ends_with(".json"):
            if "/lang/" in p:
                save(dest+"/"+p.get_file(),FileAccess.get_file_as_bytes(p))
                continue
            var contents = JSON.parse_string(FileAccess.get_file_as_string(p))
            if contents == null:
                errors.append([p,"json"])
                continue
            var data = {}
            gather_json(contents,"",data)
            assets[p] = data
        if p.ends_with(".tscn.remap"):
            read_scene(p.trim_suffix(".remap"))
        elif p.ends_with(".scn") and not p.begins_with("res://.godot/exported/"):
            read_scene(p)
    for leaf in ["language","lang_translation","language_row","hand_font","console_look","menu_style","hud_look"]:
        var p = "res://scripts/ui/"+leaf+".gd"
        var scr = load(p)
        if scr == null: continue
        var obj = {"methods":{},"constants":{},"properties":{}}
        for m in scr.get_script_method_list():
            obj.methods[m.name] = [m.args.map(func(a): return a.name),m.flags]
        for k in scr.get_script_constant_map():
            obj.constants[k] = str(scr.get_script_constant_map()[k]).left(140)
        for k in scr.get_script_property_list():
            obj.properties[k.name] = k.type
        interfaces[leaf] = obj
    save(dest+"/interfaces.json",interfaces)
    save(dest+"/scripts.json",scripts)
    save(dest+"/assets.json",assets)
    save(dest+"/scenes.json",scenes)
    save(dest+"/extract.json",{"paths":paths.size(),"scripts":scripts.size(),"fonts":fonts.size(),"scenes":scenes.size(),"json_other":assets.size(),"versions":versions,"errors":errors})
    api.log_info("Export: %d fonts, %d scripts, %d data, %d errors" % [fonts.size(),scripts.size(),assets.size(),errors.size()])
