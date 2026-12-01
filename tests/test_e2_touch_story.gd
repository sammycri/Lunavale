extends "res://tests/test_e2_opening_story.gd"
## Repeat the integrated E2 route with real ScreenTouch and ScreenDrag events.

class TouchRoute extends "res://tests/real_input_driver.gd":
	const STICK_FINGER := 4
	const BUTTON_FINGER := 1
	var _stick_down := false
	var _stick_point := Vector2.ZERO
	var _stick_direction := Vector2.ZERO

	func steer(direction: Vector2) -> void:
		var discrete := Vector2(signf(direction.x) if absf(direction.x) > 0.15 else 0.0,
			signf(direction.y) if absf(direction.y) > 0.15 else 0.0).normalized()
		if discrete == Vector2.ZERO:
			release_all()
			return
		var stick: Rect2 = main.touch_controls.control_rect("joystick")
		var local := stick.get_center() + discrete * (stick.size.x * 0.497)
		var coordinate: Vector2 = _screen(main.touch_controls.get_global_transform_with_canvas() * local)
		if not _stick_down:
			_stick_down = true
			_send_touch(STICK_FINGER,coordinate,true)
		elif discrete != _stick_direction:
			var drag := InputEventScreenDrag.new()
			drag.index = STICK_FINGER
			drag.position = coordinate
			drag.relative = coordinate - _stick_point
			Input.parse_input_event(drag)
			Input.flush_buffered_events()
			event_count += 1
		_stick_point = coordinate
		_stick_direction = discrete

	func release_all() -> void:
		if not _stick_down:
			return
		_stick_down = false
		_stick_direction = Vector2.ZERO
		_send_touch(STICK_FINGER,_stick_point,false)

	func activate_button(prefix: String) -> bool:
		await settle()
		if prefix.begins_with("Abrir a porta") and not await skip_opening_film():
			return false
		if not is_instance_valid(main.ui.panel):
			return fail("No modal for touch button: " + prefix)
		for button: Button in main.ui.panel.find_children("*","Button",true,false):
			if button.is_visible_in_tree() and not button.disabled and button.text.begins_with(prefix):
				await mouse_click(_screen(button.get_global_rect().get_center()))
				return true
		return fail("No visible touch button: " + prefix)

	func tap_key(key: int) -> void:
		if key >= KEY_1 and key <= KEY_7:
			var slot := key - KEY_1
			if main.tool == slot:
				return
			var tool_button: Button = main.ui.tools_row.get_child(slot)
			await mouse_click(_screen(tool_button.get_global_rect().get_center()))
			if main.tool != slot:
				fail("Touch toolbar did not select slot " + str(slot))
			return
		if key == KEY_ESCAPE and main.ui.modal:
			var close: Button = main.ui.panel.find_child("CloseScreen",true,false)
			if is_instance_valid(close):
				await mouse_click(_screen(close.get_global_rect().get_center()))
			else:
				fail("Touch close button is missing")
			return
		var control: String = {KEY_E:"interact",KEY_SPACE:"use_tool",KEY_ESCAPE:"pause"}.get(key,"")
		if control.is_empty():
			fail("Unexpected keyboard-only action in touch route " + str(key))
			return
		var widget: Rect2 = main.touch_controls.control_rect(control)
		if not widget.has_area() or not main.touch_controls.enabled():
			fail("The touch control is unavailable: " + control)
			return
		var point: Vector2 = main.touch_controls.get_global_transform_with_canvas() * widget.get_center()
		await mouse_click(_screen(point))

	func mouse_click(screen_position: Vector2, _button: int = MOUSE_BUTTON_LEFT) -> void:
		_send_touch(BUTTON_FINGER,screen_position,true)
		await settle(2)
		_send_touch(BUTTON_FINGER,screen_position,false)
		await settle(3)

	func _send_touch(finger: int, at: Vector2, pressed: bool) -> void:
		var event := InputEventScreenTouch.new()
		event.index = finger
		event.position = at
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		event_count += 1

	func _screen(logical: Vector2) -> Vector2:
		return tree.root.get_final_transform() * logical

func _route_driver(scene: Node) -> RefCounted:
	root.size = Vector2i(960,540)
	root.content_scale_size = Vector2i(960,540)
	Input.emulate_mouse_from_touch = true
	scene.change_preference("touch_controls","on")
	scene.touch_controls.configure({"safe_insets":Vector4(22,10,20,12)})
	scene._sync_safe_ui()
	print("E2 route uses native touch events with emulation and simulated safe insets.")
	return TouchRoute.new(scene)

func _select_named(driver: RefCounted, id: String) -> bool:
	return await _click_named(driver,id)
