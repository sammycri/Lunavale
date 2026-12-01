extends "res://tests/test_e2_sword_crescent.gd"
## Native duel followed by repeatable spacing and wall fixtures in release.tscn.

const RECOVERY_READY_FRAME := 21
const Crescent := preload("res://scripts/vertical_slice_sword_crescent.gd")

class BeforeFeedback extends "res://scripts/vertical_slice_sword_crescent.gd":
	func feedback_geometry(feet: Vector2, facing: Vector2, _world: Node2D) -> Dictionary:
		return super.feedback_geometry(feet, facing, null)

class DuelDriver extends "res://tests/real_input_driver.gd":
	var track_hits := false
	var hits: Array[Dictionary] = []

	func step() -> void:
		if not track_hits:
			super.step()
			return
		var before := {}
		for enemy: Dictionary in main.enemies:
			before[enemy.id] = {"hp": float(enemy.hp), "range": main.hero.distance_to(enemy.pos)}
		super.step()
		for id: String in before:
			var survivors: Array = main.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.id == id)
			var hp := 0.0 if survivors.is_empty() else float(survivors[0].hp)
			if hp < before[id].hp:
				hits.append({"id": id, "frame": frame_count, "hp_before": before[id].hp,
					"hp_after": hp, "range_before": before[id].range})

var samples: Array[Dictionary] = []
var capture_dir := ""
var baseline := false

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_DUEL_QA").replace("\\", "/").simplify_path()
	var current := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not current.begins_with(isolated + "/"):
		push_error("O duelo da Aurora exige dados descartáveis.")
		quit(2)
		return
	baseline = "--before-fix" in OS.get_cmdline_user_args()
	capture_dir = OS.get_environment("LUNAVALE_E7_DUEL_CAPTURE")
	if not capture_dir.is_empty() and (DisplayServer.get_name() == "headless"
			or DirAccess.make_dir_recursive_absolute(capture_dir) != OK):
		push_error("A captura exige uma janela e uma pasta gravável.")
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	if scene.get_script() == null:
		scene.free()
		quit(2)
		return
	scene.save_directory = "user://e7_aurora_duel"
	if baseline:
		scene._sword_crescent = BeforeFeedback.new()
	root.add_child(scene)
	scene.set_process(false)
	root.size = Vector2i(640, 360)
	root.content_scale_size = Vector2i(640, 360)
	var driver := DuelDriver.new(scene)
	var ok := await _enter(driver) and await _duel_cases(driver)
	driver.release_all()
	if not capture_dir.is_empty():
		var receipt := FileAccess.open(capture_dir.path_join("duelo.json"), FileAccess.WRITE)
		if receipt:
			receipt.store_string(JSON.stringify({"ok": ok, "baseline": baseline, "hz": 60,
				"native_hits": driver.hits, "input_events": driver.event_count, "samples": samples,
				"failures": driver.failures}, "\t"))
	for failure: String in driver.failures:
		push_error(failure)
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: duelo nativo, cadência, alcance e parede. %d contatos nativos e %d amostras." %
			[driver.hits.size(), samples.size()])
	quit(0 if ok and shutdown.released else 1)

func _enter(driver: RefCounted) -> bool:
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	root.get_node("Game").set_flag("talk_rony")
	_stock_fixture_tools(0b0011000)
	driver.main.set_region("stone", Vector2(1184, 333), false)
	await driver.advance(0.40)
	if not capture_dir.is_empty():
		# The opening toast expires naturally before combat pauses its clock.
		await create_timer(4.65).timeout
	return await _portal(driver, "enter_mine", "mine")

func _duel_cases(driver: DuelDriver) -> bool:
	var scene: Node = driver.main
	if scene.world.floor_index != 1 or scene.enemies.is_empty():
		return driver.fail("O piso 1 precisa fornecer um inimigo natural.")
	var template: Dictionary = scene.enemies[0].duplicate(true)
	driver.track_hits = true
	if not await _natural_encounter(driver) or driver.hits.size() < 2:
		return driver.fail("O lodo natural precisa ser vencido com dois ou mais contatos registrados.")
	driver.track_hits = false
	await driver.advance(0.4)
	if not await _spacing(driver, template, 40.0) or not await _spacing(driver, template, 60.0):
		return false
	return await _hit_at_back_wall(driver, template) and await _hit_toward_wall(driver, template)

func _spacing(driver: DuelDriver, template: Dictionary, distance: float) -> bool:
	var scene: Node = driver.main
	var start := _open_stance(scene.world)
	var game := root.get_node("Game")
	if not start.is_finite():
		return driver.fail("O piso precisa de espaço aberto para a bancada do golpe.")
	var enemy := _idle_fixture(template, start + Vector2.RIGHT * distance)
	_prepare_swing(scene, game, start, Vector2.RIGHT, enemy)
	_press(driver)
	for tick: int in 8:
		driver.step()
	if not baseline and distance == 40.0:
		var crescent: RefCounted = scene._sword_crescent
		var drawn: Dictionary = crescent.feedback_geometry(scene.hero, scene.sword_facing, scene.world)
		if drawn.fills.size() != 1 or drawn.fills[0] != crescent.outline(scene.hero, scene.sword_facing):
			return driver.fail("No chão livre a meia-lua mantém o contorno inteiro.")
	var recoil := Vector2(enemy.pos).distance_to(start + Vector2.RIGHT * distance)
	_sample(driver, enemy, "aberto-%d-primeiro" % distance)
	if enemy.hp != 286.0 or not is_equal_approx(recoil, 12.0):
		return driver.fail("Primeiro contato: 14 de dano e 12 px de recuo em espaço aberto.")
	for tick: int in 12:
		driver.step()
	_press(driver)
	_sample(driver, enemy, "aberto-%d-toque-precoce" % distance)
	if game.energy != 95.0 or scene.attack_timer >= 0.02:
		return driver.fail("A entrada antes da recuperação não cobra energia nem começa outro arco.")
	driver.step()
	_press(driver)
	for tick: int in 8:
		driver.step()
	_sample(driver, enemy, "aberto-%d-segundo" % distance)
	var expected_hp := 272.0 if distance == 40.0 else 286.0
	if game.energy != 90.0 or enemy.hp != expected_hp or scene.hero != start:
		return driver.fail("Segundo gesto acerta a 40 px sem recuar. A 60 px iniciais passa no vazio após o recuo.")
	for tick: int in RECOVERY_READY_FRAME:
		driver.step()
	return true

func _hit_at_back_wall(driver: DuelDriver, template: Dictionary) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	# Seek a natural solid wall behind a slime along a short cardinal lane.
	for y: int in range(64, int(scene.world.bounds.y) - 64, 4):
		for x: int in range(64, int(scene.world.bounds.x) - 64, 4):
			var start := Vector2(x, y)
			var enemy := _idle_fixture(template, start + Vector2.RIGHT * 40.0)
			var wall := Grid.cell_at(Vector2(enemy.pos) + Vector2.RIGHT * 18.0)
			if int(scene.world.data.tiles[wall.y][wall.x]) != 0:
				continue
			if not scene.world.has_line_of_sight(start, enemy.pos):
				continue
			var pushed: Vector2 = scene.world.move_dungeon_enemy(enemy, Vector2.RIGHT * 12.0)
			var recoil := pushed.distance_to(enemy.pos)
			if recoil >= 12.0:
				continue
			_prepare_swing(scene, game, start, Vector2.RIGHT, enemy)
			var before: Vector2 = enemy.pos
			for swing: int in 2:
				_press(driver)
				for tick: int in 8:
					driver.step()
				_sample(driver, enemy, "parede-atras-%d" % (swing + 1))
				for tick: int in RECOVERY_READY_FRAME - 8:
					driver.step()
			if enemy.hp != 272.0 or not is_equal_approx(Vector2(enemy.pos).distance_to(before), recoil):
				return driver.fail("Parede atrás mantém dois danos e reduz o recuo à folga admitida.")
			return scene.world.walkable(enemy.pos) or driver.fail("O lodo deve parar no chão transitável.")
	return driver.fail("A planta precisa fornecer parede sólida atrás de um lodo ao alcance.")

func _hit_toward_wall(driver: DuelDriver, template: Dictionary) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var case := _solid_wall_case(scene)
	if case.is_empty():
		return driver.fail("A planta precisa fornecer parede entre duas posições dentro do arco.")
	var enemy := _idle_fixture(template, case.enemy)
	_prepare_swing(scene, game, case.hero, case.facing, enemy)
	driver.step()
	scene.update_camera(0.0, true)
	if not await _capture("parede-repouso"):
		return false
	_press(driver)
	for tick: int in 8:
		driver.step()
	_sample(driver, enemy, "parede-entre-contato")
	if enemy.hp != 300.0 or game.energy != 95.0 or not scene._sword_action.marks.is_empty():
		return driver.fail("A parede entre jogador e lodo impede dano, recuo e faísca.")
	var crescent: RefCounted = scene._sword_crescent
	var full: PackedVector2Array = crescent.outline(scene.hero, scene.sword_facing)
	var drawn: Dictionary = crescent.feedback_geometry(scene.hero, scene.sword_facing, scene.world)
	var visible_area := 0.0
	for ring: PackedVector2Array in drawn.fills:
		visible_area += _area(ring)
	samples.back()["sweep_area"] = snappedf(_area(full), 0.01)
	samples.back()["visible_area"] = snappedf(visible_area, 0.01)
	if baseline and not is_equal_approx(visible_area, _area(full)):
		return driver.fail("A comparação reproduz o efeito integral anterior.")
	if not baseline and visible_area >= _area(full):
		return driver.fail("A meia-lua deve terminar na parede.")
	return await _capture("parede-arco")

func _solid_wall_case(scene: Node) -> Dictionary:
	var crescent := Crescent.new()
	var world: Node2D = scene.world
	for y: int in range(32, int(world.bounds.y) - 32, 4):
		for x: int in range(32, int(world.bounds.x) - 32, 4):
			var hero := Vector2(x, y)
			if not world.walkable(hero):
				continue
			for facing: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
				var target := hero + facing * 52.0
				var wall := Grid.cell_at(hero.lerp(target, 0.5))
				if int(world.data.tiles[wall.y][wall.x]) == 0 and world.walkable(target) \
						and crescent.evaluate(hero, facing, "slime", target).hit:
					return {"hero":hero, "facing":facing, "enemy":target}
	return {}

func _prepare_swing(scene: Node, game: Node, at: Vector2, heading: Vector2, enemy: Dictionary) -> void:
	scene.hero = at
	scene.facing = heading
	scene.pointer_work_point = Vector2.INF
	scene.enemies.assign([enemy])
	scene.particles.clear()
	game.energy = 100.0

func _press(driver: DuelDriver) -> void:
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)

func _sample(driver: DuelDriver, enemy: Dictionary, event: String) -> void:
	var scene: Node = driver.main
	var hp: float = enemy.hp
	var hero: Vector2 = scene.hero
	var at: Vector2 = enemy.pos
	var camera: Vector2 = scene.camera.position
	var heading: Vector2 = scene.sword_facing
	samples.append({"event": event, "frame": driver.frame_count, "target_hp": hp,
		"range": hero.distance_to(at), "recovery_ms": snappedf(scene.attack_timer * 1000.0, 0.1),
		"energy": root.get_node("Game").energy, "hero": [hero.x, hero.y], "target": [at.x, at.y],
		"facing": [heading.x, heading.y], "camera": [camera.x, camera.y]})

func _capture(frame: String, _floor_probe: Vector2 = Vector2.INF) -> bool:
	if capture_dir.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and image.get_size() == Vector2i(640, 360) \
		and image.save_png(capture_dir.path_join(frame + ".png")) == OK
