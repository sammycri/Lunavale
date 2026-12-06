extends "res://tests/test_e7_conversation.gd"
## Inherit the actual E7 offer, double-click, refusal and acceptance routes.
## The launcher guarantees a private profile and a private desktop.
func _start()->void:
	var isolated:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	photos=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if isolated.is_empty() or photos.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(isolated+"/"):
		quit(2);return
	var scene:Node
	if "--study" in OS.get_cmdline_user_args():
		scene=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new()
		scene.name="Lunavale"
	else:
		scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://reencontro"
	root.add_child(scene)
	scene.set_process(false)
	var driver:=InputDriver.new(scene)
	var ok:bool=scene.ui.crafted_ui and await _opening_computer(driver) and await driver.travel("town") and await _inspect_dialogues(driver)
	driver.release_all()
	for failure:String in driver.failures:push_error(failure)
	var file:=FileAccess.open(photos.path_join("reencontro.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"ok":ok,"checks":evidence,"inputs":driver.event_count,"failures":driver.failures}))
	file.close()
	var shutdown:=await Shutdown.shutdown(self,scene)
	if ok and shutdown.released:print("PASS reencontro")
	quit(0 if ok and shutdown.released else 1)
