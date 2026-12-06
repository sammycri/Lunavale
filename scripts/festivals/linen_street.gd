extends "res://scripts/festivals/paint.gd"
## One working press and one selling bench on the road to the nursery.
## Both poles are firmly planted. The air beneath the line is walkable.
const Picture = preload("res://scripts/festivals/linen_picture.gd")
const POST := Vector2(800,690)
const FABRIC := Vector2(68,34)
const CONTACT := Vector2(754,684)
const DRAW_AREA := Rect2(690,610,104,49)


static func floor_linen(canvas:Node2D, event:Dictionary) -> void:
	var desk:Vector2=event.game_pos
	var market:Vector2=event.stall_pos
	sprite(canvas,"linen_rug",desk+Vector2(-1,17),Color(.87,.85,.86,.95))
	sprite(canvas,"linen_herbs",desk+Vector2(-64,1))
	fit(canvas,"linen_herbs",POST+Vector2(18,-1),Vector2(46,14))
	shade(canvas,desk+Vector2(1,2),Vector2(68,9))
	shade(canvas,market,Vector2(36,7))
	shade(canvas,POST,Vector2(14,4))


static func _arc(start: Vector2,end: Vector2, u:float) -> Vector2:
	return (start.lerp(end,u)+Vector2(0,11.0*u*(1.0-u)*4.0)).round()


static func _tie(canvas: CanvasItem, p:Vector2, tint:Color) -> void:
	fit(canvas,"linen_pin",p+Vector2(0,3),Vector2(3,9),tint)


static func _wind(t:float) -> float:
	# A surge gently opens the fabric toward the east and dies away.
	return .14+.072*sin(t*2.8)+.16*pow(.5+.5*sin(t*.95),3.0)


static func draw_line(canvas:CanvasItem, desk:Vector2, tint: Color,
		roof:float, elapsed:float, reduced:bool, record:Dictionary) -> void:
	var first:=desk+Vector2(54,-6)
	sprite(canvas,"linen_pole",first,tint)
	sprite(canvas,"linen_pole",POST,tint)
	var a:=first+Vector2(4,-83)
	var b:=POST+Vector2(4,-83)
	var prev:=a
	for i:int in range(1,9):
		var p:=_arc(a,b,i*.125)
		canvas.draw_line(prev,p,Color("67422c")*tint,2)
		canvas.draw_line(prev-Vector2.DOWN,p-Vector2.DOWN,Color("efd18b")*tint,1)
		prev=p
	var mine:bool=record.get("has_keepsake",false)
	if roof<=0 and not mine:return
	var breeze := 0.0 if reduced else (1.2 if Game.weather_kind()=="wind" else .68)
	var fade:=tint
	fade.a*=smoothstep(.0,.90,roof)
	if roof>0.0:
		var from := _arc(a,b,.08)
		var sway:=Picture.breeze(from,24,_arc(a,b,.28).y-from.y,_wind(elapsed)*breeze)
		canvas.draw_set_transform_matrix(sway)
		fit(canvas,"linen_hanging_blue",Vector2(12,36),Vector2(24,36),fade)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		_tie(canvas,from+Vector2(4,1),fade)
		_tie(canvas,from+Vector2(19,3),fade)
	var start:=_arc(a,b,.33 if mine else .39)
	var end:=_arc(a,b,.89 if mine else .785)
	var tilt:=end.y-start.y
	var swing:=_wind(elapsed-.38)*breeze
	var mounted:=Picture.breeze(start,FABRIC.x if mine else 48.0,tilt,swing)
	if mine:
		Picture.draw_cloth(canvas,Rect2(Vector2.ZERO,FABRIC),record.get("work",{}),1.0,tint,mounted)
	else:
		canvas.draw_set_transform_matrix(mounted)
		fit(canvas,"linen_hanging_cream",Vector2(24,31),Vector2(48,31),fade)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	_tie(canvas,start+Vector2(4,1),tint if mine else fade)
	_tie(canvas,end+Vector2(-5,1),tint if mine else fade)


static func decor(canvas: CanvasItem, role:String, at:Vector2,
		tint:Color, phase:String, roof:float, elapsed:float, reduced:bool) -> void:
	if phase=="setup" and role=="game":
		fit(canvas,"linen_dyes",at+Vector2(24,-36),Vector2(19,15),tint)
	if role=="stall":
		sprite(canvas,"linen_pot",at+Vector2(38,1),tint)
		if not reduced and roof>.7:
			# A butterfly lands briefly beside the living dye plants.
			_flutter(canvas,at+Vector2(38,-31),tint,elapsed)
	elif not reduced and Game.is_raining() and roof>.9:
		drip(canvas,at+Vector2(52,-11),11,elapsed,tint)


static func _flutter(canvas:CanvasItem, at:Vector2, tint: Color, elapsed:float) -> void:
	if Game.is_raining():return
	# Slow looping visitation, brief rests, and light/dark wing beats.
	var t:=fposmod(elapsed,18.0)
	if t>7.0:return
	var z:=smoothstep(1.9,0.0,t)+smoothstep(4.5,7.0,t)
	var pos:=at+Vector2(z*(21.0 if t<3.0 else -18.0)+sin(t*12)*z,-23*z+2.9*cos(t*8.2)*z).round()
	var colour:=tint
	colour.a*=1.0-smoothstep(.72,.98,z)
	var open:=roundf(1.4+(.9 if z>.01 else .34)*sin(t*14))
	canvas.draw_rect(Rect2(pos,Vector2(1,2)),Color("573b36")*colour)
	canvas.draw_rect(Rect2(pos-Vector2(open,1),Vector2(open,2)),Color("eb9964")*colour)
	canvas.draw_rect(Rect2(pos+Vector2(1,-1),Vector2(open,2)),Color("fbda96")*colour)
