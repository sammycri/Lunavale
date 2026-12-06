extends SceneTree
const Inventory=preload("res://addons/lunavale_export/release_inventory.gd")
func _initialize():
	var paths:=PackedStringArray()
	for path:String in Inventory.collect():
		paths.append(path.trim_prefix("res://assets/"))
	paths.sort()
	var target:=FileAccess.open("res://scripts/e9_catalogue.gd",FileAccess.WRITE)
	target.store_string("extends RefCounted\nconst FILES := "+JSON.stringify(paths)+"\n")
	target.close()
	print("Runtime catalogue ",paths.size())
	quit(0)
