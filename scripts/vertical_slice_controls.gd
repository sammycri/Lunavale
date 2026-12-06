extends VBoxContainer

const UI := preload("res://scripts/ui_components.gd")
const Bindings := preload("res://scripts/control_bindings.gd")
const Art := preload("res://scripts/interface/atelier.gd")
var crafted_ui:=false

const DEVICES := ["Teclado e mouse", "Controle", "Toque"]

var _tabs := ButtonGroup.new()
var _bindings: Dictionary
var _commit: Callable
var _device: int
var _scroll: ScrollContainer
var _rows: VBoxContainer
var _status: Label
var _accept: Button
var _cancel: Button
var _reset: Button
var _origin: Button
var _action := ""
var _slot := 0
var _proposal: Dictionary = {}
var _reviewing := false

func configure(device: int, bindings: Dictionary = {}, commit: Callable = Callable(), back: Callable = Callable()) -> void:
	_bindings = bindings.duplicate(true)
	_commit = commit
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 7)
	var tabs := UI.horizontal(self, 6)
	for index in DEVICES.size():
		var tab := UI.action(DEVICES[index], _select.bind(index), Vector2(0, 38))
		tab.name = "ControlDevice%d" % index
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.button_group = _tabs
		tab.button_pressed = index == device
		if crafted_ui:
			tab.icon=Art.emblem([&"keyboard",&"gamepad",&"phone"][index],true)
			tab.add_theme_constant_override("icon_max_width",20)
		tabs.add_child(tab)
	_scroll = UI.scroll(self)
	if crafted_ui:
		var backing:=PanelContainer.new()
		backing.size_flags_horizontal=SIZE_EXPAND_FILL
		backing.add_theme_stylebox_override("panel",Art.frame(&"paper",9))
		_scroll.add_child(backing)
		_rows=UI.vertical(backing,2)
	else:
		_rows = UI.vertical(_scroll, 4)
	if _commit.is_valid():
		_status = UI.label("", 14, UI.INK, true)
		_status.name = "ControlsStatus"
		add_child(_status)
		var buttons := UI.horizontal(self, 8)
		_accept = UI.action("Aplicar", _apply)
		_accept.name = "ControlApply"
		_cancel = UI.action("Cancelar alteração", _cancel_change)
		_cancel.name = "ControlCancel"
		_reset = UI.action("Restaurar padrões", _confirm_reset)
		_reset.name = "ControlReset"
		for button: Button in [_accept, _cancel, _reset]:
			buttons.add_child(button)
		if back.is_valid():
			var return_button := UI.action("Voltar", back)
			return_button.name = "Action_back"
			buttons.add_child(return_button)
			return_button.call_deferred("grab_focus")
	_select(device)

func _select(index: int) -> void:
	_origin = null
	_finish("")
	_device = index
	_build_rows()
	if is_instance_valid(_reset):
		_reset.visible = _device != Bindings.TOUCH

func _build_rows() -> void:
	UI.clear(_rows)
	if not _commit.is_valid():
		_build_summary()
		return
	for action: String in Bindings.LABELS:
		if _device == Bindings.TOUCH and not Bindings.TOUCH_LABELS.has(action):
			continue
		if _device == Bindings.CONTROLLER and Bindings.STICK.has(action) and action != "move_up":
			continue
		var row := UI.horizontal(_rows, 9)
		var label: String = "Mover" if action == "move_up" and _device != Bindings.KEYBOARD else Bindings.LABELS[action]
		var name_label := UI.label(label, 15 if crafted_ui else 13, Art.CHARCOAL if crafted_ui else UI.MUTED, true)
		name_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		name_label.custom_minimum_size.x = 114
		row.add_child(name_label)
		if _device == Bindings.TOUCH or (_device == Bindings.CONTROLLER and Bindings.STICK.has(action)):
			var label_node := UI.label(Bindings.prompt(_bindings, action, _device), 15 if crafted_ui else 14, Art.CHARCOAL if crafted_ui else UI.INK, true)
			if action == "move_up":
				label_node.name = "ControlBinding0"
			row.add_child(label_node)
			continue
		var codes: Array = Bindings.keys(_bindings, action) if _device == Bindings.KEYBOARD else [Bindings.button(_bindings, action)]
		for slot in codes.size():
			var code: int = codes[slot]
			var caption := Bindings.code_name(_device, code) if code >= 0 else Bindings.prompt(_bindings, action, _device)
			var entry := UI.action(caption, Callable(), Vector2(94, 32))
			entry.name = "Binding_%s_%d" % [action, slot]
			entry.size_flags_horizontal = SIZE_EXPAND_FILL
			entry.tooltip_text = "Alterar %s" % label
			entry.accessibility_name="%s, comando %d, %s"%[label,slot+1,caption]
			if crafted_ui:entry.custom_minimum_size.x=64
			entry.pressed.connect(_capture.bind(entry, action, slot))
			row.add_child(entry)
			UI.keep_focus_visible(_scroll, entry)
		if _device == Bindings.KEYBOARD and Bindings.MOUSE_LABELS.has(action):
			row.add_child(UI.label(Bindings.MOUSE_LABELS[action], 13, Art.CHARCOAL if crafted_ui else UI.MUTED, true))

func _build_summary() -> void:
	var open := _prompt("next_tool")
	if _device == Bindings.KEYBOARD:
		var shortcuts: PackedStringArray = []
		for slot in range(1, 8):
			shortcuts.append(_prompt("hotbar_%d" % slot))
		open = "%s / %s / roda" % [" ".join(shortcuts), open]
	for entry: Array in [
		["Mover", _movement_summary()],
		["Correr / esquivar", "%s / %s" % [_prompt("run"), _prompt("dash")]],
		["Interagir", _prompt("interact") + (" ou botão direito" if _device == Bindings.KEYBOARD else "")],
		["Usar ferramenta", _prompt("use_tool") + (" ou clique esquerdo" if _device == Bindings.KEYBOARD else "")],
		["Trocar ferramenta", open],
		["Sementes / refeição", "%s / %s" % [_prompt("seed_menu"), _prompt("eat")]],
		["Mochila / diário", "%s / %s" % [_prompt("inventory"), _prompt("journal")]],
		["Mapa / pausa", "%s / %s" % [_prompt("map"), _prompt("pause")]],
	]:
		var row := UI.horizontal(_rows, 9)
		var label := UI.label(entry[0], 15 if crafted_ui else 13, Art.CHARCOAL if crafted_ui else UI.MUTED, true)
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		if crafted_ui:Art.emphasis(label)
		label.custom_minimum_size.x = 112
		row.add_child(label)
		var caption := UI.label(entry[1], 15 if crafted_ui else 14, Art.CHARCOAL if crafted_ui else UI.INK, true)
		if crafted_ui:
			row.custom_minimum_size.y=25
			caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			var rule:=ColorRect.new()
			rule.color=Color(Art.OXIDE,0.23)
			rule.custom_minimum_size.y=1
			rule.mouse_filter=Control.MOUSE_FILTER_IGNORE
			_rows.add_child(rule)
		if entry[0] == "Mover":
			caption.name = "ControlBinding0"
		row.add_child(caption)

func _prompt(action: String) -> String:
	return Bindings.prompt(_bindings, action, _device)

func _movement_summary() -> String:
	if _device != Bindings.KEYBOARD:
		return _prompt("move_up")
	var primary: PackedStringArray = []
	var secondary: PackedStringArray = []
	for action in ["move_up", "move_left", "move_down", "move_right"]:
		var keys := Bindings.keys(_bindings, action)
		primary.append(Bindings.code_name(_device, keys[0]))
		secondary.append(Bindings.code_name(_device, keys[1]))
	var first := "WASD" if "".join(primary) == "WASD" else " ".join(primary)
	var alternative := "setas" if secondary == PackedStringArray(["Seta ↑", "Seta ←", "Seta ↓", "Seta →"]) else " ".join(secondary)
	return "%s ou %s" % [first, alternative]

func _capture(origin: Button, action: String, slot: int) -> void:
	_origin = origin
	_action = action
	_slot = slot
	_reviewing = false
	_accept.hide()
	_cancel.show()
	_reset.hide()
	_status.text = "Pressione uma tecla. Esc cancela." if _device == Bindings.KEYBOARD else "Pressione um botão do controle para revisar a mudança."
	_status.show()
	set_process_input(true)

func _input(event: InputEvent) -> void:
	if _action.is_empty() or _reviewing or not is_visible_in_tree():
		return
	var code := -1
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_cancel_change()
			return
		if _device == Bindings.KEYBOARD:
			code = event.physical_keycode
	elif event is InputEventJoypadButton and event.pressed and _device == Bindings.CONTROLLER:
		code = event.button_index
	if code < 0 or (_device == Bindings.KEYBOARD and code == KEY_NONE):
		return
	get_viewport().set_input_as_handled()
	var requested := Bindings.change(_bindings, _action, _device, _slot, code)
	if not requested.ok:
		_finish(requested.message)
		return
	_review(requested.bindings, "%s → %s" % [Bindings.LABELS[_action], Bindings.code_name(_device, code)])

func _confirm_reset() -> void:
	_origin = _reset
	_review({}, "Restaurar os comandos padrão de teclado e controle?")

func _review(proposal: Dictionary, message: String) -> void:
	_proposal = proposal
	_reviewing = true
	set_process_input(false)
	_status.text = message
	_status.show()
	_reset.hide()
	_accept.show()
	_cancel.show()
	_accept.call_deferred("grab_focus")

func _apply() -> void:
	var focus_name := str(_origin.name) if is_instance_valid(_origin) else ""
	if not _commit.call(_proposal):
		_finish("Não foi possível guardar os controles.")
		return
	_bindings = _proposal.duplicate(true)
	_origin = null
	_finish("Controles atualizados.")
	_build_rows()
	if not focus_name.is_empty():
		var destination := _reset if focus_name == "ControlReset" else _rows.find_child(focus_name, true, false) as Button
		if destination:
			_restore_focus.call_deferred(destination)

func cancel_change() -> bool:
	if _action.is_empty() and not _reviewing:
		return false
	_cancel_change()
	return true

func _cancel_change() -> void:
	_finish("Alteração cancelada.")

func _finish(message: String) -> void:
	_action = ""
	_reviewing = false
	_proposal = {}
	set_process_input(false)
	if is_instance_valid(_status):
		_status.text = message
		_status.visible = not message.is_empty()
		_accept.hide()
		_cancel.hide()
		_reset.visible = _device != Bindings.TOUCH
	if is_instance_valid(_origin) and _origin.visible:
		_restore_focus.call_deferred(_origin)
	_origin = null

func _restore_focus(button: Button) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_instance_valid(button) or not button.is_visible_in_tree():
		return
	button.grab_focus()
	if _scroll.is_ancestor_of(button):
		UI.reveal_focus(_scroll, button)
