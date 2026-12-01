extends "res://tests/test_e5_cardinal_actions.gd"
var failures: Array[String] = []
var checks := 0
var photo_dir := ""

func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_SWEEP_PROFILE").replace("\\", "/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(profile + "/"):
		quit(2)
		return
	photo_dir = OS.get_environment("LUNAVALE_SWEEP_OUTPUT")
	if not photo_dir.is_empty() and (DisplayServer.get_name() == "headless" or DirAccess.make_dir_recursive_absolute(photo_dir) != OK):
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	if scene.get_script() == null or not scene.has_method("use_tool"):
		scene.free()
		quit(2)
		return
	scene.save_directory = "user://sweeps"
	root.add_child(scene)
	scene.set_process(false)
	var game := root.get_node("Game")
	game.new_game()
	game.set_flag("e2_tool_progression", true)
	game.set_flag("e2_tool_mask", 127)
	scene.started = true
	scene.ui.close()
	scene.set_region("farm", Vector2(800, 614), false)
	var driver := Driver.new(scene)
	for slot: int in [4, 6]:
		var sword := slot == 4
		var family := "espada" if sword else "rede"
		await driver.tap_key(KEY_5 if sword else KEY_7)
		await driver.mouse_click_world(scene.hero + Vector2.RIGHT * 58)
		_check(scene.tool == slot and (scene.sword_active if sword else scene.net_timer > 0),
			"%s iniciou a leste" % family)
		var paid: float = game.energy
		driver.step()
		await driver.mouse_click_world(scene.hero + Vector2.LEFT * 58)
		_check((scene.sword_facing if sword else scene.net_facing).dot(Vector2.RIGHT) > 0.99
			and is_equal_approx(paid, game.energy), "%s preservou o golpe e o custo durante o segundo clique" % family)
		await driver.advance(0.6)
		print("%s repouso=%s energia=%.2f" % [family, scene.facing, game.energy])
		_check(scene.facing.dot(Vector2.RIGHT) > 0.99, "%s volta ao repouso olhando para o último gesto aceito" % family)
		await driver.mouse_click_world(scene.hero + Vector2.LEFT * 58)
		_check((scene.sword_facing if sword else scene.net_facing).dot(Vector2.LEFT) > 0.99,
			"%s aceita a nova direção após recuperar" % family)
		await driver.advance(0.6)

	scene.set_region("lake", Vector2(1100, 760), false)
	scene.update_camera(0.0, true)
	var feet: Vector2 = scene.hero
	_check(scene.world.walkable(feet), "Margem transitável")
	await driver.tap_key(KEY_6)
	var energy_before: float = game.energy
	await driver.mouse_click_world(feet + Vector2.LEFT * 58)
	print("vara para terra origem=%s boia=%s sessão=%s" % [feet, scene.bobber, scene.fishing != null])
	_check(scene.fishing == null and scene.tool_action == "hero_rod" and is_equal_approx(energy_before, game.energy),
		"Apontar a vara para terra desenha o lance em seco")
	await driver.advance(0.16)
	await _photo(scene, "vara-para-terra")
	if scene.fishing != null: scene.cancel_fishing()
	await driver.advance(0.7)
	await driver.mouse_click_world(feet + Vector2.RIGHT * 58)
	var cast: bool = scene.fishing != null
	_check(cast and feet.direction_to(scene.bobber).dot(Vector2.RIGHT) > 0.92,
		"Apontar a vara para água lança à frente da margem")
	if cast:
		var catch_id := "fishing:" + str(scene.fishing_session_id)
		var fish_before: int = game.count("fish")
		for tick in 18 * 60:
			if scene.fishing == null or scene.fishing.state == "bite":
				break
			driver.step()
		await driver.mouse_click_world(feet + Vector2.RIGHT * 58)
		var fish_after: int = game.count("fish")
		var caught: bool = scene.fishing == null and game.reward_receipts.has(catch_id)
		_check(caught and fish_after > fish_before, "O clique na mordida entrega o peixe")
		await driver.mouse_click_world(feet + Vector2.LEFT * 58)
		driver.step()
		print("vara retirada=%s rumo=%s peixe=%d" % [scene._rod_presentation.has_withdrawal(), scene.facing, fish_after])
		_check(scene._rod_presentation.has_withdrawal() and scene.facing.dot(Vector2.RIGHT) > 0.92
			and game.count("fish") == fish_after, "Clique na recuperação preserva retirada e entrega única")
		await driver.advance(0.1)
		await _photo(scene, "vara-retirada")
	await driver.advance(0.7)
	var spot: Dictionary = {}
	for marker: Dictionary in scene.world.interactions:
		if marker.id == "fishing":
			spot = marker
			break
	_check(not spot.is_empty(), "O Lago tem ponto de pesca indicado")
	if not spot.is_empty():
		scene.set_region("lake", spot.pos, false)
		scene.facing = Vector2.LEFT
		driver.step()
		await driver.tap_key(KEY_E)
		_check(scene.fishing != null and scene.world.water_at(scene.bobber),
			"Interagir com a placa da margem encontra água mesmo de costas")
		scene.cancel_fishing()
		await driver.advance(0.7)
	_check(await _net(scene, game, driver), "Abertura da rede captura um inseto nas oito direções de mira")
	_check(await _rod(scene, game, driver), "Vara lança em seco e recolhe peixes nas oito direções de mira")
	driver.release_all()
	failures.append_array(driver.failures)
	var teardown := await Shutdown.shutdown(self, scene)
	for failure: String in failures:
		push_error(failure)
	print("%d verificações; %d falhas; %d entradas e %d quadros." % [checks, failures.size(), driver.event_count, driver.frame_count])
	quit(0 if failures.is_empty() and teardown.released else 1)

func _check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures.append(detail)

func _photo(scene: Node, filename: String) -> void:
	if photo_dir.is_empty():
		return
	scene.queue_redraw()
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var shot := root.get_texture().get_image()
	_check(shot != null and not shot.is_empty() and shot.save_png(photo_dir.path_join(filename + ".png")) == OK, "Captura " + filename)
