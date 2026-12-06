extends "res://scripts/festivals/paint.gd"
const Table = preload("res://scripts/festivals/post_table.gd")
const Boats = preload("res://scripts/festivals/boats_street.gd")
const Stones = preload("res://scripts/festivals/stones_street.gd")
const Broth = preload("res://scripts/festivals/broth_street.gd")
const Linen = preload("res://scripts/festivals/linen_street.gd")
const Post = preload("res://scripts/festivals/post_street.gd")


static func key_for(id: String, role: String, raised: bool) -> String:
	if role=="letter":
		return "post_writing" if raised else "post_writing_sleep"
	if role=="stall":
		return id+"_market" if raised else id+"_market_sleep"
	return id+"_open" if raised else id+"_sleep"


static func invite(canvas: CanvasItem, at: Vector2, elapsed: float, reduced: bool, id: String = "post") -> void:
	# Attach at the side of the house door. The invitation sits under a
	# tiny timber hood. Only the fabric below the envelope moves.
	var size := Vector2(25,38)
	fit(canvas,"memory_invite",at+Vector2(1,1),size,Color(.20,.12,.10,.5))
	fit(canvas,"memory_invite",at,size)
	if id != "post":
		fit(canvas,id+"_invitation",at+Vector2(0,-15),Vector2(17,10))
	if not reduced:
		var p := at+Vector2(-9,-15)
		var offset := roundf(sin(elapsed*1.9))
		canvas.draw_line(p,p+Vector2(-1+offset,4),Color("be5747"),1.8)


static func floor_art(canvas: Node2D, event: Dictionary, letter: Vector2) -> void:
	if str(event.id)=="post":
		Post.floor_post(canvas,event,letter)
	elif str(event.id)=="linen":
		Linen.floor_linen(canvas,event)
	elif str(event.id)=="broth":
		Broth.floor_broth(canvas,event)
	elif str(event.id)=="stones":
		Stones.floor_stones(canvas,event)
	elif str(event.id)=="boats":
		Boats.floor_boats(canvas,event)


static func prop(canvas: CanvasItem, event: Dictionary, role: String, at: Vector2,
		tint: Color, phase: String, roof: float, elapsed: float, reduced: bool, record: Dictionary) -> void:
	var id: String = event.id
	var down := key_for(id,role,false)
	var up := key_for(id,role,true)
	if id=="stones" and role=="stall":
		Stones.market(canvas,at,tint,roof,elapsed,reduced)
	elif id=="broth" and role=="game":
		Broth.stove(canvas,at,tint,roof)
	elif roof <= 0.0:
		sprite(canvas,down,at,tint)
	elif roof >= 1.0:
		sprite(canvas,up,at,tint)
	else:
		_unfold(canvas,up,down,at,tint,roof)
	if id=="post":
		Post.decor(canvas,event,role,at,tint,phase,roof,elapsed,reduced,record)
	elif id=="linen":
		Linen.decor(canvas,role,at,tint,phase,roof,elapsed,reduced)
	elif id=="broth":
		Broth.decor(canvas,role,at,tint,phase,roof,elapsed,reduced)
	elif id=="stones":
		Stones.decor(canvas,role,at,tint,phase,roof,elapsed,reduced)
	elif id=="boats":
		Boats.decor(canvas,role,at,tint,phase,roof,elapsed,reduced)


static func bandstand_floor(canvas: Node2D, at: Vector2) -> void:
	for p: Vector2 in [Vector2(17,72),Vector2(28,116),Vector2(20,158),Vector2(17,198)]:
		fit(canvas,"post_steps",at+p,Vector2(40,49),Color(.85,.87,.95,.83))
	fit(canvas,"post_cobbles",at+Vector2(0,36),Vector2(90,46),Color(.89,.88,.89))
	sprite(canvas,"post_border",at+Vector2(-64,-11))
	shade(canvas,at+Vector2(4,1),Vector2(79,18))
	sprite(canvas,"post_platform",at+Vector2(0,20))


static func postcard(canvas: CanvasItem, display: Dictionary, at: Vector2, size: Vector2) -> void:
	var r := Rect2(at-Vector2(floorf(size.x/2),size.y),size)
	Table.draw_keepsake(canvas,r,str(display.get("work",{}).get("stamp","")))


static func _unfold(canvas: CanvasItem, up: String, down: String, at: Vector2, tint: Color, phase: float) -> void:
	# Lift the awning vertically from behind the base. Never scale the
	# merchant's goods, poles or the painted emblem during the transition.
	var src := Art.texture(up)
	var base := Art.texture(down)
	if not src or not base: return
	var sz := src.get_size()
	var high := sz.y
	var upper := maxf(0.0,high-base.get_height())
	var exposed := roundf(upper*smoothstep(.06,.94,phase))
	var x := at.x-floorf(sz.x*.5)
	if exposed>0:
		canvas.draw_texture_rect_region(src,Rect2(x,at.y-high+upper-exposed,sz.x,exposed),
				Rect2(0,0,sz.x,exposed),tint)
	var t:=smoothstep(.14,.62,phase)
	if t<1:
		var rear:=tint
		rear.a*=1.0-t
		sprite(canvas,down,at,rear)
	if t>0:
		var front:=tint
		front.a*=t
		canvas.draw_texture_rect_region(src,Rect2(x,at.y-high+upper,sz.x,high-upper),
				Rect2(0,upper,sz.x,high-upper),front)
