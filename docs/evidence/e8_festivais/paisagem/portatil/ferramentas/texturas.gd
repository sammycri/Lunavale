extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):quit(2);return
	var scene:=load("res://scenes/release.tscn").instantiate() as Node
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	await process_frame
	var cache:Dictionary=scene.art.textures
	var gained:Dictionary={}
	var usage:Dictionary={}
	for key:String in cache:
		if "action_v6" not in key and "rod_actions_v1" not in key:continue
		var texture:Texture2D=cache[key]
		if not texture:continue
		var size:=texture.get_size()
		var rgba:=int(size.x*size.y)*4
		gained[key]={"refs":texture.get_reference_count(),"bytes":rgba,"width":size.x,"height":size.y}
	for key in gained:cache.erase(key)
	await process_frame
	for key in gained:
		gained[key]["alive"]=ResourceLoader.has_cached(key)
		var family:String=str(key).get_slice("/",4)
		if not usage.has(family):usage[family]={"bytes":0,"released":0,"count":0,"dead":0}
		var v:Dictionary=usage[family]
		v.count+=1
		v.bytes+=gained[key].bytes
		if not gained[key].alive:
			v.released+=gained[key].bytes
			v.dead+=1
	var file:=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	if file:file.store_string(JSON.stringify({"cache":gained,"families":usage},"  "))
	print(usage)
	scene.queue_free()
	await process_frame
	await process_frame
	quit()

