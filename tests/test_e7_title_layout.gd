extends SceneTree
## Front end layout and focus on the actual Godot controls, including touch-safe margins.
const Title := preload("res://scripts/valley_title_screen.gd")
var failures := PackedStringArray()
var checks := 0
var last_action := ""

func _initialize() -> void:
	run.call_deferred()

func expect(condition: bool, why: String) -> void:
	checks += 1
	if not condition:
		failures.append(why)
		push_error(why)

func record(action: String) -> void:
	last_action = action

func run() -> void:
	var host := Control.new()
	root.add_child(host)
	var title := Title.new()
	host.add_child(title)
	var callbacks := {}
	for key: String in ["continue", "new_game", "settings", "help", "quit", "replay"]:
		callbacks[key] = record.bind(key)
	for dimensions: Vector2 in [Vector2(480, 270), Vector2(640, 360), Vector2(960, 540), Vector2(1280, 540)]:
		host.size = dimensions
		for has_save: bool in [false, true]:
			for large: bool in [false, true]:
				var insets := Vector4(16, 8, 30, 8)
				title.configure({"has_save": has_save, "reduced_motion": true, "large_text": large, "touch": true, "safe_insets": insets}, callbacks)
				await process_frame
				await process_frame
				var safe := Rect2(Vector2(insets.x, insets.y), dimensions - Vector2(insets.x + insets.z, insets.y + insets.w)).grow(1)
				var buttons := title.find_children("*", "Button", false, false)
				var previous: Array[Rect2] = []
				var prefix := "%s save=%s grande=%s" % [dimensions, has_save, large]
				expect(buttons.size() == (6 if has_save else 5), "Todas as ações são acessíveis " + prefix)
				for item: Button in buttons:
					var box := item.get_rect()
					expect(safe.encloses(box), "Ação dentro da área segura " + item.name + " " + prefix)
					for occupied in previous:
						expect(not occupied.intersects(box), "Botões separados " + item.name + " " + prefix)
					previous.append(box)
				var first: Button = title.find_child("Action_continue" if has_save else "Action_new_game", false, false)
				expect(root.gui_get_focus_owner() == first, "Foco inicial " + prefix)
				expect(not title.is_processing(), "Preferência de movimento reduzido " + prefix)
				expect(not title._subtitle.get_rect().intersects(title._logo.get_rect()), "Legenda e marca separadas " + prefix)
				for item: Button in buttons:
					expect(not item.get_rect().intersects(title._subtitle.get_rect()), "Legenda e botões separados " + prefix)
					if item.disabled:
						continue
					expect(item.get_node(item.focus_next) != null and item.get_node(item.focus_previous) != null, "Navegação por foco " + prefix)
				last_action = ""
				Input.parse_input_event(key_event(KEY_ENTER, true))
				Input.flush_buffered_events()
				await process_frame
				Input.parse_input_event(key_event(KEY_ENTER, false))
				Input.flush_buffered_events()
				await process_frame
				expect(last_action == ("continue" if has_save else "new_game"), "Enter aciona a escolha focada " + prefix)
	title.configure({}, callbacks)
	await process_frame
	expect(title.is_processing() and title._landscape != null and title._logo.texture != null, "O título animado carrega a paisagem e a marca.")
	host.queue_free()
	await process_frame
	print("%s: %d verificações da tela inicial, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func key_event(code: Key, pressed: bool) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	return event
