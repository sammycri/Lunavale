extends SceneTree
## Runs the real table and public controller API. No campaign or player saves.
const Round = preload("res://scripts/festivals/post_round.gd")
const GameView = preload("res://scripts/festivals/game_view.gd")
const Table = preload("res://scripts/festivals/post_table.gd")
const Controls = preload("res://scripts/control_bindings.gd")
const Records = preload("res://scripts/festivals/records.gd")
const CUSTOM := {"keys":{"interact":[KEY_K],"move_left":[KEY_U],"move_right":[KEY_O]},
	"buttons":{"interact":JOY_BUTTON_Y}}
var view: GameView
var finished: Array[Dictionary] = []
var cancelled := 0
var cues: Array[String] = []
var failed := 0
var checks := 0
var group := ""
var names: Array[String] = []
var rows: Array[Dictionary] = []


func _initialize() -> void:
	run.call_deferred()


func test(name_: String) -> void:
	group = name_
	names.append(name_)


func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failed += 1
		push_error("%s — %s" % [group,label])


func run() -> void:
	_model()
	Controls.apply(CUSTOM)
	view=GameView.new()
	view.position=Vector2(91,27)
	view.size=GameView.PREFERRED
	# Also exercise begin() before mounting the modal.
	view.begin("post",4)
	root.add_child(view)
	view.finished.connect(func(a:Dictionary):finished.append(a))
	view.cancelled.connect(func():cancelled+=1)
	view.cue_requested.connect(func(s:String):cues.append(s))
	await process_frame
	test("mount")
	check(root.gui_get_focus_owner() != null, "Initial focus after mount")
	_keyboard()
	_controller()
	_pointer()
	_modal()
	_lifecycle()
	_paths()
	await _layouts()
	view.queue_free()
	await process_frame
	await process_frame
	var report := {"cases":names,"checks":checks,"failures":failed,"paths":rows,
		"engine":Engine.get_version_info().string}
	var out_path := OS.get_environment("LUNAVALE_E8_REPORT")
	if not out_path.is_empty():
		var f := FileAccess.open(out_path,FileAccess.WRITE)
		f.store_string(JSON.stringify(report,"  "))
	print("E8 postal sorting: %d checks in %d groups, %d failures." % [checks,names.size(),failed])
	quit(1 if failed else 0)


func _model() -> void:
	test("year variants")
	var round_:=Round.new()
	var variants: Dictionary={}
	for year in range(1,33):
		round_.begin(year)
		var counts := [0,0,0]
		var returns := 0
		var routes: Dictionary = {}
		for c: Vector3i in round_.cards:
			check(c.x!=c.y and c.z in [0,1],"Distinct sender and receiver")
			returns += c.z
			routes[Vector2i(c.x,c.y)] = true
			counts[Round.destination(c)] += 1
		check(counts==[2,2,2] and routes.size()==6,"Balanced batch with all routes")
		check(returns==(0 if year==1 else 3),"Return cards in subsequent years")
		check(round_.cards[0].z==0,"Always lead with an ordinary card")
		variants[str(round_.cards)] = true
	check(variants.size()>=4,"Changes across years")
	test("error recovery and strict states")
	round_.begin(2)
	check(not round_.send(0) and not round_.impress(0),"Actions blocked before start")
	check(round_.show_example(),"Demo starts")
	round_.advance(INF)
	round_.advance(-.5)
	check(round_.progress()==0.0,"Invalid time ignored")
	round_.advance(.51)
	check(round_.start(),"Can begin while demo plays")
	check(not round_.send(-1) and not round_.send(3) and not round_.show_example(),"Invalid choices ignored")
	check(round_.result().is_empty(),"No early result")
	for i in 6:
		var c := round_.card()
		var target := Round.destination(c)
		if i==1:
			for miss in 3:
				check(round_.send(c.y),"Can select wrong square of returned letter")
				check(round_.phase==&"refused" and not round_.send(target),"Cannot interrupt wrong dispatch")
				round_.advance(1)
				check(round_.card()==c and round_.index==1,"Keeps same sender, recipient and index")
		check(round_.send(target),"Correct selection")
		check(not round_.send(target) and not round_.impress(target),"Cannot interact through motion")
		round_.advance(.8)
	check(round_.phase==&"sign" and round_.clean==5,"All delivered, one imperfect")
	check(round_.result().is_empty(),"No result before pressing mark")
	check(not round_.impress(-1) and not round_.impress(3),"Unknown mark ignored")
	check(round_.impress(1),"Valid mark")
	round_.advance(.20)
	check(round_.result().is_empty() and not round_.redo_print(),"Stamp in progress")
	round_.advance(.36)
	check(round_.result()=={"score":83,"distinction":false,"work":{"stamp":"leaf","clean":5,"returned":true}},"Public receipt")
	check(round_.redo_print() and round_.impress(2),"Reissue a mark before commit")
	round_.advance(.55)
	check(round_.result().work.stamp=="boat","New mark reflected")
	test("timing and audio at multiple frame rates")
	for rate: int in [30,60,120]:
		for reduced: bool in [false,true]:
			round_.begin(1,reduced)
			var sounds: Array=[]
			var relay:=func(id:String):sounds.append(id)
			round_.cue_requested.connect(relay)
			round_.start()
			round_.send(Round.destination(round_.card()))
			var seconds := .22 if reduced else .52
			for t in floori(seconds*.73*rate):
				round_.advance(1.0/rate)
			check(sounds==["post_paper","post_paper"],"No sound before entering bag")
			round_.advance(.08)
			check(sounds.count("post_slide")==1,"Contact has one sound")
			round_.advance(1)
			round_.advance(1)
			check(round_.index==1 and sounds.count("post_slide")==1,"Large frame advances a single letter")
			round_.cue_requested.disconnect(relay)


func _open(day:=4,opts:Dictionary={},old:Dictionary={}) -> void:
	var o:=opts.duplicate()
	o["bindings"]=CUSTOM
	view.begin("post",day,old,o)
	view.activity.set_process(false)
	cues.clear()
	cancelled=0
	finished.clear()


func _state() -> Dictionary:
	return view.snapshot()


func _advance(dt:=1.0) -> void:
	view.activity.advance_time(dt)


func _key(code:Key,echo:=false) -> void:
	for pressed: bool in [true,false]:
		var e:=InputEventKey.new()
		e.echo=echo
		e.physical_keycode=code
		e.keycode=code
		e.pressed=pressed
		root.push_input(e,true)


func _pad(key:JoyButton) -> void:
	for pressed: bool in [true,false]:
		var e:=InputEventJoypadButton.new()
		e.button_index=key;e.pressed=pressed;root.push_input(e,true)


func _axis(axis:JoyAxis,v:float) -> void:
	var e:=InputEventJoypadMotion.new()
	e.axis=axis;e.axis_value=v;root.push_input(e,true)


func _mouse(p:Vector2,down:bool,repeat:=false,emulated:=false) -> void:
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT;e.pressed=down;e.position=p;e.double_click=repeat
	if emulated:e.device=InputEvent.DEVICE_ID_EMULATION
	root.push_input(e,true)


func _move(p:Vector2, finger:=-1) -> void:
	if finger<0:
		var e:=InputEventMouseMotion.new()
		e.position=p
		root.push_input(e,true)
	else:
		var e:=InputEventScreenDrag.new()
		e.index=finger;e.position=p
		root.push_input(e,true)


func _touch(p:Vector2,down:bool,finger:=0,canceled:=false) -> void:
	var e:=InputEventScreenTouch.new()
	e.index=finger;e.position=p;e.pressed=down;e.canceled=canceled
	root.push_input(e,true)


func _tap(pos:Vector2) -> void:
	_touch(pos,true)
	_touch(pos,false)


func _at(dst:int) -> Vector2:
	if dst>=100:
		var b:=view.activity.get_node("DeskAction%d"%(dst-100)) as Button
		return b.get_global_transform_with_canvas()*(b.size*.5)
	var at:=Vector2(Table.bag_x(dst),104) if dst<3 else Table.PAPER
	return (view.activity.stage as Table).screen_at(at)


func _keyboard() -> void:
	test("remapped keyboard, focus and demo")
	_open()
	_key(KEY_E)
	check(_state().phase=="welcome","Former interact key ignored")
	_key(KEY_O)
	_key(KEY_K)
	check(_state().phase=="example","Open demo with remapped direction and interact")
	_advance(2.2)
	check(_state().phase=="welcome" and _state().index==0,"Demo never affects batch")
	_key(KEY_K)
	check(_state().phase=="sort" and _state().navigation==0,"Independent press to start")
	check(String(view.activity.get_node("Tip").text).contains("K"),"Shows remapped key")
	check(String(view.activity.get_node("Tip").text).contains("U / O"),"Shows remapped directions")
	check(root.gui_get_focus_owner().accessibility_description.contains("Carimbo de folha, selo de telha"),"Spoken card describes both symbols")
	_key(KEY_K,true)
	check(_state().phase=="sort","Echo ignored")
	_key(KEY_U)
	check(_state().navigation==2,"Left wraps")
	_key(KEY_TAB)
	check(_state().navigation==100,"Tab enters actions")
	_key(KEY_K)
	check(_state().reading,"Read a card by keyboard")
	_key(KEY_O)
	check(_state().navigation==0,"Selection returns to bags")
	_key(KEY_K)
	check(_state().phase=="sent","Ready to enter bag")
	_key(KEY_K)
	_advance()
	check(_state().index==1 and _state().phase=="sort","No duplicate during transition")
	check(root.gui_get_focus_owner().name=="DeskChoice0","Keyboard focus on bag after transition")


func _controller() -> void:
	test("controller dpad, analogue hysteresis, remap")
	_open(60)
	_pad(JOY_BUTTON_Y)
	check(_state().phase=="sort" and _state().device==Controls.CONTROLLER,"Controller opens")
	check(String(view.activity.get_node("Tip").text).contains("Triângulo"),"Custom assignment shown")
	_axis(JOY_AXIS_LEFT_X,.41)
	check(_state().navigation==0,"Small deflection ignored")
	_axis(JOY_AXIS_LEFT_X,.78)
	_axis(JOY_AXIS_LEFT_X,.84)
	_axis(JOY_AXIS_LEFT_X,.58)
	_axis(JOY_AXIS_LEFT_X,.63)
	check(_state().navigation==1,"Only one movement under noisy held stick")
	_axis(JOY_AXIS_LEFT_X,.16);_axis(JOY_AXIS_LEFT_X,.85)
	check(_state().navigation==2,"Neutral resets latch")
	_pad(JOY_BUTTON_DPAD_RIGHT)
	check(_state().navigation==0,"Dpad wraps")
	_pad(JOY_BUTTON_Y);_advance()
	var c:Vector3i=_state().card
	check(c.z==1,"Second letter is returned")
	_pad(JOY_BUTTON_Y);_advance()
	check(_state().index==1 and _state().errors==1,"Square originally addressed to plaza refused")
	_pad(JOY_BUTTON_DPAD_RIGHT);_pad(JOY_BUTTON_Y);_advance()
	check(_state().index==2 and _state().clean==1,"Original sender accepted")


func _pointer() -> void:
	test("pointer ownership and device changes")
	_open()
	var start:=_at(100)
	_mouse(start,true);_mouse(start+Vector2(520,0),false)
	check(_state().phase=="welcome","Release outside does nothing")
	_mouse(start,true);_mouse(start,false)
	check(_state().phase=="sort","Click to start")
	_mouse(_at(0),true,true);_mouse(_at(0),false)
	check(_state().phase=="sort","Double-click does not dispatch through page transition")
	_move(_at(2));_key(KEY_O)
	check(_state().navigation==0 and root.gui_get_focus_owner().name=="DeskChoice0","Keyboard resumes after mouse")
	_touch(_at(3),true,4)
	_touch(_at(1),true,5);_touch(_at(1),false,5)
	_mouse(_at(1),true,false,true);_mouse(_at(1),false,false,true)
	_key(KEY_K)
	check(_state().phase=="sort","Second finger, emulated mouse and key cannot steal active drag")
	_move(_at(0),4)
	check(_state().dragging,"Paper follows first finger")
	_touch(_at(0),false,4,true)
	check(_state().phase=="sort" and not _state().dragging and _state().errors==0,"System canceled drag")
	_touch(_at(3),true);_move(Vector2.ZERO,0);_touch(Vector2.ZERO,false)
	check(_state().phase=="sort" and _state().errors==0,"Drop outside returns paper")
	_tap(_at(3))
	check(_state().reading,"Tap paper opens reading")
	_touch(_at(3),true);_move(_at(0),0);_touch(_at(0),false)
	check(_state().phase=="sent" and not _state().dragging,"Drag into bag")
	_advance()
	_mouse(_at(3),true);_move(_at(2));_mouse(_at(2),false)
	check(_state().phase=="sent","Mouse drag")
	_advance()
	_tap(_at(1))
	check(_state().phase=="sent","Tap on correct bag")


func _modal() -> void:
	test("suspension, focus loss and cancel")
	_open()
	_key(KEY_K);_key(KEY_K);_advance(.08)
	var t:float=_state().progress
	view.set_suspended(true)
	_advance(5);_key(KEY_ESCAPE)
	check(not _state().confirming_leave and _state().progress==t,"Suspended table ignores time and confirm")
	view.set_suspended(false)
	_pad(JOY_BUTTON_B)
	_advance(2.0)
	check(_state().confirming_leave and _state().progress==t,"Exit prompt freezes flight")
	_key(KEY_ESCAPE)
	_advance()
	check(_state().index==1,"Resume same trajectory")
	_touch(_at(3),true);_move(_at(1),0)
	view.activity.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_touch(_at(1),false)
	check(_state().suspended and not _state().dragging,"Focus loss releases paper")
	view.activity.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	_touch(_at(1),false)
	check(_state().phase=="sort","Late release ignored after focus loss")
	_key(KEY_ESCAPE);_key(KEY_O);_key(KEY_K)
	check(cancelled==1 and finished.is_empty() and _state().ended,"Cancel emits one signal and no result")
	_key(KEY_K);view.request_back()
	check(cancelled==1 and finished.is_empty(),"Late input ignored")
	_open()
	view.request_back()
	check(cancelled==1 and finished.is_empty(),"Intro back returns directly to world")


func _lifecycle() -> void:
	test("same-day retry, old instances and preserved public artwork")
	_open(60,{},{"stamp":"boat","clean":6,"returned":false})
	check(_state().previous_mark=="boat","Prior stamp shown")
	var old := view.activity
	_key(KEY_K);_tap(_at(1));_advance()
	check(_state().errors==1,"Refused before restart")
	_open(60)
	check(_state().previous_mark=="" and _state().errors==0,"Starting a missed edition does not imply prior visit")
	old.finished.emit({"score":100})
	old.cancelled.emit()
	old.cue_requested.emit("post_stamp")
	check(finished.is_empty() and cancelled==0 and cues.is_empty(),"Retired round cannot signal")
	for i in 20:
		_open()
		_key(KEY_K)
		view.request_back();_tap(_at(101))
		check(cancelled==1 and finished.is_empty(),"Repeated open/leave")
	check(not view.begin("absent",4) and view.snapshot().is_empty(),"Unknown activity cannot stay open")


func _select(id:int,device:int) -> void:
	if device==Controls.TOUCH:
		_tap(_at(id))
	else:
		if id<100:
			for n in 3:
				if int(_state().navigation)==id:break
				if device==Controls.KEYBOARD:_key(KEY_O)
				else:_pad(JOY_BUTTON_DPAD_RIGHT)
		if device==Controls.KEYBOARD:_key(KEY_K)
		else:_pad(JOY_BUTTON_Y)


func _paths() -> void:
	test("equivalent full runs")
	for day: int in [4,60]:
		for device: int in [Controls.KEYBOARD,Controls.CONTROLLER,Controls.TOUCH]:
			for mode: String in ["flawless","retry","guided"]:
				_open(day,{"reduced_effects":mode=="guided"})
				_select(100,device)
				var clean:=0
				for i in 6:
					var target:=Round.destination(_state().card)
					if (i==2 and mode=="retry") or mode=="guided":
						_select((target+1)%3,device)
						_advance()
						_select((target+2)%3,device)
						_advance()
					else:clean+=1
					_select(target,device);_advance()
					check(int(_state().index)==i+1,"Delivery advanced once")
				check(_state().phase=="sign","Can select public mark")
				_select(1,device);_advance()
				check(_state().phase=="review" and finished.is_empty(),"Preview before commit")
				_tap(_at(101))
				_select(2,device);_advance()
				_select(100,device)
				var expected={"score":roundi(clean*100.0/6),"distinction":clean==6,"work":{"stamp":"boat","clean":clean,"returned":day>4}}
				check(finished==[expected] and cancelled==0,"Expected receipt")
				check(finished.size()==1 and Records.valid_result("post",day,finished[0]),"Receipt accepted by campaign records")
				check(cues.count("post_stamp")==2 and cues.count("post_slide")==6 and cues.count("post_return")==2*(6-clean),"Audio cue counts")
				rows.append({"day":day,"device":device,"mode":mode,"result":finished[0] if finished else {}})


func _measure() -> void:
	var p := view.activity
	var bounds:=Rect2(Vector2.ZERO,p.size)
	var arts:=p.stage as Table
	var r:=arts.fitted()
	r.position+=arts.position
	for label_id: String in ["Kicker","Season","Title","Ticket","Voice","Tip"]:
		var label:=p.get_node(label_id) as Label
		var ll:=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size"))
		check(ll.x<=label.size.x+.5,"%s shows full text" % label_id)
		check(bounds.encloses(label.get_rect()),"%s stays inside panel" % label_id)
		check(not r.intersects(label.get_rect()),"%s avoids surface" % label_id)
	for btn:Button in p._buttons:
		if btn.visible:
			check(bounds.encloses(btn.get_rect()),"Footer inside panel")
			var textsize := btn.get_theme_font("font").get_string_size(btn.text,HORIZONTAL_ALIGNMENT_LEFT,-1,btn.get_theme_font_size("font_size"))
			check(textsize.x<=btn.size.x-3,"Action fits")
	if _state().phase=="sort" or _state().phase=="sign":
		for j in 3:
			check(p._objects[j].size.x>=44 and p._objects[j].size.y>=44,"Touch target size")
			check(arts.target(arts.page_at(_at(j)))==j,"Hit region and art still match after resize")


func _layouts() -> void:
	test("adaptive sizing and legibility")
	for dimensions: Vector2 in [GameView.PREFERRED,Vector2(480,304),Vector2(568,350),Vector2(840,342)]:
		for large: bool in [false,true]:
			_open(60,{"large_story_text":large,"weather":"rain","reduced_effects":large},{"stamp":"leaf"})
			view.size=dimensions
			await process_frame
			_measure()
			_tap(_at(100))
			_measure()
			_tap(_at(0))
			_measure()
			_advance()
			_measure()
			_tap(_at(3))
			_measure()
			view.request_back()
			_measure()
			view.request_back()
			for i in 5:
				_tap(_at(Round.destination(_state().card)));_advance()
			_measure()
			_tap(_at(1));_advance()
			_measure()
