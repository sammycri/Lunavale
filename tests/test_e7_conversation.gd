extends "res://tests/test_e2_opening_story.gd"
## Replays offers and secondary topics in the actual distribution scene.

const HARVEST := "e2_harvest_accepted"
const PRIMARY := "Aceitar o pedido dos três nabos"

var photos := ""
var before := false
var evidence: Array[Dictionary] = []

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_DIALOGUE_QA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("A revisão de falas exige um perfil isolado.")
		quit(2)
		return
	photos = OS.get_environment("LUNAVALE_E7_DIALOGUE_CAPTURE")
	before = "--before" in OS.get_cmdline_user_args()
	if not photos.is_empty() and (DisplayServer.get_name() == "headless"
			or DirAccess.make_dir_recursive_absolute(photos) != OK):
		push_error("O ensaio gráfico exige tela e pasta gravável.")
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	if scene.get_script() == null:
		scene.free()
		quit(2)
		return
	scene.save_directory = "user://e7_dialogue"
	root.add_child(scene)
	scene.set_process(false)
	var driver := InputDriver.new(scene)
	var ok := await _opening_computer(driver) and await driver.travel("town") and await _inspect_dialogues(driver)
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	if not photos.is_empty():
		var output := FileAccess.open(photos.path_join("roteiro.json"), FileAccess.WRITE)
		if output:
			output.store_string(JSON.stringify({"ok":ok, "before":before, "checks":evidence,
				"input_events":driver.event_count, "failures":driver.failures}, "\t"))
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: ofertas reais, volta, recusa, aceite, Bento, texto longo e controles em 960 × 540 e 640 × 360.")
	quit(0 if ok and shutdown.released else 1)

func _inspect_dialogues(driver: RefCounted) -> bool:
	var scene: Node = driver.main
	var game := root.get_node("Game")
	for width: int in [960, 640]:
		root.content_scale_size = Vector2i(width, width * 9 / 16)
		root.size = root.content_scale_size
		scene.change_preference("large_story_text", width == 640)
		if width == 640:
			Input.emulate_mouse_from_touch = true
			scene.change_preference("touch_controls", "on")
			scene.touch_controls.configure({"safe_insets": Vector4(35, 16, 30, 16)})
			scene._sync_safe_ui()
		await driver.settle()
		if not await driver.approach_npc("celia") or not await _offer(driver):
			return false
		if game.flag(HARVEST) or game.count("seed") != 0:
			return driver.fail("A oferta ainda precisa ser voluntária.")
		if not await _record(driver, "celia-%d" % width, PRIMARY):
			return false
		if width == 960:
			if not await driver.activate_button("Até logo") or game.count("seed") != 0 or game.flag(HARVEST):
				return driver.fail("A despedida recusa sem mudar o pedido.")
			if not before and (not await _revisit_offer_by_pointer(driver, false) or not await driver.activate_button("Até logo")):
				return false
		elif before:
			if not await driver.activate_button(PRIMARY):
				return false
		else:
			if not await driver.activate_button("Até logo") or not await _revisit_offer_by_pointer(driver, true) or not await _touch_choice(driver, PRIMARY):
				return false
		if width == 640 and (game.count("seed") != 8 or not scene.has_tool_slot(2)):
			return driver.fail("Aceitar concede exatamente o kit da missão.")
		if not await driver.approach_npc("bento"):
			return false
		await _joy(driver, JOY_BUTTON_A)
		if scene.ui.screen_id != "village_conversation" or scene.ui.conversation_speaker != "bento":
			return driver.fail("O controle abre a fala do morador certo.")
		if not await _record(driver, "bento-%d" % width, "Continuar"):
			return false
		await _joy(driver, JOY_BUTTON_A)
		if _choice(scene, "Responder") == null:
			return driver.fail("O controle avança a fala curta em %d. Foco: %s." % [width, root.gui_get_focus_owner()])
		await _joy(driver, JOY_BUTTON_B)
		if scene.ui.modal:
			return driver.fail("B encerra sem acionar a resposta.")
		if not await _long_line(driver, width):
			return false
	return true

func _offer(driver: RefCounted) -> bool:
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar"):
		return false
	if before:
		return await driver.activate_button("Responder")
	var response := _choice(driver.main, "Responder")
	if response == null or root.gui_get_focus_owner() != response:
		return driver.fail("O próximo gesto de teclado precisa começar em Responder.")
	driver.press_key(KEY_ENTER)
	for repeat in 6:
		var echo := InputEventKey.new()
		echo.keycode = KEY_ENTER
		echo.physical_keycode = KEY_ENTER
		echo.pressed = true
		echo.echo = true
		Input.parse_input_event(echo)
		Input.flush_buffered_events()
		await driver.settle(3)
	driver.release_key(KEY_ENTER)
	await driver.settle()
	return _choice(driver.main, PRIMARY) != null and not root.get_node("Game").flag(HARVEST)

func _revisit_offer_by_pointer(driver: RefCounted, touch: bool) -> bool:
	var game := root.get_node("Game")
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Continuar"):
		return false
	var response := _choice(driver.main, "Responder")
	if response == null:
		return driver.fail("Responder precisa estar disponível na nova visita.")
	var screen_point: Vector2 = root.get_final_transform() * response.get_global_rect().get_center()
	if touch:
		if not await _touch_choice(driver, "Responder"):
			return false
	else:
		await driver.mouse_click(screen_point)
	var accept := _choice(driver.main, PRIMARY)
	if accept == null:
		return driver.fail("O primeiro clique precisa apenas abrir a oferta.")
	# Second half of the same physical double-click at the original location.
	for down: bool in [true, false]:
		if touch:
			var tap := InputEventScreenTouch.new()
			tap.position = screen_point
			tap.index = 1
			tap.pressed = down
			tap.double_tap = down
			Input.parse_input_event(tap)
		else:
			var click := InputEventMouseButton.new()
			click.position = screen_point
			click.global_position = screen_point
			click.button_index = MOUSE_BUTTON_LEFT
			click.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
			click.pressed = down
			click.double_click = down
			Input.parse_input_event(click)
		Input.flush_buffered_events()
		await driver.settle(2)
	if game.flag(HARVEST) or game.count("seed") != 0 or _choice(driver.main, PRIMARY) == null:
		return driver.fail("O gesto repetido escolheu uma resposta. Toque=%s, aceitou=%s, sementes=%d, tela=%s." %
			[touch, game.flag(HARVEST), game.count("seed"), driver.main.ui.screen_id])
	evidence.append({"case":"toque-duplo" if touch else "clique-duplo", "sementes":game.count("seed"),
		"oferta_aberta":true, "pedido_aceito":false})
	return true

func _long_line(driver: RefCounted, width: int) -> bool:
	var scene: Node = driver.main
	var text := ("Quando a antiga forja começava a esfriar, sempre deixávamos o carvão em lugar seco e o martelo virado para a porta. Cada marca tinha uma história. ".repeat(9)
		+ "A última peça ainda está sobre a bancada.")
	var acknowledged := [false]
	var options: Array[Dictionary] = [
		{"label":"Continuar", "callback":func(): acknowledged[0] = true; scene.ui.close()},
		{"label":"Perguntar pela forja", "callback":scene.ui.close},
		{"label":"Até logo", "callback":scene.ui.close},
	]
	scene.ui.show_village_line("Bento", scene.npc_portrait("bento"), text, options,
		scene.village_portrait_frames("bento", "greet"), "bento")
	await driver.settle(6)
	if not await _record(driver, "fala-longa-%d" % width, "Continuar"):
		return false
	if not before:
		var scroll: ScrollContainer = scene.ui.panel.find_child("ConversationReading", true, false)
		var narrative: Label = scene.ui.panel.find_child("NarrativeText", true, false)
		if scroll == null or root.gui_get_focus_owner() != scroll or scroll.scroll_vertical != 0 \
				or narrative.text != text or (width == 640 and narrative.get_theme_font_size("font_size") <= 19):
			return driver.fail("A fala longa abre no início da leitura e preserva texto e fonte.")
		await _joy(driver, JOY_BUTTON_DPAD_DOWN)
		if scroll.scroll_vertical <= 0:
			return driver.fail("O direcional precisa rolar a fala focada.")
		await driver.tap_key(KEY_PAGEDOWN)
		if scroll.scroll_vertical <= 35:
			return driver.fail("Page Down precisa continuar a leitura.")
		if not await _record(driver, "fala-longa-rolada-%d" % width, "Continuar"):
			return false
	return await driver.activate_button("Continuar") and acknowledged[0] and not scene.ui.modal

func _record(driver: RefCounted, label: String, primary: String) -> bool:
	await driver.settle(6)
	var ui: Node = driver.main.ui
	var panel: Rect2 = ui.panel.get_global_rect()
	var portrait: TextureRect = ui.panel.find_child("VillagePortrait", true, false)
	var action := _choice(driver.main, primary)
	var exit := _choice(driver.main, "Até logo")
	var topics := _choice(driver.main, "Gostos e lembranças")
	var safe: Rect2 = ui.safe_ui_rect()
	var visible_exit := exit == null or _visible_in_ancestors(exit, ui.panel, panel)
	var visible_primary := action != null and _visible_in_ancestors(action, ui.panel, panel)
	var visible_topics := topics == null or _visible_in_ancestors(topics, ui.panel, panel)
	var current_focus := root.gui_get_focus_owner()
	var texture_size := Vector2.ZERO if portrait.texture == null else portrait.texture.get_size()
	evidence.append({"case": label, "panel": [panel.position.x, panel.position.y, panel.size.x, panel.size.y],
		"portrait": [portrait.size.x, portrait.size.y], "exit_fully_visible": visible_exit,
		"portrait_source": [texture_size.x, texture_size.y], "primary_fully_visible": visible_primary,
		"last_topic_fully_visible": visible_topics, "speaker": ui.conversation_speaker,
		"focus": "" if current_focus == null else String(current_focus.name)})
	if not before and (not safe.encloses(panel) or not visible_primary or not visible_exit
			or (label == "celia-960" and not visible_topics) or portrait.size.x < 88.0 or portrait.texture == null):
		return driver.fail("Retrato, desfecho e próxima ação devem caber em " + label)
	if photos.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and image.get_size() == root.content_scale_size and image.save_png(photos.path_join(label + ".png")) == OK

func _visible_in_ancestors(node: Control, panel: Control, boundary: Rect2) -> bool:
	var ancestor := node.get_parent()
	while ancestor != panel and ancestor != null:
		if ancestor is ScrollContainer:
			boundary = boundary.intersection(ancestor.get_global_rect())
		ancestor = ancestor.get_parent()
	return boundary.encloses(node.get_global_rect())

func _choice(scene: Node, label: String) -> Button:
	if not is_instance_valid(scene.ui.panel):
		return null
	for node: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if node.text == label:
			return node
	return null

func _joy(driver: RefCounted, button: int) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle()

func _touch_choice(driver: RefCounted, label: String) -> bool:
	var button := _choice(driver.main, label)
	if button == null:
		return driver.fail("Ação ausente no toque: " + label)
	var point := root.get_final_transform() * button.get_global_rect().get_center()
	for down: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 1
		event.position = point
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle()
	return true

func _capture(_label: String) -> bool:
	return true
