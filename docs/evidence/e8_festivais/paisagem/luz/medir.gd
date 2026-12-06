extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Compare the same populated landscape with and without the light layer.
## The actor, routes, fixtures, terrain and update loop remain the same.
## Both measurements use the same atlas cache and fixed in-game clock.
var setup:Dictionary={}

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	warmup=65
	samples=180
	if "--longo" in args:
		warmup=120
		samples=600
	var keys:Array=[]
	if "--all" in args:keys=SITES.keys()
	for arg in args:
		if SITES.has(arg):keys.append(arg)
	if keys.is_empty():keys=["town","forest","lake"]
	photos=false
	var cls=load("res://docs/evidence/e8_festivais/paisagem/luz/campanha.gd")
	if not cls or not cls.can_instantiate():
		quit(1)
		return
	scene=cls.new()
	scene.use_kit=false
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	for region:String in keys:
		scene.use_kit=false
		scene.set_region(region,SITES[region],false)
		scene.hero=scene.world.nearest_walkable(SITES[region])
		await resize_to(PLAYER_VIEW)
		# First draw accesses any textures used by the ordinary town. Then
		# observe the incremental cost of enabling illumination.
		for i in 6:
			scene._process(1./60.)
			await process_frame
			await RenderingServer.frame_post_draw
		scene.use_kit=true
		var memory:=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
		var t:=Time.get_ticks_usec()
		scene.sync_lighting()
		var base:=Time.get_ticks_usec()-t
		var initial:Array=Array(scene.lightkit.field.costs)
		await process_frame
		await RenderingServer.frame_post_draw
		var post:=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
		var services:=PackedInt64Array()
		var rebuilds:=PackedInt64Array()
		for round_number in 8:
			scene.world.lighting_generation+=1
			t=Time.get_ticks_usec()
			scene.sync_lighting()
			rebuilds.append(Time.get_ticks_usec()-t)
		for i in 10:
			t=Time.get_ticks_usec()
			for j in 500:scene.sync_lighting()
			services.append(Time.get_ticks_usec()-t)
		var sky:Node=scene.lightkit
		setup[region]={
			"initial_us":initial,"costs":Array(sky.field.costs),"legacy":Array(sky.field.original_paths),"turn_on_us":base,"refresh_cached_us":Array(rebuilds),"500_services_us":Array(services),
			"texture_before":memory,"texture_after":post,"sources":sky.field.light.size(),
			"casters":sky.field.casters.size(),"blockers":sky.field.barriers.size(),
			"target_w":sky.view.size.x,"target_h":sky.view.size.y
		}
		for minute in [480,1210]:
			var sequence:=0
			var loop:Array=[false,true,true,false]
			if "--short" in args:loop=[false,true]
			for enabled:bool in loop:
				scene.use_kit=enabled
				scene.elapsed=13.
				var marker:="active" if enabled else "control"
				await sample("%s-%d-%s-%d"%[region,minute,marker,sequence],minute)
				sequence+=1
				# Record the number of map updates needed in the idle case.
				measurements.back()["field_updates"]=sky.field.revision
	var report:={"engine":Engine.get_version_info().string,"graphics":RenderingServer.get_video_adapter_name(),
		"display":DisplayServer.get_name(),"processor":OS.get_processor_name(),"platform":OS.get_name(),
		"setup":setup,"measurements":measurements,"samples":samples,"warmup":warmup,
		"size":[PLAYER_VIEW.x,PLAYER_VIEW.y],"args":Array(args),"weather":game.weather_kind()}
	var f:=FileAccess.open(output.path_join("bench.json"),FileAccess.WRITE)
	if not f:quit(1);return
	f.store_string(JSON.stringify(report,"  ")+"\n")
	f.close()
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)
