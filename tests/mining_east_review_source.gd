extends RefCounted
## Input hygiene for visual review, not an artistic acceptance algorithm.
## The numerical clock fixture must never be presented as mining animation.
static func read(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path): return _invalid("explicit_existing_profile_required")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary: return _invalid("invalid_profile_json")
	var profile: Dictionary=parsed
	for field: Variant in [profile.get("pilot_id",""),profile.get("scope",""),profile.get("clip",{}).get("dataset_id","") if profile.get("clip") is Dictionary else ""]:
		if "synthetic" in str(field).to_lower(): return _invalid("synthetic_fixture_is_not_animation")
	if not profile.get("clip") is Dictionary or not profile.clip.get("frames") is Array or profile.clip.frames.size()!=5:
		return _invalid("five_real_keys_required")
	if not profile.get("source_hashes") is Dictionary: return _invalid("source_index_required")
	var regions: Dictionary={}
	var hashes: Dictionary={}
	var images: Dictionary={}
	var body_regions: Array[Dictionary]=[]
	for raw: Variant in profile.clip.frames:
		if not raw is Dictionary or not raw.get("layers") is Array or raw.layers.is_empty() or not raw.layers[0] is Dictionary:
			return _invalid("body_source_required")
		var layer: Dictionary=raw.layers[0]
		if not layer.get("path") is String: return _invalid("real_body_source_required")
		var source: String=layer.path
		var hash_value: String=str(profile.source_hashes.get(source,""))
		if not source.begins_with("res://assets/art/") or not source.ends_with(".png") or ".." in source or "/idle/" in source or hash_value.is_empty():
			return _invalid("real_body_source_required")
		# A legitimate atlas shares a file/hash across keys. Validate the exact
		# native rectangle before any conversion or image-region read.
		var raw_rect: Variant=layer.get("rect")
		if not raw_rect is Array or raw_rect.size()!=4: return _invalid("invalid_body_region")
		for component: Variant in raw_rect:
			if typeof(component) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(component)) or float(component)!=floorf(float(component)) or float(component)<0 or float(component)>2147483647.0:
				return _invalid("invalid_body_region")
		if float(raw_rect[2])!=64.0 or float(raw_rect[3])!=64.0: return _invalid("invalid_body_region")
		if not images.has(source):
			if not FileAccess.file_exists(source): return _invalid("unavailable_body_raster")
			var decoded:=Image.new()
			if decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(source))!=OK or decoded.is_empty(): return _invalid("unavailable_body_raster")
			decoded.convert(Image.FORMAT_RGBA8)
			images[source]=decoded
		var image: Image=images[source]
		if float(raw_rect[0])>float(image.get_width())-64.0 or float(raw_rect[1])>float(image.get_height())-64.0:
			return _invalid("body_region_outside_source")
		var rect:=Rect2i(int(raw_rect[0]),int(raw_rect[1]),64,64)
		var identity: String="%s:%d,%d,64,64"%[source,rect.position.x,rect.position.y]
		var raster: Image=image.get_region(rect)
		var pixels: PackedByteArray=raster.get_data()
		if raster.get_size()!=Vector2i(64,64) or raster.get_format()!=Image.FORMAT_RGBA8 or pixels.size()!=64*64*4:
			return _invalid("invalid_body_region_raster")
		var context:=HashingContext.new()
		if context.start(HashingContext.HASH_SHA256)!=OK or context.update(pixels)!=OK: return _invalid("body_region_hash_failed")
		var pixel_hash: String=context.finish().hex_encode()
		regions[identity]=true;hashes[pixel_hash]=true
		body_regions.append({"path":source,"rect":[rect.position.x,rect.position.y,64,64],"rgba_sha256":pixel_hash})
	if regions.size()!=5 or hashes.size()!=5: return _invalid("five_distinct_body_rasters_required")
	# Full PNG/index hashes and the whole profile remain validated by Main.
	return {"valid":true,"reason_code":"","profile":profile,"body_regions":body_regions}

static func _invalid(reason: String) -> Dictionary: return {"valid":false,"reason_code":reason}
