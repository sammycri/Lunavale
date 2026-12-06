extends SceneTree
const Inventory:=preload("res://addons/lunavale_export/release_inventory.gd")
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1:quit(2);return
	var start:=Time.get_ticks_usec()
	var found:=Inventory.collect()
	var time:=Time.get_ticks_usec()-start
	var sizes:Dictionary={}
	for key:String in found:
		var file:=FileAccess.open(key,FileAccess.READ)
		if file:sizes[key]=file.get_length()
	var out:=FileAccess.open(args[0],FileAccess.WRITE)
	if not out:quit(1);return
	out.store_string(JSON.stringify({"files":sizes,"count":found.size(),"usec":time,"classes":ProjectSettings.get_global_class_list().size()}))
	print("Inventory · ",found.size()," · ",time/1000.0)
	quit()

