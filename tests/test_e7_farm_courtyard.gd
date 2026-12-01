extends SceneTree
## Fixed route through the farm courtyard on the distribution scene.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Farmstead := preload("res://scripts/e3_farmstead.gd")
const Grid := preload("res://scripts/world_grid.gd")
const OLD_PLOT := Vector2i(23, 18)
const OPEN_SOIL := Vector2i(13, 19)
const PROTECTED := Vector2i(25, 14)

class RouteDriver extends "res://tests/real_input_driver.gd":
	var capture_path := ""
	var image_number := 0
	var capture_active := false

	func step() -> void:
		super.step()
		if capture_active and frame_count % 6 == 0:
			var name := "frame-%04d" % image_number
			image_number += 1
			capture(name)

	func capture(name: String) -> void:
		if capture_path.is_empty():
			return
		RenderingServer.force_draw(true)
		var image := tree.root.get_texture().get_image()
		if image == null or image.save_png(capture_path.path_join(name + ".png")) != OK:
			fail("Não foi possível gravar " + name)

var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_FARM_ROUTE_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use um perfil descartável para o ensaio da fazenda.")
		quit(2)
		return
	root.size = Vector2i(960, 540)
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_farm_route_" + str(OS.get_process_id())
	root.add_child(scene)
	scene.set_process(false)
	var game := root.get_node("Game")
	var capture_root := OS.get_environment("LUNAVALE_E7_FARM_ROUTE_CAPTURE")
	if DisplayServer.get_name() == "headless":
		capture_root = ""
	for fixture: Dictionary in [{"weather":"seco", "day":1}, {"weather":"chuva", "day":4}]:
		var driver := RouteDriver.new(scene)
		if not capture_root.is_empty():
			driver.capture_path = capture_root.path_join(fixture.weather)
			DirAccess.make_dir_recursive_absolute(driver.capture_path)
		if not await _walk(scene, game, driver, fixture):
			failures.append("Percurso interrompido em " + str(fixture.weather))
		failures.append_array(driver.failures)
		driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A distribuição fecha após os dois percursos.")
	for failure: String in failures:
		push_error(failure)
	print("%s: BL-078, %d verificações em tempo seco e chuva, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)

func _walk(scene: Node, game: Node, driver: RouteDriver, fixture: Dictionary) -> bool:
	game.new_game()
	for day in range(1, int(fixture.day)):
		game.sleep_day()
	game.minutes = 600
	game.set_flag("e2_tool_progression", true)
	game.set_flag("e2_tool_mask", 0b111)
	game.inventory["seed"] = 8
	scene.started = true
	scene.elapsed = 20.0
	scene.ui.close()
	scene.ui.hud.show()
	scene.set_region("farm", Vector2(800, 530), false)
	_check(game.weather_kind() == ("rain" if fixture.day == 4 else "clear"), "O relógio aplica o clima correto.")
	await driver.advance(0.50)
	if not await driver.travel("farm_house"):
		return false
	await driver.advance(0.50)
	if not await driver.travel("farm"):
		return false
	await driver.advance(0.30)
	driver.capture("01-soleira")
	driver.capture_active = not driver.capture_path.is_empty()
	await driver.advance(0.40)

	var world: Node = scene.world
	_check(not world.walkable(Farmstead.SHIPPING_FOOT - Vector2(0, 6))
		and world.walkable(Farmstead.SHIPPING_APPROACH), "A base da caixa é sólida e a frente permanece livre.")
	_check(scene.is_farm_cell(OLD_PLOT) and scene.is_farm_cell(OPEN_SOIL)
		and not scene.is_farm_cell(PROTECTED), "Mantém as duas terras livres e o pátio protegido.")
	if not await driver.walk_to(Vector2(916, 520)) or not await driver.walk_to(Farmstead.SHIPPING_APPROACH):
		return false
	driver.capture("02-caixa")
	await driver.tap_key(KEY_E)
	_check(scene.ui.modal and scene.ui.screen_id == "inventory", "A caixa continua abrindo a venda pela interação normal.")
	if scene.ui.modal:
		await driver.tap_key(KEY_ESCAPE)
	if not await _field(scene, game, driver, OLD_PLOT, Vector2.UP):
		return false
	driver.capture("03-terra-perto")
	if not await _field(scene, game, driver, OPEN_SOIL, Vector2.UP):
		return false
	driver.capture("04-terra-livre")
	_check(game.count("seed") == 6 and game.plots.size() == 2, "A grade aplica o plantio exatamente em duas células do percurso.")
	if not await driver.walk_to(Vector2(576, 543)) or not await driver.walk_to(Vector2(813, 495)):
		return false
	_check(world.props.filter(func(prop: Dictionary) -> bool: return prop.get("visual_id") == Farmstead.APPLE_ID).size()
		== Farmstead.ORCHARD_SITES.size(), "O pomar mantém as quatro árvores.")
	if not await driver.travel("farm_house"):
		return false
	driver.capture_active = false
	_check(scene.world.region == "farm_house" and scene.world.interior_data.size() > 0, "A volta pela soleira abre o interior.")
	_check(game.last_save_result.get("success", false), "O progresso continua válido após cruzar a soleira.")
	return true

func _field(scene: Node, game: Node, driver: RouteDriver, cell: Vector2i, aim: Vector2) -> bool:
	var target := Grid.center(cell)
	var approach := target - aim * Grid.SIZE
	if not await driver.walk_to(approach):
		return false
	for key: int in [KEY_1, KEY_2, KEY_3]:
		await driver.tap_key(key)
		await driver.mouse_click_world(target)
		_check(scene.active_work_intent.get("cell") == cell, "A ferramenta captura %s." % str(cell))
		await driver.advance(0.60)
	var crop: Dictionary = game.plot_status(cell)
	_check(crop.planted and crop.effective_watered, "Preparo, plantio e umidade em %s." % str(cell))
	return true

