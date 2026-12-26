extends SceneTree

func _initialize():
    var out = FileAccess.open(OS.get_environment("DV_OUT") + "/probe.json", FileAccess.WRITE)
    if not out:
        quit(1)
        return
    var config = {}
    for key in ProjectSettings.get_property_list():
        if key.name.begins_with("internationalization/") or key.name.begins_with("autoload/") or key.name in ["application/config/name", "application/run/main_scene", "gui/theme/custom_font"]:
            config[key.name] = ProjectSettings.get_setting(key.name)
    var res = {"godot": Engine.get_version_info(), "settings": config, "dirs": DirAccess.get_directories_at("res://"), "root": DirAccess.get_files_at("res://"), "user": OS.get_user_data_dir()}
    out.store_string(JSON.stringify(res,"  "))
    out.close()
    quit()
