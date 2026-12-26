extends Node
# DefiladeSE owns this node. No patch to the executable, PCK or game preferences.
const TABLES = ["Text/vi.json"]
const FACES = ["Inter.woff2","Caveat.ttf","PermanentMarker.ttf","NotoSansSC-Defilade.woff2","OpenSans-SemiBold.woff2"]
const MARK = r"(?!(?<=[0-9])% +[a-zA-Z][a-zA-ZÀ-ỹ])%(?:%|[-+0 #]*\d*(?:\.\d+)?[sdifxXeEgGc])|\{\w+\}|\$[A-Z][A-Z_0-9]*|\[/?(?:b|i|u|s|url|img|font|color|bgcolor|font_size|center|right|left|outline_color|outline_size|table|cell|indent|wave|pulse|shake|rainbow|hint|code|br)(?:=[^\]]*)?\]"
var api
var root_dir: String
var lang: Script
var dossier: Script
var adapter: Script
var active: Translation
var prior_locale := ""
var prior_language := ""
var font_state := {}
var matcher := RegEx.new()
var enabled := true
var next_check := 0
var failed := false
var loaded_count := 0

func _mod_init(host):
    api = host
    root_dir = host.mod_dir
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_process(false)
    set_process_input(false)
    if DisplayServer.get_name() == "headless":
        return
    lang = load("res://scripts/ui/language.gd")
    dossier = load("res://scripts/ui/dossier.gd")
    adapter = load("res://scripts/ui/lang_translation.gd")
    if not lang or not dossier or not adapter or not lang.has_method("_compile") or not lang.has_method("_off") or not (dossier.get("lang") is Dictionary):
        api.log_error("Bản game chưa tương thích. Giữ nguyên ngôn ngữ.")
        return
    if matcher.compile(MARK) != OK:
        return
    set_process_input(true)
    _reload()

func _process(_delta: float):
    # A game-side locale switch can detach the dictionary during a scene change.
    # Respect a user toggle for the lifetime of this mod instance.
    if not enabled or not active or Time.get_ticks_msec() < next_check:
        return
    next_check = Time.get_ticks_msec() + 350
    if lang.get("_tr") != active or lang.get("current") != "vi" or TranslationServer.get_locale() != "vi":
        set_process(false)
        _reload()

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
        var entries = _read(name_in)
        for en in entries:
            var vi = entries[en]
            if vi is String and vi.is_empty(): continue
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
    if data.is_empty(): _reject("Không có bản dịch.")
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
    enabled=true
    set_process(true)
    _refresh()
    api.log_info("VI | %d chuỗi, %d mẫu động, %d font" % [loaded_count,lang.get("_tpl").size(),font_state.size()])

func _refresh():
    if is_inside_tree() and get_tree().root:
        get_tree().root.propagate_notification(Node.NOTIFICATION_TRANSLATION_CHANGED)
        for item in get_tree().root.find_children("*","Control",true,false):
            item.queue_redraw()

func _restore():
    set_process(false)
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

func _input(event: InputEvent):
    if not (event is InputEventKey and event.pressed and not event.echo):
        return
    if not event.ctrl_pressed or not event.alt_pressed or event.shift_pressed or event.meta_pressed:
        return
    if event.keycode == KEY_V:
        get_viewport().set_input_as_handled()
        if active:
            enabled = false
            _restore()
            api.notify("Đã tắt tiếng Việt cho phiên này", "info", 2.0)
            return
    elif event.keycode == KEY_R and enabled:
        get_viewport().set_input_as_handled()
    else:
        return
    _reload()
    if failed:
        api.notify("Kiểm tra dữ liệu dịch hoặc font", "warning", 3.0)
    else:
        api.notify("Tiếng Việt · %d mục" % loaded_count, "info", 2.0)

func _mod_unload():
    enabled = false
    set_process_input(false)
    _restore()
