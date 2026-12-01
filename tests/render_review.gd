extends SceneTree
## Run with a real graphics driver, never --headless. Captures deterministic QA
## fixtures into test-results while all gameplay writes use an isolated save.
const Npcs = preload("res://scripts/npc_visual_catalog.gd")
const Enemies = preload("res://scripts/enemy_visual_catalog.gd")
const HeroActions = preload("res://scripts/hero_action_catalog.gd")
const HeroTools = preload("res://scripts/hero_tool_catalog.gd")
const Content = preload("res://scripts/content.gd")
const Fishing = preload("res://scripts/fishing_session.gd")
const OUTPUT := "res://test-results"
var main: Node
var game: Node
var isolated_directory: String
var report: Dictionary = {}
var failures: Array[String] = []

class ContactSheet extends Node2D:
	var enemies := false
	var sword := false
	var action_id := "hero_attack"
	var textures: Dictionary = {}
	var canvas_size := Vector2(1920, 1440)

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var catalog = (HeroActions if action_id == "hero_attack" else HeroTools) if sword else Enemies if enemies else Npcs
		var ids: Array = [action_id] if sword else ["slime", "bat", "crystal_crab", "guardian"] if enemies else []
		if not enemies and not sword:
			for npc: Dictionary in Content.NPCS: ids.append(npc.id)
		for id: String in ids:
			var path: String = catalog.visual(id).path
			if not textures.has(path): textures[path] = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))
		queue_redraw()

	func sprite(catalog, id: String, index: int, at: Vector2, height: float) -> void:
		var visual: Dictionary = catalog.visual(id)
		var size: Vector2 = catalog.draw_size(id, index, height)
		var origin := at - Vector2(size.x / 2, size.y)
		if visual.has("pivots"):
			var pivot: Array = visual.pivots[index]
			origin = at - Vector2(pivot[0], pivot[1]) * height / float(visual.source_height)
		draw_texture_rect_region(textures[visual.path], Rect2(origin.round(), size.round()), Rect2(catalog.frame_rect(id,index)))

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO, canvas_size), Color("112522"))
		var action_name: String = {"hero_attack":"ESPADA","hero_hoe":"ENXADA","hero_pickaxe":"PICARETA","hero_watering":"REGADOR"}.get(action_id,action_id)
		draw_string(font,Vector2(28,42),"LUNAVALE · " + (action_name + " / seis poses por direção" if sword else "INIMIGOS / seis poses por ciclo" if enemies else "24 MORADORES / frente, costas, esquerda, direita"),HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color("e7d5a8"))
		draw_string(font,Vector2(28,70),"Captura de revisão · arte real dos catálogos · escala constante entre quadros",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("abc6bd"))
		if enemies or sword:
			var ids := ["down", "up", "left", "right"] if sword else ["slime", "bat", "crystal_crab", "guardian"]
			for row in range(4):
				var y := 100 + row*220
				draw_rect(Rect2(20,y,1480,205),Color("1c3530"))
				draw_string(font,Vector2(36,y+28),ids[row],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("f0d792"))
				for frame in range(6):
					var at := Vector2(190+frame*240,y+175)
					draw_line(at-Vector2(65,0),at+Vector2(65,0),Color("425e52"))
					if sword:
						var catalog = HeroActions if action_id == "hero_attack" else HeroTools
						sprite(catalog,action_id,catalog.frame_indices(action_id,ids[row])[frame],at,125)
					else: sprite(Enemies,ids[row],frame,at,135)
					draw_string(font,at+Vector2(-3,22),str(frame+1),HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("adc6bc"))
		else:
			for index in range(Content.NPCS.size()):
				var npc: Dictionary = Content.NPCS[index]
				var origin := Vector2(20+(index%6)*316,100+(index/6)*325)
				draw_rect(Rect2(origin,Vector2(302,307)),Color("1c3530"))
				draw_string(font,origin+Vector2(12,28),npc.name,HORIZONTAL_ALIGNMENT_LEFT,285,22,Color("f0d792"))
				draw_string(font,origin+Vector2(12,50),npc.role,HORIZONTAL_ALIGNMENT_LEFT,285,13,Color("adc6bc"))
				var directions := ["down", "up", "left", "right"]
				var captions := ["frente", "costas", "esq.", "dir."]
				for dir_index in range(4):
					var at := origin+Vector2(40+dir_index*74,175)
					var frame: int = Npcs.frame_indices(npc.id,directions[dir_index])[0]
					sprite(Npcs,npc.id,frame,at,90)
					draw_string(font,origin+Vector2(19+dir_index*74,201),captions[dir_index],HORIZONTAL_ALIGNMENT_LEFT,64,12,Color("adc6bc"))
				for frame in range(6): sprite(Npcs,npc.id,frame,origin+Vector2(26+frame*50,275),46)
				if not bool(Npcs.visual(npc.id).get("directions_complete", false)):
					draw_string(font,origin+Vector2(12,299),"Direções laterais ainda usam fallback",HORIZONTAL_ALIGNMENT_LEFT,290,12,Color("e8b28c"))

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("render_review requires an actual graphics driver; no headless captures.")
		quit(1)
		return
	root.size = Vector2i(1440,810)
	root.content_scale_size = Vector2i(960,540)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	if "--contacts-only" in OS.get_cmdline_user_args():
		await _contacts(false,"review_npcs.png",Vector2i(1920,1440))
		await _contacts(true,"review_enemies.png",Vector2i(1536,1024))
		await _contacts(false,"review_sword.png",Vector2i(1536,1024),true)
		for id: String in HeroTools.VISUALS: await _contacts(false,"review_%s.png" % id,Vector2i(1536,1024),true,id)
		print("PASS: GPU contact sheets captured; no game or save loaded.")
		quit(0 if failures.is_empty() else 1)
		return
	var actor_paths: Dictionary = {}
	for npc: Dictionary in Content.NPCS: actor_paths[Npcs.visual(npc.id).path] = true
	actor_paths[Npcs.visual("hero").path] = true
	actor_paths[HeroActions.visual("hero_attack").path] = true
	actor_paths[Enemies.visual("slime").path] = true
	for id: String in HeroTools.VISUALS: actor_paths[HeroTools.visual(id).path] = true
	for path: String in actor_paths:
		if not FileAccess.file_exists(path+".import"):
			push_error("Run Godot --editor --import before GPU review: " + path)
			quit(1)
			return
	game = root.get_node("Game")
	isolated_directory = "user://render_review_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(isolated_directory)
	game.save_override = isolated_directory+"/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.camera.position_smoothing_enabled = false
	if main.music: main.music.set_volume(0.0)
	game.minutes = 660
	await _fishing_captures()
	await _depth_captures()
	await _performance_sample()
	await _texture_memory_sample()
	await _contacts(false,"review_npcs.png",Vector2i(1920,1440))
	await _contacts(true,"review_enemies.png",Vector2i(1536,1024))
	await _contacts(false,"review_sword.png",Vector2i(1536,1024),true)
	for id: String in HeroTools.VISUALS: await _contacts(false,"review_%s.png" % id,Vector2i(1536,1024),true,id)
	main.queue_free()
	await process_frame
	# AudioServer releases the stopped PCM playback on its own mixing thread.
	# Allow that shutdown to finish before ending this short-lived QA process.
	await create_timer(0.3).timeout
	game.save_override = ""
	for filename: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(isolated_directory+"/"+filename): DirAccess.remove_absolute(isolated_directory+"/"+filename)
	DirAccess.remove_absolute(isolated_directory)
	var file := FileAccess.open(OUTPUT+"/render_review.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print(("PASS" if failures.is_empty() else "FAIL") + ": GPU review screenshots captured in test-results; isolated save removed. " + JSON.stringify(report))
	for failure: String in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func _settle() -> void:
	main._process(0.0)
	main.camera.force_update_scroll()
	main.queue_redraw()
	for frame in range(3):
		await process_frame
		await RenderingServer.frame_post_draw

func _capture(filename: String) -> void:
	await _settle()
	var image := root.get_texture().get_image()
	var error := image.save_png(OUTPUT+"/"+filename)
	if error != OK: failures.append("Save failed: " + filename)
	report[filename] = {"region":main.world.region,"hero":[main.hero.x,main.hero.y],"size":[image.get_width(),image.get_height()],"gpu_rendered":true}

func _fishing_captures() -> void:
	main.set_region("lake",Vector2(1100,680),false)
	main.start_fishing()
	if main.fishing == null:
		failures.append("Fishing fixture did not start")
		return
	main.fishing.start(18427,3,1)
	main.fishing.set_reel_pressed(false)
	main.fishing.tick(0.70)
	main.elapsed = 2.0
	await _capture("review_fishing_wait.png")
	report["review_fishing_wait.png"]["state"] = main.fishing.state
	while main.fishing != null and main.fishing.state != "bite": main.fishing.tick(0.01)
	if main.fishing == null:
		failures.append("Fishing never reached bite")
		return
	main.elapsed = 2.3
	await _capture("review_fishing_bite.png")
	report["review_fishing_bite.png"]["state"] = main.fishing.state
	main.cancel_fishing()

func _depth_captures() -> void:
	main.ui.toast_timer = 0.0
	main.ui.toast_label.hide()
	main.set_region("forest",Vector2(800,276),false)
	main.facing = Vector2.UP
	main.update_occlusion(0.5)
	await _capture("review_depth_arch.png")
	report["review_depth_arch.png"]["walkable"] = main.world.walkable(main.hero)
	main.set_region("farm",Vector2(800,340),false)
	main.facing = Vector2.RIGHT
	main.update_occlusion(0.5)
	await _capture("review_depth_house.png")
	report["review_depth_house.png"]["walkable"] = main.world.walkable(main.hero)
	for object: Dictionary in main.world.props:
		if str(object.asset).begins_with("home_"):
			var alpha: float = float(object.get("occlusion_alpha",1.0))
			report["review_depth_house.png"]["occlusion_alpha"] = alpha
			if not is_equal_approx(alpha,0.58): failures.append("House occlusion did not settle to 0.58")
	main.hero = Vector2(900,360)
	main.update_occlusion(0.5)
	await _capture("review_depth_house_side.png")

func _contacts(enemy_sheet: bool, filename: String, size: Vector2i, sword_sheet: bool = false, action_id: String = "hero_attack") -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var sheet := ContactSheet.new()
	sheet.enemies = enemy_sheet
	sheet.sword = sword_sheet
	sheet.action_id = action_id
	sheet.canvas_size = Vector2(size)
	viewport.add_child(sheet)
	for frame in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var error := viewport.get_texture().get_image().save_png(OUTPUT+"/"+filename)
	if error != OK: failures.append("Save failed: " + filename)
	report[filename] = {"size":[size.x,size.y],"gpu_rendered":true}
	viewport.queue_free()
	await process_frame

func _performance_sample() -> void:
	main.set_region("town",Vector2(800,560),false)
	await _settle()
	var viewport_rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport_rid,true)
	var process_samples: Array[float] = []
	var render_cpu_samples: Array[float] = []
	var render_gpu_samples: Array[float] = []
	for frame in range(120):
		var start := Time.get_ticks_usec()
		main._process(1.0/60.0)
		process_samples.append(float(Time.get_ticks_usec()-start)/1000.0)
		await process_frame
		await RenderingServer.frame_post_draw
		if frame >= 20:
			render_cpu_samples.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport_rid))
			render_gpu_samples.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport_rid))
	process_samples.sort()
	render_cpu_samples.sort()
	render_gpu_samples.sort()
	report["performance_sample"] = {"scope":"Lunavale town, 120 scripted frames, 1440x810; excludes screenshot readback; not universal FPS claim", "renderer":RenderingServer.get_video_adapter_name(),"driver":RenderingServer.get_current_rendering_method(),"cpu":OS.get_processor_name(),"main_process_median_ms":process_samples[60],"main_process_p95_ms":process_samples[114],"render_cpu_median_ms":render_cpu_samples[50],"render_gpu_median_ms":render_gpu_samples[50],"render_gpu_p95_ms":render_gpu_samples[95]}

func _texture_memory_sample() -> void:
	# Controlled reconstruction of the previous retain-every-visited-sheet policy,
	# not a measurement of an older executable or GPU-wide dedicated VRAM usage.
	main.set_region("lake",Vector2(1100,680),false)
	var active_actor_ids: Array = []
	for npc: Dictionary in main.available_npcs(): active_actor_ids.append(npc.id)
	main.art.prepare_actors(active_actor_ids)
	await _settle()
	var baseline := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	for npc: Dictionary in Content.NPCS:
		var data: Dictionary = Npcs.visual(npc.id)
		for index in range(data.frames.size()): main.art.actor_texture(npc.id,index)
	await _settle()
	var accumulated := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	var accumulated_count: int = main.art.actor_frames.size()
	main.art.prepare_actors(active_actor_ids)
	await _settle()
	var released := Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	report["texture_memory_sample"] = {"scope":"Engine-reported texture bytes, graphics driver sample; before contact-sheet viewports. Accumulated comparison deliberately loads all 24 NPC sheets, then prepare_actors releases unrelated maps. Not GPU-wide VRAM or a historical executable benchmark.","map_cache_baseline_bytes":baseline,"simulated_accumulated_cache_bytes":accumulated,"released_map_cache_bytes":released,"simulated_accumulated_frame_count":accumulated_count,"released_frame_count":main.art.actor_frames.size()}
