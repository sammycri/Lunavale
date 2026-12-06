extends SceneTree

const Driver := preload("res://tests/real_input_driver.gd")
const Marsh := preload("res://scripts/e3_marsh.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

var captures := OS.get_environment("LUNAVALE_REMANSO_CAPTURE")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sandbox := OS.get_environment("LUNAVALE_REMANSO_PROFILE").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/") or (not captures.is_empty() and DisplayServer.get_name() == "headless"):
		push_error("Use um perfil isolado e uma tela virtual para capturas do Remanso.")
		quit(2)
		return
	if not captures.is_empty():
		DirAccess.make_dir_recursive_absolute(captures)
	var scene := load("res://scenes/release.tscn").instantiate() as Node2D
	scene.save_directory = "user://playtests/e7_remanso"
	root.add_child(scene)
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	for day: int in [1, 4]:
		if not ok:
			break
		ok = await _walk_and_fish(driver, day)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	for failure: String in driver.failures:
		push_error(failure)
	if ok and teardown.released:
		print("PASS: Remanso · ida e volta, borda sólida, arremesso fora de alcance, fisgada e recebimento em tempo seco e chuva.")
	quit(0 if ok and teardown.released else 1)

func _walk_and_fish(driver: Driver, day: int) -> bool:
	var game := root.get_node("Game")
	var scene := driver.main
	game.day = day
	game.minutes = 720.0
	game.energy = 100.0
	game.set_flag("e2_tool_mask", 1 << 5)
	scene.set_region("marsh", Vector2(958, 707), false)
	await driver.advance(0.12)
	if scene.world.decks != [Marsh.DECK] or scene.world.walkable(Vector2(1225, 749)):
		return driver.fail("Only the deck should support movement on the water.")
	await driver.tap_key(KEY_6)
	await driver.tap_key(KEY_SPACE)
	if scene.fishing != null or ("margem" not in scene.ui.toast_label.text or "vara" not in scene.ui.toast_label.text):
		return driver.fail("A cast inland should explain the shore requirement.")
	await driver.advance(0.8)
	scene.ui.toast_timer = 0.0
	scene.ui.toast_label.hide()
	if not await driver.walk_to(Vector2(1038, 704)):
		return false
	if not await _leg(driver, KEY_D, day, "ida"):
		return false
	if scene.hero.x < 1220.0 or not scene.world.water_at(scene.hero) or not scene.world.walkable(scene.hero):
		return driver.fail("The hero should walk from the trail onto the deck.")
	var starting_fish: int = game.count("fish")
	await driver.mouse_click_world(scene.hero + Vector2(72, 0))
	if scene.fishing == null or not scene.world.water_at(scene.bobber) or Marsh.DECK.has_point(scene.bobber):
		return driver.fail("The bobber must land in real water beyond the planks.")
	var receipt := "fishing:" + str(scene.fishing_session_id)
	for tick: int in range(18 * 60):
		if scene.fishing == null or scene.fishing.state == "bite":
			break
		driver.step()
		if tick % 120 == 0:
			await process_frame
	if scene.fishing == null or scene.fishing.state != "bite" or not await _capture("%d-fisgada" % day):
		return driver.fail("The cast must reach a readable bite.")
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.7)
	if game.count("fish") != starting_fish + 2 or not game.reward_receipts.has(receipt):
		return driver.fail("Reeling during the bite should grant the usual two fish in a single receipt.")
	if not await _leg(driver, KEY_A, day, "volta"):
		return false
	return (scene.hero.x < Marsh.DECK.position.x and not scene.world.water_at(scene.hero)) \
		or driver.fail("The route should lead off the deck back to dry land.")

func _leg(driver: Driver, key: int, day: int, direction: String) -> bool:
	await driver.advance(0.1)
	driver.press_key(key)
	for frame: int in range(115):
		driver.step()
		if frame % 5 == 0 and not await _capture("%d-%s-%03d" % [day, direction, frame / 5]):
			return driver.fail("Unable to capture the crossing.")
	driver.release_key(key)
	return true

func _capture(name: String) -> bool:
	if captures.is_empty():
		return true
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	return image != null and image.save_png(captures.path_join(name + ".png")) == OK
