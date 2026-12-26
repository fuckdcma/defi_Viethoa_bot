extends Node
# DefiladeSE owns this node. No patch to the executable, PCK or game preferences.
const TABLES = ["01_Game.json","02_UI.json","03_Missions.json","04_Extra.json","05_Review.json","06_PatchNotes.json","07_Custom.json"]
const FACES = ["Inter.woff2","Caveat.ttf","PermanentMarker.ttf","NotoSansSC-Defilade.woff2","OpenSans-SemiBold.woff2"]
const MARK = r"%(?:%|[-+0 #]*\d*(?:\.\d+)?[sdifxXeEgGc])|\{\w+\}|\$[A-Z][A-Z_0-9]*|\[/?(?:b|i|u|s|url|img|font|color|bgcolor|font_size|center|right|left|outline_color|outline_size|table|cell|indent|wave|pulse|shake|rainbow|hint|code|br)(?:=[^\]]*)?\]"
var api
var root_dir := OS.get_executable_path().get_base_dir().get_base_dir()
var lang: Script
var dossier: Script
var adapter: Script
var active: Translation
var prior_locale := ""
var prior_language := ""
var font_state := {}
var matcher := RegEx.new()
var test_name := OS.get_environment("DV_TEST")
var failed := false
var loaded_count := 0
var tester

func _mod_init(host):
    api = host
    process_mode = Node.PROCESS_MODE_ALWAYS
    if DisplayServer.get_name()=="headless" and test_name.is_empty():
        return
    if test_name=="export":
        var exporter = _helper("export.gd")
        if exporter:
            var target = OS.get_environment("DV_OUT")
            if target.is_empty(): return
            exporter.run(target,api)
        return
    lang = load("res://scripts/ui/language.gd")
    dossier = load("res://scripts/ui/dossier.gd")
    adapter = load("res://scripts/ui/lang_translation.gd")
    if not lang or not dossier or not adapter or not lang.has_method("_compile") or not lang.has_method("_off") or not (dossier.get("lang") is Dictionary):
        api.log_error("Bản game chưa tương thích. Giữ nguyên ngôn ngữ.")
        return
    matcher.compile(MARK)
    _reload()
    if not test_name.is_empty():
        tester = _helper("verify.gd")
        if tester: tester.run(self,root_dir,test_name)

func _helper(file: String):
    var script = GDScript.new()
    script.source_code = FileAccess.get_file_as_string(api.mod_dir.path_join(file))
    if script.reload() != OK: return null
    return script.new()

func _reject(msg: String):
    failed = true
    api.log_error(msg)

func _read(file: String) -> Dictionary:
    var doc = JSON.new()
    var path = root_dir.path_join(file)
    if not FileAccess.file_exists(path):
        _reject("Thiếu tệp "+file)
        return {}
    if doc.parse(FileAccess.get_file_as_string(path).trim_prefix("\ufeff"))!=OK or not doc.data is Dictionary:
        _reject("%s, dòng %d: %s" % [file,doc.get_error_line(),doc.get_error_message()])
        return {}
    return doc.data

func _marks(s: String) -> Array:
    var out = []
    for token in matcher.search_all(s):
        out.append(token.get_string())
    return out

func _messages() -> Dictionary:
    var data = {}
    for name_in in TABLES:
        var entries = _read("Text/"+name_in)
        for en in entries:
            var vi = entries[en]
            if vi == "": continue
            if not vi is String or en.is_empty() or vi.strip_edges().is_empty() or data.has(en) or _marks(en)!=_marks(vi):
                _reject("%s: kiểm tra khóa, biến và thẻ ở %s" % [name_in,en.left(64)])
                continue
            data[en] = vi
    return data

func _prepare_fonts() -> Dictionary:
    var config = _read("Fonts/font_map.json")
    var prepared = {}
    for face in FACES:
        var rule = config.get(face)
        if not rule is Dictionary:
            _reject("Thiếu cấu hình font "+face)
            continue
        var base = ThemeDB.fallback_font if face==FACES[4] else load("res://Assets/UI/fonts/"+face)
        if base is FontVariation: base=base.base_font
        if not base is FontFile:
            _reject("Thiếu FontFile "+face)
            continue
        var entry = {"base":base}
        for kind in ["replace","fallback"]:
            var file = rule.get(kind,"")
            if not file is String or file.contains("..") or file.contains(":") or file.is_absolute_path():
                _reject("Đường dẫn font không hợp lệ "+face)
                continue
            if file=="": continue
            var src = root_dir.path_join("Fonts").path_join(file)
            var f = FontFile.new()
            if not FileAccess.file_exists(src) or f.load_dynamic_font(src)!=OK or f.get_glyph_index(20,65,0)==0:
                _reject("Không đọc được "+file)
                continue
            if kind=="fallback" and int(rule.get("weight",0))>0:
                var varfont = FontVariation.new()
                varfont.base_font=f
                varfont.variation_opentype={2003265652:int(rule.weight)}
                entry[kind]=varfont
            else:
                entry[kind]=f
        prepared[face]=entry
    return prepared

func _apply_fonts(mapping: Dictionary):
    for face in mapping:
        var cfg = mapping[face]
        var base: FontFile = cfg.base
        var old = {"font":base,"fallbacks":base.fallbacks.duplicate()}
        if cfg.has("replace"):
            old["data"]=base.data
            base.data=cfg.replace.data
        if cfg.has("fallback"):
            var fallbacks: Array[Font] = base.fallbacks.duplicate()
            fallbacks.push_front(cfg.fallback)
            base.fallbacks=fallbacks
        font_state[face]=old

func _restore_fonts():
    for state in font_state.values():
        if state.has("data"): state.font.data=state.data
        state.font.fallbacks=state.fallbacks
    font_state.clear()

func _reload():
    failed=false
    var data = _messages()
    if test_name=="full" and DisplayServer.get_name()=="headless":
        for k in _read("Text/Reference/zh_CN.json").messages:
            if not data.has(k): data[k]="[VI] "+k
    var fonts = _prepare_fonts()
    if failed:
        api.log_warn("Dữ liệu lỗi. Đã giữ trạng thái trước khi nạp.")
        return
    if active: _restore()
    prior_locale=TranslationServer.get_locale()
    prior_language=str(lang.get("current"))
    if lang.get("_tr")!=null:
        lang.call("_off")
    active=adapter.new()
    active.locale="vi"
    for en in data: active.add_message(en,data[en])
    lang.set("_tr",active)
    lang.set("current","vi")
    dossier.set("lang",data)
    lang.get("_seen").clear()
    lang.get("_tpl").clear()
    lang.call("_compile",data)
    dossier.set("lang_on",true)
    _apply_fonts(fonts)
    TranslationServer.add_translation(active)
    TranslationServer.set_locale("vi")
    loaded_count=data.size()
    _refresh()
    api.log_info("VI | %d chuỗi, %d mẫu động, %d font" % [loaded_count,lang.get("_tpl").size(),font_state.size()])

func _refresh():
    if is_inside_tree() and get_tree().root:
        get_tree().root.propagate_notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
        for item in get_tree().root.find_children("*","Control",true,false):
            item.queue_redraw()

func _restore():
    if not active: return
    var ours = lang.get("_tr")==active
    _restore_fonts()
    if ours:
        lang.call("_off")
        lang.get("_seen").clear()
        lang.get("_tpl").clear()
        dossier.set("lang",{})
        dossier.set("lang_on",false)
        lang.set("_tr",null)
        lang.set("current","en")
        if prior_language!="" and prior_language!="en" and prior_language!="vi":
            lang.call("use",prior_language)
        else:
            TranslationServer.set_locale(prior_locale)
    else:
        TranslationServer.remove_translation(active)
    active=null
    loaded_count=0
    _refresh()

func _input(event):
    if lang==null or not (event is InputEventKey and event.pressed and not event.echo and event.ctrl_pressed and event.alt_pressed): return
    if event.keycode==KEY_R or event.keycode==KEY_V:
        get_viewport().set_input_as_handled()
        if event.keycode==KEY_V and active: _restore()
        else: _reload()
        api.notify("Kiểm tra tệp dịch" if failed else ("Tiếng Việt · %d" % loaded_count if active else "Đã tắt tiếng Việt"),"info",2.0)

func _mod_unload():
    _restore()

