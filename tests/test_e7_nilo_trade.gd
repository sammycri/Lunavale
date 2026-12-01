extends SceneTree
## Drives the distribution shop through the exact buy/sell sequence and origin checks.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Bindings := preload("res://scripts/control_bindings.gd")
const Farmstead := preload("res://scripts/e3_farmstead.gd")
const OFFER := "4 × Semente de nabo — 48 ouros"

var scene: Node
var game: Node
var driver: RefCounted
var checks := 0
var failures: Array[String] = []
var captures := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_NILO_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use um perfil descartável para testar o balcão de Nilo.")
		quit(2)
		return
	captures = OS.get_environment("LUNAVALE_E7_NILO_CAPTURE") if DisplayServer.get_name() != "headless" else ""
	var emulation := Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch = false
	game = root.get_node("Game")
	scene = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_nilo_%d" % OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	driver = Driver.new(scene)
	if not await _flow():
		failures.append("O percurso de comércio foi interrompido.")
	failures.append_array(driver.failures)
	driver.release_all()
	Input.emulate_mouse_from_touch = emulation
	var teardown := await Shutdown.shutdown(self, scene)
	_check(teardown.released, "A distribuição encerra depois da rota.")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações do balcão de Nilo, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures.append(description)

func _button(prefix: String) -> Button:
	for button: Button in scene.ui.panel.find_children("*", "Button", true, false):
		if button.text.begins_with(prefix):
			return button
	return null

func _has_text(text: String) -> bool:
	for label: Label in scene.ui.panel.find_children("*", "Label", true, false):
		if text in label.text:
			return true
	return false

func _touch(button: Button) -> bool:
	if not is_instance_valid(button) or button.disabled:
		return false
	var at := root.get_final_transform() * button.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 1
		event.position = at
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		var mouse := InputEventMouseButton.new()
		mouse.device = InputEvent.DEVICE_ID_EMULATION
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		mouse.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		mouse.position = at
		mouse.global_position = at
		Input.parse_input_event(mouse)
		Input.flush_buffered_events()
		await driver.settle(1)
	await driver.settle(4)
	return true

func _pad(button: int) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await driver.settle(1)
	await driver.settle(4)

func _focus_is(prefix: String) -> bool:
	var focused := root.gui_get_focus_owner() as Button
	return focused != null and focused.text.begins_with(prefix)

func _state(ouros: int, sementes: int, point: String) -> void:
	_check(game.money == ouros and game.count("seed") == sementes,
		"%s → %d ouros, %d sementes." % [point, ouros, sementes])

func _capture(name: String) -> void:
	if captures.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(captures)
	RenderingServer.force_draw(true)
	var frame := root.get_texture().get_image()
	_check(frame != null and frame.save_png(captures.path_join(name + ".png")) == OK, "Captura " + name)

func _door(target: String) -> Dictionary:
	for portal: Dictionary in scene.world.portals:
		if portal.get("target") == target:
			return portal
	return {}

func _flow() -> bool:
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	game.minutes = 600
	if not await driver.travel("town") or not await driver.cross_portal(_door("nilo_shop")) \
			or not await driver.approach_npc("nilo"):
		return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ver mercadorias e serviços"):
		return false
	_state(140, 0, "Chegada")
	_check(_has_text("Saldo: 140 ouros"), "A loja apresenta o saldo inicial.")
	if not await driver.activate_button(OFFER):
		return false
	_state(140, 0, "Revisão antes de comprar")
	_check(_has_text("Total: 48 ouros"), "O preço do lote é visível antes de confirmar.")
	_capture("01-antes-de-comprar")
	var remap := Bindings.change(scene.preferences.controls, "pause", Bindings.KEYBOARD, 0, KEY_K)
	_check(remap.ok and scene._commit_controls(remap.bindings), "O comando de voltar foi remapeado para K.")
	await driver.tap_key(KEY_K)
	await driver.settle(4)
	_state(140, 0, "Compra cancelada")
	_check(_focus_is(OFFER), "Voltar da compra restaura o foco na oferta escolhida.")
	await _pad(JOY_BUTTON_A)
	if not await driver.activate_button("Confirmar compra"):
		return false
	_state(92, 4, "Primeira compra")
	_check(_has_text("Compra guardada na mochila.") and not scene.ui.toast_label.visible, "O recibo de compra fica dentro da loja.")
	if not await driver.activate_button(OFFER) or not await driver.activate_button("Confirmar compra"):
		return false
	_state(44, 8, "Segunda compra")
	if root.size != Vector2i(640, 360):
		root.size = Vector2i(640, 360)
		root.content_scale_size = Vector2i(640, 360)
	await driver.settle(5)
	var sold_out := _button(OFFER)
	_check(root.size == Vector2i(640, 360), "A rodada de venda usa janela pequena.")
	_check(sold_out != null and sold_out.disabled and _has_text("Faltam 4 ouros."),
		"A oferta conserva o preço visível e explica por que falta saldo.")
	if sold_out == null:
		return false
	await driver.mouse_click(root.get_final_transform() * sold_out.get_global_rect().get_center())
	_state(44, 8, "Oferta indisponível")
	_capture("02-saldo-insuficiente")
	if not await _touch(_button("Vender produtos")) or scene.ui.screen_id != "inventory":
		return driver.fail("O toque não abriu o modo de venda.")
	_check(_has_text("Venda para Nilo") and _button("Voltar ao balcão") != null,
		"A Mochila identifica o vendedor e oferece o retorno ao balcão.")
	var seed_slot: Button = null
	for item_button: Button in scene.ui.inventory_view.item_buttons:
		if item_button.get_meta("item_id") == "seed":
			seed_slot = item_button
			break
	if not await _touch(seed_slot):
		return false
	var amount: SpinBox = scene.ui.inventory_view.amount
	if amount == null:
		return driver.fail("O seletor de quantidade não está disponível.")
	amount.value = 2
	if not await _touch(_button("Vender 2")):
		return false
	_check(_has_text("Total: 16 ouros"), "O total para duas unidades aparece na revisão.")
	if not await _touch(_button("Cancelar")):
		return false
	_state(44, 8, "Venda cancelada")
	_check(scene.ui.inventory_view.selected_id == "seed", "Cancelar preserva a seleção de sementes.")
	if not await _touch(_button("Vender 1")):
		return false
	_check(_has_text("Total: 8 ouros"), "A revisão repete a quantidade e o preço da venda unitária.")
	_check(not _has_text("Compra guardada na mochila.") and not scene.ui.toast_label.visible, "A revisão de venda limpa o aviso da compra anterior.")
	_capture("03-revisao-da-venda")
	if not await _touch(_button("Confirmar venda")):
		return false
	_state(52, 7, "Venda confirmada")
	_check(_has_text("Venda concluída") and not scene.ui.toast_label.visible, "O recibo de venda fica na Mochila.")
	_capture("04-recibo-na-mochila")
	_check(game.load_game(), "A transação de balcão gravou um progresso válido.")
	_state(52, 7, "Recarga")
	if not await _touch(_button("Voltar ao balcão")):
		return false
	_check(_focus_is("Vender produtos"), "Retomar o balcão restaura o foco em Vender produtos.")
	_check(_has_text("Saldo: 52 ouros") and _button(OFFER) != null and not _button(OFFER).disabled,
		"A oferta volta a ficar disponível quando o saldo sobe.")
	_capture("05-balcao-restaurado")
	if not await driver.activate_button("Vender produtos"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	await driver.settle(4)
	_check(scene.ui.screen_id != "inventory" and _focus_is("Vender produtos"),
		"Esc na Mochila do balcão volta à loja e à ação de venda.")
	_state(52, 7, "Retorno com Esc")
	game.inventory["seed"] = 1_000_000_000
	_check("pilha" in game.purchase_block_reason("seed", 4, 48) and not game.buy("seed", 4, 48),
		"A mesma validação explica a lotação e impede comprar além da capacidade.")
	_state(52, 1_000_000_000, "Capacidade máxima")
	game.inventory["seed"] = 7
	if not await driver.activate_button("Até logo") or not await driver.cross_portal(_door("town")) \
			or not await driver.travel("farm") or not await driver.walk_to(Farmstead.SHIPPING_APPROACH):
		return false
	await driver.tap_key(KEY_E)
	_check(scene.ui.screen_id == "inventory" and _has_text("Caixa de venda") and _button("Voltar ao balcão") == null,
		"A caixa física continua com a sua própria origem.")
	await driver.tap_key(KEY_K)
	_check(not scene.ui.modal and scene.world.region == "farm", "Voltar da caixa fecha para o mundo.")
	return true

