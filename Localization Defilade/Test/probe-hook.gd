extends Node
var base := OS.get_executable_path().get_base_dir().get_base_dir()
func _mod_init(api):
    var sc = load("res://scripts/ui/language.gd")
    var ds = load("res://scripts/ui/dossier.gd")
    var t = load("res://scripts/ui/lang_translation.gd").new()
    var doc = {}
    var fallback = ThemeDB.fallback_font
    var ff = fallback.base_font if fallback is FontVariation else fallback
    if ff is FontFile and ff.data.size()>0:
        doc["fallback"]=[ff.get_font_name(),ff.data.size(),ff.data.slice(0,4).hex_encode()]
        var raw = FileAccess.open(base+"/Fonts/Original/OpenSans-SemiBold.ttf",FileAccess.WRITE)
        raw.store_buffer(ff.data)
        raw.close()
    var sample = {"OPTIONS":"TÙY CHỌN","%d MEN":"%d LÍNH","%s WON":"%s THẮNG","PLAY":"CHƠI","QUIT":"THOÁT","Language":"Ngôn ngữ","MENU":"TRÌNH ĐƠN"}
    doc["before"]=[str(ds.get("lang")).left(64),str(ds.get("lang_on")),str(sc.get("current"))]
    t.locale = "vi"
    for k in sample: t.add_message(k,sample[k])
    sc.set("_tr",t)
    sc.set("current","vi")
    ds.set("lang",sample)
    sc.call("_compile",sample)
    ds.set("lang_on",true)
    TranslationServer.add_translation(t)
    TranslationServer.set_locale("vi")
    doc["after"]=[str(ds.get("lang")).left(250),str(ds.get("lang_on")),str(sc.get("current")),str(sc.get("_tr")),TranslationServer.get_locale()]
    for s in ["OPTIONS","4 MEN","TEAM WON"," Random ","%d MEN","QUIT","OPTIONS  ·  PLAY","PLAY"]:
        doc[s]=[sc.call("look",s),t.get_message(s),TranslationServer.translate(s),tr(s)]
    for s in ds.get_script_method_list():
        if str(s.name).contains("lang") or s.name in ["tr","t","word"]: doc[s.name]=s.args
    var list=[]
    for n in get_tree().root.find_children("*","Control",true,false):
        if n is Button or n is Label or n is RichTextLabel:
            if n.is_visible_in_tree() or n.text in sample:
                list.append([n.text.left(80),n.tr(n.text).left(80),n.is_visible_in_tree(),n.can_auto_translate()])
    doc["controls"]=list.slice(0,120)
    var file = FileAccess.open(base+"/Evidence/hook-probe.json",FileAccess.WRITE)
    file.store_string(JSON.stringify(doc,"  "))
    file.close()
    api.log_info("Hook probe done")
