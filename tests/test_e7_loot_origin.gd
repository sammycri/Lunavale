extends "res://tests/test_e2_mine_incursion.gd"
## Real ore and enemy drops, with a controlled overlapping pickup on the same floor.

var output := ""

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(isolated + "/"):
		push_error("Use um perfil descartável para observar o saque.")
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://e7_aurora_loot_origin"
	root.add_child(scene)
	scene.set_process(false)
	if "--compact" in OS.get_cmdline_user_args():
		root.size = Vector2i(640, 360)
		root.content_scale_size = Vector2i(640, 360)
	if DisplayServer.get_name() != "headless":
		output = OS.get_environment("LUNAVALE_E7_LOOT_PHOTOS")
		if not output.is_empty():
			DirAccess.make_dir_recursive_absolute(output)
	var driver := Driver.new(scene)
	var ok := await _enter(driver) and await _live_drops(driver) and await _pickups(driver)
	if ok and "--before-fix" not in OS.get_cmdline_user_args():
		ok = _batch_pickups(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: veios e inimigos no mesmo piso, duas origens observáveis e coleta conservada.")
	quit(0 if ok and shutdown.released else 1)

func _live_drops(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var scene: Node = driver.main
	game.inventory.copper = game.MAX_COUNT
	game.money = game.MAX_COUNT
	for enemy: Dictionary in scene.enemies:
		enemy.cooldown = 100.0
	var selected := _reachable_ore(driver)
	if selected.is_empty() or not await driver.walk_to(selected.stance):
		return driver.fail("A Aurora não abriu um veio alcançável por uma ação real.")
	driver.steer(selected.direction)
	await driver.advance(0.07)
	driver.release_all()
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.58)
	if selected.ore.hp != 1:
		return driver.fail("A primeira ação deve fragilizar o veio natural.")
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.80)
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if piles.size() != 1 or not piles[0].id.begins_with("ground-resource:"):
		return driver.fail("A picareta precisa deixar a origem mineral no piso.")
	var enemy: Dictionary = scene.enemies[0]
	var feet: Vector2 = scene.hero
	var facing := Vector2.ZERO
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		if scene.world.move_actor(feet, direction * 44).distance_to(feet + direction * 44) < 0.15:
			facing = direction
			break
	if facing == Vector2.ZERO:
		return driver.fail("Sem espaço para isolar o golpe de espada.")
	enemy.pos = feet + facing * 36
	enemy.attack_phase = ""
	enemy.hp = 1.0
	driver.steer(facing)
	await driver.advance(0.05)
	driver.release_all()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.85)
	piles = game.visible_ground_rewards()
	if piles.size() != 2 or not piles.any(func(pile: Dictionary) -> bool: return pile.id.begins_with("combat:")):
		return driver.fail("O ataque deve dar uma segunda pilha sem mover a anterior.")
	print("Piso natural · duas origens · %s" % JSON.stringify(piles))
	return await _photo("01-queda-das-duas-origens")

func _reachable_ore(driver: RefCounted) -> Dictionary:
	var scene: Node = driver.main
	var start: Vector2 = scene.hero
	var ores: Array = scene.world.resources.filter(func(item: Dictionary) -> bool:
		return item.kind == "copper" and item.hp == 2)
	ores.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return start.distance_squared_to(a.pos) < start.distance_squared_to(b.pos))
	driver._prepare_nav()
	for ore: Dictionary in ores:
		for direction: Vector2 in [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT]:
			var stance: Vector2 = ore.pos - direction * 43
			if not scene.world.walkable(stance) or not scene.world.has_line_of_sight(stance, ore.pos, ore.id):
				continue
			var origin: Vector2i = driver._grid_near(start)
			var destination: Vector2i = driver._grid_near(stance)
			if origin.x >= 0 and destination.x >= 0 and not driver.nav.get_id_path(origin, destination).is_empty():
				return {"ore": ore, "stance": stance, "direction": direction}
	return {}

func _pickups(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var pickup: Vector2 = game.visible_ground_rewards()[0].position
	# Keep both real receipts and rewards. The fixture aligns their positions so
	# one normal step enters both pickup radii on the same simulation update.
	for receipt: String in game.ground_reward_locations:
		game.ground_reward_locations[receipt].point = [pickup.x, pickup.y]
	if not await driver.walk_to(pickup):
		return false
	await driver.advance(0.15)
	if game.visible_ground_rewards().size() != 2:
		return driver.fail("As duas pilhas precisam esperar com pilha e saldo completos.")
	if not await _photo("02-pilha-cheia"):
		return false
	var outside := Vector2.INF
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		var point := pickup + direction * 43
		if scene.world.walkable(point) and scene.world.has_line_of_sight(point, pickup):
			outside = point
			break
	if not outside.is_finite() or not await driver.walk_to(outside):
		return driver.fail("Sem ponto observável fora do alcance das duas pilhas.")
	# Normalize native keys as a save does, retaining this encounter's arrival order.
	var before_pickup: Dictionary = JSON.parse_string(JSON.stringify(game.pack(), "", false, true))
	game.inventory.copper = 0
	game.money = 0
	if not await driver.walk_to(pickup):
		return false
	await driver.advance(0.13)
	var notice: String = scene.ui.toast_label.text
	print("Caminhada · %s · %d cobre · %d ouros" % [notice, game.count("copper"), game.money])
	if game.count("copper") != 2 or game.money != 5 or not game.visible_ground_rewards().is_empty():
		return driver.fail("Recolher as duas pilhas deve somar duas unidades de cobre e cinco ouros.")
	if not await _photo("03-recibo-na-coleta"):
		return false
	if "--before-fix" in OS.get_cmdline_user_args():
		return notice == "Recolheu 1 × Minério de cobre, 5 ouros" or driver.fail("A linha anterior devia mostrar só o último saco.")
	if "Mineração" not in notice or "Combate" not in notice:
		return driver.fail("O recibo deve permitir reconhecer as duas origens.")
	if not (game.save_game() and game.load_game() and game.count("copper") == 2 and game.money == 5
			and game.visible_ground_rewards().is_empty()):
		return driver.fail("A coleta integral precisa sobreviver à recarga.")
	if not game.unpack(before_pickup):
		return driver.fail("Não foi possível repetir a aproximação com capacidade parcial.")
	return await _partial_pickup(driver, pickup, outside)

func _partial_pickup(driver: RefCounted, pickup: Vector2, outside: Vector2) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	game.inventory.copper = game.MAX_COUNT - 1
	game.money = 0
	scene.set_region("mine", outside, false, 1)
	await driver.advance(0.58)
	if not await driver.walk_to(pickup):
		return false
	await driver.advance(0.12)
	var remaining: Array[Dictionary] = game.visible_ground_rewards()
	print("Capacidade parcial · %s · %d cobre · %d ouros" % [JSON.stringify(remaining), game.count("copper"), game.money])
	if (remaining.size() != 1 or remaining[0].items.size() != 1 or int(remaining[0].items.get("copper", 0)) != 1
			or int(remaining[0].money) != 0 or game.count("copper") != game.MAX_COUNT or game.money != 5):
		return driver.fail("O espaço parcial deixa o segundo cobre no piso e recolhe as moedas uma vez.")
	var notice: String = scene.ui.toast_label.text
	var ore_collected := str(remaining[0].id).begins_with("combat:")
	if ("Mineração" in notice) != ore_collected or "Combate" not in notice or "Restante no chão." not in notice:
		return driver.fail("O aviso parcial deve declarar as origens que entraram na mochila e o restante físico.")
	var actor: Vector2 = scene.get_global_transform_with_canvas() * scene.hero
	var silhouette := Rect2(actor - Vector2(16, 50), Vector2(32, 52))
	var notice_rect: Rect2 = scene.ui.toast_label.get_global_rect()
	if notice_rect.intersects(silhouette) or not scene.ui.safe_ui_rect().encloses(notice_rect):
		return driver.fail("O recibo precisa caber inteiro na tela e deixar livre a personagem que recolheu a pilha.")
	if not await _photo("04-recolhimento-parcial"):
		return false
	if not await driver.walk_to(outside) or not game.save_game() or not game.load_game():
		return driver.fail("Não foi possível gravar fora do alcance da pilha restante.")
	if game.visible_ground_rewards() != remaining:
		return driver.fail("A recarga deve conservar posição, recibo e quantidade restantes.")
	game.inventory.copper -= 1
	scene.set_region("mine", outside, false, 1)
	await driver.advance(0.58)
	if not await driver.walk_to(pickup) or not await driver.walk_to(outside) or not await driver.walk_to(pickup):
		return false
	await driver.advance(0.15)
	print("Capacidade parcial · segunda passagem e recarga · %d cobre · %d ouros" % [game.count("copper"), game.money])
	return (game.count("copper") == game.MAX_COUNT and game.money == 5 and game.visible_ground_rewards().is_empty()
		) or driver.fail("A pilha restante precisa entrar uma vez, sem repetir ouro.")

func _batch_pickups(driver: RefCounted) -> bool:
	var layout: RefCounted = driver.main.ground_loot
	layout.reset()
	var mine_loot: Array[Dictionary] = [{"success": true, "receipt": "ground-resource:sample",
		"items": {"copper": 1}, "money": 0, "depleted": false}]
	var combat_loot: Array[Dictionary] = [{"success": true, "receipt": "combat:sample",
		"items": {"copper": 2}, "money": 5, "depleted": true}]
	var first: String = layout.pickup_notice(mine_loot, 0.1, "")
	var next: String = layout.pickup_notice(combat_loot, 0.3, first)
	if not ("Restante no chão." in first and "Restante no chão." in next and "Mineração" in next and "Combate" in next):
		return driver.fail("Eventos próximos devem manter ambas as origens e indicar a coleta parcial.")
	var later: String = layout.pickup_notice(combat_loot, 0.9, next)
	if "Mineração" in later or "Restante no chão." in later:
		return driver.fail("Uma coleta posterior não deve reutilizar o lote anterior.")
	var interrupted: String = layout.pickup_notice(mine_loot, 0.95, "Outro aviso")
	return "Combate" not in interrupted or driver.fail("O lote deve recomeçar após outro aviso.")

func _photo(name: String) -> bool:
	if output.is_empty():
		return true
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if "--compact" in OS.get_cmdline_user_args() and (frame == null or frame.get_size() != Vector2i(640, 360)):
		return false
	return frame != null and frame.save_png(output.path_join(name + ".png")) == OK
