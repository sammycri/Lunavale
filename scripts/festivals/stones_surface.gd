extends "res://scripts/festivals/craft_surface.gd"
const Round=preload("res://scripts/festivals/stones_round.gd")
const LIT:=Color("#ffe49a")
const THREAD:=Color("#e9bb86")
const CREAM:=Color("#ffedd0")
const FELT:=Color("#512d35")
var r:Round:
	get:return clock as Round

func center(i:int) -> Vector2:
	return Vector2(84+154*i,122)

func slot(i:int,y:=213.0) -> Vector2:
	return Vector2(164+i*104,y)

func slots() -> bool:
	return r.phase in [&"rest",&"select",&"move_rest"]

func hit(ix:int) -> Rect2:
	if slots():return Rect2(slot(ix)-Vector2(50,36),Vector2(100,72))
	return Rect2(center(ix)-Vector2(70,40),Vector2(140,95))

func slab(n:int,p:Vector2,scale_:float,tint:=Color.WHITE) -> void:
	if n<0:return
	object("stones_slab_%d"%n if n else "stones_rest",p,tint,scale_)

func _ring(pos:Vector2,shape:float,fade:float) -> void:
	pose(pos,0,Vector2(1,.39))
	draw_arc(Vector2.ZERO,shape,0,TAU,48,Color(LIT,fade),3.2)
	pose()

func _keys() -> void:
	for i in 4:
		var n:int=Round.KEYS[i]
		var p:=center(i)
		var focus:=selected==i and not slots()
		var active:=r.note==n
		var released:=r.elapsed>=Round.ATTACK
		var after:=clampf((r.elapsed-Round.ATTACK)/.38,0,1)
		var offset:=Vector2(0,2*(1.0-smoothstep(0,.22,after))) if active and released and not r.reduced else Vector2.ZERO
		var tint:=Color(.68,.56,.51) if r.phase==&"compose" and i==3 else Color.WHITE
		shadow(p+Vector2(0,16),Vector2(51,9))
		object("stones_pad",p+Vector2(0,5),tint)
		if active and released and not r.reduced and n:
			_ring(p,52+23*after,1.0-after)
			_ring(p,42+23*after,(1.0-after)*.63)
		slab(n,p-Vector2(0,10)+offset,.97,tint)
		text_at(Round.SIGNS[n],Rect2(p.x-52,145,104,29),15,CREAM)
		if focus or active:
			select_corners(Rect2(p-Vector2(61,39),Vector2(122,91)))
	_mallet()

func spot(n:int,up:bool) -> Vector2:
	return center(Round.KEYS.find(n))-Vector2(12 if up else 0,43 if up else 11)

func _mallet() -> void:
	var loc:=spot(0,false)
	var angle:=-.69
	var ph:=r.phase
	if ph==&"lift":
		var travel:=smoothstep(0,1,r.progress())
		if not r.reduced:
			loc=loc.lerp(spot(r.playing()[0],true),travel)-Vector2(0,32*sin(PI*travel))
	elif r.note>=0:
		var down:=smoothstep(0,Round.ATTACK,r.elapsed)
		var hit_angle:=-1.35 if r.note else -.69
		var top:=spot(r.note,true)
		var contact:=spot(r.note,false)
		var following:=ph==&"listening" and r.beat<3
		var dest:=spot(r.playing()[r.beat+1],true) if following else spot(0,false)
		var takeoff:=.32 if r.note==0 else .20
		if ph==&"tap":takeoff=.17
		var travel:=smoothstep(takeoff,r.duration,r.elapsed)
		if r.reduced:down=1;travel=0
		loc=top.lerp(contact,down).lerp(dest,travel)-Vector2(0,37*sin(PI*travel))
		angle=lerpf(lerpf(-.69,hit_angle,down),-.69,travel)
	# The same mallet crosses from one slab to the next. Its spherical
	# head is the pivot, including when it comes to rest for a silence.
	pose(loc,angle)
	paint("stones_mallet",Rect2(-12,-12,63,49))
	pose()

func _band(notes:Array,y:float,marked:int,label:String,mark_matches:=false) -> void:
	# Four leather tabs sewn onto one strip. The shape itself names the
	# note, so an identical melody can be learned without the audio.
	var ribbon:=Rect2(39,y-24,553,48)
	draw_rect(Rect2(ribbon.position+Vector2(2,3),ribbon.size),SHADOW)
	draw_rect(ribbon,FELT)
	for offset in [-20,20]:
		draw_dashed_line(Vector2(42,y+offset),Vector2(588,y+offset),Color(THREAD,.66),1,3)
	text_at(label,Rect2(43,y-14,67,28),16,CREAM)
	for i in 4:
		var p:=slot(i,y)
		var b:=Rect2(p-Vector2(42,19),Vector2(84,38))
		draw_rect(b,Color("#936051") if i==marked else Color("#694145"))
		if notes.size()>i and int(notes[i])>=0:
			slab(notes[i],p,.47)
		else:text_at(str(i+1),b,17,CREAM)
		if i==marked:select_corners(b)
		if mark_matches:
			var at_:=p+Vector2(33,-1)
			if r.comparison&(1<<i):
				draw_polyline(PackedVector2Array([at_+Vector2(-7,0),at_+Vector2(-3,4),at_+Vector2(4,-4)]),LIT,2)
			else:
				draw_line(at_-Vector2(4,4),at_+Vector2(4,4),CREAM,2)
				draw_line(at_+Vector2(4,-4),at_+Vector2(-4,4),CREAM,2)
	for seam in [549,556,563]:
		draw_line(Vector2(seam,y-8),Vector2(seam+7,y+7),THREAD,2)

func scene() -> void:
	paint("stones_desk",Rect2(Vector2.ZERO,PAGE))
	if r.phase==&"compare":
		_band(r.prompt,119,-1,"Mara")
		_band(r.response,198,-1,"Você",true)
		return
	_keys()
	var label:="Mara"
	var phrase:Array=[]
	var mark:=r.beat
	if not r.composition.is_empty():
		label="Você"
		phrase=r.composition
		if slots():mark=selected
		elif r.phase==&"compose":mark=r.picked
	elif r.phase==&"listening":
		phrase=r.prompt.slice(0,mark+1)
	elif r.phase in [&"answer",&"tap"]:
		phrase=r.prompt if r.guide else r.response
		label="Mara" if r.guide else "Você"
		if mark<0:mark=r.response.size()
	elif r.familiar:
		phrase=r.prompt
		label="Você"
	_band(phrase,207,mark,label)
