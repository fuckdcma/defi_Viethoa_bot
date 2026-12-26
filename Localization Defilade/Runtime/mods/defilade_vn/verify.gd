extends RefCounted
const ABC = "aăâbcdđeêghiklmnoôơpqrstuưvxyàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ"

func run(host,root_dir: String,test_name: String):
    var tree = host.get_tree()
    var ts = TextServerManager.get_primary_interface()
    var result = {"count":host.loaded_count,"font":{},"menu":[],"templates":{},"lang":host.lang.get("current"),"locale":TranslationServer.get_locale(),"server":ts.get_name()}
    for key in host.font_state:
        var font=host.font_state[key].font
        var missing = ""
        var chars=ABC+ABC.to_upper()
        for i in chars.length():
            var ok = false
            for rid in font.get_rids():
                if ts.font_has_char(rid,chars.unicode_at(i)):
                    ok=true
                    break
            if not ok: missing+=chars.substr(i,1)
        result.font[key]=[font.get_font_name(),font.get_rids().size(),chars.length(),missing]
    for s in ["OPTIONS","QUIT","   7 LEFT","   5 INSIDE, 2 ON TOP","EARLY ACCESS · v0.1.261 · © 2026 RBGames","untouched / 0123456"]:
        result.templates[s]=[host.lang.call("look",s),host.tr(s)]
    for n in tree.root.find_children("*","Control",true,false):
        if (n is Button or n is Label or n is RichTextLabel) and n.is_visible_in_tree():
            result.menu.append([n.text.left(110),n.tr(n.text).left(110),n.can_auto_translate()])
    if DisplayServer.get_name()=="headless":
        if test_name=="full":
            var entries=host._read("Text/Reference/zh_CN.json").messages
            var misses=[]
            var start=Time.get_ticks_msec()
            for k in entries:
                if str(host.tr(k))!=str(host.dossier.get("lang")[k]):
                    misses.append(k.left(100))
            result["full_test"]={"keys":entries.size(),"matches":entries.size()-misses.size(),"misses":misses.slice(0,6),"ms":Time.get_ticks_msec()-start}
        var key=InputEventKey.new()
        key.ctrl_pressed=true
        key.alt_pressed=true
        key.pressed=true
        key.keycode=KEY_V
        host._input(key)
        result["off"]=[host.tr("OPTIONS"),host.lang.call("look","OPTIONS"),TranslationServer.get_locale()]
        host._input(key)
        result["on"]=[host.tr("OPTIONS"),host.lang.call("look","OPTIONS"),TranslationServer.get_locale()]
        key.keycode=KEY_R
        host._input(key)
        result["reload"]=[host.tr("OPTIONS"),host.lang.call("look","OPTIONS"),TranslationServer.get_locale()]
    var out=FileAccess.open(root_dir+"/Evidence/"+test_name+".json",FileAccess.WRITE)
    out.store_string(JSON.stringify(result,"  "))
    out.close()
    if DisplayServer.get_name()!="headless":
        for x in 55: await tree.process_frame
        host.api.log_info("Capture viewport")
        RenderingServer.force_draw(false)
        RenderingServer.force_sync()
        var img=tree.root.get_texture().get_image()
        if img:
            img.save_png(root_dir+"/Evidence/"+test_name+".png")
            host.api.log_info("Preview saved")
        if test_name=="menu_vi":
            var layer=CanvasLayer.new()
            layer.layer=120
            host.add_child(layer)
            var bg=ColorRect.new()
            bg.color=Color("#141e27")
            layer.add_child(bg)
            bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            var panel=VBoxContainer.new()
            bg.add_child(panel)
            panel.position=Vector2(50,30)
            for face in host.font_state:
                var lbl=Label.new()
                lbl.text=face
                lbl.add_theme_color_override("font_color",Color("#7ad8b4"))
                lbl.add_theme_font_size_override("font_size",18)
                panel.add_child(lbl)
                var sample=Label.new()
                sample.add_theme_font_override("font",host.font_state[face].font)
                sample.add_theme_font_size_override("font_size",28)
                sample.text="Tiếng Việt • Đội hình bộ binh • Hướng dẫn chiến đấu • Ắ Ằ Ẵ Ặ Ễ Ệ Ỗ Ộ Ớ Ợ Ử Ự Ỹ Ỵ\n"
                panel.add_child(sample)
            for x in 8: await tree.process_frame
            RenderingServer.force_draw(false)
            RenderingServer.force_sync()
            tree.root.get_texture().get_image().save_png(root_dir+"/Evidence/fonts_vi.png")
            layer.queue_free()
