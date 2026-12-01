class_name ProductionKitCatalog
extends RefCounted
## BL012.01 candidates plus accepted sources by reference. Review state is data;
## this catalog does not replace world content or approve an unreviewed family.
const Existing := preload("res://scripts/visual_prop_catalog.gd")
const PATH := "res://assets/art/kit_v1/manifest.json"
const MINERAL_IDS := ["stone","copper","iron","crystal"]
static var _data: Dictionary = {}
static var _mineral_cache: Dictionary = {}

static func reload() -> void:
	_data.clear()
	_mineral_cache.clear()

static func manifest() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(PATH):
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary: _data=parsed
	return _data.duplicate(true)

static func ids() -> Array[String]:
	if _data.is_empty(): manifest()
	var result: Array[String]=[]
	for id: String in _data.get("existing_aliases",{}): result.append(id)
	for id: String in _data.get("entries",{}): result.append(id)
	return result

static func definition(id: String) -> Dictionary:
	if _data.is_empty(): manifest()
	if _data.get("existing_aliases",{}).has(id):
		return Existing.definition(str(_data.existing_aliases[id]))
	return _data.get("entries",{}).get(id,{}).duplicate(true)

static func mineral_definition(id: String) -> Dictionary:
	# Optional authoring probe. Publication must consume mineral_result and
	# handle its explicit refusal, rather than infer a legacy replacement.
	var result:=mineral_result(id)
	return result.definition if result.success else {}

static func mineral_result(id: String) -> Dictionary:
	# Load native geometry exactly once from its hashed source. This catalog
	# never installs a ResourceGeometry profile or approves a review state.
	if _data.is_empty(): manifest()
	if id not in MINERAL_IDS: return _mineral_error("unsupported_id",id)
	if _data.is_empty(): return _mineral_error("invalid_manifest",id)
	if not _data.get("minerals") is Dictionary: return _mineral_error("invalid_minerals",id)
	if not _data.minerals.has(id): return _mineral_error("missing_entry",id)
	if _mineral_cache.has(id): return _mineral_cache[id].duplicate(true)
	var entry: Variant=_data.minerals[id]
	if not entry is Dictionary: return _mineral_error("invalid_entry",id)
	var path:=str(entry.get("geometry_path",""))
	var expected:=str(entry.get("geometry_sha256",""))
	if not path.begins_with("res://") or not path.ends_with(".json") or ".." in path or expected.length()!=64:
		return _mineral_error("invalid_geometry_reference",id,path)
	for character: String in expected:
		if character.to_lower() not in "0123456789abcdef": return _mineral_error("invalid_geometry_hash",id,path)
	if not FileAccess.file_exists(path): return _mineral_error("missing_geometry",id,path)
	if FileAccess.get_sha256(path)!=expected: return _mineral_error("geometry_hash_mismatch",id,path)
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not raw is Dictionary or raw.get("id","")!=id: return _mineral_error("invalid_geometry_metadata",id,path)
	var result: Dictionary={"success":true,"reason_code":"","id":id,"path":path,"geometry_sha256":expected,"catalog_review":str(entry.get("review","pending")),"definition":raw}
	_mineral_cache[id]=result
	return result.duplicate(true)

static func _mineral_error(reason: String, id: String, path: String = "") -> Dictionary:
	return {"success":false,"reason_code":reason,"id":id,"path":path,"definition":{}}

static func mineral_profiles_result() -> Dictionary:
	# Production publication is all-or-nothing. Candidate authoring fixtures may
	# inspect mineral_result individually, but cannot pass this review gate.
	var definitions: Dictionary={}
	var errors: Array[Dictionary]=[]
	for id: String in MINERAL_IDS:
		var result:=mineral_result(id)
		if not result.success:
			errors.append({"id":id,"reason_code":result.reason_code,"path":result.path})
			continue
		var data: Dictionary=result.definition
		if result.catalog_review!="approved" or data.get("review_status","")!="approved":
			errors.append({"id":id,"reason_code":"unapproved_material","path":result.path})
			continue
		var image_check:=_mineral_image_result(data)
		if not image_check.success:
			errors.append({"id":id,"reason_code":image_check.reason_code,"path":image_check.path})
			continue
		definitions[id]=data
	if not errors.is_empty(): return {"success":false,"reason_code":"mineral_kit_incomplete_or_invalid","errors":errors,"definitions":{}}
	return {"success":true,"reason_code":"","errors":[],"definitions":definitions}

static func _mineral_image_result(data: Dictionary) -> Dictionary:
	var path:=str(data.get("path",""))
	var expected:=str(data.get("source_sha256",""))
	if not path.begins_with("res://") or not path.ends_with(".png") or ".." in path or expected.length()!=64: return _image_check("invalid_image_reference",path)
	for character: String in expected:
		if character.to_lower() not in "0123456789abcdef": return _image_check("invalid_source_hash",path)
	var canvas: Variant=data.get("native_canvas")
	if not canvas is Array or canvas.size()!=2: return _image_check("invalid_image_canvas",path)
	for value: Variant in canvas:
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(value)) or float(value)<=0 or floorf(float(value))!=float(value): return _image_check("invalid_image_canvas",path)
	var size:=Vector2(float(canvas[0]),float(canvas[1]))
	if OS.has_feature("template"):
		# Export may omit original PNGs. Keep the logical resource path and source
		# hash as provenance; neither CTEX bytes nor GPU readback replace that PNG.
		return _imported_texture_result(path,size)
	if not FileAccess.file_exists(path): return _image_check("missing_image",path)
	if FileAccess.get_sha256(path)!=expected: return _image_check("image_hash_mismatch",path)
	var image:=Image.new()
	var decoded:=image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	if decoded!=OK or Vector2(image.get_size())!=size: return _image_check("image_canvas_mismatch",path)
	return _image_check("",path)

static func _imported_texture_result(path: String, size: Vector2) -> Dictionary:
	if not ResourceLoader.exists(path,"Texture2D"): return _image_check("missing_imported_texture",path)
	var texture:=ResourceLoader.load(path,"Texture2D")
	if not texture is Texture2D: return _image_check("invalid_imported_texture",path)
	if texture.get_size()!=size: return _image_check("imported_canvas_mismatch",path)
	return _image_check("",path)

static func _image_check(reason: String, path: String) -> Dictionary:
	return {"success":reason.is_empty(),"reason_code":reason,"path":path}
