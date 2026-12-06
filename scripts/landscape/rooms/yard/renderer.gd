extends "res://scripts/landscape/rooms/renderer.gd"
## The foot of the stairs is a shared anchor for the landscape beyond
## the threshold. The actual room is drawn over this quiet painting.
const Surveys=preload("res://scripts/landscape/rooms/yard/plans.gd")
const SURFACE:="res://assets/art/landscape/rooms/yard/"
const BASE:="res://assets/art/landscape/rooms/yard/masonry.png"
const AIR:=Color(21./255.,25./255.,32./255.)
var yard_path:=""
var garden:Texture2D
var sill:Texture2D

static func garden_path(home:String,index:int)->String:
	return "%s%s-%d.webp" % [SURFACE,home,index]

func clear_garden()->void:
	yard_path=""
	garden=null

func draw_surroundings(owner:CanvasItem,data:Dictionary)->void:
	var home:String=data.room_shell.key
	if not Surveys.ROOMS.has(home):
		super(owner,data)
		return
	var spec:Dictionary=Surveys.ROOMS[home]
	var path:=garden_path(home,Game.season_index())
	if yard_path!=path:
		garden=load(path) as Texture2D
		yard_path=path
	if not sill:sill=load(BASE) as Texture2D
	if not garden or not sill:
		super(owner,data)
		return
	var step:=Vector2(spec.foot[0],spec.foot[1])
	var start_at:=Vector2(spec.origin[0],spec.origin[1])
	owner.draw_rect(Rect2(Vector2.ZERO,data.bounds).grow(4096),AIR)
	owner.draw_texture_rect(garden,Rect2(start_at,garden.get_size()*2),false)
	var slab:Array=spec.stone
	for wall:Array in spec.spans:
		var start:=Vector2(wall[0],wall[1])
		var x:=0.
		while x<wall[2]:
			var dim:=Vector2(minf(slab[2],wall[2]-x),slab[3])
			owner.draw_texture_rect_region(sill,Rect2(start+Vector2(x,0),dim),Rect2(Vector2(slab[0],slab[1]),dim))
			x+=dim.x
	var s:Array=spec.landing
	var src:=Rect2(s[0],s[1],s[2],s[3])
	var dst:=Rect2(step-Vector2(floorf(src.size.x*.5),0),src.size)
	owner.draw_texture_rect_region(sill,dst,src,Color(.85,.84,.80))
