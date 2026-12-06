extends RefCounted
const Shutdown=preload("res://tests/scene_shutdown.gd")
const OUTPUT="LUNAVALE_E8_OUTPUT"
static func attach(tree:SceneTree)->Node:
	var path:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var output:=OS.get_environment(OUTPUT)
	if path.is_empty() or output.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(path+"/"):
		push_error("Use um perfil vazio e separado.")
		tree.quit(2);return null
	var scene:Node
	if "--study" in OS.get_cmdline_user_args():
		scene=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new()
		scene.name="Lunavale"
	else:scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://leitura"
	tree.root.add_child(scene)
	scene.set_process(false)
	if not scene.ui.crafted_ui:
		push_error("Esta cena não está com as novas páginas.")
		tree.quit(2);return null
	if "--compact" in OS.get_cmdline_user_args():
		tree.root.content_scale_size=Vector2i(640,360)
		tree.root.size=tree.root.content_scale_size
		scene.change_preference("large_story_text",true)
		scene.change_preference("touch_controls","on")
		scene.touch_controls.configure({"safe_insets":Vector4(34,16,33,13)})
		scene._sync_safe_ui()
	if DisplayServer.get_name()!="headless":
		OS.set_environment("LUNAVALE_E2_PHOTOS",output)
	return scene

static func finish(tree:SceneTree,scene:Node,driver:RefCounted,key:String,ok:bool,more:PackedStringArray=[])->void:
	driver.release_all()
	var errors:=PackedStringArray(driver.failures)
	errors.append_array(more)
	for failure:String in errors:printerr(failure)
	var game:=tree.root.get_node("Game")
	var state:={"name":key,"inputs":driver.event_count,"day":game.day,"screen":scene.ui.screen_id,
		"chapter":game.quest_index,"receipts":game.reward_receipts.keys(),"failures":errors}
	var shutdown:=await Shutdown.shutdown(tree,scene)
	state.ok=ok and errors.is_empty() and shutdown.released
	var f:=FileAccess.open(OS.get_environment(OUTPUT).path_join("piloto.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(state))
	f.close()
	print("PASS " if state.ok else "FAIL ",key," · ",driver.event_count)
	tree.quit(0 if state.ok else 1)
