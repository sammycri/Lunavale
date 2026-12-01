extends "res://tests/playtest_vertical_slice.gd"
## Verifies stored gameplay bindings and menu navigation through InputEvents.
const Bindings := preload("res://scripts/control_bindings.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Fishing := preload("res://scripts/fishing_session.gd")
const Preferences := preload("res://scripts/player_preferences.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E5_CONTROLS_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or "--e3-preview" not in OS.get_cmdline_user_args():
		push_error("Use dados temporários e a cena da expansão.")
		quit(2)
		return
	_open_preview()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	scene.set_process(false)
	var driver := Driver.new(scene)
	var passed := await _keyboard_settings(driver) and await _controller_settings(driver) \
		and await _gameplay_and_mochila(driver) and await _restore(driver) and await _accessibility(driver)
	if passed and DisplayServer.get_name() == "headless":
		passed = await _small_layout(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self, scene)
	if passed and shutdown.released:
		print("PASS: BL-050 remapeamento, conflitos, foco, rollback, mochila, leitura, efeitos e pesca nas três entradas.")
	quit(0 if passed and shutdown.released else 1)

func _focus(driver: Driver, name: String) -> bool:
	var button: Button = driver.main.ui.panel.find_child(name, true, false)
	return await _focus_button(driver, button, name)

func _focus_button(driver: Driver, button: Button, name: String) -> bool:
	if not is_instance_valid(button) or not button.is_visible_in_tree():
		return driver.fail("Controle ausente: " + name)
	for _attempt in range(90):
		if root.gui_get_focus_owner() == button:
			return true
		await driver.tap_key(KEY_TAB)
	return driver.fail("Foco inacessível pelo teclado: " + name)

func _activate(driver: Driver, name: String) -> bool:
	if not await _focus(driver, name):
		return false
	await driver.tap_key(KEY_ENTER)
	return true

func _joy(driver: Driver, button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle(2)

func _center(button: Button) -> Vector2:
	return root.get_final_transform() * (button.get_global_transform_with_canvas() * (button.size / 2.0))

func _tap_button(driver: Driver, button: Button) -> void:
	await _tap_screen(driver, _center(button))

func _tap_screen(driver: Driver, point: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle(2)

func _drag_between(driver: Driver, from: Button, to: Button) -> void:
	var source := _center(from)
	var destination := _center(to)
	await _move_mouse(driver, source, Vector2.ZERO, false)
	for pressed: bool in [true, false]:
		if not pressed:
			await _move_mouse(driver, source.lerp(destination, 0.3), (destination - source) * 0.3, true)
			await _move_mouse(driver, destination, (destination - source) * 0.7, true)
		var event := InputEventMouseButton.new()
		event.position = source if pressed else destination
		event.global_position = event.position
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle(2)

func _move_mouse(driver: Driver, point: Vector2, relative: Vector2, held: bool) -> void:
	var event := InputEventMouseMotion.new()
	event.position = point
	event.global_position = point
	event.relative = relative
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await driver.settle(2)

func _open_controls(driver: Driver) -> bool:
	return await driver.activate_button("Opções") and await driver.activate_button("Controles") \
		and driver.main.ui.screen_id == "control_guide"

func _status(driver: Driver) -> String:
	var label: Label = driver.main.ui.panel.find_child("ControlsStatus", true, false)
	return label.text if label else ""

func _keyboard_settings(driver: Driver) -> bool:
	if not await _open_controls(driver) or not await _activate(driver, "Binding_use_tool_0"):
		return false
	await driver.tap_key(KEY_E)
	if not _status(driver).contains("já está em uso em Interagir") or not driver.main.preferences.controls.is_empty():
		return driver.fail("Dois comandos de teclado com a mesma tecla precisam ser recusados.")
	if not await _capture("controles"):
		return driver.fail("A captura dos controles falhou.")
	if not await _activate(driver, "Binding_use_tool_0"):
		return false
	await driver.tap_key(KEY_F)
	await driver.tap_key(KEY_ESCAPE)
	if driver.main.ui.screen_id != "control_guide" or not _status(driver).contains("cancelada"):
		return driver.fail("Cancelar a revisão precisa conservar a tela e o foco.")
	if not await _activate(driver, "Binding_use_tool_0"):
		return false
	await driver.tap_key(KEY_F)
	var path: String = driver.main.preferences_path()
	var stage := path + ".tmp"
	if DirAccess.make_dir_absolute(stage) != OK:
		return driver.fail("Não foi possível obstruir o arquivo temporário de preferências.")
	if not await driver.activate_button("Aplicar"):
		return false
	if not _status(driver).contains("Não foi possível guardar") or driver.main.gameplay_prompt("use_tool") != "Espaço":
		return driver.fail("Falha de gravação preserva o mapeamento anterior.")
	if DirAccess.remove_absolute(stage) != OK:
		return driver.fail("Não foi possível liberar o temporário isolado.")
	if not await _activate(driver, "Binding_use_tool_0"):
		return false
	await driver.tap_key(KEY_F)
	if not await driver.activate_button("Aplicar") or not await _activate(driver, "Binding_hotbar_1_0"):
		return false
	await driver.tap_key(KEY_R)
	if not await driver.activate_button("Aplicar"):
		return false
	var reopened := Preferences.new()
	reopened.load_from(path)
	return (Bindings.keys(reopened.controls, "use_tool") == [KEY_F] \
		and Bindings.keys(reopened.controls, "hotbar_1") == [KEY_R] \
		and driver.main.ui.tool_key_labels[0].text == "R") or driver.fail("Teclas salvas devem reaparecer no arquivo e no HUD.")

func _controller_settings(driver: Driver) -> bool:
	if not await _focus(driver, "ControlDevice1"):
		return false
	await _joy(driver, JOY_BUTTON_A)
	if not await _activate(driver, "Binding_map_0"):
		return false
	await _joy(driver, JOY_BUTTON_A)
	if not _status(driver).contains("já está em uso em Interagir"):
		return driver.fail("Sobreposição de botões de jogo precisa ser recusada no controle.")
	if not await _activate(driver, "Binding_map_0"):
		return false
	await _joy(driver, JOY_BUTTON_RIGHT_STICK)
	await _joy(driver, JOY_BUTTON_A)
	var reopened := Preferences.new()
	reopened.load_from(driver.main.preferences_path())
	if Bindings.button(reopened.controls, "map") != JOY_BUTTON_RIGHT_STICK:
		return driver.fail("A revisão com A precisa guardar um botão novo sem perder as teclas.")
	if not await driver.activate_button("Voltar") or not await driver.activate_button("Voltar"):
		return false
	return driver.main.ui.screen_id == "title" or driver.fail("Voltar precisa reabrir a tela de título após editar os controles.")

func _gameplay_and_mochila(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	await driver.advance(5.0)
	var silence: String = scene.ui.toast_label.text
	await driver.tap_key(KEY_1)
	if scene.hotbar_position != -1:
		return driver.fail("O número anterior não deve equipar o atalho remapeado.")
	await driver.tap_key(KEY_R)
	if scene.hotbar_position != 0 or scene.tool != -1 or scene.ui.toast_label.text != silence:
		return driver.fail("Um atalho vazio por teclado remapeado é silencioso.")
	await _joy(driver, JOY_BUTTON_RIGHT_SHOULDER)
	if scene.hotbar_position != 1 or scene.tool != -1 or scene.ui.toast_label.text != silence:
		return driver.fail("O controle também percorre a posição vazia sem uma mensagem.")
	await _joy(driver, JOY_BUTTON_RIGHT_STICK)
	if scene.ui.screen_id != "vale_map":
		return driver.fail("O botão remapeado deve abrir o mapa em jogo.")
	await _joy(driver, JOY_BUTTON_B)
	if scene.ui.modal:
		return driver.fail("O comando de voltar do menu continua no controle.")
	await _tap_button(driver, scene.ui.tools_row.get_child(2))
	if scene.hotbar_position != 2 or scene.tool != -1 or scene.ui.toast_label.text != silence:
		return driver.fail("Um toque na posição vazia da barra precisa ser silencioso.")
	_stock_fixture_tools(1 << 4)
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	if scene.sword_active:
		return driver.fail("A tecla anterior de uso não deve iniciar ataque.")
	await driver.tap_key(KEY_F)
	if not scene.sword_active:
		return driver.fail("A nova tecla de uso deve iniciar um ataque real.")
	await driver.advance(0.6)
	game.add("wood", 2)
	await _joy(driver, JOY_BUTTON_Y)
	if scene.ui.screen_id != "inventory" or scene.ui.panel.find_child("OrganizeHeading", true, false) == null:
		return driver.fail("A mochila deve abrir diretamente na organização.")
	if not await _capture("mochila_unificada"):
		return false
	var source := game.inventory_positions().find("wood") as int
	if not await _focus(driver, "Position_%d" % source):
		return false
	await _joy(driver, JOY_BUTTON_A)
	for _column in range(posmod(source, 7)):
		await _joy(driver, JOY_BUTTON_DPAD_LEFT)
	for _row in range(floori(source / 7.0)):
		await _joy(driver, JOY_BUTTON_DPAD_UP)
	if root.gui_get_focus_owner().name != &"Position_0":
		return driver.fail("O direcional precisa atravessar a grade de mochila para os atalhos.")
	await _joy(driver, JOY_BUTTON_A)
	if game.shortcut_ids()[0] != "wood" or game.count("wood") != 2 \
			or root.gui_get_focus_owner().name != &"Position_0":
		return driver.fail("A mochila precisa mover a pilha inteira via seleção e devolver o foco ao destino.")
	await _tap_button(driver, scene.ui.panel.find_child("Position_0", true, false))
	await _tap_button(driver, scene.ui.panel.find_child("Position_1", true, false))
	if game.shortcut_ids()[1] != "wood" or game.count("wood") != 2:
		return driver.fail("Dois toques precisam mover a pilha entre atalhos sem exigir arrasto.")
	await _drag_between(driver, scene.ui.panel.find_child("Position_1", true, false),
		scene.ui.panel.find_child("Position_0", true, false))
	if game.shortcut_ids()[0] != "wood" or game.count("wood") != 2:
		return driver.fail("Arrastar com o mouse precisa mover a mesma pilha entre atalhos.")
	var order: Array = game.shortcut_ids()
	if not game.load_game() or game.shortcut_ids() != order or game.count("wood") != 2:
		return driver.fail("Save5 deve preservar os atalhos e a quantidade da pilha movida.")
	await _joy(driver, JOY_BUTTON_B)
	return not scene.ui.modal or driver.fail("Voltar do controle precisa fechar a mochila após organizar.")

func _restore(driver: Driver) -> bool:
	await driver.tap_key(KEY_ESCAPE)
	if not await _open_controls(driver) or not await driver.activate_button("Restaurar padrões") \
			or not await driver.activate_button("Aplicar"):
		return false
	var reopened := Preferences.new()
	reopened.load_from(driver.main.preferences_path())
	var keyboard := Bindings.keys(reopened.controls, "use_tool") == [KEY_SPACE] \
		and Bindings.keys(reopened.controls, "hotbar_1") == [KEY_1]
	var controller := Bindings.button(reopened.controls, "map") == -1
	return (keyboard and controller and driver.main.ui.tool_key_labels[0].text == "1") \
		or driver.fail("Restaurar deve reativar e persistir os padrões dos dois dispositivos.")

func _accessibility(driver: Driver) -> bool:
	var scene := driver.main
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Acessibilidade"):
		return false
	for key: String in ["large_story_text", "reduced_effects", "fishing_assistance"]:
		if not await _activate(driver, "Accessibility_" + key):
			return false
	var preferences := Preferences.new()
	preferences.load_from(scene.preferences_path())
	if not preferences.values.large_story_text or not preferences.values.reduced_effects or not preferences.values.fishing_assistance:
		return driver.fail("As opções de acessibilidade precisam persistir em preferências.")
	if not await _capture("acessibilidade"):
		return driver.fail("A captura de acessibilidade falhou.")
	for _index in range(3):
		await driver.tap_key(KEY_ESCAPE)
	if scene.ui.modal:
		return driver.fail("Escape precisa voltar da acessibilidade para o jogo.")
	var line := "Na mesa está o computador velho da infância. Vá até a praça quando estiver pronto."
	var choices: Array[Dictionary] = [{"label":"Entendi", "callback":scene.ui.close}]
	scene.ui.show_village_line("Célia", scene.npc_portrait("celia"), line, choices,
		scene.village_portrait_frames("celia", "listen"), "celia")
	await driver.settle()
	var narrative: Label = scene.ui.panel.find_child("NarrativeText", true, false)
	if narrative.get_theme_font_size("font_size") <= 19 or narrative.text != line:
		return driver.fail("O diálogo precisa ampliar a leitura sem perder conteúdo.")
	if not await _capture("dialogo_ampliado") or not await driver.activate_button("Entendi"):
		return false
	var before: Vector2 = scene.hero
	await driver.tap_key(KEY_CTRL)
	await driver.advance(0.15)
	if scene.hero.distance_to(before) <= 5.0 or not scene.dash_trails.is_empty():
		return driver.fail("A esquiva continua jogável com os rastros decorativos desativados.")
	await driver.advance(0.5)
	scene.hurt(8.0)
	var tint: Color = scene._hero_damage_tint()
	await driver.advance(0.11)
	if tint == Color.WHITE or scene._hero_damage_tint() != tint:
		return driver.fail("O efeito de dano precisa continuar visível sem piscar.")
	scene.change_preference("sfx", 0.0)
	scene.change_preference("music", 0.0)
	scene.change_preference("touch_controls", "on")
	_stock_fixture_tools(1 << 5)
	scene.set_region("lake", Vector2(1220, 666), false)
	scene.facing = Vector2.DOWN
	await driver.tap_key(KEY_6)
	for device in [Bindings.KEYBOARD, Bindings.CONTROLLER, Bindings.TOUCH]:
		if not await _fish_with(driver, device):
			return false
	return true

func _fishing_press(driver: Driver, device: int) -> void:
	match device:
		Bindings.KEYBOARD: await driver.tap_key(KEY_SPACE)
		Bindings.CONTROLLER: await _joy(driver, JOY_BUTTON_X)
		Bindings.TOUCH:
			var controls: Control = driver.main.touch_controls
			var area: Rect2 = controls.control_rect("use_tool")
			await _tap_screen(driver, root.get_final_transform() * (controls.get_global_transform_with_canvas() * area.get_center()))

func _fish_with(driver: Driver, device: int) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	await driver.advance(0.5)
	var before: int = game.count("fish")
	await _fishing_press(driver, device)
	if scene.fishing == null:
		return driver.fail("A pesca não iniciou com a entrada %d." % device)
	var normal := Fishing.reaction_window(game.level("fishing"), int(scene.fishing_species.rarity))
	if not is_equal_approx(scene.fishing.bite_window, normal + Fishing.ASSISTANCE_SECONDS):
		return driver.fail("A assistência amplia apenas a janela após a boia afundar.")
	for _frame in range(600):
		driver.step()
		if scene.fishing == null or scene.fishing.state == "bite":
			break
	if scene.fishing == null or not scene.ui.fishing_bite or not scene.ui.hint_label.text.begins_with("↓  Recolha agora!"):
		return driver.fail("A fisgada precisa de uma indicação textual com seta, mesmo sem som.")
	if device == Bindings.KEYBOARD and not await _capture("aviso_da_pesca"):
		return driver.fail("A captura do aviso da pesca falhou.")
	await driver.advance(normal + 0.2)
	await _fishing_press(driver, device)
	return (scene.fishing == null and game.count("fish") == before + 2) \
		or driver.fail("A opção deve aceitar uma nova pressão após o limite normal na entrada %d." % device)

func _capture(name: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E5_CONTROLS_PHOTOS")
	if directory.is_empty():
		return true
	if DisplayServer.get_name() == "headless":
		return false
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var texture := root.get_texture().get_image()
	return texture != null and not texture.is_empty() and texture.save_png(directory.path_join(name + ".png")) == OK

func _small_layout(driver: Driver) -> bool:
	var scene := driver.main
	root.content_scale_size = Vector2i(640, 360)
	root.size = Vector2i(640, 360)
	scene.touch_controls.configure({"safe_insets":Vector4(12, 10, 14, 11)})
	scene._sync_safe_ui()
	await driver.advance(0.5)
	if scene.ui.safe_ui_rect().size.x > 640.0:
		return driver.fail("O ensaio precisa criar um viewport lógico compacto.")
	scene.ui.set_fishing_focus(true, true)
	var hint: Rect2 = scene.ui.hint_label.get_global_rect()
	if hint.intersects(scene.ui._stats_panel.get_global_rect()) or hint.intersects(scene.ui._location_panel.get_global_rect()) \
			or not scene.ui.safe_ui_rect().encloses(hint):
		return driver.fail("O aviso de pesca deve caber na área segura sem cobrir atributos ou local.")
	scene.ui.set_fishing_focus(false)
	await driver.tap_key(KEY_ESCAPE)
	if not await _open_controls(driver) or not await _focus(driver, "Binding_hotbar_7_0"):
		return false
	if not _check_compact_panel(driver, "Controles"):
		return false
	await driver.tap_key(KEY_ENTER)
	await driver.tap_key(KEY_ESCAPE)
	if not _check_compact_panel(driver, "Controles após cancelar alteração"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.activate_button("Acessibilidade") or not await _focus(driver, "Accessibility_fishing_assistance"):
		return false
	if not _check_compact_panel(driver, "Acessibilidade"):
		return false
	for _exit in range(3):
		await driver.tap_key(KEY_ESCAPE)
	var choices: Array[Dictionary] = []
	for label in ["Voltar ao caminho", "Contar sobre a mina", "Pedir ajuda na fazenda", "Voltar depois da feira",
			"Ver itens oferecidos", "Perguntar pelo lago", "Conversar sobre o inverno", "Encerrar a conversa"]:
		choices.append({"label":label, "callback":scene.ui.close})
	scene.ui.show_village_line("Célia", scene.npc_portrait("celia"), "Há tanta coisa acontecendo nesta semana. Por onde vamos começar?", choices,
		scene.village_portrait_frames("celia", "listen"), "celia")
	await driver.settle()
	var final_choice: Button
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.text == "Encerrar a conversa":
			final_choice = button
			break
	if not await _focus_button(driver, final_choice, "Encerrar a conversa") or not _check_compact_panel(driver, "Diálogo ampliado"):
		return false
	await driver.tap_key(KEY_ENTER)
	if scene.ui.modal:
		return driver.fail("A última escolha focada precisa fechar o diálogo.")
	scene.show_inventory(false, "wood")
	scene.ui.toast("Aviso de teste da mochila.")
	await driver.settle()
	var notice: Label = scene.ui.panel.find_child("InventoryNotice", true, false)
	if notice == null or not notice.visible or scene.ui.toast_label.visible:
		return driver.fail("O aviso deve permanecer dentro da mochila, sem sobrepor controles.")
	if not _check_compact_panel(driver, "Mochila"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	return not scene.ui.modal or driver.fail("O comando Voltar fecha a mochila compacta.")

func _check_compact_panel(driver: Driver, label: String) -> bool:
	var ui: CanvasLayer = driver.main.ui
	var panel: Rect2 = ui.panel.get_global_rect()
	if not ui.safe_ui_rect().encloses(panel) or not panel.encloses(ui.screen_footer.get_global_rect()):
		return driver.fail("%s estourou a área segura ou o rodapé no viewport compacto. Área segura %s, painel %s, rodapé %s." %
			[label, ui.safe_ui_rect(), panel, ui.screen_footer.get_global_rect()])
	for button: Control in ui.panel.find_children("*", "Button", true, false):
		if not button.is_visible_in_tree():
			continue
		var visible := button.get_global_rect()
		var ancestor := button.get_parent()
		while ancestor != null and ancestor != ui.panel:
			if ancestor is ScrollContainer:
				visible = visible.intersection(ancestor.get_global_rect())
			ancestor = ancestor.get_parent()
		if root.gui_get_focus_owner() == button and not visible.encloses(button.get_global_rect()):
			return driver.fail("O foco de %s ficou recortado no painel compacto de %s. Botão %s, área visível %s." % [
				button.text, label, button.get_global_rect(), visible])
		if visible.has_area() and not panel.encloses(visible):
			return driver.fail("Botão %s saiu do painel compacto de %s." % [button.text, label])
	return true
