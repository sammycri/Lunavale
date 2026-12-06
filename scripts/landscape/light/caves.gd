extends RefCounted
## Roofed portals. The two work lamps and the light deep inside Aurora
## are anchored in its timber frame. The Abismo is lit by mineral seams.
const PORTAL := {
	"aurora":[Vector2(.279,.53),Vector2(.754,.525),Vector2(.53,.635)],
	"abyss":[Vector2(.143,.78),Vector2(.892,.59),Vector2(.465,.91)],
}

static func sources(house:Dictionary)->PackedVector2Array:
	var points:=PackedVector2Array()
	if not PORTAL.has(house.art):return points
	var bounds:Rect2=house.rect
	for uv:Vector2 in PORTAL[house.art]:points.append(bounds.position+uv*bounds.size)
	return points

static func lit(canvas:CanvasItem,house:Dictionary,halo:Texture2D,opacity:float,night:float,phase:float,safe:bool)->void:
	if not PORTAL.has(house.art):return
	var crystal:bool=house.art=="abyss"
	var light:=Color("d6c0ff") if crystal else Color("ffd67a")
	var flash:=.0 if safe else .026*sin(phase*(1.14 if crystal else 3.4))
	var a:=opacity*(.16+.84*night)*(1.+flash)
	for point:Vector2 in sources(house):
		if not safe:
			canvas.draw_texture_rect(halo,Rect2(point-Vector2(24,24),Vector2(48,48)),false,Color(light,a*.23))
		var r:=Vector2(2.5,4.) if crystal else Vector2(4.,5.)
		canvas.draw_texture_rect(halo,Rect2(point-r,2*r),false,Color(light.lightened(.72),a*.85))
