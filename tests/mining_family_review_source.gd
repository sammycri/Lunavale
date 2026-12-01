extends RefCounted
## Real-asset hygiene, independent of metadata/compositor validation and art QA.
const Family=preload("res://scripts/review/mining_family.gd")
static func read(path: String) -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path): return _bad("explicit_existing_family_profile_required")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary: return _bad("invalid_json")
	var raw: Dictionary=parsed
	if "synthetic" in str(raw.get("family_id","")).to_lower() or "synthetic" in str(raw.get("scope","")).to_lower(): return _bad("synthetic_fixture_is_not_art")
	if not raw.get("directions") is Dictionary or raw.directions.size()!=8 or not raw.get("source_hashes") is Dictionary: return _bad("complete_family_required")
	var images: Dictionary={};var observations: Dictionary={}
	for direction: String in Family.DIRECTIONS:
		var entry: Variant=raw.directions.get(direction)
		if not entry is Dictionary or not entry.get("clip") is Dictionary: return _bad("missing_clip:"+direction)
		var clip: Dictionary=entry.clip
		if "synthetic" in str(clip.get("dataset_id","")).to_lower() or not clip.get("frames") is Array or clip.frames.size()!=5: return _bad("real_five_keys_required:"+direction)
		var regions: Dictionary={};var pixel_hashes: Dictionary={};var rows: Array[Dictionary]=[]
		for frame: Variant in clip.frames:
			if not frame is Dictionary or not frame.get("layers") is Array: return _bad("missing_body_layers")
			var base: Dictionary={}
			for layer: Variant in frame.layers:
				if layer is Dictionary and typeof(layer.get("depth")) in [TYPE_INT,TYPE_FLOAT] and float(layer.depth)==0.0:
					if not base.is_empty(): return _bad("ambiguous_base_layer")
					base=layer
			if base.is_empty() or not base.get("path") is String: return _bad("missing_base_body")
			var source: String=base.path
			if not source.begins_with("res://assets/art/") or not source.ends_with(".png") or ".." in source or "/idle/" in source or "synthetic" in source.to_lower() or not raw.source_hashes.has(source): return _bad("real_body_source_required")
			var rectangle: Variant=base.get("rect")
			if not rectangle is Array or rectangle.size()!=4: return _bad("invalid_region")
			for component: Variant in rectangle:
				if typeof(component) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(component)) or float(component)<0 or float(component)>2147483647.0 or float(component)!=floorf(float(component)): return _bad("invalid_region")
			if float(rectangle[2])!=64 or float(rectangle[3])!=64: return _bad("invalid_region_canvas")
			if not images.has(source):
				if not FileAccess.file_exists(source): return _bad("unavailable_body_image")
				var decoded:=Image.new()
				if decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(source))!=OK or decoded.is_empty(): return _bad("unavailable_body_image")
				decoded.convert(Image.FORMAT_RGBA8);images[source]=decoded
			var image: Image=images[source]
			if float(rectangle[0])>float(image.get_width())-64 or float(rectangle[1])>float(image.get_height())-64: return _bad("region_outside_source")
			var rect:=Rect2i(int(rectangle[0]),int(rectangle[1]),64,64)
			var rgba: PackedByteArray=image.get_region(rect).get_data()
			if rgba.size()!=64*64*4: return _bad("invalid_rgba_region")
			var context:=HashingContext.new()
			if context.start(HashingContext.HASH_SHA256)!=OK or context.update(rgba)!=OK: return _bad("hash_failed")
			var hash_value: String=context.finish().hex_encode()
			regions["%s:%d,%d"%[source,rect.position.x,rect.position.y]]=true;pixel_hashes[hash_value]=true
			rows.append({"path":source,"rect":[rect.position.x,rect.position.y,64,64],"rgba_sha256":hash_value})
		if regions.size()!=5 or pixel_hashes.size()!=5: return _bad("five_distinct_body_regions_required:"+direction)
		observations[direction]=rows
	return {"valid":true,"reason_code":"","profile":raw,"body_regions":observations}
static func _bad(reason: String) -> Dictionary: return {"valid":false,"reason_code":reason}
