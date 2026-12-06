extends SceneTree
## Resolve the same runtime inventory used by the editor export plugin.
const Inventory:=preload("res://addons/lunavale_export/release_inventory.gd")
const BASE:="res://assets/art/landscape/terrain/"
const EXPECTED:=[
	"farm.res","town.res","forest.res","grove.res","lake.res","marsh.res",
	"stone.res","markers.res","seasons.res","ripples.res"
]
func _initialize()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var assets:=Inventory.collect()
	var included:Dictionary={}
	var errors:Array[String]=[]
	for path:String in assets:
		if path.begins_with(BASE):
			included[path.get_file()]=FileAccess.get_file_as_bytes(path).size()
			if path.get_file() not in EXPECTED:errors.append("unexpected "+path)
	for file:String in EXPECTED:
		if file not in included:errors.append("missing "+file)
	var handle:=FileAccess.open(output.path_join("inventory.json"),FileAccess.WRITE)
	handle.store_string(JSON.stringify({"included":included,"errors":errors},"  ")+"\n")
	if errors:printerr(errors)
	quit(0 if errors.is_empty() else 1)

