extends RefCounted
## World coordinates identify the foot of the timber. The registered glass
## occupies its own small plane high above the base. Neither plane is a hitbox.
const Space := preload("res://scripts/visual_space.gd")
const POST := {
	"town": {
		"path":"res://assets/art/landscape/light/town.res",
		"glow":"res://assets/art/landscape/light/town_glass.res",
		"post":"res://assets/art/landscape/light/town_post.res",
		"pendant":"res://assets/art/landscape/light/town_pendant.res","hook":Vector2(25,19),
		"native_canvas":[34,108],"alpha_bbox":[0,0,34,108],"pivot_native":[7,107],
		"footprints_native":[[-4,-7,8,7]],"sort_offset_native":0,"glass_native":Vector2(25,37),
		"reach":Vector2(128,89),
	},
	"lake": {
		"path":"res://assets/art/landscape/light/lake.res",
		"glow":"res://assets/art/landscape/light/lake_glass.res",
		"post":"res://assets/art/landscape/light/lake_post.res",
		"pendant":"res://assets/art/landscape/light/lake_pendant.res","hook":Vector2(27,21),
		"native_canvas":[38,103],"alpha_bbox":[0,0,38,103],"pivot_native":[10,102],
		"footprints_native":[[-5,-8,10,8]],"sort_offset_native":0,"glass_native":Vector2(28,37),
		"reach":Vector2(108,76),
	},
	"marsh": {
		"path":"res://assets/art/landscape/light/marsh.res",
		"glow":"res://assets/art/landscape/light/marsh_glass.res",
		"post":"res://assets/art/landscape/light/marsh_post.res",
		"pendant":"res://assets/art/landscape/light/marsh_pendant.res","hook":Vector2(21,14),
		"native_canvas":[32,97],"alpha_bbox":[0,0,32,97],"pivot_native":[5,96],
		"footprints_native":[[-3,-8,6,8]],"sort_offset_native":0,"glass_native":Vector2(21,31),
		"reach":Vector2(94,67),
	},
}
const SOURCE := {"lamp":"town","furnishing_marsh_lantern":"marsh","furnishing_lake_shore_lantern":"lake"}

static func install(world:Node) -> int:
	var count := 0
	for obj:Dictionary in world.props:
		var id:=str(obj.get("asset",""))
		if not SOURCE.has(id):continue
		var variant:String = SOURCE[id]
		var native:Dictionary=POST[variant]
		var foot:Vector2=obj.pos
		foot.y=float(obj.sort_y)
		if variant=="town" and foot.distance_to(Vector2(727,374))<2:
			# The deeper roof needs space around the doorstep and its window.
			foot=Vector2(686,431)
			obj.sort_y=foot.y
		# Keep the earlier six shoreline contacts where they already work.
		# In the square only the timber meets the ground.
		var footprints:Array[Rect2]=[]
		for rect:Rect2 in obj.get("footprints",[]):footprints.append(rect)
		if footprints.is_empty():
			var size:=Vector2(7,6)
			var base:=Rect2(foot-Vector2(size.x*.5,size.y),size)
			footprints.append(base)
			world.obstacles.append(base)
		obj.erase("asset")
		obj.erase("furnishing")
		obj["lantern"]=variant
		obj["visual_id"]="valley_lamp_"+variant
		obj["native_visual"]=native
		obj.pos=foot
		obj.footprints=footprints
		obj["occlusion_alpha"]=1.0
		count+=1
	return count

static func rect(obj:Dictionary) -> Rect2:
	var m:Dictionary=obj.native_visual
	var s:=Vector2(m.native_canvas[0],m.native_canvas[1])*Space.WORLD_SCALE
	var pivot:=Vector2(m.pivot_native[0],m.pivot_native[1])*Space.WORLD_SCALE
	var p:Vector2=obj.pos
	return Rect2((p-pivot).round(),s.round())

static func wick(obj:Dictionary)->Vector2:
	return rect(obj).position+Vector2(obj.native_visual.glass_native)*Space.WORLD_SCALE

static func wind_lean(p:Vector2,wind:float,seconds:float)->float:
	if wind<.1:return 0.
	var t:=seconds+p.x*.0023+p.y*.001
	var pulse:=.57+.32*sin(t*1.49)+.11*sin(2.96*t+1.)
	return wind*wind*.028*pulse

## Peg under the left eave of the well. Find the contact from the
## architectural profile so changing the model's size preserves the joint.
static func peg(raw:Dictionary)->Vector2:
	var top:Rect2=raw.settlement.rect
	return (top.position+top.size*Vector2(.12,.345)).round()

static func fetch(art:Object,cache:Dictionary,kind: String)->void:
	for key:String in ["post","pendant","glow"]:
		var path:String=POST[kind][key]
		if not cache.has(path):cache[path]=art.motion_texture(path)

static func hang(canvas:CanvasItem,cache:Dictionary,layout:Dictionary,anchor:Vector2,scale_factor:float,opacity:float,wind:float,phase:float,strength:float,halo:Texture2D)->void:
	var size:=Vector2(layout.native_canvas[0],layout.native_canvas[1])
	var pin:Vector2=layout.hook
	var angle:=-wind_lean(anchor,wind,phase)
	var glass:=Vector2(layout.glass_native)
	var silhouette:=Rect2(-pin,size)
	canvas.draw_set_transform(anchor,angle,Vector2.ONE*scale_factor)
	canvas.draw_texture_rect(cache[layout.pendant],silhouette,false,Color(Color.WHITE,opacity))
	if strength>.001:
		var f:=.98+.013*sin(phase*2.38+anchor.x*.017)+.006*sin(phase*.76+anchor.y*.01)
		if halo:
			canvas.draw_texture_rect(halo,Rect2(glass-pin-Vector2(25,25),Vector2(50,50)),false,Color(1,.71,.30,strength*opacity*.25*f))
		canvas.draw_texture_rect(cache[layout.glow],silhouette,false,Color(Color.WHITE,strength*opacity*f))
	canvas.draw_set_transform(Vector2.ZERO)

