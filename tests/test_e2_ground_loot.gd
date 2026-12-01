extends "res://tests/playtest_vertical_slice.gd"
## Verify the live pickaxe and sword reward paths, and saved partial pickup.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	super._start()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if ok:
		_stock_fixture_tools(0b0011000)
		ok = await _quarry(driver)
	if ok:
		ok = await _damaged_copper(driver)
	if ok:
		ok = await _combat(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: E2 ground loot from pickaxe and sword, partial pickup, save/load, failed write, daily recovery.")
		quit()
	else:
		quit(1)

func _quarry(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var scene: Node = driver.main
	if not await driver.travel("stone") or not await driver.walk_to(Vector2(1040, 551)):
		return false
	game.inventory["stone"] = game.MAX_COUNT - 1
	driver.steer(Vector2.DOWN)
	await driver.advance(0.10)
	driver.release_all()
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.55)
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if piles.size() != 1 or piles[0].items.get("stone") != 2 or game.count("stone") != game.MAX_COUNT - 1:
		return driver.fail("Rock break must leave both stones on the ground")
	var point: Vector2 = piles[0].position
	if not scene.world.walkable(point) or scene.world.touches_water(point):
		return driver.fail("New pile must rest on walkable dry ground")
	if game.claim_pending_rewards().success:
		return driver.fail("The inventory tab must not claim a physical pile")
	if not await _capture("01_recompensa_de_mineracao"):
		return false
	if not await driver.walk_to(point):
		return false
	await driver.advance(0.7)
	piles = game.visible_ground_rewards()
	if game.count("stone") != game.MAX_COUNT or piles.size() != 1 or piles[0].items.get("stone") != 1:
		return driver.fail("Pickup must leave the excess of a partially full stack")
	if not game.save_game():
		return driver.fail("The remaining stone must be saved")
	var save: String = game.save_override
	var digest := FileAccess.get_sha256(save)
	game.save_override = save.get_base_dir() + "/unused_subdirectory/state.json"
	var refused: bool = not game.save_game()
	game.save_override = save
	if not refused or FileAccess.get_sha256(save) != digest or game.visible_ground_rewards().size() != 1:
		return driver.fail("A failed write must preserve the prior save and the live pile")
	if not game.load_game() or game.visible_ground_rewards().size() != 1:
		return driver.fail("The same partial pile must reload from disk")
	if not await driver.travel("town") or not game.visible_ground_rewards().is_empty():
		return driver.fail("A reward from another map must be hidden")
	if not await driver.travel("stone"):
		return false
	piles = game.visible_ground_rewards()
	if piles.size() != 1 or piles[0].position != point or piles[0].items.get("stone") != 1:
		return driver.fail("The old pile must stay in the same place after return")
	var side := Vector2.ZERO
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		if scene.world.walkable(point + direction * 24):
			side = direction
			break
	if side == Vector2.ZERO or not await driver.walk_to(point + side * 24):
		return driver.fail("No point beside the original pile for a line-of-sight check")
	var mid: Vector2 = point.lerp(scene.hero, 0.5)
	var barrier := Rect2(mid - Vector2.ONE, Vector2(2,2))
	scene.world.obstacles.append(barrier)
	game.inventory["stone"] = game.MAX_COUNT - 1
	await driver.advance(0.7)
	var kept: bool = game.count("stone") == game.MAX_COUNT - 1 and game.visible_ground_rewards().size() == 1
	scene.world.obstacles.erase(barrier)
	if not kept:
		return driver.fail("The pickup did not respect a physical obstacle inside its radius")
	await driver.advance(0.7)
	return (game.count("stone") == game.MAX_COUNT and game.visible_ground_rewards().is_empty()) or driver.fail("Returning with capacity must collect only what remains")

func _damaged_copper(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	var point := Vector2(960,548)
	if not await driver.walk_to(point):
		return false
	var copper: Dictionary = scene.world.resources.filter(func(ore: Dictionary) -> bool:
		return str(ore.id).ends_with(":sample_copper"))[0]
	driver.steer(Vector2.DOWN)
	await driver.advance(0.08)
	driver.release_all()
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.52)
	if copper.hp != 1 or copper.get("hit_at",-INF) < 0 or game.removed.has(copper.id):
		return driver.fail("The first copper contact must leave a damaged rock")
	if not await _capture("03_cobre_fragilizado"):
		return false
	var hero: Vector2 = scene.hero
	if not game.save_game() or not game.load_game():
		return driver.fail("The damaged mineral must be saveable")
	scene.set_region("stone",hero,false)
	copper = scene.world.resources.filter(func(ore: Dictionary) -> bool:
		return str(ore.id).ends_with(":sample_copper"))[0]
	if copper.hp != 1 or copper.has("hit_at"):
		return driver.fail("Load must restore the damage without replaying impact")
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.21)
	if not game.removed.has(copper.id) or not scene.show_removed_mineral(copper):
		return driver.fail("Only the just-depleted rock should still be drawn as fragments")
	if not await _capture("04_cobre_fratura"):
		return false
	await driver.advance(0.5)
	return not scene.show_removed_mineral(copper) or driver.fail("The fragments must disappear")

func _combat(driver: RefCounted) -> bool:
	# Isolate a vulnerable real floor-one slime for deterministic sword input.
	# Entry discovery and the return path are covered by the integrated route.
	var scene: Node = driver.main
	var game := root.get_node("Game")
	scene.set_region("mine", Vector2.ZERO)
	await driver.advance(0.4)
	if scene.enemies.is_empty():
		return driver.fail("Floor one did not load its enemies")
	var enemy: Dictionary = scene.enemies[0]
	var player: Vector2 = scene.hero
	var direction := Vector2.ZERO
	for possible: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		if scene.world.has_line_of_sight(player,player+possible*52.0):
			direction = possible
			break
	if direction == Vector2.ZERO:
		return driver.fail("No clear approach for the focal sword input")
	enemy.pos = player + direction * 36.0
	enemy.hp = 1.0
	for creature: Dictionary in scene.enemies:
		creature.cooldown = 100.0
	driver.steer(direction)
	await driver.advance(0.06)
	driver.release_all()
	var copper: int = game.count("copper")
	var coins: int = game.money
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.42)
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if scene.enemies.has(enemy) or piles.size() != 1 or piles[0].items.get("copper") != 1 or piles[0].money != 5 or game.count("copper") != copper or game.money != coins:
		return driver.fail("A sword defeat must leave ore and coins on the mine floor")
	if not await _capture("02_saque_de_combate"):
		return false
	var point: Vector2 = piles[0].position
	if not game.save_game() or not game.load_game() or game.visible_ground_rewards().size() != 1:
		return driver.fail("Mine drops must survive a save and load")
	scene.set_region("mine", Vector2.ZERO, false, 2)
	if not game.visible_ground_rewards().is_empty():
		return driver.fail("A pile in floor one must be hidden in floor two")
	scene.set_region("mine", Vector2.ZERO, false, 1)
	piles = game.visible_ground_rewards()
	if piles.size() != 1 or piles[0].position != point:
		return driver.fail("Floor-one pile must survive entering another floor")
	scene.hurt_timer = 0.0
	scene.hurt(10000.0)
	if scene.world.region != "farm" or not game.visible_ground_rewards().is_empty():
		return driver.fail("Fainting must return the player safely without carrying floor loot")
	if not await driver.activate_button("Respirar e continuar"):
		return false
	scene.set_region("mine", Vector2.ZERO, false, 1)
	if game.visible_ground_rewards().size() != 1:
		return driver.fail("Returning after fainting must restore the same physical pile")
	scene.set_region("farm",Vector2(800,700))
	game.sleep_day()
	return (game.visible_ground_rewards().is_empty() and not game.reserved_rewards().is_empty()) or driver.fail("A retired expedition must preserve its unclaimed reward")

func _capture(frame: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.save_png(directory.path_join(frame + ".png")) == OK
