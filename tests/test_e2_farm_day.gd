extends "res://tests/playtest_vertical_slice.gd"
## Initial BL-016 baseline through the preview's actual farm and bed.
const InputDriver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Visuals := preload("res://scripts/farm_visuals.gd")
const Grid := preload("res://scripts/world_grid.gd")
const PLOTS := [Vector2i(23, 18), Vector2i(23, 19)]
const FAILURE_PLOT := Vector2i(23, 20)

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
	var driver := InputDriver.new(scene)
	var ok := await _work_two_days(driver)
	if ok:
		ok = await _store_cook_and_sell(driver)
	if ok:
		ok = await _failure_and_rain(driver)
	for problem: String in driver.failures:
		push_error(problem)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, scene)
	if ok and teardown.released:
		print("PASS: E2 rural cycle includes storage, cooking, sale, cancellation, empty seed pouch, blocked plot, energy and rain.")
		quit()
	else:
		quit(1)

func _work_two_days(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	_stock_fixture_tools(0b0000111,12)
	await driver.tap_key(KEY_C)
	if not await driver.activate_button("Selecionar Semente de nabo"):
		return false
	for cell: Vector2i in PLOTS:
		if not await _face_plot(driver, cell):
			return false
		await _stroke(driver, KEY_1)
		if not game.plot_status(cell).tilled:
			return driver.fail("The marked cell did not till")
		var seed_count: int = game.count("seed")
		await _stroke(driver, KEY_2)
		if not game.plot_status(cell).planted or game.count("seed") != seed_count - 1:
			return driver.fail("Planting did not consume a seed exactly once")
	if not await _sample_crop(driver, PLOTS[1], "01_nabo_plantado"):
		return false
	for age: int in [1, 2]:
		for cell: Vector2i in PLOTS:
			if not await _face_plot(driver, cell):
				return false
			await _stroke(driver, KEY_3)
			if not game.plot_status(cell).watered:
				return driver.fail("The crop was not watered before night " + str(age))
		if not await _sleep(driver):
			return false
		for cell: Vector2i in PLOTS:
			if game.plot_status(cell).age != age:
				return driver.fail("The plant did not grow by one day")
	for cell: Vector2i in PLOTS:
		if not await _face_plot(driver, cell):
			return false
		if cell == PLOTS[0] and not await _sample_crop(driver, cell, "02_nabo_maduro"):
			return false
		var previous: int = game.count("turnip")
		await driver.tap_key(KEY_E)
		if game.count("turnip") <= previous or game.plot_status(cell).planted:
			return driver.fail("The mature turnip could not be harvested")
	return true

func _store_cook_and_sell(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.travel("farm_house") or not await driver.walk_to(Vector2(400, 350)):
		return false
	var turnips: int = game.count("turnip")
	await driver.tap_key(KEY_E)
	if not await _select_named(driver, "Deposit_turnip"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if game.count("turnip") != turnips or game.storage.farm_house.get("turnip", 0) != 0:
		return driver.fail("Closing the chest before confirmation changed inventory")
	await driver.tap_key(KEY_E)
	if not await _select_named(driver, "Deposit_turnip") or not await driver.activate_button("Guardar"):
		return false
	if game.count("turnip") != turnips - 1 or game.storage.farm_house.get("turnip", 0) != 1:
		return driver.fail("The chest did not store exactly one turnip")
	if not await _select_named(driver, "Withdraw_turnip") or not await driver.activate_button("Retirar"):
		return false
	if game.count("turnip") != turnips or game.storage.farm_house.get("turnip", 0) != 0:
		return driver.fail("Withdrawing did not restore the turnip")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.walk_to(Vector2(528, 356)):
		return false
	var meals: int = game.count("stew")
	var herbs: int = game.count("herb")
	await driver.tap_key(KEY_E)
	if not await _capture("03_cozinha") or not await driver.activate_button("Cozinhar Ensopado do vale"):
		return false
	if game.count("stew") != meals + 1 or game.count("turnip") != turnips - 1 or game.count("herb") != herbs - 1:
		return driver.fail("Cooking did not exchange the expected ingredients")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.travel("farm") or not await driver.walk_to(Vector2(928, 662)):
		return false
	var previous_money: int = game.money
	await driver.tap_key(KEY_E)
	if not await _click_named(driver, "Item_turnip") or not await _click_named(driver, "SellSelected"):
		return false
	if game.count("turnip") != turnips - 2 or game.money <= previous_money:
		return driver.fail("The shipping box did not exchange a turnip for gold")
	await driver.tap_key(KEY_ESCAPE)
	return true

func _failure_and_rain(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	var main: Node = driver.main
	if not await _face_plot(driver, FAILURE_PLOT):
		return false
	var seeds: int = game.count("seed")
	await _stroke(driver, KEY_2)
	if game.plot_status(FAILURE_PLOT).planted or game.count("seed") != seeds or not _toast_contains(main, "Prepare a terra"):
		return driver.fail("Planting on untilled ground had no clear rejection")
	await driver.tap_key(KEY_1)
	await driver.tap_key(KEY_SPACE)
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	await driver.advance(0.75)
	if game.plot_status(FAILURE_PLOT).tilled:
		return driver.fail("Pausing before hoe contact should cancel the pending effect")
	# These fixtures isolate scarcity after the normal cycle. No positive
	# gameplay outcome depends on modifying the player's state.
	game.energy = 0.0
	await _stroke(driver, KEY_1)
	if game.plot_status(FAILURE_PLOT).tilled or not _toast_contains(main, "Sem energia"):
		return driver.fail("Exhaustion did not keep the soil and explain the failure")
	game.energy = game.max_energy()
	await _stroke(driver, KEY_1)
	game.inventory.erase("seed")
	await _stroke(driver, KEY_2)
	if game.plot_status(FAILURE_PLOT).planted or not _toast_contains(main, "Sem sementes"):
		return driver.fail("An empty seed pouch did not keep the plot and explain the failure")
	game.inventory.seed = seeds
	await _stroke(driver, KEY_2)
	var after_planting: int = game.count("seed")
	await _stroke(driver, KEY_2)
	if game.count("seed") != after_planting or not _toast_contains(main, "Já existe uma planta"):
		return driver.fail("Planting twice charged a seed or failed to explain the occupied plot")
	if not await _sleep(driver):
		return false
	if not game.is_raining() or game.plot_status(FAILURE_PLOT).age != 0 or not await _face_plot(driver, FAILURE_PLOT):
		return driver.fail("Day four should bring rain without growing the previous dry plot")
	await _stroke(driver, KEY_3)
	if not await _capture("04_canteiro_na_chuva"):
		return false
	if not _toast_contains(main, "já recebeu água") or game.plot_status(FAILURE_PLOT).watered:
		return driver.fail("Rain should explain why more watering is unnecessary")
	return await _sleep(driver) and game.plot_status(FAILURE_PLOT).age == 1

func _sample_crop(driver: RefCounted, cell: Vector2i, frame: String) -> bool:
	var anchor := Visuals.root(cell)
	var main: Node = driver.main
	if not Grid.rect(cell).has_point(anchor) or anchor != Grid.center(main.farm_target_cell()) or not main.world.walkable(anchor):
		return driver.fail("Crop root, tool and passable plot do not share the same cell")
	return await _capture(frame)

func _capture(frame: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return false
	return image.save_png(directory.path_join(frame + ".png")) == OK

func _toast_contains(main: Node, expected: String) -> bool:
	return expected in main.ui.toast_label.text

func _click_named(driver: RefCounted, id: String) -> bool:
	await driver.settle()
	var target: Button = driver.main.ui.panel.find_child(id, true, false)
	if not is_instance_valid(target) or not target.is_visible_in_tree() or target.disabled:
		return driver.fail("Missing button " + id)
	await driver.mouse_click(root.get_final_transform() * target.get_global_rect().get_center())
	return true

func _select_named(driver: RefCounted, id: String) -> bool:
	await driver.settle()
	var target: Button = driver.main.ui.panel.find_child(id, true, false)
	if not is_instance_valid(target) or target.disabled:
		return driver.fail("Missing button " + id)
	for attempt: int in range(60):
		if root.gui_get_focus_owner() == target:
			await driver.tap_key(KEY_ENTER)
			return true
		await driver.tap_key(KEY_TAB)
	return driver.fail("Keyboard focus cannot reach " + id)

func _face_plot(driver: RefCounted, cell: Vector2i) -> bool:
	if not await driver.walk_to(Vector2(797, cell.y * 32 + 16)):
		return false
	driver.steer(Vector2.LEFT)
	await driver.advance(0.10)
	driver.release_all()
	return driver.main.farm_target_cell() == cell or driver.fail("Input selected a neighboring cell instead of the turnip plot")

func _stroke(driver: RefCounted, slot: int) -> void:
	await driver.tap_key(slot)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.75)

func _sleep(driver: RefCounted) -> bool:
	if not await driver.travel("farm_house") or not await driver.walk_to_marker("bed",Vector2(3,20)):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Descansar até amanhã"):
		return false
	return await driver.travel("farm")
