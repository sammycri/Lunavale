extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load("res://docs/evidence/e8_festivais/paisagem/casario/placas/cena.gd").new()
	scene.save_directory="user://placas"
	root.add_child(scene)
	scene.set_process(false)
	scene.ui.close()
	game=root.get_node("Game")
	game.new_game()
	game.minutes=714
	scene.started=true
	scene.ui.hide()
	for id:String in SITES:
		scene.set_region(id,SITES[id],false)
		resize_to(Vector2i(scene.world.bounds))
		scene.hero=Vector2(234,980)
		for tick in 3:
			scene._process(1./60.)
			await process_frame
			await RenderingServer.frame_post_draw
		for state:bool in [false,true]:
			scene.world.new_art=state
			scene.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			save_picture(id+("" if state else "-base"))
	var report:Dictionary=scene.world.labels.duplicate()
	var file:=FileAccess.open(output.path_join("placas.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	print(report.size()," placas.")
	var end:=await Shutdown.shutdown(self,scene)
	quit(0 if end.released else 1)
