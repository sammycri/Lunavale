class_name FarmVisuals
extends RefCounted
## Authored plants only. CropCatalog and Game own growth, seasons and harvests.
## size/pivot are already in world pixels; render at planting point minus pivot.
const Grid := preload("res://scripts/world_grid.gd")
const MANIFEST := "res://assets/art/farm_v5/crops_atlas.json"
const STAGES: Array[String] = ["sprout","growing","mature","regrowing"]
static var _loaded := false
static var _source: Texture2D
static var _entries: Dictionary = {}
static var _textures: Dictionary = {}

static func _ensure_loaded() -> void:
	if _loaded: return
	_loaded = true
	if not FileAccess.file_exists(MANIFEST): return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not parsed is Dictionary: return
	_source = load(str(parsed.get("source","")))
	_entries = parsed.get("crops",{})

static func root(cell: Vector2i) -> Vector2:
	return Grid.center(cell)

static func stage(crop_id: String, stage_id: String) -> Dictionary:
	_ensure_loaded()
	var data: Dictionary = _entries.get(crop_id,{}).get(stage_id,{})
	if data.is_empty() or _source==null: return {}
	var key := crop_id+":"+stage_id
	if not _textures.has(key):
		var texture := AtlasTexture.new()
		texture.atlas = _source
		var rect: Array = data.rect
		texture.region = Rect2(rect[0],rect[1],rect[2],rect[3])
		texture.filter_clip = true
		_textures[key] = texture
	var size: Array = data.size
	var pivot: Array = data.pivot
	return {"texture":_textures[key],"size":Vector2(size[0],size[1]),"pivot":Vector2(pivot[0],pivot[1]),"crop_id":crop_id,"stage":stage_id}

static func ids() -> Array[String]:
	_ensure_loaded()
	var result: Array[String] = []
	for id: String in _entries: result.append(id)
	return result
