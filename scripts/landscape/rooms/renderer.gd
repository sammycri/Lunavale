extends "res://scripts/e3_shop_interiors.gd"
## The cutaway is an exact painting of the room's authored floor geometry.
## Objects and residents retain their own depth sorting and behaviors.
const Furniture := preload("res://scripts/landscape/rooms/furniture.gd")
const Marks := preload("res://scripts/landscape/rooms/memories.gd")
var active_path:=""
var active:Texture2D

func draw_floor(owner:CanvasItem,data:Dictionary)->void:
	if not data.has("room_shell"):
		super.draw_floor(owner,data)
		return
	var path:String=data.room_shell.path
	if path!=active_path:
		active=load(path) as Texture2D
		active_path=path
	if not active:
		super.draw_floor(owner,data)
		return
	draw_surroundings(owner,data)
	var pos:Vector2=data.room_shell.rect.position
	owner.draw_texture(active,pos+Vector2(3,9),Color(0.0,0.0,0.0,0.28))
	owner.draw_texture(active,pos)
	Marks.draw(owner,data)

func draw_surroundings(owner:CanvasItem,data:Dictionary)->void:
	owner.draw_rect(Rect2(Vector2.ZERO,data.bounds),data.void_color)

func draw_prop(owner:CanvasItem,prop:Dictionary,art:Variant=null)->void:
	if Furniture.draw(owner,prop):return
	var region_world:=owner.get("world") as Node2D
	if region_world and region_world.interior_data.has("room_shell") and prop.asset=="window":
		return
	super.draw_prop(owner,prop,art)
