class_name DirectionPilotCatalog
extends RefCounted
## Isolated BL-010 direction test; not a production catalog override.
const PATH := "res://assets/art/pilot_v1/manifest.json"
const WORLD_SCALE := 47.0 / 56.0
static var _data: Dictionary = {}
static var _textures: Dictionary = {}

static func manifest() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(PATH):
		_data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return _data

static func definition(id: String) -> Dictionary:
	return manifest().get("entries", {}).get(id, {}).duplicate(true)

static func texture(id: String) -> Texture2D:
	if _textures.has(id): return _textures[id]
	var data := definition(id)
	if data.is_empty() or not ResourceLoader.exists(str(data.path)): return null
	_textures[id] = load(str(data.path))
	return _textures[id]

static func footprints(id: String, feet: Vector2) -> Array[Rect2]:
	var result: Array[Rect2] = []
	for box: Array in definition(id).get("footprints_native", []):
		result.append(Rect2(feet + Vector2(box[0],box[1])*WORLD_SCALE, Vector2(box[2],box[3])*WORLD_SCALE))
	return result

static func sort_y(id: String, feet: Vector2) -> float:
	return feet.y + float(definition(id).get("sort_offset_native",0))*WORLD_SCALE

static func draw_prop(canvas: CanvasItem, id: String, feet: Vector2, opacity: float = 1.0) -> void:
	var data := definition(id)
	var tex := texture(id)
	if tex == null: return
	var pivot: Array = data.pivot_native
	var size: Array = data.native_canvas
	canvas.draw_texture_rect(tex,Rect2(feet-Vector2(pivot[0],pivot[1])*WORLD_SCALE,Vector2(size[0],size[1])*WORLD_SCALE),false,Color(1,1,1,opacity))
