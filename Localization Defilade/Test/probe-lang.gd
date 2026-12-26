extends Node
var base := OS.get_executable_path().get_base_dir().get_base_dir()
func _mod_init(api):
    var files := ["language","lang_translation","menu_style","hand_font"]
    var props = {}
    for leaf in files:
        var path = "res://scripts/ui/"+leaf+".gdc"
        var b := FileAccess.get_file_as_bytes(path)
        var n := b.decode_u32(8)
        b = b.slice(12)
        if n > 0: b = b.decompress(n,FileAccess.COMPRESSION_ZSTD)
        var pos := 16
        var ids = []
        for i in b.decode_u32(0):
            var length = b.decode_u32(pos)*4
            pos += 4
            var name = b.slice(pos,pos+length)
            for j in name.size(): name[j] ^= 0xb6
            ids.append(name.get_string_from_utf32())
            pos += length
        var sc = load(path.trim_suffix("c"))
        var stat = {}
        for id in ids:
            if id.begins_with("_") or id in ["messages","current","table","active","base","source","map","font","fonts","tr","lang","seen","cache"]:
                var val = sc.get(id)
                if val != null and not val is Callable:
                    stat[id] = [type_string(typeof(val)),str(val).left(160)]
        props[leaf] = {"identifiers":ids,"static":stat}
    var lang = load("res://scripts/ui/language.gd")
    var orig = {}
    for id in props.language.static:
        var val = lang.get(id)
        if val is Array or val is Dictionary: orig[id] = val.duplicate()
    var model = {"OPTIONS":"TÙY CHỌN","%d MEN":"%d LÍNH","%s WON":"%s THẮNG"}
    var tests = {"current":lang.get("current"),"locale":TranslationServer.get_locale(),"before":lang.call("look","OPTIONS")}
    lang.call("_compile",model)
    for s in ["OPTIONS","4 MEN","TEAM WON"," RANDOM ","%d MEN"]:
        tests[s] = lang.call("look",s)
    for id in orig:
        if lang.get(id) != orig[id]: tests["change "+id] = str(lang.get(id)).left(240)
    props["case"]=tests
    var labels = []
    var seen = {}
    for node in get_tree().root.find_children("*","Control",true,false):
        if node is Label or node is Button or node is RichTextLabel:
            var name_key = "normal_font" if node is RichTextLabel else "font"
            var f = node.get_theme_font(name_key)
            if not seen.has(f.get_instance_id()):
                seen[f.get_instance_id()] = [f.resource_path,f.get_font_name(),f.get_class(),f.base_font.resource_path if f is FontVariation and f.base_font else "", f.has_char(0x1ea5)]
            if node.visible and node.text.length()>1 and labels.size()<50:
                labels.append([str(node.get_path()),node.text.left(80),f.get_font_name(),node.auto_translate_mode,node.is_visible_in_tree()])
    props["controls"]=labels
    props["faces"]=seen
    var file = FileAccess.open(base+"/Evidence/lang-probe.json",FileAccess.WRITE)
    file.store_string(JSON.stringify(props,"  "))
    file.close()
    api.log_info("Language probe done")
