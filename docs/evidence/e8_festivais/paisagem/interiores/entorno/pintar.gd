extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load("res://docs/evidence/e8_festivais/paisagem/interiores/entorno/entorno.gd").new()
	scene.save_directory="user://hortos"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hide()
	for area:String in SITES:
		for i in 4:
			game.day=1+14*i
			game.minutes=760
			scene.set_region(area,SITES[area],false)
			var dims:=Vector2i(scene.world.bounds)
			scene.hero=Vector2(dims)*.5
			resize_to(dims+Vector2i(768,768))
			for tick in 8:
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
			var at:=scene.get_global_transform_with_canvas() as Transform2D
			if not at.is_equal_approx(Transform2D(0.0,Vector2(384,384))):
				errors.append(area+" "+str(at))
			save_picture(area+str(i))
	var end:=await Shutdown.shutdown(self,scene)
	print(errors)
	quit(0 if errors.is_empty() and end.released else 1)
