extends SceneTree
const Inventory:=preload("res://addons/lunavale_export/release_inventory.gd")
func _initialize()->void:
	var list:=PackedStringArray()
	var data:=Inventory.collect()
	for p:String in data:
		if not p.begins_with("res://assets/"):continue
		if not FileAccess.file_exists(p):continue
		list.append(p.trim_prefix("res://assets/"))
	list.sort()
	var target:=FileAccess.open("res://scripts/probe_paths.gd",FileAccess.WRITE)
	if not target:quit(1);return
	target.store_string("extends RefCounted\nconst FILES := "+JSON.stringify(list)+"\n")
	print("Expected ",list.size()," assets")
	quit()

