class_name OutdoorMaterials
extends RefCounted
## Original rasters are preserved; AtlasTexture only omits transparent margins.
const PROPS := {
	"crate": {"path":"res://assets/art/outdoor_v3/produce_crate.png","rect":Rect2(4,9,56,52),"width":34.0},
	"board": {"path":"res://assets/art/outdoor_v3/notice_board.png","rect":Rect2(197,268,797,803),"width":48.0},
	"table": {"path":"res://assets/art/outdoor_v3/community_table.png","rect":Rect2(331,244,1008,466),"width":64.0},
	"computer": {"path":"res://assets/art/outdoor_v3/childhood_computer.png","rect":Rect2(249,135,775,970),"width":56.0}
}
var textures: Dictionary={}

func texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path]

func furniture(kind: String) -> Texture2D:
	var key:="furnishing:"+kind
	if not textures.has(key):
		var entry: Dictionary=PROPS[kind]
		var result:=AtlasTexture.new()
		result.atlas=texture(entry.path)
		result.region=entry.rect
		result.filter_clip=true
		textures[key]=result
	return textures[key]

func draw_furniture(canvas: CanvasItem, kind: String, feet: Vector2) -> void:
	if not PROPS.has(kind): return
	var sprite:=furniture(kind)
	var extent:=Vector2(float(PROPS[kind].width),float(PROPS[kind].width)*sprite.get_height()/sprite.get_width())
	canvas.draw_texture_rect(sprite,Rect2(feet-Vector2(extent.x*0.5,extent.y),extent),false)
