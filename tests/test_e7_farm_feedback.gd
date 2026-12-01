extends SceneTree
## Replays the cultivation observations on the distribution scene with synthetic input.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Bindings := preload("res://scripts/control_bindings.gd")
const TARGET := Vector2i(13, 19)
const FAR := Vector2i(13, 16)
const SECONDARY := Vector2i(14, 20)
const PROTECTED := Vector2i(25, 14)
const FARM_FEET := Vector2(434.6228, 654.8755)
const YARD_FEET := Vector2(813.4474, 495.162)

var main: Node
var game: Node
var driver: RefCounted
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_FARM_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use uma pasta de dados isolada no teste de cultivo.")
		quit(1)
		return
	var emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = false
	root.size = Vector2i(960, 540)
	game = root.get_node("Game")
	main = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	main.save_directory = "user://e7_farm_%d" % OS.get_process_id()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main)
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		await _cultivate()
		await _protected_ground()
	else:
		failures.append_array(driver.failures)
	driver.release_all()
	Input.emulate_mouse_from_touch = emulation
	var teardown := await Shutdown.shutdown(self, main)
	_expect(teardown.released, "A cena encerra sem manter entradas ou estado da sessão.")
	print("%s: BL-073, %d verificações de cultivo, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _expect(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)
		push_error(description)

func _hint() -> String:
	return main.ui.hint_label.text

func _aim(cell: Vector2i) -> void:
	var event := InputEventMouseMotion.new()
	event.position = driver.world_to_screen(Grid.center(cell))
	event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	driver.step()

func _button(button: int) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func _touch(cell: Vector2i) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 13
		event.position = driver.world_to_screen(Grid.center(cell))
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func _cultivate() -> void:
	# The complete opening route earns the tools in test_e2_opening_story.
	game.set_flag("e2_tool_mask", 0b1111)
	game.inventory["seed"] = 8
	game.action_rest = 30.0
	main.set_region("farm", FARM_FEET, false)
	await driver.advance(0.25)
	_expect(main.is_farm_cell(TARGET) and main.is_farm_cell(FAR), "Os dois alvos da reprodução continuam sendo terra livre fora do canteiro.")
	await driver.tap_key(KEY_2)
	_aim(TARGET)
	_expect("enxada" in _hint() and "plantar" not in _hint(), "Em solo cru, a dica de sementes explica o preparo.")
	var energy: float = game.energy
	await driver.mouse_click_world(Grid.center(TARGET))
	_expect(main.tool_action_timer > 0.0, "A ferramenta continua livre para animar mesmo em uma recusa.")
	await driver.advance(0.7)
	_expect(game.plots.is_empty() and game.count("seed") == 8 and is_equal_approx(game.energy, energy), "A semente não altera solo, bolsa ou energia antes de arar.")

	await driver.tap_key(KEY_1)
	main.facing = Vector2.RIGHT
	_aim(FAR)
	_expect(main._farm_work_feedback.get("cell") == TARGET and "Mira distante" in _hint(), "O hover distante já indica o alvo próximo na direção do ponteiro.")
	await driver.mouse_click_world(Grid.center(FAR))
	_expect(main.active_work_intent.get("cell") == TARGET, "O clique distante captura o mesmo alvo que a prévia.")
	_aim(Vector2i(14, 20))
	_expect(main._farm_work_feedback.get("cell") == TARGET, "Mover o ponteiro durante o gesto mantém o destaque na célula capturada.")
	await driver.advance(0.8)
	_expect(game.plot_status(TARGET).tilled and not game.plot_status(FAR).tilled and game.plots.size() == 1, "O golpe distante só prepara a célula indicada.")
	_expect("quadrado destacado" in main.ui.toast_label.text and is_equal_approx(game.energy, energy - 3.0), "A mensagem confirma o alvo efetivo e o gasto de um preparo.")

	await driver.tap_key(KEY_2)
	_aim(TARGET)
	_expect("Terra arada" in _hint() and "×8" in _hint() and "plantar" in _hint(), "O solo preparado apresenta o plantio e a pilha.")
	_touch(TARGET)
	_expect(main.active_work_intent.get("cell") == TARGET, "O toque direto captura a célula prevista.")
	_aim(SECONDARY)
	_expect(main.controls_device == Bindings.TOUCH and main._farm_work_feedback.get("cell") == TARGET,
		"Mover o mouse durante o gesto de toque preserva a célula capturada.")
	await driver.advance(0.8)
	_expect(game.plot_status(TARGET).planted and game.count("seed") == 7 and game.plots.size() == 1, "O toque planta uma semente na célula anunciada.")
	_aim(SECONDARY)
	_expect(not main.pointer_work_point.is_finite(), "No modo de toque, mover o ponteiro não substitui a mira do próximo comando virtual.")

	await driver.tap_key(KEY_3)
	var remap := Bindings.change(main.preferences.controls, "use_tool", Bindings.KEYBOARD, 0, KEY_K)
	_expect(remap.ok and main._commit_controls(remap.bindings), "O comando do regador aceita remapeamento.")
	main.facing = Vector2.UP
	driver.step()
	_expect("Seco" in _hint() and "K regar" in _hint(), "O nabo seco apresenta a tecla configurada.")
	await driver.tap_key(KEY_K)
	_expect(main.active_work_intent.get("cell") == TARGET, "A tecla remapeada captura o alvo direcional.")
	await driver.advance(0.8)
	_expect(game.plot_status(TARGET).watered and "Regado" in _hint() and "dias de rega" in _hint(), "A dica mantém fase e rega visíveis após o contato.")
	# Lock natural regeneration while measuring refusal costs. The UI clock
	# advances independently from the fixed gameplay driver.
	game.action_rest = 30.0
	energy = game.energy
	await driver.tap_key(KEY_K)
	await driver.advance(0.8)
	main.ui._process(4.6)
	_expect(is_equal_approx(game.energy, energy) and not main.ui.toast_label.visible and "Regado" in _hint(), "A segunda rega preserva energia, e o estado segue consultável após o aviso.")

	# Use a rainy day with soil not manually watered to exercise effective moisture.
	game.day = 4
	game.plots["13,19"].watered = false
	driver.step()
	_expect("Regado" in _hint() and not game.plot_status(TARGET).watered, "Chuva aparece como umidade efetiva sem exigir rega manual.")
	_aim(SECONDARY)
	_expect(main._farm_work_feedback.get("cell") == SECONDARY, "Mover o mouse em modo teclado destaca o alvo apontado.")
	_button(JOY_BUTTON_RIGHT_STICK)
	driver.step()
	_expect(main.controls_device == Bindings.CONTROLLER and main._farm_work_feedback.get("cell") == TARGET,
		"Passar ao controle limpa a mira anterior e destaca o alvo direcional.")
	_aim(SECONDARY)
	_expect(main._farm_work_feedback.get("cell") == TARGET and "X / Quadrado" in main.gameplay_prompt("use_tool"),
		"No controle, mover o mouse não troca a célula indicada.")
	_button(JOY_BUTTON_X)
	_expect(main.active_work_intent.get("cell") == main._farm_work_feedback.get("cell"), "O controle atinge a célula anunciada antes do comando.")
	await driver.advance(0.8)
	_expect(is_equal_approx(game.energy, energy) and not game.plot_status(TARGET).watered, "Regar um nabo já molhado pela chuva não cobra nem altera a rega manual.")
	await driver.mouse_click_world(Grid.center(SECONDARY))
	_expect(main.controls_device == Bindings.KEYBOARD and main.active_work_intent.get("cell") == SECONDARY,
		"Um clique físico depois do controle volta ao modo teclado e usa a célula apontada.")
	await driver.advance(0.8)
	_expect(is_equal_approx(game.energy, energy) and not game.plot_status(SECONDARY).tilled,
		"Voltar ao mouse preserva a recusa e o custo da célula apontada.")
	_button(JOY_BUTTON_RIGHT_STICK)
	main.facing = Vector2.UP
	game.sleep_day()
	driver.step()
	_expect("Seco" in _hint() and game.plot_status(TARGET).days_remaining == 1, "O dia seguinte reflete o crescimento e a terra seca.")
	_button(JOY_BUTTON_X)
	await driver.advance(0.8)
	game.sleep_day()
	driver.step()
	_expect("Pronto" in _hint() and "colher" in _hint(), "Ao amadurecer, a planta pede interação com o comando do dispositivo.")
	await driver.tap_key(KEY_4)
	game.action_rest = 30.0
	energy = game.energy
	await driver.mouse_click_world(Grid.center(TARGET))
	await driver.advance(0.8)
	_expect(game.plot_status(TARGET).ready and is_equal_approx(energy, game.energy), "A picareta preserva o nabo maduro e a energia.")
	var harvested: int = game.count("turnip")
	await driver.tap_key(KEY_E)
	await driver.advance(0.35)
	_expect(game.count("turnip") > harvested and not game.plot_status(TARGET).planted, "A colheita pelo teclado recolhe o nabo na mesma célula.")
	await _restore_empty_soil()
	game.player_pos = FARM_FEET
	_expect(game.save_game() and game.load_game() and game.count("seed") == 7 and not game.plot_status(TARGET).planted, "Recarga preserva cultivo, semente e colheita.")

func _restore_empty_soil() -> void:
	await driver.tap_key(KEY_4)
	_aim(TARGET)
	var key := "%d,%d" % [TARGET.x, TARGET.y]
	_expect(main.mining_target_cell_snapshot().get("tint") == Color("b9d990"), "A borda verde da picareta identifica a terra que ela pode desfazer.")
	_expect("desfazer canteiro" in _hint(), "O quadrado arado explica a ação da picareta antes do golpe.")
	# An occupied cell and lack of energy must leave the same plot intact.
	game.farm_sprinklers[key] = "sprinkler_cross"
	driver.step()
	_expect(main.mining_target_cell_snapshot().get("tint") != Color("b9d990"), "O aspersor não marca o quadrado de verde.")
	await driver.mouse_click_world(Grid.center(TARGET))
	await driver.advance(0.8)
	_expect(game.plots.has(key) and game.farm_sprinklers.get(key) == "sprinkler_cross", "A picareta preserva o aspersor e o solo sob ele.")
	game.farm_sprinklers.erase(key)
	var available_energy: float = game.energy
	game.energy = 1.0
	game.action_rest = 30.0
	driver.step()
	_expect(main.mining_target_cell_snapshot().get("tint") != Color("b9d990"), "Sem energia, a mira da picareta não promete desfazer a terra.")
	await driver.mouse_click_world(Grid.center(TARGET))
	await driver.advance(0.8)
	_expect(game.plots.has(key) and is_equal_approx(game.energy, 1.0), "Sem energia, o golpe deixa o canteiro inteiro.")
	game.energy = available_energy
	game.action_rest = 30.0
	main.ui._process(4.6)
	_aim(TARGET)
	var energy: float = game.energy
	await _capture_ground("canteiro-antes")
	await driver.mouse_click_world(Grid.center(TARGET))
	_expect(main.active_work_intent.get("cell") == TARGET and game.plot_status(TARGET).tilled, "O solo continua preparado durante a antecipação da picareta.")
	_aim(SECONDARY)
	await driver.advance(0.8)
	print("PICARETA solo=%s arado_após=%s energia=%.1f→%.1f" % [TARGET, game.plot_status(TARGET).tilled, energy, game.energy])
	await _capture_ground("canteiro-depois")
	_expect(not game.plots.has(key) and is_equal_approx(game.energy, energy - 4.0), "No contato, a picareta desfaz um único canteiro vazio e desconta quatro de energia.")
	energy = game.energy
	game.action_rest = 30.0
	await driver.mouse_click_world(Grid.center(TARGET))
	await driver.advance(0.8)
	_expect(not game.plots.has(key) and is_equal_approx(energy, game.energy), "A repetição em terra crua conserva a energia.")
	_expect(game.save_game() and game.load_game() and not game.plots.has(key), "O solo recuperado continua livre ao carregar a fazenda.")

func _capture_ground(filename: String) -> void:
	var folder := OS.get_environment("LUNAVALE_FIELD_CAPTURE")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	main.queue_redraw()
	await RenderingServer.frame_post_draw
	_expect(root.get_texture().get_image().save_png(folder.path_join(filename + ".png")) == OK, "Captura do terreno " + filename)

func _protected_ground() -> void:
	main.set_region("farm", YARD_FEET, false)
	await driver.advance(0.25)
	await driver.tap_key(KEY_1)
	_aim(PROTECTED)
	_expect(main._farm_work_feedback.get("cell") == PROTECTED and "Solo protegido" in _hint(), "Pátio revela a célula protegida e indica terra livre.")
	game.action_rest = 30.0
	var energy: float = game.energy
	var plots: Dictionary = game.plots.duplicate(true)
	await driver.mouse_click_world(Grid.center(PROTECTED))
	await driver.advance(0.8)
	_expect("Solo protegido" in main.ui.toast_label.text and plots == game.plots and is_equal_approx(game.energy, energy), "A recusa no pátio mantém os recursos e explica a restrição.")
	# An old layout can leave a plot under a newly authored walkway.
	var protected_key := "%d,%d" % [PROTECTED.x, PROTECTED.y]
	game.plots[protected_key] = game._empty_plot(true)
	await driver.tap_key(KEY_4)
	await driver.mouse_click_world(Grid.center(PROTECTED))
	await driver.advance(0.8)
	_expect(game.plots.has(protected_key) and is_equal_approx(game.energy, energy), "O golpe no piso do pátio preserva inclusive um canteiro antigo embaixo do piso.")
	game.plots.erase(protected_key)
	await driver.tap_key(KEY_1)
	main.set_region("town", Vector2(800, 800), false)
	await driver.advance(0.25)
	await driver.tap_key(KEY_K)
	await driver.advance(0.8)
	_expect("terra livre na fazenda" in main.ui.toast_label.text and plots == game.plots and is_equal_approx(game.energy, energy), "Fora da fazenda o gesto ainda acontece, com motivo local e sem efeito no solo.")

