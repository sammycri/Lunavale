extends SceneTree
## Rule boundaries and input parity for the four activities following the post.
const View=preload("res://scripts/festivals/game_view.gd")
const Bindings=preload("res://scripts/control_bindings.gd")
const DAYS={"linen":13,"boats":19,"stones":33,"broth":46}
const CUSTOM:={"keys":{"interact":[KEY_K],"move_left":[KEY_U],"move_right":[KEY_O]},"buttons":{"interact":JOY_BUTTON_Y}}
var id:=""
var view:View
var checks:=0
var failures:=0
var leaves:=0
var result:Dictionary
var deliveries:=0
var sounds:Array[String]
var kind:="keyboard"
var records:=[]
var groups:={}

func _initialize() -> void:run.call_deferred()

func run() -> void:
	Bindings.apply(CUSTOM)
	view=View.new()
	root.add_child(view)
	view.size=View.PREFERRED
	view.position=Vector2(92,27)
	view.finished.connect(func(work:Dictionary):
		deliveries+=1
		result=work)
	view.cancelled.connect(func():leaves+=1)
	view.cue_requested.connect(func(n:String):sounds.append(n))
	await process_frame
	var args:=OS.get_cmdline_user_args()
	for name_:String in DAYS:
		if args.size() and not name_ in args:continue
		id=name_
		var before:=checks
		call("model_"+id)
		common()
		var ref:={}
		for input_:String in ["keyboard","pad","touch"]:
			kind=input_
			setup(2,kind=="touch")
			call("play_"+id)
			verify(deliveries==1 and not result.is_empty(),"delivered once")
			if not ref:ref=result
			verify(ref==result,"identical across devices")
			view.request_back()
			verify(deliveries==1 and leaves==0,"single terminal")
			records.append({"id":id,"device":kind,"receipt":result,"sounds":sounds.duplicate()})
		groups[id]=checks-before
		await process_frame
	view.queue_free()
	await process_frame
	var report:=OS.get_environment("LUNAVALE_E8_REPORT")
	if report:
		var file=FileAccess.open(report,FileAccess.WRITE)
		file.store_string(JSON.stringify({"checks":checks,"failed":failures,"groups":groups,"runs":records}," "))
		file.close()
	print("E8 workshop: %d checks, %d failures. %s"%[checks,failures,groups])
	quit(1 if failures or checks==0 else 0)

func verify(b:bool,what:String) -> void:
	checks+=1
	if not b:
		failures+=1
		if failures<20: push_error("%s %s — %s"%[id,kind,what])

func setup(year:=1,compact:=false,previous:Dictionary={}) -> void:
	result={}
	deliveries=0
	leaves=0
	sounds.clear()
	view.size=Vector2(480,304) if compact else View.PREFERRED
	view.begin(id,DAYS[id]+56*(year-1),previous,{"bindings":CUSTOM,"large_story_text":compact,"reduced_effects":compact})
	view.activity.set_process(false)

func wait_(t:=3.0) -> void:view.activity.advance_time(t)

func send(which:String) -> void:
	if kind=="pad":
		var button:=InputEventJoypadButton.new()
		button.pressed=true
		button.button_index={"ok":JOY_BUTTON_Y,"left":JOY_BUTTON_DPAD_LEFT,"right":JOY_BUTTON_DPAD_RIGHT,"up":JOY_BUTTON_DPAD_UP,"down":JOY_BUTTON_DPAD_DOWN,"back":JOY_BUTTON_B}[which]
		root.push_input(button,true)
	else:
		var key:=InputEventKey.new()
		key.keycode={"ok":KEY_K,"left":KEY_U,"right":KEY_O,"up":KEY_UP,"down":KEY_DOWN,"back":KEY_ESCAPE}[which]
		key.physical_keycode=key.keycode
		key.pressed=true
		root.push_input(key,true)

func point(ix:int) -> Vector2:
	var button:=view.activity._control(ix)
	if not button:return Vector2(-100,-100)
	return button.get_global_transform_with_canvas()*(button.size*.5)

func touch(p:Vector2,pressed:bool,idx:=0) -> void:
	var t:=InputEventScreenTouch.new()
	t.position=p
	t.pressed=pressed
	t.index=idx
	root.push_input(t,true)

func hit(ix:int,cols:=0) -> void:
	verify(view.activity._control(ix)!=null,"valid target %d in %s"%[ix,view.snapshot().phase])
	if kind=="touch":
		touch(point(ix),true)
		touch(point(ix),false)
		return
	for i in 12:
		var from:=view.activity.navigation
		if ix==from:send("ok");return
		if (from<100)!=(ix<100):
			send("down")
		elif cols>0 and from<100 and (from/cols)!=(ix/cols):
			send("down" if ix>from else "up")
		else:
			send("right")
	verify(false,"cannot focus target %d"%ix)

func common() -> void:
	kind="keyboard"
	setup()
	verify(view.snapshot().phase=="welcome","welcome")
	send("back")
	verify(leaves==1 and result.is_empty(),"cancel before play")
	setup()
	hit(100)
	var prior:=view.snapshot()
	view.set_suspended(true)
	send("ok")
	wait_(100)
	view.set_suspended(false)
	verify(view.snapshot()==prior,"suspended at launch")
	view.request_back()
	verify(view.snapshot().confirming_leave,"deliberate leave")
	wait_(100)
	send("ok")
	verify(view.snapshot().phase==prior.phase,"decision untouched")
	view.request_back()
	hit(101)
	verify(leaves==1 and deliveries==0,"cancel during play")

func model_linen() -> void:
	const Round=preload("res://scripts/festivals/linen_round.gd")
	var r:=Round.new()
	var previous:={"motifs":[0,0],"cells":[4,3]}
	r.begin(2,previous)
	previous.cells[0]=6
	verify(r.sample().cells[0]==4,"old art isolated")
	for year in [1,2]:
		for a in 9:
			for b in 9:
				r.begin(year,{},a%2==1)
				r.command("start")
				r.choose(3+int(year>1))
				verify(r.phase==&"matrix","matrix unavailable")
				r.choose(0)
				r.choose(a)
				r.advance(1)
				var leaf:=(b%4)%(3+int(year>1))
				r.choose(leaf)
				r.choose(b)
				if b==a:
					verify(r.phase==&"position" and r.cells==[a] and r.blocked,"same cell blocked")
					continue
				r.advance(1)
				r.command("print")
				r.command("open")
				r.advance(30)
				verify(r.phase==&"closed" and not r.result(),"physical print awaits opening")
				r.command("open")
				r.advance(1)
				r.command("hang")
				r.advance(1)
				verify(r.result()=={"score":100,"distinction":leaf!=0,"work":{"motifs":[0,leaf],"cells":[a,b]}},"every arrangement survives hanging")
				r.command("undo")
				verify(r.cells==[a] and r.motifs==[0] and not r.result(),"retain first after editing")
	setup(2,true)
	hit(100)
	var s:Control=view.activity.stage
	var dst:Vector2=s.screen_at(Vector2(390,98))
	touch(point(3),true)
	touch(point(0),true,1)
	touch(dst,false,1)
	verify(view.snapshot().phase=="matrix","second finger ignored")
	touch(dst,false)
	wait_()
	verify(view.snapshot().work=={"cells":[2],"motifs":[3]},"drag maps to same stitch")
	touch(point(0),true)
	touch(point(0),false)
	var size_:Vector2=view.activity._control(0).size
	verify(size_.x>=40 and size_.y>=40,"enlarged grid accessible at 480x304")

func play_linen() -> void:
	hit(101)
	wait_(4)
	hit(100)
	hit(3,2)
	hit(2,3)
	wait_()
	hit(1,2)
	hit(2,3)
	verify(view.snapshot().blocked,"rejected occupied")
	hit(7,3)
	wait_()
	for i in 4:
		hit(100)
		wait_()
	verify(result.get("work")=={"motifs":[3,1],"cells":[2,7]},"kept own cloth")
	verify(sounds==["linen_open","linen_leaf","linen_leaf","linen_roll","linen_open","linen_pin"],"cue order")

func model_boats() -> void:
	const Round=preload("res://scripts/festivals/boats_round.gd")
	var r:=Round.new()
	for year_ in [1,2,3]:
		for pilot in [false,true]:
			var baseline:={}
			for mode:int in [30,60,120,0]:
				r.begin(year_)
				verify(r.course==(year_-1)%2,"edition")
				r.command("step" if mode==0 else "start")
				r.advance(.67)
				for s in 27:
					if pilot:
						var n:=drive(r.snapshot())
						r.set_trim(move_toward(r.trim,n,1))
					if mode==0:
						for sub in 2:
							var before:=r.tick
							r.advance(50)
							verify(r.tick==before,"wait indefinitely")
							r.command("pulse")
							for i in 2:r.advance(.125)
					else:
						for i in mode:r.advance(1.0/mode)
					verify(r.tick==(s+1)*60,"exact fixed steps")
				r.advance(1)
				verify(r.phase==&"review","docked")
				verify(r.gates==(15 if pilot else 0),"skill matters")
				verify(r.grounded==0,"safe course")
				if not baseline:baseline=r.result()
				verify(r.result()==baseline,"frame rate and step parity")
	r.begin(1)
	r.command("start")
	r.advance(.67)
	r.set_trim(6)
	verify(r.trim==2,"sail limit")
	for i in 40:r.advance(.1)
	var stamp:=r.tick
	verify(r.phase==&"grounded" and r.grounded==1,"bank")
	r.advance(90)
	r.command("release")
	r.advance(.45)
	verify(r.tick==stamp and abs(r.y)==.78 and r.trim==0 and r.speed==0,"release at same x")
	setup()
	hit(100)
	wait_(.67)
	var from:=point(0)
	var to:Vector2=view.activity.surface.screen_at(Vector2(564,205))
	touch(from,true)
	touch(to,false)
	verify(view.snapshot().trim==2,"drag to deep trim")
	var before:int=view.snapshot().tick
	view.activity.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	wait_(10)
	view.activity.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	wait_(10)
	verify(view.snapshot().tick==before and view.snapshot().step,"explicit resumption after blur")

func drive(s:Dictionary) -> int:
	return clampi(roundi(((s.target-s.lateral)*.80-.26*s.wind-.35*s.speed)/.33),-2,2)

func play_boats() -> void:
	hit(101)
	wait_()
	for turn in 54:
		var state:=view.snapshot()
		var n:=drive(state)
		if n!=state.trim:
			if kind=="touch":hit(0 if n<state.trim else 1)
			else:send("up" if n<state.trim else "down")
		hit(100)
		for f in 4:wait_(.1)
	wait_()
	verify(view.snapshot().phase=="review","finished all segments")
	hit(100)
	verify(result.get("score")==100 and result.get("work",{}).get("course")==1,"perfect second route")
	verify(sounds.count("boats_gate")==4 and "boats_dock" in sounds,"bell at each gate")

func model_stones() -> void:
	const Round=preload("res://scripts/festivals/stones_round.gd")
	var r:=Round.new()
	for trial in 108:
		var silence:=trial%4
		var seq:=trial/4
		r.begin(2,{"notes":[0,2,1,3]},bool(trial%2))
		verify(r.familiar and r.prompt==[0,2,1,3],"previous phrase leads")
		r.command("start")
		r.advance(5)
		for j in 4:
			r.choose([3,1,2,2][j])
			r.advance(.31)
		verify(r.phase==&"compare" and r.matched==3 and r.comparison==11,"position-by-position matching")
		r.command("compose")
		r.choose(silence)
		var expect:=[0,0,0,0]
		for j in 4:
			if j!=silence:
				expect[j]=seq%3+1
				r.choose(3)
				verify(r.phase==&"compose","second rest rejected")
				r.choose(seq%3)
				r.advance(.31)
				seq/=3
		verify(r.phase==&"select" and r.composition==expect,"compose every legal pattern")
		r.command("confirm")
		r.advance(4)
		verify(r.result()=={"score":75,"distinction":false,"work":{"notes":expect,"echo":3}},"saved exact phrase")
		r.command("edit")
		r.choose(silence)
		r.choose((silence+1)%4)
		verify(r.composition.count(0)==1 and r.composition[(silence+1)%4]==0,"move rest swaps notes")
	for invalid in [[0,0,1,2],[1,2,3,1],["1",0,2,3],[0,2,3,3.5],[2,1]]:
		r.begin(2,{"notes":invalid})
		verify(not r.familiar and r.prompt==[3,3,0,2],"safe default")
	var times:=[]
	var watch:=[0]
	r.begin(2)
	r.cue_requested.connect(func(id_:String):times.append([id_,watch[0]]))
	r.command("start")
	for i in 300:
		watch[0]+=1
		r.advance(.01)
	verify(times==[["stones_3",51],["stones_3",109],["stones_2",225]],"separate attacks, 580ms apart and silent rest")
	r.choose(2)
	r.advance(.31)
	r.command("listen")
	r.advance(4)
	verify(r.response==[3],"replay preserves partial echo")
	r.command("undo")
	verify(r.response.is_empty(),"undo allowed")

func play_stones() -> void:
	hit(101)
	hit(0)
	wait_(.32)
	hit(100)
	wait_(3)
	hit(101)
	verify(view.snapshot().guide,"mute-friendly assistance")
	for j in [2,2,3,1]:
		hit(j)
		wait_(.32)
	hit(100)
	hit(2)
	for j in [1,2,0]:
		hit(j)
		wait_(.32)
	hit(2)
	hit(0)
	hit(100)
	wait_(3)
	hit(101)
	wait_(3)
	hit(100)
	verify(result=={"score":100,"distinction":true,"work":{"notes":[0,3,2,1],"echo":4}},"new phrase and matching echo")

func model_broth() -> void:
	const Round=preload("res://scripts/festivals/broth_round.gd")
	var r:=Round.new()
	for yr in [1,2]:
		for variant in 36:
			r.begin(yr,{},variant%2==1)
			r.command("start")
			var hits_:=0
			var last_:={}
			for client in 3:
				verify(r.client==client and r.phase==&"vessel","patron awaits")
				var v:=variant/12
				var topping:=variant%3
				var level:=1+((variant/3)%4)
				last_={"vessel":v,"level":level,"topping":topping}
				r.choose(v)
				r.advance(1)
				r.choose(1)
				r.command("top")
				verify(r.level==0 and r.phase==&"measure" and r.rejected=="empty","cannot plate empty")
				for i in 5:
					r.choose(0)
					r.choose(0)
					r.advance(1)
				verify(r.level==4 and r.rejected=="full","rim is limit")
				for i in range(level,4):
					r.choose(1)
					r.advance(.54)
				r.command("top")
				r.choose(topping)
				r.advance(.55)
				verify(r.actual()==last_,"cooked correct composition")
				var exact_:=(r.recipe()==last_)
				r.command("serve")
				if not exact_:
					verify(not r.discrepancy().is_empty() and r.phase==&"different","must confirm mismatched portion")
					r.command("anyway")
				else:hits_+=1
				r.advance(4)
				verify(r.phase==&"received" and r.exact==hits_ and r.delivered.size()==client+1,"count actual delivered")
				r.command("next")
			last_["exact"]=hits_
			verify(r.result().work==last_ and r.result().score==roundi(100*hits_/3.0),"keeps last actual portion")
	r.command("start")
	verify(not r.result() and not r.delivered and not r.exact,"restart at counter")
	r.choose(2)
	r.advance(1)
	r.choose(0)
	r.advance(1)
	r.command("top")
	r.choose(1)
	r.advance(1)
	r.command("adjust")
	verify(r.vessel==2 and r.level==1 and r.topping<0,"unseason")
	r.command("vessel")
	verify(r.phase==&"vessel" and not r.level and r.vessel<0,"switch bowl")

func play_broth() -> void:
	hit(100)
	for client in 3:
		var want:Dictionary=view.snapshot().order
		hit(want.vessel)
		wait_()
		for n:int in want.level+1:
			hit(0)
			wait_()
		hit(1)
		wait_()
		hit(100)
		hit(want.topping)
		wait_()
		hit(100)
		wait_()
		verify(view.snapshot().phase=="received" and view.snapshot().client==client,"patron reaction visible before next")
		hit(100)
	hit(100)
	verify(result=={"score":100,"distinction":true,"work":{"exact":3,"vessel":0,"level":2,"topping":2}},"second winter menu")
	verify(sounds.count("broth_serve")==3 and sounds.count("broth_return")==3,"physical exchanges")
