extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## The full campaign receives identical saves in both versions, measured
## through the same view. Only the painted outdoor surface changes.
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var is_new:=not ("--original" in OS.get_cmdline_user_args())
	photos=false
	warmup=25
	samples=125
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
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	resize_to(PLAYER_VIEW)
	for day:int in [1,4,43]:
		game.day=day
		for region:String in SITES:
			game.minutes=590
			var begin:=Time.get_ticks_usec()
			scene.set_region(region,SITES[region],false)
			var mount_us:=Time.get_ticks_usec()-begin
			scene.hero=scene.world.nearest_walkable(SITES[region])
			var live:bool=scene.world.has_method("has_painted_terrain") and scene.world.has_painted_terrain()
			if is_new!=live:errors.append(region+" wrong fixture")
			scene.elapsed=21.
			var first:=Time.get_ticks_usec()
			scene._process(1./60.)
			await process_frame
			await RenderingServer.frame_post_draw
			var first_frame:=Time.get_ticks_usec()-first
			await sample(region+"/"+game.weather_kind(),590)
			measurements[-1].merge({"region":region,"day":day,"weather":game.weather_kind(),
				"mounted":live,"configure_ms":mount_us/1000.0,"first_ms":first_frame/1000.0})
	var micro:Array[Dictionary]=[]
	if is_new:
		var board:Node2D=load("res://scripts/landscape/terrain/painting.gd").new()
		for region:String in SITES:
			var cost:=PackedFloat64Array()
			for pass_id:int in 7:
				var start:=Time.get_ticks_usec()
				if not board.mount(region,Vector2i(1600,1088),0):errors.append("mount "+region)
				cost.append((Time.get_ticks_usec()-start)/1000.0)
				board.clear()
			micro.append({"region":region,"mount_ms":percentiles(cost)})
		board.free()
	var file:=FileAccess.open(output.path_join("timings.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"shots":measurements,"is_new":is_new,"frames":samples,"micro":micro,"gpu":RenderingServer.get_video_adapter_name()}))
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

