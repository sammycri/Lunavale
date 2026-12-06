extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Full map and normal player composition, no HUD. Time is fixed within
## each shot and the profile is disposable.
func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var regions:=PackedStringArray()
	var days:=PackedInt32Array([1])
	var parts:=PackedInt32Array([590])
	for arg:String in OS.get_cmdline_user_args():
		if arg in SITES:regions.append(arg)
		if arg=="--all":regions=PackedStringArray(SITES.keys())
		if arg=="--seasons":days=PackedInt32Array([1,15,29,43])
		if arg=="--night":parts.append(1230)
		if arg=="--inverno":days=PackedInt32Array([43])
		if arg=="--chuva":days=PackedInt32Array([4])
	if regions.is_empty():regions.append("town")
	scene=load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	for day in days:
		game.day=day
		for area:String in regions:
			var t:=Time.get_ticks_usec()
			scene.set_region(area,SITES[area],false)
			var mounted:Node2D=scene.world.get_node_or_null("PaintedTerrain")
			print(area," mounted=",bool(mounted and mounted.visible)," ms=",(Time.get_ticks_usec()-t)*.001)
			scene.hero=scene.world.nearest_walkable(SITES[area])
			for minute in parts:
				var key:="%s-%d-%d"%[area,game.season_index(),minute]
				resize_to(Vector2i(960,540))
				for i in 12:
					game.minutes=minute
					scene._process(1.0/60)
					await process_frame
				if DisplayServer.get_name()!="headless":
					await RenderingServer.frame_post_draw
					save_picture(key)
					resize_to(Vector2i(1600,1088))
					for i in 4:await process_frame
					await RenderingServer.frame_post_draw
					save_picture(key+"-mapa")
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)
