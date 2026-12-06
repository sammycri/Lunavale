extends "res://scripts/festivals/game_panel.gd"
## Shared shell for the wood, water, stone and kitchen tables. A candidate
## reaches the campaign only on deliberate confirmation of the finished work.
const Clock = preload("res://scripts/festivals/craft_clock.gd")
const Surface = preload("res://scripts/festivals/craft_surface.gd")
var clock: Clock
var surface: Surface
var title := ""
var host := ""
var season := ""
var _tag := ""
var _style := &"none"
var _old_revision := -1
var _window:Control


func _setup_game() -> void:
	_create()
	stage = surface
	clock.begin(year,previous,bool(options.get("reduced_effects",false)))
	clock.cue_requested.connect(_relay)
	surface.configure(clock,options)
	_old_revision = clock.revision
	_tag = "%s    ·    ANO %d" % [season,year]


func _build() -> void:
	super._build()
	# A panoramic view may draw beyond the nominal 640 px. The fitted
	# rectangular window, not the modal, must be the clipping ancestor.
	_window=Control.new()
	_window.name="Illustration"
	_window.clip_contents=true
	_window.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(_window)
	move_child(_window,0)
	stage.reparent(_window,false)

func _layout() -> void:
	if _window:_window.position=Vector2.ZERO
	super._layout()
	if _window:
		_window.position=_paper.position
		_window.size=_paper.size
		stage.position-=_window.position

func _create() -> void:
	pass


func _relay(name_:String) -> void:
	if not ended:
		cue_requested.emit(name_)


func _sync() -> void:
	if _old_revision==clock.revision:
		return
	_old_revision=clock.revision
	_clear_pointer()
	_refresh(_suggestion())


func _process(delta:float) -> void:
	# A device pause or shader stall must not play an entire sequence of
	# notes within a single displayed frame.
	advance_time(minf(.125,delta))

func _advance(dt:float) -> void:
	clock.advance(dt)
	surface.paint_step(dt)
	_sync()


func _pick(ix:int) -> void:
	clock.choose(ix)
	_sync()


func _command(id:String) -> void:
	if id=="finish":
		_finish(clock.result())
	else:
		clock.command(id)
		_sync()


func _at_start() -> bool:
	return clock.phase in [&"welcome",&"demo"]


func _object_area(ix:int) -> Rect2:
	var h:=surface.local_hit(ix)
	if _window:h.position+=_window.position
	return h


func _object_at(p:Vector2) -> int:
	var point:=surface.page_at(p)
	for ix: int in _object_labels().size():
		if surface.hit(ix).has_point(point):
			return ix
	return -1


func _show_selection(ix:int) -> void:
	if ix!=surface.selected:
		surface.selected=ix
		surface.queue_redraw()


func _cancel_drag() -> void:
	if surface.dragging>=0:
		surface.dragging=-1
		surface.queue_redraw()


func _drag(ix:int, pos:Vector2) -> void:
	if _is_draggable(ix):
		surface.dragging=ix
		surface.pointer=surface.page_at(pos).clamp(Vector2(16,16),Surface.PAGE-Vector2(16,16))
		surface.queue_redraw()


func _direction_grid(dx:int,dy:int,cycle:bool,columns:int) -> void:
	var n:=_object_labels().size()
	if navigation>=0 and navigation<ACTION and n and not cycle and not confirming_leave:
		var row:=int(navigation/columns)
		var col:=navigation%columns
		if dx:
			var width:=mini(columns,n-row*columns)
			_focus(row*columns+posmod(col+dx,width))
		elif dy:
			var other:=(row+dy)*columns
			if other<0 or other>=n:
				_focus(ACTION)
			else:
				_focus(mini(n-1,other+col))
	else:
		super._direction(dx,dy,cycle)


func words(ticket:String, voice:String, tip:String) -> Dictionary:
	return {"kicker":host,"title":title,"season":_tag,"ticket":ticket,"voice":voice,"tip":tip}


func hint(touch:String,action:String) -> String:
	if device==Bindings.TOUCH:
		return touch
	var key := Bindings.prompt(_bindings,"interact",device)
	var move := "Direcional" if device==Bindings.CONTROLLER else "Setas"
	if device==Bindings.KEYBOARD and _bindings.get("keys",{}).has("move_left"):
		move="%s / %s" % [Bindings.prompt(_bindings,"move_left",device),Bindings.prompt(_bindings,"move_right",device)]
	return "%s para escolher   ·   %s para %s" % [move,key,action]


func snapshot() -> Dictionary:
	var s:=clock.snapshot()
	s.merge({"phase":String(clock.phase),"progress":clock.progress(),"year":year,
		"navigation":navigation,"selected":selected,"dragging":surface.dragging>=0,"elapsed":clock.elapsed,
		"confirming_leave":confirming_leave,"suspended":suspended or _app_blurred,"ended":ended,"device":device})
	return s


func _draw() -> void:
	preload("res://scripts/festivals/frame.gd").paint(self,_style,accent,_paper)
