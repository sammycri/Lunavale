extends "res://scripts/festivals/craft_clock.gd"
const Course=preload("res://scripts/festivals/boats_course.gd")
const TICKS:=1620
const HZ:=60
const DT:=1.0/HZ
const WIDTH:=.25
const TRAIL:=30
var course:=0
var step_mode:=false
var tick:=0
var trim:=0
var y:=0.0
var speed:=0.0
var gates:=0
var grounded:=0
var wake:Array[int]
var crossed_ago:=1000
var trail:PackedVector2Array
var tail:=0
var count:=0
var budget:=0
var accum:=0.0

func reset() -> void:
	course=posmod(year-1,2)
	step_mode=false
	tick=0
	trim=0
	y=0.0
	speed=0.0
	gates=0
	grounded=0
	wake.clear()
	crossed_ago=1000
	trail.resize(TRAIL)
	tail=0
	count=0
	budget=0
	accum=0

func x() -> float:
	return float(tick)/TICKS

func wind(ahead:=0.0) -> float:
	return sin((x()+ahead/27)*TAU*2.25+.52+course*PI)

func target() -> float:
	return Course.CENTERS[course][wake.size()] if wake.size()<4 else 0.0

func hits() -> int:
	return (gates&1)+((gates>>1)&1)+((gates>>2)&1)+((gates>>3)&1)

func active() -> bool:
	return phase==&"afloat"

func _trail() -> void:
	trail[tail]=Vector2(x(),y)
	tail=(tail+1)%TRAIL
	count=mini(count+1,TRAIL)

func trail_point(i:int) -> Vector2:
	return trail[posmod(tail-1-i,TRAIL)]

func _tick() -> void:
	tick+=1
	crossed_ago+=1
	speed=move_toward(speed,.33*trim+.26*wind(),1.5*DT)
	y+=DT*speed
	if tick%5==0:_trail()
	var gate:=wake.size()
	if gate<4 and x()>=Course.GATES[gate]:
		crossed_ago=0
		if abs(y-target())<=WIDTH:
			gates|=1<<gate
			cue_requested.emit("boats_gate")
		wake.append(roundi(100*clampf(y,-1,1)))
		revision+=1
	if abs(y)>1.0:
		y=signf(y)
		grounded|=1<<wake.size()
		accum=0
		budget=0
		cue_requested.emit("boats_ground")
		enter(&"grounded")
	elif tick>=TICKS:
		enter(&"docking",.75,.2,.56,"boats_dock")

func idle(dt:float) -> void:
	if not active() or (step_mode and budget<=0):return
	# A stalled frame cannot carry the hull past a gate unseen.
	var rate:=1.0 if not step_mode else (6.0 if reduced else 2.0)
	accum+=minf(dt,.125)*rate
	while accum+.00000001>=DT and active():
		accum-=DT
		if step_mode:budget-=1
		_tick()
		if step_mode and budget<=0:
			accum=0.0
			revision+=1
			return

func moving() -> bool:
	return super.moving() or (active() and (not step_mode or budget>0))

func set_trim(value:int) -> void:
	if not active() or (step_mode and budget>0):return
	var n:=clampi(value,-2,2)
	if trim!=n:
		trim=n
		cue_requested.emit("boats_trim")
		revision+=1

func choose(ix:int) -> void:
	if ix==0:set_trim(trim-1)
	if ix==1:set_trim(trim+1)

func command(action:String) -> void:
	match action:
		"start","step":
			if phase in [&"welcome",&"review"]:
				reset()
				step_mode=action=="step"
				_trail()
				enter(&"launch",.67,.15,.25,"boats_launch")
		"demo":
			if phase==&"welcome":enter(&"demo",3.8,3.8)
		"stop_demo":
			if phase==&"demo":enter(&"welcome")
		"pulse":
			if active() and step_mode and budget==0:
				budget=30
				revision+=1
		"rest":
			if active() and not step_mode:
				step_mode=true
				accum=0
				revision+=1
		"run":
			if active() and step_mode and not budget:
				step_mode=false
				revision+=1
		"release":
			if phase==&"grounded":enter(&"release",.45,.16,.18,"boats_release")

func settle() -> void:
	match phase:
		&"launch":enter(&"afloat")
		&"release":
			y*=.78
			trim=0
			speed=0
			tail=0
			count=0
			_trail()
			if tick>=TICKS:enter(&"docking",.75,.2,.56,"boats_dock")
			else:enter(&"afloat")
		&"docking":enter(&"review")
		&"demo":enter(&"welcome")

func result() -> Dictionary:
	if phase!=&"review":return {}
	return {"score":hits()*25,"distinction":gates==15 and grounded==0,
		"work":{"course":course,"gates":gates,"grounded":grounded,"wake":wake.duplicate()}}

func snapshot() -> Dictionary:
	return {"course":course,"tick":tick,"x":x(),"lateral":y,"speed":speed,
		"wind":wind(),"target":target(),"trim":trim,"step":step_mode,"budget":budget,
		"gates":gates,"grounded":grounded,"wake":wake.duplicate()}
