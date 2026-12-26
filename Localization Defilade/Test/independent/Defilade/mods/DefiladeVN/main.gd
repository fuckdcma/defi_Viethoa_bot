extends Node

func _ready():
    print("[DefiladeVN] Standalone startup OK ",ProjectSettings.get_setting("application/config/name"))
    var out=FileAccess.open(OS.get_environment("DV_REPORT"), FileAccess.WRITE)
    if out:
        out.store_string(JSON.stringify({"game":ProjectSettings.get_setting("application/config/name"),"node":str(get_path()),"godot":Engine.get_version_info(),"user":OS.get_user_data_dir()}))
        out.close()
