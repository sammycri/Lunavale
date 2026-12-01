class_name ValeVisualPropCatalog
extends RefCounted
## Selected sources plus versioned production contact metadata. The BL010
## study stays immutable; its shallow candidate contacts are not reused here.
const PATH := "res://assets/art/space_v1/manifest.json"
static var _data: Dictionary = {}

static func manifest() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(PATH):
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary: _data=parsed
	return _data.duplicate(true)

static func definition(id: String) -> Dictionary:
	if _data.is_empty(): manifest()
	return _data.get("entries",{}).get(id,{}).duplicate(true)
