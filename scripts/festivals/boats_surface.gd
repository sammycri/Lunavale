extends "res://scripts/festivals/craft_surface.gd"
const Round=preload("res://scripts/festivals/boats_round.gd")
const Course=Round.Course
const SEA:=Color("#b8fff9")
const FOAM:=Color(.86,1,.95,.65)
const RAIL:=512
var r:Round:
	get:return clock as Round
var bounds:=Rect2(0,0,768,256)
var displayed:=0.0
var _last:=0.0

func wants_ambient() -> bool:return true

func hit(ix:int) -> Rect2:
	return Rect2(RAIL,28+ix*100,128,100)

func drag_trim(p:Vector2) -> int:
	return clampi(roundi((p.y-128)/37),-2,2)

func at(x:float,y:float) -> Vector2:
	return Course.channel_point(bounds,x,y)

func paint_step(dt:float) -> void:
	var goal:=float(drag_trim(pointer) if dragging>=0 else r.trim)
	displayed=goal if r.reduced else move_toward(displayed,goal,dt*8)
	if displayed!=_last:
		_last=displayed
		queue_redraw()
	super.paint_step(dt)

func _ring(p:Vector2,w:float,color:Color) -> void:
	pose(p,0,Vector2(1,.35))
	draw_arc(Vector2.ZERO,w,0,TAU,24,color,1.8)
	pose()

func _wave(t:float) -> void:
	# Groups of broken glints move downstream. Keep their spatial identity
	# when the camera follows the hull.
	for i in 36:
		var x:=fposmod(i*.623+t*.007,1.0)
		var y:=sin(i*2.32)*.95
		var w:=.5+.5*sin(i*3.8+t*1.45)
		var p:=at(x,y)
		if p.x<0 or p.x>RAIL:continue
		var tint:=Color(.7,1,1,.07+.23*w)
		draw_line(p.round(),p.round()+Vector2(3+7*w,0),tint,1)
		draw_line(p.round()+Vector2(-3,2),p.round()+Vector2(1,2),tint,1)

func _path(ghost:bool) -> void:
	var w:Array=r.previous.get("wake",[]) if ghost else r.wake
	if w.size()!=4:return
	var points:=PackedVector2Array()
	for i in 65:
		var x:=i/64.0
		points.append(at(x,Course.remembered(w,x)))
	draw_polyline(points,Color(.78,1,.96,.60),1.6)

func _buoys(t:float,next:int) -> void:
	for i in 4:
		var p:=at(Course.GATES[i],Course.CENTERS[r.course][i])
		if p.x< -24 or p.x>RAIL+20:continue
		var active:=i==next
		var hit_:=bool(r.gates&(1<<i)) or (r.phase==&"demo" and i<next)
		var tint:=Color.WHITE if i>=next or hit_ else Color(.68,.70,.69,.8)
		# Borders of the open corridor are exactly +/-20px at full scale.
		var a:=p-Vector2(0,20)
		var b:=p+Vector2(0,20)
		var color:=Color(1,.92,.63,.9) if active else Color(.7,.95,1,.46)
		draw_dashed_line(a,b,color,1.5,3)
		for j in 2:
			var n:=Vector2(0,sin(t*2+i+j))
			var contact:=a-Vector2(0,6) if not j else b+Vector2(0,12)
			_ring(contact,10.0+n.y,FOAM)
			object("boats_buoy_%d"%j,contact+n-Vector2(0,9),tint,.73)
			var edge:=a if j==0 else b
			draw_line(edge-Vector2(5,0),edge+Vector2(5,0),color,2)
		if active:
			draw_polyline(PackedVector2Array([p+Vector2(-12,-4),p+Vector2(-7,0),p+Vector2(-12,4)]),GOLD,2)
		elif i<next:
			if hit_:
				draw_polyline(PackedVector2Array([p+Vector2(-5,0),p+Vector2(-2,4),p+Vector2(5,-4)]),GOLD,2)
			else:
				draw_line(p-Vector2(4,4),p+Vector2(4,4),Color.WHITE,2)
				draw_line(p+Vector2(-4,4),p+Vector2(4,-4),Color.WHITE,2)
		if i==next-1 and hit_ and r.crossed_ago<46 and not r.reduced:
			var f:=r.crossed_ago/46.0
			_ring(p,9+38*f,Color(1,.94,.73,1-f))

func _wake(pos:Vector2) -> void:
	if r.count<2:return
	var a:=pos
	for i in r.count:
		var point:=r.trail_point(i)
		var b:=at(point.x,point.y)
		if a.distance_to(b)>.1:
			var f:=float(i)/r.count
			var d:=(a-b).normalized().orthogonal()*(2+f*8)
			for s in [-1,1]:
				draw_line(a+s*d,b+s*d,Color(.78,1,.94,.7*(1-f)),1.4)
		a=b

func _boat(pos:Vector2,trim_:float,drift:float,t:float) -> void:
	shadow(pos+Vector2(1,5),Vector2(21,7),Color(.0,.14,.16,.48))
	pose(pos,.45*drift)
	object("boats_hull",Vector2.ZERO,Color.WHITE,.75)
	# The cloth rotates about the socket in the keel, never its center.
	pose(pos,trim_*.33+.03*sin(2.9*t))
	paint("boats_sail",Rect2(-25,-34,28,35))
	pose()

func _hud(force:float,trim_:float,active:bool) -> void:
	var tex:=Art.texture("boats_desk")
	draw_texture_rect_region(tex,Rect2(RAIL,0,128,256),Rect2(512,0,128,256),Color(.89,.81,.67))
	draw_rect(Rect2(RAIL,0,3,256),INK)
	# Weather vane built into the top of the wooden trim rail.
	draw_rect(Rect2(RAIL+3,0,125,40),Color(.12,.17,.13,.83))
	text_at("Rajada",Rect2(RAIL+5,4,66,28),15,Color.WHITE)
	var ox:=Vector2(RAIL+86,18)
	pose(ox,force*1.25)
	paint("boats_flag",Rect2(-2,-6,25,12))
	pose()
	draw_circle(ox,3,GOLD)
	var track:=Vector2(543,128)
	draw_line(track-Vector2(0,74),track+Vector2(0,74),INK,5)
	for i in range(-2,3):
		draw_circle(track+Vector2(0,37*i),3.5,GOLD)
	var knob:=track+Vector2(0,37*trim_)
	draw_circle(knob,9,INK)
	draw_circle(knob,6,GOLD)
	draw_line(knob,knob+Vector2(19,0),INK,2)
	for i in 2:
		var s:=-1 if i==0 else 1
		var p:=Vector2(595,128+60*s)
		draw_circle(p,21,Color(.22,.15,.07,.78))
		draw_polyline(PackedVector2Array([p+Vector2(-10,-4*s),p+Vector2(0,5*s),p+Vector2(10,-4*s)]),GOLD,3)
		if selected==i and active:select_corners(Rect2(p-Vector2.ONE*23,Vector2.ONE*46))
	text_at("Vela",Rect2(558,112,74,29),20,INK)
	for i in 4:
		var p:=Vector2(538+i*25,234)
		draw_circle(p,8,INK)
		if r.gates&(1<<i):draw_circle(p,5,GOLD)
		elif i<r.wake.size():draw_line(p-Vector2(3,0),p+Vector2(3,0),Color.WHITE,2)

func scene() -> void:
	var p:=r.progress()
	var x:=r.x()
	var y:=r.y
	var trim_:=displayed
	var t:=0.0 if r.reduced else age
	var next:=r.wake.size()
	var demo:=r.phase==&"demo"
	if demo:
		x=.24*p
		y=Course.CENTERS[r.course][0]*smoothstep(0,.62,p)
		trim_=signf(y)*sin(PI*p)
		if p>.67:next=1
	if r.phase==&"release":y*=1-.22*smoothstep(0,1,p)
	bounds.position.x=-roundf(256.0*smoothstep(.04,.92,x))
	paint("boats_channel",bounds)
	_wave(t)
	if r.phase==&"welcome" and not r.previous.is_empty():_path(true)
	var moor:=at(1,0)
	var dock:=r.phase in [&"docking",&"review"]
	object("boats_rail",moor+Vector2(40,1),Color.WHITE,.69)
	object("boats_flag",moor+Vector2(22,-18),Color.WHITE,.58)
	if dock:y*=1-smoothstep(0,1,1 if r.phase==&"review" else p)
	var pos:=at(x,y)
	if r.phase==&"grounded" or r.phase==&"release":
		_ring(at(x,r.y),24.0,GOLD)
		object("boats_shingle",at(x,r.y*1.10),Color.WHITE,.47)
	if r.phase==&"review":_path(false)
	else:_wake(pos)
	_buoys(t,next)
	if r.phase==&"launch" and not r.reduced:
		if p>.25:
			var f:=(p-.25)/.75
			_ring(pos,14+f*35,Color(SEA,1-f))
		pos.y-=17*(1-smoothstep(0,.25,p))
	_boat(pos,trim_,r.speed,t)
	_hud(r.wind(1.2),trim_,r.active())
