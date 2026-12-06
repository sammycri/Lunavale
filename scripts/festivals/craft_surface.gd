extends Control
## Physical coordinates of the illustrated tabletop. Every hit area is
## transformed back through the same placement as the corresponding object.
const Art = preload("res://scripts/festivals/illustrations.gd")
const Clock = preload("res://scripts/festivals/craft_clock.gd")
const PAGE := Vector2(640,256)
const SHADOW := Color(0.17,0.095,0.05,0.25)
const GOLD := Color("#ffdc81")
const INK := Color("#432f21")
var clock: Clock
var age := 0.0
var selected := -1
var weather := "clear"
var dragging := -1
var pointer := Vector2.ZERO
var large := false
var mount := Transform2D.IDENTITY
var font: Font


func _ready() -> void:
	clip_contents=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=MOUSE_FILTER_IGNORE
	font=get_theme_default_font()
	resized.connect(queue_redraw)


func configure(state: Clock, options: Dictionary) -> void:
	clock = state
	large=bool(options.get("large_story_text",false))
	weather=str(options.get("weather","clear"))


func fitted() -> Rect2:
	var factor := minf(size.x/PAGE.x,size.y/PAGE.y)
	return Rect2(((size-PAGE*factor)*.5).round(),PAGE*factor)


func page_at(viewpoint: Vector2) -> Vector2:
	var local := get_global_transform_with_canvas().affine_inverse()*viewpoint
	var surface := fitted()
	return (local-surface.position)/maxf(surface.size.x/PAGE.x,.001)


func screen_at(point: Vector2) -> Vector2:
	var s:=fitted()
	return get_global_transform_with_canvas()*(s.position+point*s.size.x/PAGE.x)


func local_hit(ix:int) -> Rect2:
	var r:=hit(ix)
	var surface:=fitted()
	var k:=surface.size.x/PAGE.x
	return Rect2(position+surface.position+k*r.position,k*r.size)


func paint_step(dt:float) -> void:
	var prior:=int(age*20.0)
	age+=dt
	if clock.moving() or (wants_ambient() and not clock.reduced and prior!=int(age*20)):
		queue_redraw()


func _draw() -> void:
	if not clock or not font:
		return
	var fit:=fitted()
	var f:=fit.size.x/PAGE.x
	mount=Transform2D(Vector2(f,0),Vector2(0,f),fit.position)
	pose()
	scene()
	draw_set_transform_matrix(Transform2D.IDENTITY)


func pose(point:=Vector2.ZERO, angle:=0.0, zoom:=Vector2.ONE) -> void:
	draw_set_transform_matrix(mount*Transform2D(angle,zoom,0.0,point))


func paint(key:String,rect:Rect2,tint:=Color.WHITE) -> void:
	var tex:=Art.texture(key)
	if tex:
		draw_texture_rect(tex,rect,false,tint)


func object(key:String,point:Vector2,tint:=Color.WHITE,zoom:=1.0) -> void:
	var tex:=Art.texture(key)
	if tex:
		var extent:=(tex.get_size()*zoom).round()
		draw_texture_rect(tex,Rect2((point-extent*.5).round(),extent),false,tint)


func shadow(at:Vector2,span:Vector2,color:=SHADOW) -> void:
	pose(at,0,Vector2(1,span.y/maxf(.01,span.x)))
	draw_circle(Vector2.ZERO,span.x,color)
	pose()


func select_corners(r:Rect2,color:=GOLD) -> void:
	for corner: Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
		var edge:=r.position+corner*r.size
		var side:=Vector2.ONE-2.0*corner
		var pts:=PackedVector2Array([edge+Vector2(0,9)*side,edge,edge+Vector2(9,0)*side])
		draw_polyline(pts,INK,4.0)
		draw_polyline(pts,color,2.0)


func text_at(s:String, r:Rect2, size_:int, color:=INK) -> void:
	var sz:=size_+(2 if large else 0)
	while sz>10 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>r.size.x:
		sz-=1
	draw_string(font,r.position+Vector2(0,(r.size.y+sz*.7)*.5),s,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,sz,color)


func hit(_ix:int) -> Rect2:
	return Rect2()


func wants_ambient() -> bool:
	return false


func scene() -> void:
	pass
