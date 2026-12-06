extends "paisagem.gd"
## Check possible permanent places for the festival souvenirs across house levels.
func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Forneça um perfil isolado, saída de captura e renderização gráfica.")
		quit(2)
		return
	scene = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://e8_casas"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	scene.ui.hud.hide()
	for level in range(3):
		game.house_level=level
		scene.set_region("farm_house", Vector2(420,446), false)
		resize_to(Vector2i(scene.world.bounds))
		for i in 12:
			game.minutes = 600
			scene._process(1.0/60)
			await process_frame
			await RenderingServer.frame_post_draw
		save_picture("casa_%d" % level)
	var teardown := await Shutdown.shutdown(self,scene)
	quit(0 if teardown.released and errors.is_empty() else 1)
