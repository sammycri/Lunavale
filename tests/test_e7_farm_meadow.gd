extends SceneTree
## Replays the farmhouse entrance and the south-west grove in three weathers.

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Woodland := preload("res://scripts/woodland.gd")
const Grid := preload("res://scripts/world_grid.gd")
const HOUSE_APPROACH := Vector2(813, 495)

var notes: Array[Dictionary] = []
var capture_root := ""
var baseline := false

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var profile := OS.get_environment("LUNAVALE_E7_MEADOW_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if profile.is_empty() or not actual.begins_with(profile + "/"):
		push_error("Use um perfil isolado para o prado da fazenda.")
		quit(2)
		return
	capture_root = OS.get_environment("LUNAVALE_E7_MEADOW_CAPTURE")
	baseline = "--before" in OS.get_cmdline_user_args()
	if not capture_root.is_empty() and (DisplayServer.get_name() == "headless"
			or DirAccess.make_dir_recursive_absolute(capture_root) != OK):
		push_error("As capturas do prado exigem uma tela e uma pasta gravável.")
		quit(2)
		return
	root.size = Vector2i(960, 540)
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_farm_meadow"
	var startup := Time.get_ticks_usec()
	root.add_child(scene)
	var startup_ms := (Time.get_ticks_usec() - startup) / 1000.0
	scene.set_process(false)
	var game := root.get_node("Game")
	var driver := Driver.new(scene)
	var cases := [{"weather":"clear", "label":"seco", "day":1},
		{"weather":"wind", "label":"vento", "day":9}, {"weather":"rain", "label":"chuva", "day":4}]
	var ok := true
	for fixture: Dictionary in cases:
		if not await _walk(scene, game, driver, fixture):
			ok = false
			break
	driver.release_all()
	for problem: String in driver.failures:
		push_error(problem)
	if not capture_root.is_empty():
		var file := FileAccess.open(capture_root.path_join("roteiro.json"), FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify({"baseline":baseline, "ok":ok, "cases":notes,
				"startup_ms":startup_ms, "events":driver.event_count, "failures":driver.failures}, "\t"))
	var stopped := await Shutdown.shutdown(self, scene)
	if ok and stopped.released:
		print("PASS: prado, proteção do cultivo, contato no chão, casa e derrubada em três climas. %s" % str(notes))
	quit(0 if ok and stopped.released else 1)

func _walk(scene: Node, game: Node, driver: RefCounted, fixture: Dictionary) -> bool:
	game.new_game()
	for night: int in range(1, fixture.day):
		game.sleep_day()
	game.minutes = 590.0
	game.add(Woodland.Axe)
	var slot: int = game.inventory_positions().find(Woodland.Axe)
	if slot < 0 or (slot != 0 and not game.move_inventory_stack(slot, 0)):
		return driver.fail("O machado precisa ocupar o atalho 1.")
	scene.started = true
	scene.elapsed = 20.0
	scene.ui.close()
	scene.ui.hud.show()
	var timing := Time.get_ticks_usec()
	scene.set_region("farm", HOUSE_APPROACH, false)
	var first_ms := (Time.get_ticks_usec() - timing) / 1000.0
	var world: Node = scene.world
	if (game.weather_kind() != fixture.weather or not world.visual_terrain_renderer.is_valid()
			or not scene.is_farm_cell(Vector2i(13, 19)) or scene.is_farm_cell(Vector2i(25, 14))
			or scene.is_farm_cell(Vector2i(15, 25)) or scene.is_farm_cell(Vector2i(36, 15))):
		return driver.fail("Clima, chão livre e fileiras protegidas precisam manter suas regras.")
	if not baseline and (world.walkable(Vector2(608, 825)) or world.walkable(Vector2(1152, 494))
			or not world.walkable(Vector2(608, 805)) or not world.walkable(Vector2(608, 843))
			or not world.walkable(Vector2(430, 824)) or not world.walkable(Vector2(785, 824))):
		return driver.fail("Só a base da cerca bloqueia os pés. As pontas continuam livres.")
	await driver.advance(0.5)
	if not await _capture(fixture.label + "-casa") or not await driver.travel("farm_house"):
		return false
	if world.region != "farm_house":
		return driver.fail("A soleira ainda permite retornar à fazenda.")
	timing = Time.get_ticks_usec()
	if not await driver.travel("farm"):
		return false
	var return_ms := (Time.get_ticks_usec() - timing) / 1000.0
	var tree: Dictionary = world.woodland_sites.values().front()
	var foot: Vector2 = tree.pos
	var cell := Grid.cell_at(foot)
	var approach := Vector2.INF
	for step: Vector2i in Grid.CELL_STEPS:
		var candidate := Grid.center(cell + step)
		if world.walkable(candidate) and not world.woodland_tree_at(cell, candidate).is_empty():
			approach = candidate
			break
	if not approach.is_finite() or not await driver.walk_to(approach):
		return driver.fail("O caminho normal precisa chegar ao tronco da árvore.")
	if world.walkable(foot) or not await _capture(fixture.label + "-oeste"):
		return driver.fail("O tronco em pé conserva o contato aos pés.")
	if fixture.weather == "wind":
		await driver.tap_key(KEY_1)
		for hit in Woodland.HIT_POINTS:
			await driver.mouse_click_world(foot)
			await driver.advance(0.50)
		if world.woodland_falls.is_empty() or not await _capture(fixture.label + "-queda"):
			return driver.fail("O machado precisa iniciar a queda animada.")
		await driver.advance(1.0)
		if not world.walkable(foot) or game.visible_ground_rewards().all(
				func(pile: Dictionary) -> bool: return not pile.items.has(Woodland.Seed)):
			return driver.fail("A queda libera a base e derruba madeira e uma bolota.")
	var town_gate: Array = world.exits.filter(func(route: Dictionary) -> bool: return route.target == "town")
	if town_gate.size() != 1 or not world.walkable(Vector2(1568, 544)):
		return driver.fail("O portão de Lunavale mantém a aproximação transitável.")
	if not game.last_save_result.get("success", false):
		return driver.fail("O progresso de cada percurso precisa ser salvável.")
	notes.append({"climate":fixture.weather, "day":fixture.day, "first_install_ms":first_ms,
		"return_with_input_ms":return_ms, "tree_foot":[foot.x,foot.y], "approach":[approach.x,approach.y]})
	return true

func _capture(name: String) -> bool:
	if capture_root.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var bitmap := root.get_texture().get_image()
	return bitmap != null and bitmap.save_png(capture_root.path_join(name + ".png")) == OK
