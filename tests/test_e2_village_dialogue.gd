extends "res://tests/playtest_vertical_slice.gd"
## Input and dialogue-credit checks for Célia and Bento.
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
	var ok := await _check_conversations(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: E2 Célia/Bento dialogue, voluntary request and delivery, persistence, services and keyboard/mouse/controller.")
		quit()
	else:
		quit(1)

func _check_conversations(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	if not await driver.travel("town") or not await driver.approach_npc("celia"):
		return false
	await driver.tap_key(KEY_E)
	if not _line_contains(driver, "A porta continua emperrando") or game.flag("talk_celia"):
		return driver.fail("Célia must greet before granting credit")
	if not await _capture("01_celia_apresentacao"):
		return false
	if not await driver.activate_button("Continuar"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if driver.main.ui.modal or game.flag("talk_celia") or game.relations.get("celia", 0) != 0:
		return driver.fail("Canceling before the response must keep friendship and story unchanged")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	var friendship: int = game.relations.get("celia", 0)
	if not game.flag("talk_celia") or friendship <= 0 or not _line_contains(driver, "Um dia de cada vez"):
		return driver.fail("Completing Célia's dialogue must grant credit")
	if not await driver.activate_button("Até logo"):
		return false
	await driver.tap_key(KEY_E)
	if not _line_contains(driver, "Encontrou o que procurava"):
		return driver.fail("Célia should acknowledge a return on the same day")
	if not await driver.activate_button("Continuar") or not await driver.activate_button("Responder"):
		return false
	if game.relations.get("celia", 0) != friendship or not await driver.activate_button("Até logo"):
		return driver.fail("Repeated dialogue must not duplicate friendship")
	if not await _check_optional_request(driver):
		return false
	if not await driver.approach_npc("bento"):
		return false
	await _press_controller(driver, JOY_BUTTON_A)
	if not _line_contains(driver, "Mostre a ferramenta") or game.flag("talk_bento"):
		return driver.fail("Bento's own greeting should open on controller A")
	await _press_controller(driver, JOY_BUTTON_A)
	if not _line_contains(driver, "Se precisar de reparo"):
		return driver.fail("Controller A should advance the first spoken beat")
	if not await _click(driver, "Responder") or not game.flag("talk_bento"):
		return driver.fail("Mouse response should complete Bento's conversation")
	if not await _capture("02_bento_resposta") or not await _click(driver, "Ver a ferraria"):
		return false
	if not _line_contains(driver, "Melhorar equipamentos"):
		return driver.fail("Bento's services should follow the conversation")
	await driver.tap_key(KEY_ESCAPE)
	game.day = 4
	game.talked_today.clear()
	if not await driver.approach_npc("bento"):
		return false
	await driver.tap_key(KEY_E)
	if not _line_contains(driver, "Fechei o respiro da forja"):
		return driver.fail("Bento should react to rain")
	if not await _capture("03_bento_chuva"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	game.day = 5
	game.minutes = 470
	if not await driver.approach_npc("celia"):
		return false
	await driver.tap_key(KEY_E)
	if not _line_contains(driver, "praça pronta"):
		return driver.fail("Célia should recognize her daytime work")
	return await _continue_earlier_save(driver)

func _continue_earlier_save(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	# Saves written before the starter system have no explicit tool ownership.
	game.flags.erase("e2_tool_progression")
	game.flags.erase("e2_tool_mask")
	game.inventory["seed"] = 4
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.16)
	return (driver.main.tool_access_mask() == 127 and game.count("seed") == 4 and game.reward_receipts.has("side:s01")) or driver.fail("Earlier saves must retain their full equipment, seeds and receipts")

func _check_optional_request(driver: RefCounted) -> bool:
	var game := root.get_node("Game")
	# Seed the eligible inventory only. All request state comes from normal UI controls.
	game.inventory["turnip"] = 5
	var money: int = game.money
	var experience: int = game.skills.farming
	if not await _open_celia_requests(driver):
		return false
	if not _line_contains(driver,"Disponível · Canteiro de lembranças") or _line_contains(driver,"Entregar a Célia"):
		return driver.fail("Owning the materials must not implicitly accept a request")
	if not _line_contains(driver,"100 ouros e 25 XP de Cultivo"):
		return driver.fail("The offer must disclose its gold and skill reward")
	if not await _capture("04_pedido_disponivel"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if game.flag("e2_request_accepted:s01") or game.count("turnip") != 5:
		return driver.fail("Declining the request must leave the offer and materials intact")
	if not await _open_celia_requests(driver) or not await driver.activate_button("Aceitar · Canteiro de lembranças"):
		return false
	if not _line_contains(driver,"Pronto para entregar · Canteiro de lembranças") or game.money != money:
		return driver.fail("Acceptance with materials should enable delivery without paying out")
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Menu principal") or not await driver.activate_button("Continuar"):
		return false
	await driver.advance(0.16)
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Meus pedidos"):
		return false
	if not _line_contains(driver,"Leve os materiais a Célia") or _line_contains(driver,"Entregar a Célia"):
		return driver.fail("Continuing should restore the accepted request with no remote delivery")
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.approach_npc("celia") or not await _open_celia_requests(driver):
		return false
	if not await driver.activate_button("Entregar a Célia"):
		return false
	if not _line_contains(driver,"Concluído · Canteiro de lembranças") or game.count("turnip") != 0 or game.money != money + 100:
		return driver.fail("Delivery should consume the items and clearly pay 100 gold")
	if _line_contains(driver,"Entregar a Célia") or not game.reward_receipts.has("side:s01"):
		return driver.fail("A completed request should remove the delivery action and retain its receipt")
	if not _line_contains(driver,"25 XP de Cultivo") or game.skills.farming != experience + 25:
		return driver.fail("The completed request must show and grant its experience reward once")
	if not await _capture("05_pedido_entregue"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	return true

func _open_celia_requests(driver: RefCounted) -> bool:
	await driver.tap_key(KEY_E)
	return await driver.activate_button("Continuar") and await driver.activate_button("Responder") and await driver.activate_button("Perguntar por pedidos")

func _line_contains(driver: RefCounted, fragment: String) -> bool:
	var panel: PanelContainer = driver.main.ui.panel
	if not is_instance_valid(panel):
		return false
	for node: Node in panel.find_children("*", "Label", true, false):
		if fragment in node.text:
			return true
	for node: Node in panel.find_children("*", "Button", true, false):
		if fragment in node.text:
			return true
	return false

func _press_controller(driver: RefCounted, button: int) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle()

func _click(driver: RefCounted, label: String) -> bool:
	await driver.settle()
	var panel: PanelContainer = driver.main.ui.panel
	if is_instance_valid(panel):
		for node: Node in panel.find_children("*", "Button", true, false):
			if node.text == label and node.is_visible_in_tree() and not node.disabled:
				await driver.mouse_click(root.get_final_transform() * node.get_global_rect().get_center())
				return true
	return driver.fail("Visible dialogue choice not found: " + label)

func _capture(frame: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.save_png(directory.path_join(frame + ".png")) == OK
