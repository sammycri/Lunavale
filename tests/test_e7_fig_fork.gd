extends SceneTree
## Same route through the forest junction in spring and winter.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const Terrain := preload("res://scripts/vertical_slice_terrain.gd")
const NORTH := Vector2(800, 267)
const WEST := Vector2(548, 577)
const EAST := Vector2(1018, 546)

class TimedDriver extends "res://tests/real_input_driver.gd":
	var times := PackedFloat64Array()
	func step() -> void:
		var begin := Time.get_ticks_usec()
		super.step()
		times.append((Time.get_ticks_usec() - begin) / 1000.0)

var failures: Array[String] = []
var checks := 0
var output := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_FIG_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use um perfil isolado para a clareira.")
		quit(2)
		return
	output = OS.get_environment("LUNAVALE_E7_FIG_OUTPUT")
	if not output.is_empty():
		DirAccess.make_dir_recursive_absolute(output)
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_fig_%d" % OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	var game := root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	scene.ui.hud.show()
	var measures: Array[Dictionary] = []
	var footprints: Array = []
	for target_day in [1, 55]:
		while game.day < target_day:
			game.sleep_day()
		game.minutes = 620
		scene.elapsed = 20.0
		var clock := Time.get_ticks_usec()
		scene.set_region("forest", NORTH, false)
		var entry_ms := (Time.get_ticks_usec() - clock) / 1000.0
		var world: Node = scene.world
		var fig: Dictionary = {}
		for prop: Dictionary in world.props:
			if prop.get("visual_id") == Woods.TREE:
				fig = prop
				break
		_check(not fig.is_empty() and fig.pos == Woods.TREE_FOOT, "A figueira mantém o marco e a sua posição.")
		if not fig.is_empty():
			if footprints.is_empty():
				footprints = fig.footprints.duplicate(true)
			_check(fig.footprints == footprints and not world.walkable(Woods.TREE_FOOT - Vector2(0, 5)),
				"O tronco mantém a base sólida nos dois climas.")
		_check(game.weather_kind() == ("snow" if target_day == 55 else "clear"), "Clima da fixture confere.")
		var driver := TimedDriver.new(scene)
		await driver.advance(0.45)
		var stage := "neve" if target_day == 55 else "primavera"
		await _capture(stage + "-norte", driver)
		var fig_captured := false
		for stop: Vector2 in [Woods.FORK, EAST, Woods.FORK, WEST, Woods.FORK, NORTH]:
			if not await driver.walk_to(stop):
				break
			_check(world.region == "forest" and scene.hero.distance_to(stop) < 9.0,
				"Rota chega a %s sob %s." % [str(stop), stage])
			if stop == EAST:
				await _capture(stage + "-leste", driver)
			if stop == Woods.FORK and not fig_captured:
				fig_captured = true
				await _capture(stage + "-figueira", driver)
		driver.release_all()
		failures.append_array(driver.failures)
		var raster := []
		for sample in 5:
			clock = Time.get_ticks_usec()
			var image := Terrain.bake(world, true, game.season_index())
			raster.append((Time.get_ticks_usec() - clock) / 1000.0)
			_check(image != null and image.get_size() == Vector2i(world.bounds), "O terreno conserva as dimensões.")
		driver.times.sort()
		var p95 := driver.times[int(driver.times.size() * 0.95)]
		_check(p95 < 16.667, "O p95 da atualização em CPU cabe no intervalo de um quadro a 60 Hz.")
		measures.append({"day":target_day, "season":stage, "entry_ms":entry_ms,
			"warm_bake_ms":raster, "simulation_ticks":driver.times.size(), "simulation_p95_ms": p95})
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A distribuição fecha após o circuito.")
	if not output.is_empty():
		var report := FileAccess.open(output.path_join("performance.json"), FileAccess.WRITE)
		if report != null:
			report.store_string(JSON.stringify({"headless": DisplayServer.get_name() == "headless",
				"checks":checks, "failures":failures, "measurements":measures}, "\t"))
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações da clareira. %s" % ["PASS" if failures.is_empty() else "FAIL", checks, JSON.stringify(measures)])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)

func _capture(name: String, driver: RefCounted) -> void:
	if output.is_empty() or DisplayServer.get_name() == "headless":
		return
	await driver.advance(0.10)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image != null and image.save_png(output.path_join(name + ".png")) == OK, "Captura " + name)

