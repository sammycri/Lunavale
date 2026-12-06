extends RefCounted
const Marks := preload("res://scripts/world_waymark.gd")
const Art := preload("res://scripts/landscape/settlement/library.gd")
const REGIONS := {"town":"tilemark","stone":"rockmark","marsh":"ropemark","lake":"ropemark","farm":"leafmark","forest":"leafmark","grove":"leafmark"}

static func plate(canvas:CanvasItem,at:Vector2,region:String,kind:Dictionary)->Vector2:
	var key: String=REGIONS[region]
	var frame: Dictionary=Art.ART[key]
	var texture:Texture2D=canvas.art.motion_texture(frame.path)
	var size:=Vector2(frame.size[0],frame.size[1])
	var corner:Vector2=(at-Vector2(size.x*.5,size.y)).round()
	var mid:float=16.0 if key=="tilemark" else 13.0
	if texture:
		if kind.get("mounted",false):
			var cut:=Vector2(size.x,24)
			var ratio:=texture.get_size()/size
			canvas.draw_texture_rect_region(texture,Rect2(corner,cut),Rect2(Vector2.ZERO,cut*ratio))
		else:
			canvas.draw_texture_rect(texture,Rect2(corner,size),false)
	return (corner+Vector2(size.x*.5,mid)).round()

static func gate(canvas:Node2D,prop:Dictionary,open:bool)->void:
	var at:Vector2=prop.pos
	if not open:
		var width:=31 if prop.visual_id=="aurora_entrance" else 26
		for x in range(-width,width,4):
			var y:=roundf(-19.0-7.0*pow(float(x)/width,2.0))
			var p:=at+Vector2(x,y)
			canvas.draw_rect(Rect2(p,Vector2(5,3)),Color("362e35"))
			canvas.draw_rect(Rect2(p,Vector2(4,2)),Color("c09862"),false,1.0)
		var center:=at+Vector2(-4,-18)
		canvas.draw_rect(Rect2(center+Vector2(1,-4),Vector2(5,5)),Color("d0bb87"),false,1)
		canvas.draw_rect(Rect2(center,Vector2(9,9)),Color("362e35"))
		canvas.draw_rect(Rect2(center,Vector2(8,7)),Color("d39b57"))
		canvas.draw_rect(Rect2(center+Vector2(3,3),Vector2(2,3)),Color("654337"))
	var actor:Vector2=canvas.hero
	var visible:=1.0-smoothstep(66,156,actor.distance_to(at))
	if visible<=0:return
	var label:="Mina da Aurora" if prop.visual_id=="aurora_entrance" else "Abismo das Memórias"
	var ink:=Color(1.0,0.93,0.74,visible)
	var baseline:=at+Vector2(-77,-132)
	var f:=ThemeDB.fallback_font
	canvas.draw_string_outline(f,baseline,label,HORIZONTAL_ALIGNMENT_CENTER,154,13,4,Color(.11,.08,.10,visible))
	canvas.draw_string(f,baseline,label,HORIZONTAL_ALIGNMENT_CENTER,154,13,ink)
