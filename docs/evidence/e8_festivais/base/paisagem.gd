extends SceneTree
## Pairs a full exterior survey with timing in the normal 960×540 view.
## Saves and captures are isolated. Each region and time is a prepared fixture.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SITES := {
	"farm": Vector2(790, 546), "town": Vector2(838, 605),
	"lake": Vector2(1062, 639), "forest": Vector2(808, 439),
	"stone": Vector2(828, 480), "grove": Vector2(803, 520),
	"marsh": Vector2(1040, 665),
}
const PLAYER_VIEW := Vector2i(960,540)
var warmup := 120 if "--longo" in OS.get_cmdline_user_args() else 35
var samples := 600 if "--longo" in OS.get_cmdline_user_args() else 120
var detail := "--detalhe" in OS.get_cmdline_user_args()
var photos := not "--medir" in OS.get_cmdline_user_args()
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var scene: Node
var game: Node
var errors := PackedStringArray()
var measurements: Array[Dictionary] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty() or DisplayServer.get_name() == "headless":
		push_error("Forneça um perfil isolado, saída de captura e renderização gráfica.")
		quit(2)
		return
	if detail:
		scene = load("res://docs/evidence/e8_festivais/base/tempos.gd").new()
	else:
		scene = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://e8_paisagem"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	for region: String in SITES:
		scene.set_region(region, SITES[region], false)
		scene.hero = scene.world.nearest_walkable(SITES[region])
		if scene.world.region != region or not scene.world.walkable(scene.hero):
			errors.append("Ponto da cena inválido em " + region)
			continue
		for minute in [600,1260]:
			scene.elapsed = 12.0
			var key := region + ("-dia" if minute == 600 else "-noite")
			resize_to(PLAYER_VIEW)
			scene.ui.hud.show()
			await sample(key, minute)
			if not photos:
				continue
			scene.ui.hud.hide()
			resize_to(Vector2i(scene.world.bounds))
			for tick in 6:
				game.minutes = minute
				scene._process(1.0/60)
				await process_frame
				await RenderingServer.frame_post_draw
			save_picture(key+"-mapa")
	var report := {
		"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),
		"platform":OS.get_name(),"processor":OS.get_processor_name(),"display":DisplayServer.get_name(),
		"warmup":warmup, "samples":samples,"day":game.day,"weather":game.weather_kind(),
		"frames":measurements
	}
	var file := FileAccess.open(output.path_join("medicoes.json"),FileAccess.WRITE)
	if file == null:
		errors.append("Falha ao gravar as medições.")
	else:
		file.store_string(JSON.stringify(report,"  ")+"\n")
	var teardown := await Shutdown.shutdown(self,scene)
	if not teardown.released:
		errors.append("Recursos retidos no encerramento.")
	for failure in errors:
		push_error(failure)
	quit(0 if errors.is_empty() else 1)

func resize_to(dimensions: Vector2i) -> void:
	root.size = dimensions
	root.content_scale_size = dimensions
	scene.update_camera(0.0,true)

func sample(key: String, minute: int) -> void:
	var frames := PackedFloat64Array()
	var update := PackedFloat64Array()
	var slow: Array[Dictionary] = []
	var gpu := PackedFloat64Array()
	var render := PackedFloat64Array()
	var calls := PackedFloat64Array()
	var viewport := root.get_viewport_rid()
	for i in warmup+samples:
		var start := Time.get_ticks_usec()
		game.minutes = minute
		scene._process(1.0/60)
		var step := Time.get_ticks_usec()-start
		await process_frame
		await RenderingServer.frame_post_draw
		if i >= warmup:
			frames.append((Time.get_ticks_usec()-start)/1000.0)
			if detail and step > 8000:
				var costs: Dictionary = scene.parts.duplicate()
				costs["update_ms"] = step/1000.0
				costs["sample"] = i-warmup
				slow.append(costs)
			update.append(step/1000.0)
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
			render.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
			calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var row := {"view":key,"hero":[scene.hero.x,scene.hero.y],"map":[scene.world.bounds.x,scene.world.bounds.y],
		"size":[root.size.x, root.size.y],"frame_ms":percentiles(frames),"update_ms":percentiles(update),
		"render_cpu_ms":percentiles(render),"render_gpu_ms":percentiles(gpu),"draw_calls":percentiles(calls),
		"texture_bytes":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"woodland_sites":scene.world.woodland_sites.size()}
	if detail:
		slow.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a.update_ms > b.update_ms)
		row["slow_updates"] = slow.size()
		row["largest_updates"] = slow.slice(0,8)
	measurements.append(row)
	print(key," ",row.frame_ms)
	if photos:
		save_picture(key)

func percentiles(values: PackedFloat64Array) -> Dictionary:
	values.sort()
	return {"p50":values[ceili(values.size()*.50)-1],"p95":values[ceili(values.size()*.95)-1],"p99":values[ceili(values.size()*.99)-1],"max":values[-1]}

func save_picture(key: String) -> void:
	var capture := root.get_texture().get_image()
	if capture == null or capture.is_empty() or capture.save_png(output.path_join(key+".png")) != OK:
		errors.append("Falha ao capturar " + key)
