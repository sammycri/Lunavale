extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Configuration and first-frame measurements. Used after the second
## pack format passed the exact payload comparison. Rotate entry order.
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var painted:=not ("--original" in OS.get_cmdline_user_args())
	scene=load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.world_seed=31057
	scene.started=true
	scene.ui.close()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	resize_to(PLAYER_VIEW)
	var regions:=SITES.keys()
	var data:Array[Dictionary]=[]
	for round_id:int in 6:
		for k:int in regions.size():
			var region:String=regions[(k+round_id)%regions.size()]
			game.day=1
			game.minutes=590
			var t:=Time.get_ticks_usec()
			scene.set_region(region,SITES[region],false)
			var setup:=Time.get_ticks_usec()-t
			var ready:bool=scene.world.has_method("has_painted_terrain") and scene.world.has_painted_terrain()
			if painted!=ready:errors.append("wrong scene "+region)
			if ready and scene.world._painted.colors.revision!=2:errors.append("wrong format "+region)
			var first:=Time.get_ticks_usec()
			scene._process(1./60.)
			await process_frame
			if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
			var initial:=Time.get_ticks_usec()-first
			data.append({"region":region,"round":round_id,"mount_us":setup,"first_us":initial})
			for i in 3:
				game.minutes=590
				scene._process(1./60.)
				await process_frame
	var file:=FileAccess.open(output.path_join("timings.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"is_new":painted,"display":DisplayServer.get_name(),"errors":Array(errors),"units":"us","records":data}))
	var clean:=await Shutdown.shutdown(self,scene)
	if errors:printerr(errors)
	quit(0 if clean.released and errors.is_empty() else 1)
