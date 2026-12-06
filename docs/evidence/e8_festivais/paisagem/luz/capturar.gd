extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	var hours:=PackedInt32Array([487,1230])
	var places:=PackedStringArray()
	if "--cycle" in args:hours=PackedInt32Array([350,383,487,720,950,1060,1100,1160,1250,1390])
	if "--all" in args:places=PackedStringArray(SITES.keys())
	for arg in args:
		if arg in SITES:places.append(arg)
	if places.is_empty():places.append("town")
	var cls:Script=load("res://docs/evidence/e8_festivais/paisagem/luz/campanha.gd")
	if not cls or not cls.can_instantiate():
		quit(2)
		return
	scene=cls.new()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	var useit:Array=[false,true] if "--compare" in args else [true]
	for area:String in places:
		var center:Vector2=SITES[area]
		if "--forge" in args and area=="town":center=Vector2(460,459)
		if "--street" in args and area=="town":center=Vector2(790,568)
		if "--lamp" in args and area=="town":center=Vector2(583,519)
		scene.set_region(area,center,false)
		await resize_to(Vector2i(scene.world.bounds) if "--full" in args else PLAYER_VIEW)
		for m in hours:
			for enabled:bool in useit:
				scene.use_kit=enabled
				for i in 9:
					game.minutes=float(m)
					scene._process(1.0/60.)
					await process_frame
					await RenderingServer.frame_post_draw
				var path:=output.path_join("%s-%s%s.png"%[area,m,"" if enabled else "-antes"])
				root.get_texture().get_image().save_png(path)
				if enabled and "--map" in args:
					scene.lightkit.view.get_texture().get_image().save_png(path.get_basename()+"-campo.png")
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)
