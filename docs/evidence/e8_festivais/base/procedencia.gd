extends "paisagem.gd"
## Audit requests to the shared art library during a full-map redraw.
class SurveyArt extends "res://scripts/art_library.gd":
	var collect := false
	var observations := {}
	func get_texture(key: String) -> Texture2D:
		var texture := super.get_texture(key)
		if collect and manifest.has(key):
			var direct := texture
			while direct is AtlasTexture:
				direct=direct.atlas
			var source=manifest[key]
			var requested := str(source.get("path",""))
			var borrowed := "miaupocalipse" in str(source.get("source","")).to_lower()
			if borrowed:
				if not observations.has(key):
					observations[key] = {"key":key, "registered":requested, "calls":0,
						"resolved":direct.resource_path if direct else "", "source":"Miaupocalipse"}
				observations[key].calls += 1
		return texture

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Forneça perfil isolado, pasta de saída e renderização gráfica.")
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_procedencia"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	var original: RefCounted = scene.art
	var tracker := SurveyArt.new()
	tracker.textures = original.textures
	tracker.frames = original.frames
	scene.art=tracker
	scene.world.art=tracker
	var report := {}
	var regions=Array(SITES.keys())
	regions.append("farm_house")
	regions.append("mine")
	for region: String in regions:
		scene.set_region(region,SITES.get(region,Vector2(420,450)),false)
		resize_to(Vector2i(scene.world.bounds))
		for i in 5:
			game.minutes=600
			scene._process(1.0/60)
			await process_frame
			await RenderingServer.frame_post_draw
		tracker.observations.clear()
		tracker.collect=true
		scene.world.queue_redraw()
		scene.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		tracker.collect=false
		report[region]=tracker.observations.duplicate(true)
		print(region," ",tracker.observations.keys())
	var out := FileAccess.open(output.path_join("procedencia.json"),FileAccess.WRITE)
	if out: out.store_string(JSON.stringify(report,"  ")+"\n")
	var teardown := await Shutdown.shutdown(self,scene)
	quit(0 if out and teardown.released else 1)
