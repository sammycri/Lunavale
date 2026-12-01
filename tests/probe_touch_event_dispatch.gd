extends SceneTree
## Diagnostic only: reproduce backend reentrancy without Game or UI fixtures.
class Receiver extends Node:
	var records: Array[Dictionary]=[]
	var mode:="parse"
	func _input(event: InputEvent) -> void:
		if event is InputEventScreenTouch and event.pressed:
			get_viewport().set_input_as_handled()
			var action:=InputEventAction.new()
			action.action="dispatch_probe"
			action.pressed=true
			if mode=="parse":
				Input.parse_input_event(action)
				Input.flush_buffered_events()
			else:
				Input.action_press("dispatch_probe")
				get_viewport().push_input(action)
			get_viewport().set_input_as_handled()
		elif event is InputEventAction:
			records.append({"callback":"input","pressed":event.pressed})
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventAction: records.append({"callback":"unhandled","pressed":event.pressed})

func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	InputMap.add_action("dispatch_probe")
	var receiver:=Receiver.new()
	root.add_child(receiver)
	await process_frame
	var results: Array[Dictionary]=[]
	var standalone:=InputEventAction.new()
	standalone.action="dispatch_probe"
	standalone.pressed=true
	Input.parse_input_event(standalone)
	Input.flush_buffered_events()
	results.append({"method":"parse_outside_callback","callbacks":receiver.records.duplicate(true),"pressed":Input.is_action_pressed("dispatch_probe")})
	for mode: String in ["parse","viewport"]:
		Input.action_release("dispatch_probe")
		receiver.mode=mode
		receiver.records.clear()
		var touch:=InputEventScreenTouch.new()
		touch.index=1
		touch.position=Vector2(100,100)
		touch.pressed=true
		Input.parse_input_event(touch)
		Input.flush_buffered_events()
		results.append({"method":mode+"_inside_touch","callbacks":receiver.records.duplicate(true),"pressed":Input.is_action_pressed("dispatch_probe")})
	Input.action_release("dispatch_probe")
	var report:={"display_server":DisplayServer.get_name(),"engine":Engine.get_version_info(),"results":results}
	var file:=FileAccess.open("res://test-results/touch_dispatch_probe_"+DisplayServer.get_name()+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print(JSON.stringify(report))
	receiver.queue_free()
	await process_frame
	quit()
