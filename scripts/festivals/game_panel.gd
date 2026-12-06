extends Control
## Shared illustrated panel (UI only). A game supplies its surface, actions
## and authored movement. The campaign owns the modal and the transaction.
signal finished(result: Dictionary)
signal cancelled()
signal cue_requested(name: String)

const Bindings = preload("res://scripts/control_bindings.gd")
const ACTION := 100
const MOUSE := -1
const NONE := -2
const INK := Color("#472d22")
const MUTE := Color("#61473a")
const STOCK := Color("#f1e2be")
const EDGE := Color("#937150")

var options: Dictionary
var previous: Dictionary
var year := 1
var device := Bindings.KEYBOARD
var accent := Color("#844332")
var cloth := Color("#576663")
var stage: Control
var ended := false
var suspended := false
var confirming_leave := false
var selected := -1
var navigation := -1
var _focus_back := -1
var _large := false
var _assembled := false
var _buttons: Array[Button] = []
var _objects: Array[Button] = []
var _labels: Dictionary[String, Label] = {}
var _actions: Array = []
var _axis := Vector2i.ZERO
var _owner := NONE
var _press_id := -1
var _origin_point := Vector2.ZERO
var _moved := false
var _app_blurred := false
var _changing_focus := false
var _paper := Rect2()
var _bindings: Dictionary


func setup(absolute_day: int, last_work: Dictionary, settings: Dictionary) -> void:
	options = settings.duplicate(true)
	previous = last_work.duplicate(true)
	year = 1 + maxi(0, absolute_day-1)/56
	device = int(options.get("device",Bindings.KEYBOARD))
	_bindings = options.get("bindings",{})
	_large = bool(options.get("large_story_text",false))
	_setup_game()
	_build()
	_assembled = true
	resized.connect(_resize)
	_refresh(_suggestion())
	set_process(true)


func _ready() -> void:
	# The view may have been configured before its modal joined the tree.
	if _assembled:
		_layout()
		_focus(navigation)


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(stage)
	for label_id in ["kicker","title","season","ticket","voice","tip"]:
		var label := Label.new()
		label.name = String(label_id).capitalize()
		label.clip_text = true
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if label_id in ["season","ticket"] else HORIZONTAL_ALIGNMENT_LEFT
		if label_id in ["voice","tip"]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var tone := accent if label_id in ["kicker","season"] else (MUTE if label_id == "tip" else INK)
		label.add_theme_color_override("font_color",tone)
		label.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(label)
		_labels[label_id] = label


func _resize() -> void:
	_clear_pointer()
	if _assembled:
		_update_labels()
		_layout()


func _layout() -> void:
	if size.x<=0 or size.y<=0:
		return
	var compact := size.y<360 or size.x<500
	var outer := 12 if compact else 24
	var w := minf(size.x - outer*2,640.0)
	var left := floorf((size.x-w)*0.5)
	var header := (47 if compact else 54) + (4 if _large else 0)
	var row := (19 if compact else 23)+(5 if _large else 0)
	var footer_h := (37 if compact else 43) + (2 if _large else 0)
	var margin := (8 if compact else 13)
	var room := maxf(30,size.y - header - footer_h - 2*row - 3*margin)
	var h := minf(floorf(w*0.4),room)
	var top := floorf(header + (room-h)*0.5)
	stage.position = Vector2(left,top)
	stage.size = Vector2(w,h)
	var framed_width := minf(w,h*2.5)
	_paper = Rect2(Vector2(floorf((size.x-framed_width)*.5),top),Vector2(framed_width,h))
	var head_y := 7.0 if compact else maxf(10,top-46.0)
	var head_w := floorf(w*0.60)
	var fs := 10 if compact else 11
	_label_rect("kicker",Rect2(left,head_y,head_w,15),fs+int(_large))
	_label_rect("season",Rect2(left+head_w,head_y,w-head_w,15),fs+int(_large))
	_label_rect("title",Rect2(left,head_y+12,head_w,28), (17 if compact else 22)+2*int(_large))
	_label_rect("ticket",Rect2(left+head_w,head_y+12,w-head_w,28), (14 if compact else 16)+int(_large))
	var footer_y := floorf(size.y-margin-footer_h)
	var voice_y := floorf((top+h + footer_y - row*2)*.5)
	_label_rect("voice",Rect2(left,voice_y,w,row), (16 if compact else 18)+int(_large)*3)
	_label_rect("tip",Rect2(left,voice_y+row,w,row),(13 if compact else 15)+int(_large)*3)
	var gap := 8.0
	var bw := minf(184, floorf((w-gap*maxi(0,_actions.size()-1))/maxi(1,_actions.size())))
	var x := floorf((size.x-(bw+gap)*_actions.size()+gap)*.5)
	for i: int in _actions.size():
		var btn := _buttons[i]
		btn.add_theme_font_size_override("font_size", (14 if compact else 16)+int(_large)*2)
		btn.position = Vector2(x+i*(bw+gap),footer_y)
		btn.size = Vector2(bw,footer_h)
	for i: int in _objects.size():
		if _objects[i].visible:
			var area := _object_area(i)
			_objects[i].position = area.position
			_objects[i].size = area.size
	queue_redraw()


func _label_rect(id: String, r: Rect2, font_size: int) -> void:
	var label: Label = _labels[id]
	var font := label.get_theme_font("font")
	while font_size>12 and font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>r.size.x:
		font_size -= 1
	label.add_theme_font_size_override("font_size",font_size)
	label.position = r.position
	label.size = r.size


func _draw() -> void:
	var paper := Rect2(Vector2.ZERO,size)
	draw_rect(paper,INK)
	draw_rect(paper.grow(-2),STOCK)
	draw_rect(paper.grow(-6),Color("#c9ad84"),false,1)
	# Diagonal postal edge. Kept on the paper, clear of the illustration.
	for i: int in range(0,int(size.x)-16,20):
		var col := accent if (i/20)%2==0 else cloth
		var p := Vector2(i+6,2)
		draw_colored_polygon(PackedVector2Array([p,p+Vector2(12,0),p+Vector2(8,4),p+Vector2(-4,4)]),col)
	if _paper.size.x>0:
		draw_rect(_paper.grow(2),INK)
		draw_rect(_paper.grow(4),EDGE,false,1)


func _new_button(id: int) -> Button:
	var b := Button.new()
	b.name = ("DeskChoice%d" if id<ACTION else "DeskAction%d") % (id%ACTION)
	b.mouse_filter = MOUSE_FILTER_IGNORE
	b.focus_mode = FOCUS_ALL
	b.clip_text = true
	if id<ACTION:
		for style in ["normal","pressed","hover","focus","disabled"]:
			b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
	b.pressed.connect(_activate.bind(id))
	b.focus_entered.connect(_access_focus.bind(id))
	add_child(b)
	return b


func _style_button(button: Button, chosen: bool) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = accent if chosen else Color("#e9d7b4")
	box.border_color = INK if chosen else Color("#af9475")
	box.set_border_width_all(2 if chosen else 1)
	box.set_corner_radius_all(3)
	box.shadow_color = Color(0.30,0.18,0.13,0.19)
	box.shadow_size = 1
	box.shadow_offset = Vector2(1,1)
	for key in ["normal","hover","pressed"]:
		button.add_theme_stylebox_override(key,box)
	button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
	var fg := Color("#fff4db") if chosen else INK
	for key in ["font_color","font_pressed_color","font_hover_color","font_focus_color"]:
		button.add_theme_color_override(key,fg)


func _access_focus(id: int) -> void:
	if not _changing_focus and id!=navigation:
		_focus(id,false)


func _control(id: int) -> Button:
	var items: Array[Button] = _buttons if id>=ACTION else _objects
	var ix := id%ACTION
	return items[ix] if ix>=0 and ix<items.size() and items[ix].visible else null


func _focus(id: int, grab := true) -> void:
	var ctl := _control(id)
	navigation = id if ctl != null else -1
	if navigation>=0 and navigation<ACTION:
		selected = navigation
	_show_selection(navigation if navigation < ACTION else -1)
	for i: int in _actions.size():
		_style_button(_buttons[i],navigation==ACTION+i)
	if ctl!=null and grab and is_inside_tree() and is_visible_in_tree() and not ctl.has_focus():
		_changing_focus = true
		ctl.grab_focus()
		_changing_focus = false


func _refresh(id := -1) -> void:
	if ended:
		return
	_actions = _choices()
	var objs := _object_labels()
	if confirming_leave:
		_actions = [["stay","Continuar"],["depart","Sair sem guardar"]]
		objs = []
	while _buttons.size()<_actions.size():
		_buttons.append(_new_button(ACTION+_buttons.size()))
	while _objects.size()<objs.size():
		_objects.append(_new_button(_objects.size()))
	for i: int in _buttons.size():
		_buttons[i].visible = i<_actions.size()
		if i<_actions.size():
			_buttons[i].text = _actions[i][1]
	for i: int in _objects.size():
		_objects[i].visible = i<objs.size()
		if i<objs.size():
			_objects[i].accessibility_name = objs[i]
			_objects[i].accessibility_description = _object_description(i)
	_update_labels()
	_layout()
	_focus(id)
	stage.queue_redraw()


func _update_labels() -> void:
	var words := _words()
	if confirming_leave:
		words.voice = "Voltar ao passeio?"
		words.tip = "Esta rodada ficará sem registro."
	for k: String in _labels:
		_labels[k].text = str(words[k])


func _process(delta: float) -> void:
	advance_time(delta)


func advance_time(delta: float) -> void:
	if not _assembled or ended or suspended or _app_blurred or confirming_leave or not is_visible_in_tree():
		return
	if not is_finite(delta) or delta<=0:
		return
	_advance(delta)


func set_suspended(value: bool) -> void:
	suspended = value
	if value:
		_clear_pointer()
		_axis = Vector2i.ZERO


func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		_app_blurred = true
		_clear_pointer()
		_axis = Vector2i.ZERO
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN:
		_app_blurred = false


func request_back() -> void:
	if ended:
		return
	_clear_pointer()
	if confirming_leave:
		_stay()
	elif _at_start():
		_leave()
	else:
		_focus_back = navigation
		confirming_leave = true
		_refresh(ACTION)


func _stay() -> void:
	confirming_leave = false
	_refresh(_focus_back)


func _leave() -> void:
	if ended:
		return
	ended = true
	_clear_pointer()
	cancelled.emit()


func _finish(receipt: Dictionary) -> void:
	if ended or receipt.is_empty():
		return
	ended = true
	_clear_pointer()
	finished.emit(receipt.duplicate(true))


func _activate(id: int) -> void:
	if ended or suspended or _app_blurred or id<0:
		return
	if id >= ACTION:
		if id-ACTION>=_actions.size():
			return
		var command := String(_actions[id-ACTION][0])
		match command:
			"back": request_back()
			"stay": _stay()
			"depart": _leave()
			_: _command(command)
	elif not confirming_leave:
		_pick(id)


func _object_at_point(pos: Vector2) -> int:
	var local := get_global_transform_with_canvas().affine_inverse()*pos
	for i: int in _actions.size():
		if _buttons[i].get_rect().has_point(local):
			return ACTION+i
	return -1 if confirming_leave else _object_at(pos)


func _press(source: int, pos: Vector2, repeated: bool) -> void:
	if _owner!=NONE or repeated:
		return
	var id := _object_at_point(pos)
	if id<0:
		return
	_owner = source
	_press_id = id
	_origin_point = pos
	_moved = false
	if _control(id):
		_focus(id)


func _motion(source: int, pos: Vector2) -> void:
	var id := _object_at_point(pos)
	if _owner==source:
		if _moved or _origin_point.distance_squared_to(pos)>36:
			_moved = true
			_drag(_press_id,pos)
	elif _owner!=NONE or source!=MOUSE:
		return
	if navigation!=id and _control(id)!=null:
		_focus(id)


func _release(source: int, pos: Vector2, canceled: bool) -> void:
	if _owner!=source:
		return
	var press := _press_id
	var moved := _moved or _origin_point.distance_squared_to(pos)>36
	var id := _object_at_point(pos)
	_clear_pointer()
	if canceled:
		return
	if moved and _is_draggable(press):
		_drop(press,id,pos)
	elif press==id:
		_activate(id)


func _clear_pointer() -> void:
	if _owner==NONE:
		return
	_owner = NONE
	_press_id = -1
	if _assembled:
		_cancel_drag()


func _use_device(value: int) -> void:
	if device!=value:
		device = value
		if _assembled and not confirming_leave:
			_update_labels()
			_layout()


func _direction(dx: int,dy: int,cycle := false) -> void:
	var count := 0 if confirming_leave else _object_labels().size()
	var actions := _actions.size()
	if navigation==-1:
		_focus(0 if count else ACTION)
	elif cycle:
		var n := navigation if navigation<ACTION else count+navigation-ACTION
		var next := posmod(n+dx,maxi(1,count+actions))
		_focus(next if next<count else ACTION+next-count)
	elif navigation>=ACTION:
		if dy and count:
			_focus(clampi(selected,0,count-1))
		elif dx:
			_focus(ACTION+posmod(navigation-ACTION+dx,maxi(1,actions)))
	elif dy and actions:
		_focus(ACTION)
	elif dx:
		_focus(posmod(navigation+dx,maxi(1,count)))


func _analog(e: InputEventJoypadMotion) -> void:
	var axis := int(e.axis)
	if axis!=JOY_AXIS_LEFT_X and axis!=JOY_AXIS_LEFT_Y:
		return
	if absf(e.axis_value)<0.32:
		_axis[axis] = 0
	elif absf(e.axis_value)>=0.60:
		var side := int(signf(e.axis_value))
		if side != _axis[axis]:
			_use_device(Bindings.CONTROLLER)
			_axis[axis] = side
			_direction(side if axis==JOY_AXIS_LEFT_X else 0,side if axis==JOY_AXIS_LEFT_Y else 0)


static func _hit(e: InputEvent, key: StringName) -> bool:
	return InputMap.has_action(key) and e.is_action_pressed(key)


func consume(e: InputEvent) -> bool:
	if not _assembled or ended or not is_visible_in_tree() or is_queued_for_deletion():
		return false
	if suspended or _app_blurred:
		return true
	if e is InputEventMouseButton:
		if e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
			_use_device(Bindings.KEYBOARD)
			if e.pressed:
				_press(MOUSE,e.position,e.double_click)
			else:
				_release(MOUSE,e.position,e.canceled)
	elif e is InputEventMouseMotion:
		if e.device != InputEvent.DEVICE_ID_EMULATION:
			_motion(MOUSE,e.position)
	elif e is InputEventScreenTouch:
		if e.device != InputEvent.DEVICE_ID_EMULATION:
			_use_device(Bindings.TOUCH)
			if e.pressed:
				_press(e.index,e.position,e.double_tap)
			else:
				_release(e.index,e.position,e.canceled)
	elif e is InputEventScreenDrag:
		if e.device != InputEvent.DEVICE_ID_EMULATION:
			_motion(e.index,e.position)
	elif e is InputEventJoypadMotion:
		if _owner==NONE: _analog(e)
	elif e is InputEventKey or e is InputEventJoypadButton or e is InputEventAction:
		if not e.is_pressed() or e.is_echo():
			return true
		_use_device(Bindings.CONTROLLER if e is InputEventJoypadButton else Bindings.KEYBOARD)
		if _hit(e,&"pause") or (_hit(e,&"ui_cancel") and not _hit(e,&"interact")):
			request_back()
		elif _owner!=NONE:
			return true
		elif _hit(e,&"interact"):
			_activate(navigation)
		elif _hit(e,&"move_left") or _hit(e,&"ui_left"):
			_direction(-1,0)
		elif _hit(e,&"move_right") or _hit(e,&"ui_right"):
			_direction(1,0)
		elif _hit(e,&"move_up") or _hit(e,&"ui_up"):
			_direction(0,-1)
		elif _hit(e,&"move_down") or _hit(e,&"ui_down"):
			_direction(0,1)
		elif _hit(e,&"ui_focus_prev"):
			_direction(-1,0,true)
		elif _hit(e,&"ui_focus_next"):
			_direction(1,0,true)
		elif _hit(e,&"ui_accept"):
			_activate(navigation)
	else:
		return false
	return true


# Hooks keep the game's verbs separate from the shared illustrated shell.
func _setup_game() -> void:
	pass
func _advance(_dt: float) -> void:
	pass
func _words() -> Dictionary:
	return {}
func _choices() -> Array:
	return []
func _object_labels() -> Array:
	return []
func _object_description(_ix: int) -> String:
	return ""
func _object_area(_ix: int) -> Rect2:
	return Rect2()
func _object_at(_p: Vector2) -> int:
	return -1
func _suggestion() -> int:
	return ACTION
func _show_selection(_ix: int) -> void:
	pass
func _at_start() -> bool:
	return true
func _pick(_ix: int) -> void:
	pass
func _command(_cmd: String) -> void:
	pass
func _is_draggable(_ix: int) -> bool:
	return false
func _drag(_ix: int, _p: Vector2) -> void:
	pass
func _drop(_ix: int, _target: int, _p: Vector2) -> void:
	pass
func _cancel_drag() -> void:
	pass
func snapshot() -> Dictionary:
	return {}


func needs_musical_space() -> bool:
	return false
