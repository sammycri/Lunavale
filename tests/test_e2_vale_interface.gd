extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Grid := preload("res://scripts/world_grid.gd")
const TouchRoute := preload("res://tests/test_e2_touch_story.gd").TouchRoute
const Shutdown := preload("res://tests/scene_shutdown.gd")

func _start() -> void:
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	scene.set_process(false)
	var keyboard := Driver.new(scene)
	var touch := TouchRoute.new(scene)
	var ok := await _keyboard_route(keyboard) and await _controller_route(keyboard) and await _touch_route(touch)
	if ok: ok = await _mine_map(keyboard, touch)
	for failure: String in keyboard.failures + touch.failures:
		push_error(failure)
	var shutdown := await Shutdown.shutdown(self,scene)
	if ok and shutdown.released:
		print("PASS: E2 interface, controls before play and in Options, atlas geography and position, real input and safe area.")
	quit(0 if ok and shutdown.released else 1)

func _keyboard_route(driver: RefCounted) -> bool:
	var main: Node = driver.main
	if not await _capture("01_titulo") or not await driver.activate_button("Nova história"):
		return false
	if not await driver.skip_opening_film():
		return false
	if main.ui.screen_id != "opening_prologue" or "WASD" not in _text(main,"ControlBinding0") or not _contained(main):
		return driver.fail("The new story must show keyboard controls before entering the farm")
	if not await _capture("02_prologo") or not await driver.activate_button("Abrir a porta"):
		return false
	await driver.advance(5.0)
	if "WASD" in main.ui.hint_label.text or "computador" not in main.ui.quest_label.text:
		return driver.fail("The persistent HUD must keep objectives and omit the general movement legend")
	await driver.tap_key(KEY_M)
	if main.ui.screen_id != "vale_map" or "Você está aqui" != _text(main,"MapPlaceStatus"):
		return driver.fail("M must open the atlas at the farm")
	if not await driver.activate_button("Lunavale"):
		return false
	if "Norte · Pedra Clara" not in _text(main,"MapConnections") or "A descobrir" != _text(main,"MapPlaceStatus") or _shown(main,"TravelToPlace"):
		return driver.fail("Select the town to read actual routes without unlocking travel")
	if not await _capture("03_mapa") or not _contained(main):
		return driver.fail("The atlas must fit the viewport")
	await driver.tap_key(KEY_ESCAPE)
	if main.ui.modal or not await driver.travel("town"):
		return driver.fail("Escape must return to play and the east road must lead into town")
	if not await driver.approach_npc("celia"):
		return false
	await driver.tap_key(KEY_E)
	if main.ui.screen_id != "village_conversation" or not await _capture("09_dialogo") or not _contained(main):
		return driver.fail("Célia’s dialogue must leave the world visible and keep its actions inside the panel")
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_M)
	if "Você está aqui" != _text(main,"MapPlaceStatus"):
		return driver.fail("The atlas must update its current position after crossing the border")
	if not await driver.activate_button("Fazenda") or not _shown(main,"TravelToPlace") or not await driver.activate_button("Viajar para cá"):
		return driver.fail("Visited destinations must still support surface travel")
	if main.world.region != "farm" or main.ui.modal:
		return driver.fail("Travel must end at the destination in the world")
	await driver.advance(0.3)
	await driver.tap_key(KEY_J)
	if main.ui.screen_id != "story_journal" or not _contained(main) or not await _capture("04_diario"):
		return driver.fail("The journal must open directly and fit the viewport")
	if not await driver.activate_button("Mapa e caminhos"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if main.ui.screen_id != "story_journal":
		return driver.fail("The atlas must return to the journal from which it was opened")
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_I)
	if main.ui.screen_id != "inventory" or not _contained(main) or not await _capture("05_mochila"):
		return driver.fail("The inventory must open directly and fit the viewport")
	await driver.tap_key(KEY_ESCAPE)
	return not main.ui.modal

func _controller_route(driver: RefCounted) -> bool:
	var main: Node = driver.main
	await _press_joy(driver,JOY_BUTTON_START)
	if main.ui.screen_id != "pause" or not _contained(main) or not await _capture("06_pausa"):
		return driver.fail("Start must open a pause that fits the viewport")
	await _press_joy(driver,JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(driver,JOY_BUTTON_DPAD_DOWN)
	await _press_joy(driver,JOY_BUTTON_A)
	if main.ui.screen_id != "vale_map":
		return driver.fail("D-pad and A must reach the map in the pause menu")
	await _press_joy(driver,JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(driver,JOY_BUTTON_A)
	if "Lago Sereno" not in _text(main,"MapConnections"):
		return driver.fail("D-pad must move between atlas landmarks and A select the next one")
	await _press_joy(driver,JOY_BUTTON_B)
	if main.ui.screen_id != "pause":
		return driver.fail("B must return to the originating pause menu")
	await _press_joy(driver,JOY_BUTTON_B)
	return not main.ui.modal

func _touch_route(driver: RefCounted) -> bool:
	var main: Node = driver.main
	if DisplayServer.get_name() != "headless":
		root.size = Vector2i(800,450)
		await driver.settle(10)
	Input.emulate_mouse_from_touch = true
	main.change_preference("touch_controls","on")
	main.touch_controls.configure({"safe_insets":Vector4(42,22,38,22)})
	main._sync_safe_ui()
	await driver.settle()
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Opções") or not await driver.activate_button("Controles") \
			or not await driver.activate_button("Toque"):
		return false
	if main.ui.screen_id != "control_guide" or "Analógico na tela" not in _text(main,"ControlBinding0") or not _contained(main):
		return driver.fail("Options must expose the touch page inside the safe area")
	if not await driver.activate_button("Controle") or "Analógico esquerdo" not in _text(main,"ControlBinding0"):
		return driver.fail("The guide must change device when tapped")
	if not await _capture("07_opcoes_controles"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Mapa") or not await driver.activate_button("Pedra Clara"):
		return false
	if "Nordeste · Aurora" not in _text(main,"MapConnections") or not _contained(main):
		return driver.fail("The touch map must fit its safe area and show the Aurora route")
	if not await _capture("08_mapa_toque"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.tap_key(KEY_ESCAPE)
	return not main.ui.modal

func _press_joy(driver: RefCounted, button: int) -> void:
	for pressed: bool in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle(2)

func _mine_map(driver: RefCounted, touch: RefCounted) -> bool:
	var main: Node = driver.main
	# The floor and the player's checkpoint are fixtures. Opening the map uses game input.
	main.change_preference("touch_controls","off")
	main.set_region("mine",Vector2.ZERO,false,2)
	await driver.advance(0.12)
	await driver.tap_key(KEY_M)
	var chart: Control = main.ui.panel.find_child("DungeonChart",true,false)
	if chart == null or "Piso 2" not in _text(main,"MapPlaceStatus") or chart.player != Grid.cell_at(main.hero):
		return driver.fail("The floor plan must identify the current floor and actor cell")
	for portal: Dictionary in main.world.portals:
		if portal.id in ["mine_ascend","mine_descend"] and chart.stairs.get(portal.id,{}).get("cell") != Grid.cell_at(portal.trigger.get_center()):
			return driver.fail("The chart must use the actual portal, including a relocated return stair")
	if chart.tiles != main.world.data.tiles or _shown(main,"TravelToPlace") or not _contained(main):
		return driver.fail("The floor plan must fit the panel and use the current geometry")
	if not await _capture("10_planta_aurora"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if main.ui.modal or main.world.floor_index != 2:
		return driver.fail("Closing the chart must leave the mine floor unchanged")
	main.set_region("mine", Vector2.ZERO, false, 4)
	await driver.advance(0.12)
	await driver.tap_key(KEY_J)
	if not await driver.activate_button("Mapa e caminhos"):
		return false
	if not _fully_visible_text(main, "guardião") or not _contained(main):
		return driver.fail("The chart must explain the blocked descent using the live gate")
	if not await _capture("11_descida_fechada"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if main.ui.screen_id != "story_journal":
		return driver.fail("Closing the map must return to the journal")
	await driver.tap_key(KEY_ESCAPE)
	var canvas_size := root.content_scale_size
	root.content_scale_size = Vector2i(640, 360)
	main.change_preference("touch_controls","on")
	await touch.settle(6)
	await touch.tap_key(KEY_ESCAPE)
	if not await touch.activate_button("Mapa") or not _shown(main, "DungeonChart") or not _contained(main):
		return touch.fail("The touch pause menu must open the floor plan")
	if not _fully_visible_text(main, "guardião") or not _fully_visible_text(main, "Descida fechada"):
		return touch.fail("The compact map must keep both the closed descent and the explanation visible")
	if not await _capture("12_planta_compacta"):
		return false
	await touch.tap_key(KEY_ESCAPE)
	if main.ui.screen_id != "pause":
		return touch.fail("The chart's close target must return touch to the pause menu")
	await touch.tap_key(KEY_ESCAPE)
	root.content_scale_size = canvas_size
	return not main.ui.modal and main.world.floor_index == 4

func _shown(main: Node, name: String) -> bool:
	var control: Control = main.ui.panel.find_child(name,true,false)
	return control != null and control.is_visible_in_tree()

func _text(main: Node, name: String) -> String:
	var label: Label = main.ui.panel.find_child(name,true,false)
	return label.text if label != null else ""

func _fully_visible_text(main: Node, phrase: String) -> bool:
	for label: Label in main.ui.panel.find_children("*", "Label", true, false):
		if phrase not in label.text or not label.is_visible_in_tree():
			continue
		var bounds := label.get_global_rect()
		var ancestor := label.get_parent()
		while ancestor != main.ui.panel and ancestor is Control:
			if ancestor is ScrollContainer and not ancestor.get_global_rect().encloses(bounds):
				return false
			ancestor = ancestor.get_parent()
		return main.ui.panel.get_global_rect().encloses(bounds)
	return false

func _contained(main: Node) -> bool:
	var panel: Rect2 = main.ui.panel.get_global_rect()
	if not main.ui.safe_ui_rect().encloses(panel):
		return false
	if not panel.encloses(main.ui.screen_footer.get_global_rect()):
		return false
	for button: Control in main.ui.panel.find_children("*","Button",true,false):
		if not button.is_visible_in_tree():
			continue
		var effective := button.get_global_rect()
		var ancestor := button.get_parent()
		while ancestor != null and ancestor != main.ui.panel:
			if ancestor is ScrollContainer:
				effective = effective.intersection(ancestor.get_global_rect())
			ancestor = ancestor.get_parent()
		if effective.has_area() and not panel.encloses(effective):
			return false
	return true

func _capture(frame: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and not image.is_empty() and image.save_png(directory.path_join(frame + ".png")) == OK
