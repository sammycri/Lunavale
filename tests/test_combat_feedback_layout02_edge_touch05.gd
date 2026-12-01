extends "res://tests/test_combat_feedback_layout02_edge_touch04.gd"

class GuardedTouch extends "res://scripts/touch_controls.gd":
	func suppresses_emulated_mouse(event: InputEvent) -> bool:
		if super.suppresses_emulated_mouse(event):
			return true
		# Godot can synthesize MouseDown before the originating ScreenTouch.
		# A press over an active virtual control belongs to that control.
		return event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION \
			and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and captures_screen_position(event.position)

func setup() -> bool:
	if not await super.setup():
		return false
	var former: Control = main.touch_controls
	var layer := former.get_parent()
	layer.remove_child(former)
	former.queue_free()
	var adapter := GuardedTouch.new()
	adapter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.touch_controls = adapter
	layer.add_child(adapter)
	adapter.configure({"mode": "off"})
	adapter.set_gameplay_active(main.started and not main.ui.modal)
	adapter.resized.connect(main._sync_safe_ui)
	main._sync_safe_ui()
	return true
