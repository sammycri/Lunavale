extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Grid := preload("res://scripts/world_grid.gd")
const HoeProjection := preload("res://scripts/vertical_slice_hoe_motion.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const TARGET := Vector2i(20, 20)
const APPROACHES := [Vector2.ZERO, Vector2(8,-8), Vector2(-8,8),
	Vector2(14,-14), Vector2(-14,14), Vector2(15.5,-15.5), Vector2(-15.5,15.5)]

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_TEST_APPDATA").replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(sandbox + "/") \
			or OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"]) \
			or FileAccess.file_exists(E5_PLAYTEST_DIR.path_join("campanha-a/state.json")):
		push_error("Use um perfil temporário e vazio para a prova da enxada.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	var game := root.get_node("Game")
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	_stock_fixture_tools(1)
	var cases := 0
	if ok:
		for vertical: int in [-1, 1]:
			for side: int in [-1, 1]:
				for tier in range(4):
					for offset: Vector2 in APPROACHES:
						var delta := Vector2i(side, vertical)
						if await _swing(driver, game, delta, tier, offset):
							cases += 1
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	for failure in driver.failures:
		push_error(failure)
	ok = ok and cases == 112 and teardown.released
	print("%s: %d/112 gestos mantiveram pés, direção, célula, contato e custo." % ["PASS" if ok else "FAIL", cases])
	quit(0 if ok else 1)

func _swing(driver: Driver, game: Node, diagonal: Vector2i, tier: int, offset: Vector2) -> bool:
	var scene := driver.main
	var feet := Grid.center(TARGET - diagonal) + offset * Vector2(diagonal.x, -diagonal.y)
	var vertical := Vector2(0.0, diagonal.y)
	var label := "%s, tier %d, pés %s" % [diagonal, tier, feet]
	game.plots.clear()
	game.energy = 100.0
	game.action_rest = 30.0
	game.equipment = tier
	scene.set_region("farm", feet, false)
	await driver.tap_key(KEY_1)
	await driver.mouse_click_world(Grid.center(TARGET))
	if scene.hero != feet or scene.active_work_intent.get("cell") != TARGET or scene.tool_visual_facing != vertical \
			or scene.action_equipment_tier != tier or scene.tool_timeline_contact() != 0.21:
		return driver.fail("Mira, pés, material ou tempo alterados: " + label)
	var solution: Dictionary = scene._hoe_target_pose
	if solution.is_empty():
		return driver.fail("Projeção ausente: " + label)
	var point: Vector2
	if vertical == Vector2.UP:
		point = solution.edge
	else:
		var contact: Dictionary = scene.semantic_action_pose("hero", feet, vertical, "hoe", 0.5, 47.0, tier)
		var pose := HoeProjection.south_pose(contact, feet, 47.0, solution)
		point = pose.get("edge", Vector2.INF)
	if not Grid.rect(TARGET).has_point(point):
		return driver.fail("Lâmina fora da célula no contato: " + label)
	for tick in range(28):
		if scene.hero != feet or game.plot_status(TARGET).tilled != (tick >= 13):
			return driver.fail("O efeito saiu do tempo ou lugar esperado: " + label)
		driver.step()
	return (game.plots.size() == 1 and is_equal_approx(game.energy, 97.0)) \
		or driver.fail("Energia ou outros canteiros foram alterados: " + label)
