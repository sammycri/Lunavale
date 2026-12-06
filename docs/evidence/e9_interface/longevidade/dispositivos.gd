extends "res://docs/evidence/e9_interface/longevidade/circuito.gd"
## Same 112-day world journey. Each morning visits six pages using either
## controller navigation through the actual focus graph or direct touch.
## The player walks and takes part in festivals using the calendar pilot.
const CONFIGS=[
	[Vector2i(640,360),Vector4(14,3,14,9)],
	[Vector2i(680,380),Vector4.ZERO],
	[Vector2i(850,360),Vector4(42,7,28,9)],
	[Vector2i(760,432),Vector4(11,5,12,8)]
]
const PAD=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN]
var finger:=false
var pad_buttons:=0
var touches:=0
var changes:=0

func _circuit()->bool:
	finger=(int(game.day)%2)==0
	Input.emulate_mouse_from_touch=true
	var width:Array=CONFIGS[(int(game.day)/2)%CONFIGS.size()]
	root.size=width[0]
	root.content_scale_size=width[0]
	var big:=((int(game.day)/4)%2)==0
	var mode:="on" if finger else "off"
	app.change_preference("touch_controls",mode)
	app.change_preference("large_story_text",big)
	await driver.settle(5)
	app.touch_controls.configure({"safe_insets":width[1]})
	app._sync_safe_ui()
	changes+=1
	await driver.settle()
	var wallet:int=game.money
	var tick:=Time.get_ticks_usec()
	if finger:
		var rect:Rect2=app.touch_controls.snapshot().controls.pause
		if not await _touch_point(rect.get_center(),"HUD pause"):return false
	else:await _pad(JOY_BUTTON_START)
	_device_stamp("pause",tick)
	if not check(app.ui.screen_id=="pause","device start "+str(game.day)):return false
	var minute:float=game.minutes
	var names:=["inventory","journal","map","settings"]
	for i:int in 4:
		var action:String=names[(i+int(game.day))%4]
		if not await _enter(action):return false
		if action=="settings":
			for child:String in ["controls","accessibility"]:
				if not await _enter(child):return false
				if not await _return("settings"):return false
		if not await _return("pause"):return false
		var focus:Control=root.gui_get_focus_owner()
		if not check(is_instance_valid(focus) and focus.name==StringName("Action_"+action),"Return to "+action+" on day "+str(game.day)):return false
	check(game.money==wallet and game.minutes==minute,"Clock and purse stable inside device circuit")
	inspected+=1
	if not await _return(""):return false
	return true

func _enter(role:String)->bool:
	var goal:=app.ui.panel.find_child("Action_"+role,true,false) as Button
	if not check(is_instance_valid(goal), "Missing menu "+role):return false
	var before:String=app.ui.screen_id
	var tick:=Time.get_ticks_usec()
	if finger:
		if not await _touch_btn(goal):return false
	else:
		if not await _reach(goal):return false
		await _pad(JOY_BUTTON_A)
	_device_stamp(role,tick)
	return check(before!=app.ui.screen_id and app.ui.modal, "No response to device: "+role)

func _return(wanted:String)->bool:
	var tick:=Time.get_ticks_usec()
	if finger:
		var target:=app.ui.panel.find_child("CloseScreen",true,false) as Button
		if wanted.is_empty():target=app.ui.panel.find_child("Action_resume",true,false)
		if not await _touch_btn(target):return false
	else:await _pad(JOY_BUTTON_B)
	_device_stamp("return_"+wanted,tick)
	return check(app.ui.screen_id==wanted,"Device back yielded "+str(app.ui.screen_id)+" expected "+wanted)

func _device_stamp(label:String,tick:int)->void:
	_stamp(label,tick)
	var entry:=menu_trace.back() as Dictionary
	entry["pad"]=pad_buttons
	entry["touch"]=touches
	entry["method"]="touch" if finger else "pad"
	entry["safe"]=str(app.ui.safe_ui_rect())
	entry["large"]=app.ui.large_story_text

func _pad(code:int)->void:
	pad_buttons+=1
	for down:bool in [true,false]:
		var signal_:=InputEventJoypadButton.new()
		signal_.button_index=code
		signal_.pressed=down
		Input.parse_input_event(signal_)
		Input.flush_buffered_events()
		await driver.settle(3)

func _touch_btn(btn:Button)->bool:
	if not check(is_instance_valid(btn) and btn.is_visible_in_tree() and not btn.disabled,"Missing touch target in "+str(app.ui.screen_id)):return false
	return await _touch_point(btn.get_global_rect().get_center(),btn.text)

func _touch_point(pos:Vector2,label:String)->bool:
	touches+=1
	if not check(app.ui.safe_ui_rect().has_point(pos),"Target outside safe area: "+label):return false
	for down:bool in [true,false]:
		var signal_:=InputEventScreenTouch.new()
		signal_.position=root.get_final_transform()*pos
		signal_.pressed=down
		Input.parse_input_event(signal_)
		Input.flush_buffered_events()
		await driver.settle(3)
	return true

func _reach(goal:Control)->bool:
	var rejected:Dictionary
	for i:int in 18:
		var origin:Control=root.gui_get_focus_owner()
		if origin==goal:return true
		if not origin:break
		var side:=_direction(origin,goal,rejected)
		if side<0:break
		await _pad(PAD[side])
		if origin==root.gui_get_focus_owner():rejected[str(origin.get_instance_id())+":"+str(side)]=true
	return check(false,"Unable to reach "+str(goal.name)+" from "+str(root.gui_get_focus_owner()))

func _direction(origin:Control,goal:Control,rejected:Dictionary)->int:
	var todo:Array[Control]=[origin]
	var map_={origin:-1}
	while not todo.is_empty():
		var current:Control=todo.pop_front()
		for i:int in 4:
			if rejected.has(str(current.get_instance_id())+":"+str(i)):continue
			if current is HSlider and i in [0,2]:continue
			var next:=current.find_valid_focus_neighbor(i)
			if next and not map_.has(next) and app.ui.panel.is_ancestor_of(next):
				map_[next]=i if current==origin else int(map_[current])
				if next==goal:return int(map_[next])
				todo.append(next)
	return -1
