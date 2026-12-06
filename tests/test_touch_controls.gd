extends SceneTree
## Isolated InputAction adapter tests; no Game/main/save or mobile-device claim.
const Controls = preload("res://scripts/touch_controls.gd")
class ActionReceiver extends Node:
	var received: Array[Dictionary]=[]
	func _input(event: InputEvent) -> void:
		if event is InputEventAction: received.append({"stage":"input","action":str(event.action),"pressed":event.pressed})
	func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventAction: received.append({"stage":"unhandled","action":str(event.action),"pressed":event.pressed})
var controls: Control
var fixture: Control
var receiver: ActionReceiver
var checks:=0
var failures: Array[String]=[]
var events: Array[Dictionary]=[]
var input_events:=0
var gui_events:=0
var gui_clicks:=0
var case_name:=""

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		var failure:=case_name+": "+message
		failures.append(failure)
		push_error(failure)

func _run() -> void:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	for action: String in Controls.MOVEMENT+Controls.BUTTONS:
		if not InputMap.has_action(action): InputMap.add_action(action)
		if action in Controls.MOVEMENT: InputMap.action_set_deadzone(action,Controls.DEADZONE)
	fixture=Control.new()
	fixture.size=Vector2(960,540)
	fixture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	root.add_child(fixture)
	receiver=ActionReceiver.new()
	fixture.add_child(receiver)
	controls=Controls.new()
	controls.size=Vector2(960,540)
	fixture.add_child(controls)
	controls.action_emitted.connect(func(action: String, pressed: bool, strength: float): events.append({"action":action,"pressed":pressed,"strength":strength}))
	await process_frame
	_test_modes()
	_test_nested_action_delivery()
	_test_multitouch()
	_test_partial_strength()
	_test_reel_edges()
	await _test_ui_exclusion()
	_test_cancellation()
	await _test_resize()
	_test_screen_safe_area()
	await _test_display_mapping_scope()
	_test_emulation_origin()
	_test_all_buttons()
	case_name="exit tree"
	_touch(90,_center("use_tool"),true)
	_touch(91,_center("run"),true)
	_check(Input.is_action_pressed("use_tool") and Input.is_action_pressed("run"),"Held actions exist before teardown")
	fixture.queue_free()
	await process_frame
	_check(_all_released(),"Exiting the tree releases every action owned by touch")
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var report: Dictionary={"checks":checks,"failures":failures,"touch_mouse_input_events":input_events,"action_events":events,"sources":{"touch_controls":FileAccess.get_sha256("res://scripts/touch_controls.gd"),"test":FileAccess.get_sha256("res://tests/test_touch_controls.gd")},"scope":"Isolated synthetic ScreenTouch/ScreenDrag and mouse InputEvents, InputAction state and real GUI dispatch. No Game mutation, native mobile device, safe-area hardware or final HUD-layout certification."}
	var output:=FileAccess.open("res://test-results/touch_controls.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d touch-control checks; %d touch/mouse events; %d failures."%[checks,input_events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _center(id: String) -> Vector2:
	return controls.get_global_transform_with_canvas()*controls.control_rect(id).get_center()

func _test_display_mapping_scope() -> void:
	case_name="display mapping scope"
	_check(controls.local_to_display_transform() is Transform2D,"Actual native Window HUD exposes its display mapping")
	var off_tree:=Controls.new()
	_check(off_tree.local_to_display_transform()==null,"Unattached control does not claim a display mapping")
	off_tree.free()
	var subviewport:=SubViewport.new()
	subviewport.size=Vector2i(960,540)
	root.add_child(subviewport)
	var unsupported:=Controls.new()
	unsupported.size=Vector2(960,540)
	subviewport.add_child(unsupported)
	_check(unsupported.local_to_display_transform()==null,"SubViewport is explicitly unsupported rather than silently mis-converted")
	subviewport.queue_free()
	await process_frame

func _test_nested_action_delivery() -> void:
	case_name="native callback dispatch"
	controls.configure({"mode":"on"})
	controls.set_gameplay_active(true)
	receiver.received.clear()
	_touch(98,_center("use_tool"),true)
	_check(Input.is_action_pressed("use_tool"),"Native touch updates held InputAction state")
	_check(receiver.received==[{"stage":"input","action":"use_tool","pressed":true},{"stage":"unhandled","action":"use_tool","pressed":true}],"Native touch delivers one action to both normal input stages, including graphical DisplayServer")
	_touch(98,_center("use_tool"),false)
	_check(not Input.is_action_pressed("use_tool"),"Native release clears held InputAction state")
	_check(receiver.received.size()==4 and receiver.received[2]=={"stage":"input","action":"use_tool","pressed":false} and receiver.received[3]=={"stage":"unhandled","action":"use_tool","pressed":false},"Native release delivers exactly one action to each input stage")

func _touch(index: int, position: Vector2, pressed: bool, canceled: bool=false) -> void:
	var event:=InputEventScreenTouch.new()
	event.index=index
	event.position=position
	event.pressed=pressed
	event.canceled=canceled
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	input_events+=1

func _drag(index: int, position: Vector2) -> void:
	var event:=InputEventScreenDrag.new()
	event.index=index
	event.position=position
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	input_events+=1

func _mouse(position: Vector2, pressed: bool) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=position
	motion.global_position=position
	Input.parse_input_event(motion)
	var event:=InputEventMouseButton.new()
	event.position=position
	event.global_position=position
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	input_events+=2

func _edges(action: String, pressed: bool) -> int:
	var total:=0
	for event: Dictionary in events:
		if event.action==action and event.pressed==pressed: total+=1
	return total

func _all_released() -> bool:
	for action: String in Controls.MOVEMENT+Controls.BUTTONS:
		if Input.is_action_pressed(action): return false
	return true

func _test_modes() -> void:
	case_name="auto and preview"
	_check(not controls.enabled(),"Title/inactive state begins without a touch layer")
	controls.set_gameplay_active(true)
	var expected:=OS.get_name() in ["Android","iOS"] or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	_check(controls.enabled()==expected and Controls.platform_supported()==expected,"Auto selects native mobile or touch-capable Web rather than assuming every desktop is mobile")
	controls.configure({"mode":"on"})
	_check(controls.enabled() and controls.visible,"Explicit preview enables desktop fixtures")
	controls.configure({"mode":"off"})
	_touch(1,_center("use_tool"),true)
	_check(not controls.is_control_touch(1) and not Input.is_action_pressed("use_tool"),"Off mode does not steal screen touches")
	_touch(1,_center("use_tool"),false)
	controls.configure({"mode":"on"})
	_check(controls.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Layer itself never intercepts ordinary mouse/UI clicks")
	_check(not controls.captures_screen_position(Vector2(480,270)),"Center gameplay/UI area is not a giant transparent input blocker")
	_check(controls.captures_screen_position(_center("use_tool")),"Control hit test identifies its visible use button")

func _test_multitouch() -> void:
	case_name="independent fingers"
	var center:=_center("joystick")
	_touch(2,center,true)
	_touch(3,_center("use_tool"),true)
	_drag(2,center+Vector2(60,-60))
	_check(controls.is_control_touch(2) and controls.is_control_touch(3),"Both fingers retain independent ownership")
	_check(Input.is_action_pressed("move_right") and Input.is_action_pressed("move_up") and Input.is_action_pressed("use_tool"),"Joystick diagonal and held use coexist")
	var vector:=Input.get_vector("move_left","move_right","move_up","move_down")
	_check(vector.x>0 and vector.y<0 and vector.length()<=1.00001,"Diagonal vector is bounded, not faster than axial movement")
	_touch(4,center-Vector2(60,0),true)
	_drag(4,center-Vector2(90,0))
	_check(Input.is_action_pressed("move_right") and not Input.is_action_pressed("move_left"),"A second stick finger cannot steal its active owner")
	_touch(4,center,false)
	_check(Input.is_action_pressed("move_right"),"Releasing ignored stick finger does not cancel the original")
	_touch(3,_center("use_tool"),false)
	_check(not Input.is_action_pressed("use_tool") and Input.is_action_pressed("move_right"),"Releasing use leaves stick movement active")
	_drag(2,center+Vector2(3,2))
	_check(not Input.is_action_pressed("move_right") and not Input.is_action_pressed("move_up"),"Center deadzone clears drift")
	_drag(2,center+Vector2(-900,900))
	_check(Input.is_action_pressed("move_left") and Input.is_action_pressed("move_down") and controls.snapshot().stick.length()<=1.00001,"Dragging outside clamps the original joystick and keeps capture")
	_touch(2,center,false)
	_check(_all_released() and controls.snapshot().owners.is_empty(),"Final release leaves no held movement or action")

func _test_partial_strength() -> void:
	case_name="single analog deadzone"
	var center:=_center("joystick")
	for ratio: float in [0.1,0.35,0.4,0.7,1.0]:
		_touch(15,center,true)
		_drag(15,center+Vector2(74*ratio,0))
		var raw: float=Input.get_action_strength("move_right")
		var vector:=Input.get_vector("move_left","move_right","move_up","move_down")
		var expected_raw:=0.0 if ratio<=Controls.DEADZONE else ratio
		var expected_length:=maxf(0.0,(ratio-Controls.DEADZONE)/(1.0-Controls.DEADZONE))
		_check(absf(raw-expected_raw)<0.00001,"Touch emits raw axis strength after the center gate, without pre-remapping")
		_check(absf(vector.length()-expected_length)<0.00001,"Input.get_vector remaps the radial deadzone exactly once")
		_touch(15,center,false)
	_check(_all_released(),"Partial movement release clears the input vector")

func _test_reel_edges() -> void:
	case_name="fresh reel press"
	var before:=_edges("use_tool",true)
	var released:=_edges("use_tool",false)
	var center:=_center("use_tool")
	_touch(5,center,true)
	for iteration: int in range(6): _drag(5,center+Vector2(iteration,0))
	_touch(6,center,true)
	_check(_edges("use_tool",true)==before+1,"Holding, dragging and another finger do not fabricate repeated reel presses")
	_touch(5,center,false)
	_check(Input.is_action_pressed("use_tool") and _edges("use_tool",false)==released,"Second button owner preserves the held press")
	_touch(6,center,false)
	_check(not Input.is_action_pressed("use_tool") and _edges("use_tool",false)==released+1,"Last finger produces exactly one reel release")
	_touch(7,center,true)
	_drag(7,Vector2(480,270))
	_check(not Input.is_action_pressed("use_tool"),"Leaving button cancels its held input")
	_drag(7,center)
	_check(not Input.is_action_pressed("use_tool") and _edges("use_tool",true)==before+2,"Dragging back does not recollect a fish without a fresh touch")
	_touch(7,center,false)
	_touch(8,center,true)
	_check(_edges("use_tool",true)==before+3,"A genuinely new touch emits a new reel press")
	_touch(8,center,false,true)
	_check(_all_released(),"Canceled touch releases the held reel action")

func _test_ui_exclusion() -> void:
	case_name="GUI exclusion"
	var before:=events.size()
	_touch(10,Vector2(480,270),true)
	_drag(10,_center("use_tool"))
	_check(not controls.is_control_touch(10) and events.size()==before,"Dragging from world/UI into a control cannot acquire it")
	_touch(10,_center("use_tool"),false)
	var rect: Rect2=controls.control_rect("use_tool")
	controls.configure({"blocked_rects":[rect]})
	var button:=Button.new()
	button.text="UI fixture"
	button.position=rect.position
	button.size=rect.size
	button.pressed.connect(func(): gui_clicks+=1)
	button.gui_input.connect(func(_event: InputEvent): gui_events+=1)
	fixture.add_child(button)
	await process_frame
	var center:=rect.get_center()
	_check(not controls.captures_screen_position(center),"Explicit HUD exclusion takes priority over overlapping touch control")
	_touch(11,center,true)
	_touch(11,center,false)
	_check(not controls.is_control_touch(11) and events.size()==before,"UI touches do not emit a world action")
	_check(gui_clicks==1,"Native ScreenTouch alone activates the real GUI exactly once")
	_mouse(center,true)
	_mouse(center,false)
	await process_frame
	_check(gui_events>0 and gui_clicks>0,"The real GUI still receives and activates its button")
	_check(events.size()==before,"GUI activation never emits use_tool or a joystick command")
	button.queue_free()
	await process_frame
	controls.configure({"blocked_rects":[]})

func _test_cancellation() -> void:
	case_name="modal focus and title cancellation"
	for reason: String in ["pause","title","focus","hide","manual"]:
		_touch(20,_center("joystick"),true)
		_drag(20,_center("joystick")+Vector2(74,0))
		_touch(21,_center("run"),true)
		_touch(22,_center("use_tool"),true)
		_check(Input.is_action_pressed("run") and Input.is_action_pressed("use_tool") and Input.is_action_pressed("move_right"),reason+": fixture has held commands")
		match reason:
			"pause","title": controls.set_gameplay_active(false)
			"focus": controls.set_input_focus(false)
			"hide": controls.hide()
			"manual": controls.release_all(reason)
		_check(_all_released() and controls.snapshot().owners.is_empty(),reason+": cancels every owned command")
		controls.set_gameplay_active(true)
		controls.set_input_focus(true)
		controls.show()
		_drag(20,_center("joystick")+Vector2(74,0))
		_drag(22,_center("use_tool"))
		_check(_all_released(),reason+": resuming does not reacquire fingers still on glass")
		for index: int in [20,21,22]: _touch(index,Vector2.ZERO,false)

func _test_resize() -> void:
	case_name="safe area and resize"
	for logical: Vector2 in [Vector2(960,540),Vector2(1280,720),Vector2(800,450),Vector2(1040,450)]:
		_touch(30,_center("use_tool"),true)
		controls.size=logical
		controls.configure({"safe_insets":Vector4(44,24,36,20)})
		await process_frame
		_check(_all_released(),"Resize/configuration releases old screen-space capture")
		var data: Dictionary=controls.snapshot()
		var safe: Rect2=data.safe_rect
		_check(not (data.controls.run as Rect2).intersects(data.controls.joystick),"Correr does not share the joystick rectangle")
		if logical==Vector2(1040,450):
			_check(controls._hit(Vector2(128,225)).is_empty(),"The postal table at the west edge accepts a world touch")
		_check(safe.position==Vector2(44,24) and safe.end==logical-Vector2(36,20),"Insets remain logical and anchor to every viewport edge")
		for id: String in data.controls:
			var rect: Rect2=data.controls[id]
			_check(safe.encloses(rect),id+": hit zone fits the declared safe area")
			_check(rect.size.x>=44 and rect.size.y>=40,id+": touch target remains usable at supported landscape sizes")
			_touch(31,rect.get_center(),true)
			_check(controls.is_control_touch(31),id+": resized hit area matches its visual position")
			_touch(31,rect.get_center(),false)
		_check(not (data.controls.interact as Rect2).intersects(data.controls.use_tool),"The larger Interagir touch target stays separate from Usar")
		_check(not (data.controls.interact as Rect2).intersects(data.controls.dash),"The larger Interagir touch target stays separate from Esquiva")
	controls.size=Vector2(960,540)
	controls.configure({"safe_insets":Vector4.ZERO})
	await process_frame
	controls.position=Vector2(12,8)
	_touch(32,_center("use_tool"),true)
	_check(Input.is_action_pressed("use_tool"),"Public viewport hit coordinates survive a translated parent control")
	_touch(32,_center("use_tool"),false)
	controls.position=Vector2.ZERO

func _test_screen_safe_area() -> void:
	case_name="display safe area and letterboxing"
	var logical:=Vector2(960,540)
	var two_x:=Vector2(2,0)
	var two_y:=Vector2(0,2)
	# Explicit pixel rectangles and transforms, not fabricated native-device
	# measurements. Global display offsets must be applied to both operands.
	var cases: Array[Dictionary]=[
		{"name":"2400x1080 notch100 wholly in bar240", "area":Rect2(100,0,2300,1080),"transform":Transform2D(two_x,two_y,Vector2(240,0)),"expected":Vector4.ZERO},
		{"name":"2400x1080 notch reaches rendered canvas by60", "area":Rect2(300,0,2100,1080),"transform":Transform2D(two_x,two_y,Vector2(240,0)),"expected":Vector4(30,0,0,0)},
		{"name":"2400x1080 notch exactly ends at bar", "area":Rect2(240,0,2160,1080),"transform":Transform2D(two_x,two_y,Vector2(240,0)),"expected":Vector4.ZERO},
		{"name":"2640x1080 notch100 wholly in bar360", "area":Rect2(100,0,2540,1080),"transform":Transform2D(two_x,two_y,Vector2(360,0)),"expected":Vector4.ZERO},
		{"name":"2640x1080 real insets on all rendered edges", "area":Rect2(420,24,1800,1008),"transform":Transform2D(two_x,two_y,Vector2(360,0)),"expected":Vector4(30,12,30,24)},
		{"name":"1920x1080 no bars retains whole notch100", "area":Rect2(100,0,1820,1080),"transform":Transform2D(two_x,two_y,Vector2.ZERO),"expected":Vector4(50,0,0,0)},
		{"name":"global window offset preserves bar overlap", "area":Rect2(2020,80,2300,1080),"transform":Transform2D(two_x,two_y,Vector2(2160,80)),"expected":Vector4.ZERO},
		{"name":"global offset preserves four real insets", "area":Rect2(2220,104,1800,1008),"transform":Transform2D(two_x,two_y,Vector2(2160,80)),"expected":Vector4(30,12,30,24)},
		{"name":"top and bottom bars absorb display margins", "area":Rect2(0,40,1920,1120),"transform":Transform2D(two_x,two_y,Vector2(0,60)),"expected":Vector4.ZERO},
		{"name":"nonuniform canvas scale uses each real basis", "area":Rect2(120,95,1840,1530),"transform":Transform2D(Vector2(2,0),Vector2(0,3),Vector2(100,50)),"expected":Vector4(10,15,30,15)},
		{"name":"safe display fully encloses a translated control", "area":Rect2(-500,-500,4000,4000),"transform":Transform2D(two_x,two_y,Vector2(320,120)),"expected":Vector4.ZERO},
		{"name":"no overlap leaves no usable canvas", "area":Rect2(3000,0,100,100),"transform":Transform2D(two_x,two_y,Vector2.ZERO),"expected":Vector4(960,540,0,0)}
	]
	for entry: Dictionary in cases:
		var actual:=Controls.safe_insets_for_rect(entry.area,entry.transform,logical)
		_check(actual.is_equal_approx(entry.expected),str(entry.name)+": expected "+str(entry.expected)+", got "+str(actual))
	_check(Controls.safe_insets_for_rect(Rect2(),Transform2D.IDENTITY,logical)==Vector4.ZERO,"Unavailable native safe rectangle does not invent an inset")
	_check(Controls.safe_insets_for_rect(Rect2(0,0,1920,1080),Transform2D(Vector2.ZERO,Vector2.ZERO,Vector2.ZERO),logical)==Vector4.ZERO,"Singular transient screen transform is not inverted")
	_check(Controls.safe_insets_for_rect(Rect2(0,0,1920,1080),Transform2D.IDENTITY,Vector2.ZERO)==Vector4.ZERO,"Uninitialized logical canvas is safe to refresh")
	var manual:=Vector4(44,24,36,20)
	controls.configure({"safe_insets":manual,"blocked_rects":[]})
	var excluded:=Rect2(controls.control_rect("use_tool").get_center()-Vector2(2,2),Vector2(4,4))
	_check(controls.captures_screen_position(excluded.get_center()),"GUI-exclusion fixture starts inside an otherwise valid button")
	controls.configure({"blocked_rects":[excluded]})
	_touch(33,_center("run"),true)
	_check(Input.is_action_pressed("run"),"Refresh fixture holds a command before the mapping changes")
	controls.refresh_safe_area()
	var refreshed: Dictionary=controls.snapshot()
	_check(refreshed.safe_insets==manual and refreshed.mode=="on", "Screen refresh preserves explicit logical overrides and display mode")
	_check(refreshed.safe_rect==Rect2(Vector2(44,24),Vector2(880,496)),"Screen refresh retains manual edge anchoring")
	_check(_all_released() and refreshed.owners.is_empty(),"Screen remapping releases held commands even at unchanged logical size")
	_check(not controls.captures_screen_position(excluded.get_center()),"Screen refresh preserves excluded GUI rectangles")
	_touch(33,_center("run"),false)
	controls.configure({"safe_insets":Vector4.ZERO,"blocked_rects":[]})

func _mouse_event(point: Vector2, pressed: bool, device: int=InputEvent.DEVICE_ID_EMULATION) -> InputEventMouseButton:
	var event:=InputEventMouseButton.new()
	event.position=point
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	event.device=device
	return event

func _test_emulation_origin() -> void:
	case_name="gesture provenance after menu"
	var point:=_center("pause")
	_touch(60,point,true)
	controls.set_gameplay_active(false)
	_check(not controls.enabled() and controls.snapshot().owners.is_empty(),"Menu canceled action ownership")
	_check(controls.suppresses_emulated_mouse(_mouse_event(point,true)),"The captured touch's mouse press stays suppressed after the layer hides")
	_check(not controls.suppresses_emulated_mouse(_mouse_event(point,true,0)),"A genuine mouse click is never suppressed by touch provenance")
	var other:=Vector2(480,270)
	_touch(61,other,true)
	_check(not controls.suppresses_emulated_mouse(_mouse_event(other,true)),"Another GUI finger at another point is free to click")
	_touch(61,other,false)
	_check(not controls.suppresses_emulated_mouse(_mouse_event(other,false)),"Other GUI release is not mistaken for the control gesture")
	_touch(60,point,false)
	_check(controls.suppresses_emulated_mouse(_mouse_event(point,false)),"The originating gesture stays suppressed through emulated MouseUp")
	_check(not controls.suppresses_emulated_mouse(_mouse_event(point,true)),"MouseUp clears the guard without waiting arbitrary frames")
	controls.set_gameplay_active(true)
	_touch(62,point,true)
	controls.set_gameplay_active(false)
	_touch(62,point,false)
	_touch(63,point,true)
	_check(not controls.suppresses_emulated_mouse(_mouse_event(point,true)),"A fresh native GUI touch at the same position supersedes a leftover guard")
	_touch(63,point,false)
	_check(not controls.suppresses_emulated_mouse(_mouse_event(point,false)),"New GUI gesture remains free through its release")
	controls.set_gameplay_active(true)
	var stick:=_center("joystick")
	_touch(64,stick,true)
	_drag(64,stick+Vector2(100,0))
	controls.set_gameplay_active(false)
	_drag(64,stick+Vector2(140,0))
	_touch(64,stick+Vector2(140,0),false)
	_check(controls.suppresses_emulated_mouse(_mouse_event(stick+Vector2(140,0),false)),"Canceled joystick keeps the finger's updated release coordinate")
	_check(_all_released(),"Provenance guard never revives gameplay commands")
	controls.set_gameplay_active(true)

func _test_all_buttons() -> void:
	case_name="action bindings"
	for action: String in Controls.BUTTONS:
		var before:=_edges(action,true)
		_touch(40,_center(action),true)
		_check(Input.is_action_pressed(action) and _edges(action,true)==before+1,action+": produces its existing InputAction")
		_touch(40,_center(action),false)
		_check(not Input.is_action_pressed(action),action+": release matches the same action")
	# The integration may disable this layer synchronously when a menu press
	# reaches main. Its own callback must be safe during Input dispatch.
	var disable:=func(action: String, pressed: bool, _strength: float):
		if action=="pause" and pressed: controls.set_gameplay_active(false)
	controls.action_emitted.connect(disable)
	_touch(41,_center("pause"),true)
	_check(not controls.enabled() and controls.snapshot().owners.is_empty(),"Opening a menu can disable the adapter synchronously")
	_check(not Input.is_action_pressed("pause"),"Synchronous disable cannot leave the just-pressed menu action stuck")
	controls.action_emitted.disconnect(disable)
	controls.set_gameplay_active(true)
