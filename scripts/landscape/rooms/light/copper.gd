extends RefCounted
## Lamp in the keepsake atlas. Its enamelled dome and metal stand
## reflect light normally. Only the curved bowl below the rim emits.
const FRAME:=Vector2(29,52)
const SOURCE:=Vector2(14.5,20)
# Left, width, strength for rows 17–22 inside the glass bowl.
const GLASS:=[Vector3(6,17,.32),Vector3(6,17,.61),Vector3(7,15,.90),
	Vector3(7,15,.96),Vector3(9,11,.75),Vector3(11,7,.44)]

static func wick(rect:Rect2)->Vector2:
	return rect.position+rect.size*(SOURCE/FRAME)

static func shine(target:CanvasItem,item:Dictionary,light:float,soft:Texture2D,reduced:bool)->void:
	light*=float(item.get("occlusion_alpha",1.))
	if light<.02:return
	var rect:Rect2=item.furniture.rect
	var ratio:=rect.size/FRAME
	var bulb:=wick(rect)
	if not reduced:
		var radius:=Vector2(15.,12.)*ratio
		target.draw_texture_rect(soft,Rect2(bulb-radius,2.*radius),false,Color(1.,.72,.24,.22*light))
	for i in GLASS.size():
		var row:Vector3=GLASS[i]
		var at:Vector2=rect.position+Vector2(row.x,17.+i)*ratio
		target.draw_rect(Rect2(at,Vector2(row.y,1.)*ratio),Color(1.,.87,.48,row.z*light))
	# An edge of the metal base catches the lit bowl.
	for i in [0,1]:
		var at:Vector2=rect.position+Vector2(8.+i,38.+i)*ratio
		target.draw_rect(Rect2(at,Vector2(3.+i,1.)*ratio),Color(1.,.81,.42,light*.25))
