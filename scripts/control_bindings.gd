extends RefCounted
## Gameplay mappings are distinct from fixed menu navigation and virtual touch actions.
enum { KEYBOARD, CONTROLLER, TOUCH }

const LABELS := {
	"move_up": "Mover para cima",
	"move_down": "Mover para baixo",
	"move_left": "Mover para a esquerda",
	"move_right": "Mover para a direita",
	"run": "Correr",
	"dash": "Esquivar",
	"interact": "Interagir",
	"use_tool": "Usar ferramenta",
	"next_tool": "Percorrer atalhos",
	"inventory": "Abrir mochila",
	"seed_menu": "Escolher sementes",
	"journal": "Abrir diário",
	"map": "Abrir mapa",
	"pause": "Pausar",
	"eat": "Comer ensopado",
	"hotbar_1": "Atalho 1",
	"hotbar_2": "Atalho 2",
	"hotbar_3": "Atalho 3",
	"hotbar_4": "Atalho 4",
	"hotbar_5": "Atalho 5",
	"hotbar_6": "Atalho 6",
	"hotbar_7": "Atalho 7",
}
const KEY_DEFAULTS := {
	"move_up":[KEY_W, KEY_UP], "move_down":[KEY_S, KEY_DOWN],
	"move_left":[KEY_A, KEY_LEFT], "move_right":[KEY_D, KEY_RIGHT],
	"run":[KEY_SHIFT], "dash":[KEY_CTRL], "interact":[KEY_E], "use_tool":[KEY_SPACE],
	"next_tool":[KEY_TAB], "inventory":[KEY_I], "seed_menu":[KEY_C],
	"journal":[KEY_J], "map":[KEY_M], "pause":[KEY_ESCAPE], "eat":[KEY_Q],
	"hotbar_1":[KEY_1], "hotbar_2":[KEY_2], "hotbar_3":[KEY_3], "hotbar_4":[KEY_4],
	"hotbar_5":[KEY_5], "hotbar_6":[KEY_6], "hotbar_7":[KEY_7],
}
const BUTTON_DEFAULTS := {
	"run":JOY_BUTTON_LEFT_STICK, "dash":JOY_BUTTON_B, "interact":JOY_BUTTON_A,
	"use_tool":JOY_BUTTON_X, "next_tool":JOY_BUTTON_RIGHT_SHOULDER, "inventory":JOY_BUTTON_Y,
	"journal":JOY_BUTTON_BACK, "pause":JOY_BUTTON_START, "eat":JOY_BUTTON_LEFT_SHOULDER,
}
const STICK := {
	"move_up":[JOY_AXIS_LEFT_Y, -1.0], "move_down":[JOY_AXIS_LEFT_Y, 1.0],
	"move_left":[JOY_AXIS_LEFT_X, -1.0], "move_right":[JOY_AXIS_LEFT_X, 1.0],
}
const TOUCH_LABELS := {
	"move_up":"Analógico na tela", "run":"Segure Correr", "dash":"Esquiva",
	"interact":"Interagir", "use_tool":"Usar", "next_tool":"Toque na barra inferior",
	"inventory":"Mochila", "seed_menu":"Mochila → Sementes", "journal":"Diário",
	"map":"Pausa → Mapa", "pause":"Pausa", "eat":"Mochila → Ensopado",
}
const MOUSE_LABELS := {"interact":"Botão direito", "use_tool":"Clique esquerdo", "next_tool":"Roda"}
const FIXED_MENU_BUTTONS := {
	"ui_accept":JOY_BUTTON_A, "ui_cancel":JOY_BUTTON_B,
	"ui_up":JOY_BUTTON_DPAD_UP, "ui_down":JOY_BUTTON_DPAD_DOWN,
	"ui_left":JOY_BUTTON_DPAD_LEFT, "ui_right":JOY_BUTTON_DPAD_RIGHT,
}
const KEY_NAMES := {
	KEY_UP:"Seta ↑", KEY_DOWN:"Seta ↓", KEY_LEFT:"Seta ←", KEY_RIGHT:"Seta →",
	KEY_ESCAPE:"Esc", KEY_SPACE:"Espaço", KEY_SHIFT:"Shift", KEY_CTRL:"Ctrl", KEY_ALT:"Alt",
	KEY_BACKSPACE:"Backspace", KEY_ENTER:"Enter", KEY_TAB:"Tab",
}
const BUTTON_NAMES := {
	JOY_BUTTON_A:"A / Cruz", JOY_BUTTON_B:"B / Círculo", JOY_BUTTON_X:"X / Quadrado", JOY_BUTTON_Y:"Y / Triângulo",
	JOY_BUTTON_LEFT_STICK:"L3", JOY_BUTTON_RIGHT_STICK:"R3",
	JOY_BUTTON_LEFT_SHOULDER:"LB / L1", JOY_BUTTON_RIGHT_SHOULDER:"RB / R1",
	JOY_BUTTON_BACK:"Select / View", JOY_BUTTON_START:"Start / Menu",
	JOY_BUTTON_DPAD_UP:"Direcional ↑", JOY_BUTTON_DPAD_DOWN:"Direcional ↓",
	JOY_BUTTON_DPAD_LEFT:"Direcional ←", JOY_BUTTON_DPAD_RIGHT:"Direcional →",
}

static func keys(bindings: Dictionary, action: String) -> Array:
	return bindings.get("keys", {}).get(action, KEY_DEFAULTS[action])

static func button(bindings: Dictionary, action: String) -> int:
	return int(bindings.get("buttons", {}).get(action, BUTTON_DEFAULTS.get(action, -1)))

static func hotbar_slot(event: InputEvent) -> int:
	if (event is InputEventKey or event is InputEventJoypadButton) and event.is_pressed():
		for slot in range(7):
			if event.is_action_pressed("hotbar_%d" % (slot + 1)):
				return slot
	return -1

static func code_name(device: int, code: int) -> String:
	if code < 0:
		return "Sem botão"
	if device == CONTROLLER:
		return str(BUTTON_NAMES.get(code, "Botão %d" % (code + 1)))
	if KEY_NAMES.has(code):
		return KEY_NAMES[code]
	var key := code as Key
	if OS.has_feature("pc") and not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		var logical := DisplayServer.keyboard_get_keycode_from_physical(key)
		if logical != KEY_NONE:
			key = logical
	return OS.get_keycode_string(key)

static func prompt(bindings: Dictionary, action: String, device: int) -> String:
	if device == TOUCH:
		return TOUCH_LABELS.get(action, LABELS[action])
	if device == CONTROLLER:
		if STICK.has(action):
			return "Analógico esquerdo"
		var assigned := button(bindings, action)
		if assigned >= 0:
			return code_name(CONTROLLER, assigned)
		return {"map":"Pausa → Mapa", "seed_menu":"Mochila → Sementes"}.get(action, "Percorra a barra")
	return code_name(KEYBOARD, keys(bindings, action)[0])

static func change(bindings: Dictionary, action: String, device: int, slot: int, code: int) -> Dictionary:
	if not LABELS.has(action):
		return {"ok":false, "message":"Comando indisponível."}
	var updated := bindings.duplicate(true)
	if device == KEYBOARD and slot >= 0 and slot < KEY_DEFAULTS[action].size() and _valid_key(code):
		var keyboard: Dictionary = updated.get("keys", {})
		var assigned := keys(bindings, action).duplicate()
		assigned[slot] = code
		keyboard[action] = assigned
		updated["keys"] = keyboard
	elif device == CONTROLLER and not STICK.has(action) and code >= 0 and code < JOY_BUTTON_MAX:
		var controller: Dictionary = updated.get("buttons", {})
		controller[action] = code
		updated["buttons"] = controller
	else:
		return {"ok":false, "message":"Este comando não aceita essa entrada."}
	var conflict := _conflict(updated, device, action)
	if not conflict.is_empty():
		return {"ok":false, "message":"%s já está em uso em %s." % [code_name(device, code), LABELS[conflict]]}
	return {"ok":true, "bindings":updated}

static func sanitize(raw: Variant) -> Dictionary:
	if not raw is Dictionary:
		return {}
	var cleaned := {"keys":{}, "buttons":{}}
	var keyboard: Variant = raw.get("keys")
	var controller: Variant = raw.get("buttons")
	for action: String in LABELS:
		if keyboard is Dictionary:
			var codes: Variant = keyboard.get(action)
			if codes is Array and codes.size() == KEY_DEFAULTS[action].size() and codes.all(_valid_key):
				cleaned.keys[action] = codes.duplicate()
		if controller is Dictionary and not STICK.has(action):
			var code: Variant = controller.get(action)
			if code is int and code >= 0 and code < JOY_BUTTON_MAX:
				cleaned.buttons[action] = code
	if not _conflict(cleaned, KEYBOARD).is_empty():
		cleaned.keys.clear()
	if not _conflict(cleaned, CONTROLLER).is_empty():
		cleaned.buttons.clear()
	return {} if cleaned.keys.is_empty() and cleaned.buttons.is_empty() else cleaned

static func _valid_key(code: Variant) -> bool:
	return code is int and code > KEY_NONE and code != KEY_UNKNOWN and not OS.get_keycode_string(code as Key).is_empty()

static func _conflict(bindings: Dictionary, device: int, changed_action: String = "") -> String:
	var owners := {}
	var actions := LABELS.keys()
	if not changed_action.is_empty():
		actions.erase(changed_action)
		actions.append(changed_action)
	for action: String in actions:
		var codes: Array = keys(bindings, action) if device == KEYBOARD else [button(bindings, action)]
		for code: int in codes:
			if code < 0:
				continue
			if owners.has(code):
				return owners[code]
			owners[code] = action
	return ""

static func apply(bindings: Dictionary) -> void:
	for action: String in LABELS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for code: int in keys(bindings, action):
			var event := InputEventKey.new()
			event.physical_keycode = code as Key
			InputMap.action_add_event(action, event)
		var assigned := button(bindings, action)
		if assigned >= 0:
			InputMap.action_add_event(action, _button_event(assigned))
		if STICK.has(action):
			InputMap.action_set_deadzone(action, 0.18)
			var axis := InputEventJoypadMotion.new()
			axis.axis = STICK[action][0]
			axis.axis_value = STICK[action][1]
			InputMap.action_add_event(action, axis)
	for action: String in FIXED_MENU_BUTTONS:
		var event := _button_event(FIXED_MENU_BUTTONS[action])
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

static func _button_event(code: int) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = code as JoyButton
	return event
