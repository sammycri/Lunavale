extends "res://scripts/main.gd"
## Optional test-only observer. Each override delegates exactly once to the
## production callback; it never handles input or invokes gameplay itself.
var trace_sink: Callable

func _input(event: InputEvent) -> void:
	_record("main_input_before",event)
	super._input(event)
	_record("main_input_after",event)

func _unhandled_input(event: InputEvent) -> void:
	_record("main_unhandled_before",event)
	super._unhandled_input(event)
	_record("main_unhandled_after",event)

func _record(stage: String, event: InputEvent) -> void:
	if trace_sink.is_valid() and (event is InputEventAction or event is InputEventScreenTouch or event is InputEventMouseButton):
		trace_sink.call(stage,event)
