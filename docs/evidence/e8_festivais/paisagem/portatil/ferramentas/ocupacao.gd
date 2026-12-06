extends SceneTree
const Inventory:=preload("res://addons/lunavale_export/release_inventory.gd")
const Shutdown:=preload("res://tests/scene_shutdown.gd")
func _initialize()->void:run.call_deferred()
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):quit(2);return
	var scene:=load("res://scenes/release.tscn").instantiate() as Node
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	var textures:Dictionary={}
	for path:String in Inventory.collect():
		if "action_v6" not in path and "rod_actions_v1" not in path:continue
		if not ResourceLoader.has_cached(path):continue
		var res:=ResourceLoader.get_cached_ref(path)
		if not res is Texture2D:continue
		var chars:=path.trim_prefix("res://assets/art/")
		var size:Vector2=res.get_size()
		textures[chars]=[size.x,size.y,res.get_reference_count()]
	var file:=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	if file:file.store_string(JSON.stringify(textures))
	print(textures.size()," images")
	await Shutdown.shutdown(self,scene)
	quit()

