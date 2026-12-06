extends RefCounted
## Keep the feet on the ground at all the hours of the day. A citizen's
## projection uses an actual resident silhouette looking in the right
## direction. At night a nearby source redirects it across the path.
## The hero also receives the light at the distance of their feet.
const Bank = preload("res://scripts/landscape/light/cutouts.gd")
const PEOPLE := "res://assets/art/landscape/light/residents.res"
const ORIGIN := Vector2(32,61)
const CELL := Vector2(64,72)
var source:Bank
var scene:ShaderMaterial
var last_original:Texture2D
var last_uv:=Vector4.ZERO
var last_port:=Vector4.ZERO
var location:=Vector2.INF
var enabled:=true

func prepare(grade:ShaderMaterial)->void:
	scene=grade
	if not source:source=load(PEOPLE)

func shadow(canvas:CanvasItem,id:String,p:Vector2,look:Vector2,bearing:Vector2,density:float,contact:Texture2D)->void:
	if not enabled:return
	var k:=1 if look.x<-.75 else 3 if look.x>.75 else 2 if look.y<0 else 0
	var patch:Rect2=source.outlines.get(id+str(k),Rect2())
	if patch.has_area() and bearing.length_squared()>.00035:
		var axis:=Vector2(bearing.y,-bearing.x).normalized()*Vector2(.83,.38)
		var t:=Transform2D(axis,-bearing,p.round())
		canvas.draw_set_transform_matrix(t)
		canvas.draw_texture_rect_region(source.shapes,Rect2(-ORIGIN,CELL),patch,Color(.056,.072,.14,density))
		canvas.draw_set_transform(Vector2.ZERO)
	var base:=Vector2(26.,8.) if id in ["bento","rony","clovis"] else Vector2(22.,7.)
	canvas.draw_texture_rect(contact,Rect2(p-Vector2(base.x*.5,base.y*.63),base),false,Color(.058,.065,.113,.43))

func body_light(art:Object,at:Vector2,motion:Dictionary,look:String)->void:
	if not enabled:
		if last_port!=Vector4.ZERO:
			last_port=Vector4.ZERO
			scene.set_shader_parameter("body",Vector4.ZERO)
		return
	var pose:Dictionary=art.motion_sample("hero",motion.state,look,motion.phase)
	if pose.is_empty():
		scene.set_shader_parameter("body",Vector4.ZERO)
		last_port=Vector4.ZERO
		return
	var shape:Rect2=pose.rect
	var scale_factor:=47./float(pose.scale_height)
	var pivot:=Vector2(pose.pivot)*scale_factor
	var adjust:=Vector2(pose.get("registration_offset",Vector2.ZERO))*scale_factor
	var bounds:=Rect2((at-pivot+adjust).round(),(shape.size*scale_factor).round())
	var tex:Texture2D=art.motion_texture(str(pose.path))
	if tex!=last_original:
		scene.set_shader_parameter("wardrobe",tex)
		last_original=tex
	var width:=tex.get_width()
	var height:=tex.get_height()
	var uv:=Vector4(shape.position.x/width,shape.position.y/height,shape.size.x/width,shape.size.y/height)
	var box:=Vector4(bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y)
	if uv!=last_uv:
		scene.set_shader_parameter("wardrobe_cell",uv)
		last_uv=uv
	if box!=last_port:
		scene.set_shader_parameter("body",box)
		last_port=box
	var contact:=at.round()
	if location!=contact:
		scene.set_shader_parameter("feet",contact)
		location=contact
