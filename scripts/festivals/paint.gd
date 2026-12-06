extends RefCounted
## Drawing helpers use the bottom centre as the pivot. Align every destination
## to whole pixels. Shapes and the physical supports share world units.
const Art = preload("res://scripts/festivals/illustrations.gd")


static func sprite(canvas: CanvasItem, key: String, at: Vector2, tint := Color.WHITE) -> void:
	var tex := Art.texture(key)
	if tex:
		var size := tex.get_size()
		canvas.draw_texture(tex, (at - Vector2(floorf(size.x/2),size.y)).round(), tint)


static func fit(canvas: CanvasItem, key: String, at: Vector2, limits: Vector2, tint := Color.WHITE) -> void:
	var tex := Art.texture(key)
	if tex:
		var size := tex.get_size()
		size = (size * minf(limits.x/size.x,limits.y/size.y)).round()
		canvas.draw_texture_rect(tex, Rect2((at - Vector2(floorf(size.x/2),size.y)).round(),size), false, tint)


static func shade(canvas: CanvasItem, center: Vector2, radii: Vector2, strength := 1.0) -> void:
	# Two overlapping contact shadows under the feet. A foreground player
	# never inherits these shadows, which belong to the persistent floor pass.
	canvas.draw_set_transform(center,0.0,Vector2(1.0,radii.y/radii.x))
	canvas.draw_circle(Vector2.ZERO,radii.x,Color(.085,.078,.105,.17*strength))
	canvas.draw_circle(Vector2.ZERO,radii.x*.73,Color(.095,.076,.100,.17*strength))
	canvas.draw_set_transform(Vector2.ZERO)


static func cloth(canvas: CanvasItem, key: String, pin: Vector2, size: Vector2, gust: float, tint: Color) -> void:
	var tex := Art.texture(key)
	if not tex: return
	var natural := tex.get_size()
	var x := pin.x - floorf(size.x*.5)
	for i: int in 4:
		var a := float(i)/4.0
		var b := float(i+1)/4.0
		var y0 := floorf(a*size.y)
		var y1 := floorf(b*size.y)
		var shift := roundf(gust*a)
		var v0 := floorf(a*natural.y)
		var v1 := floorf(b*natural.y)
		canvas.draw_texture_rect_region(tex,Rect2(x+shift,pin.y+y0,size.x,y1-y0),
				Rect2(0,v0,natural.x,v1-v0),tint)


static func drip(canvas: CanvasItem, lip: Vector2, height: float, tick: float, tint: Color) -> void:
	# Short bead at the drip edge, accelerating drop, two tiny splashes.
	var p := fposmod(tick,1.3)
	var gleam := Color(.83,.92,1,.64)*tint
	if p < .22:
		canvas.draw_rect(Rect2(lip,Vector2(1,ceil(p*8))),gleam)
	elif p < .64:
		var t := (p-.22)/.42
		canvas.draw_rect(Rect2(lip+Vector2(0,roundf(height*t*t)),Vector2(1,3)),gleam)
	elif p < .82:
		var t := (p-.64)/.18
		for side in [-1,1]:
			canvas.draw_rect(Rect2(lip+Vector2(roundf(4*t)*float(side),height-roundf(2*sin(t*PI))),Vector2(2,1)),gleam)
