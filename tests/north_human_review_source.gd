extends RefCounted
## Shared literal N/starter fixture reader for the static bench and isolated Main.
## Valid composition is not art/cycle/rig approval. No family/catalog writes.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const NORTH_STARTS: Array[float]=[0.0,0.100,0.140,0.180,0.400]
const NORTH_SOURCE_PREFIX:="res://assets/art/action_v6/mining_north_human_pilot02/"

static func read(path: String, expected_sha: String) -> Dictionary:
	if not path.begins_with("res://") or not path.ends_with(".json") or ".." in path or "\\" in path or expected_sha.length()!=64 or FileAccess.get_sha256(path)!=expected_sha: return _north_invalid("fixture_hash_or_path_mismatch")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary: return _north_invalid("invalid_fixture_json")
	return validate_fixture(parsed)

static func validate_fixture(raw: Dictionary) -> Dictionary:
	if raw.get("schema_version")!=1 or raw.get("direction")!="up" or raw.get("tier")!="starter": return _north_invalid("only_north_starter")
	if raw.get("review_status","pending")!="pending": return _north_invalid("invalid_pilot_identity")
	if raw.get("duration_seconds")!=0.475 or raw.get("contact_seconds")!=0.140: return _north_invalid("invalid_pilot_clock")
	if not raw.get("clip") is Dictionary or not raw.get("equipment") is Dictionary or not raw.get("source_hashes") is Dictionary: return _north_invalid("missing_pilot_data")
	var clip: Dictionary=raw.clip
	# JSON numeric arrays use doubles; compare exact numeric components, not
	# Array element types. Keep the same64/32/60/0 values without tolerance.
	if not _north_numbers(clip.get("canvas"),[64,64]) or not _north_numbers(clip.get("pivot"),[32,60]) or not _north_numbers(clip.get("registration_offset"),[0,0]) or not _north_number(clip.get("scale_height")) or float(clip.scale_height)!=56.0: return _north_invalid("invalid_registration")
	if clip.get("review_status")!="pending" or clip.get("rigid_trajectory","")!="" or not clip.get("dataset_id") is String or str(clip.dataset_id).is_empty(): return _north_invalid("invalid_clip_identity")
	if not _north_number(clip.get("revision")) or float(clip.revision)<1 or floorf(float(clip.revision))!=float(clip.revision): return _north_invalid("invalid_revision")
	if not _north_pair(clip.get("contact_native")) or not _north_number(clip.get("contact_phase")) or absf(float(clip.contact_phase)-0.140/0.475)>0.000000000001 or clip.get("contact_frame")!=2: return _north_invalid("invalid_contact_metadata")
	if not clip.get("frames") is Array or clip.frames.size()!=5: return _north_invalid("five_authored_keys_required")
	var required: Dictionary={}
	var used_views: Dictionary={}
	for index: int in range(5):
		var frame_value: Variant=clip.frames[index]
		if not frame_value is Dictionary: return _north_invalid("invalid_frame")
		var frame: Dictionary=frame_value
		if not _north_number(frame.get("start_phase")) or absf(float(frame.start_phase)-NORTH_STARTS[index]/0.475)>0.000000000001: return _north_invalid("invalid_key_clock")
		if not frame.get("layers") is Array or frame.layers.is_empty() or frame.layers.size()>8: return _north_invalid("invalid_body_layers")
		for layer_value: Variant in frame.layers:
			if not layer_value is Dictionary: return _north_invalid("invalid_body_layer")
			var layer: Dictionary=layer_value
			if not _north_source(layer) or layer.rect[2]!=64 or layer.rect[3]!=64 or not _north_integer(layer.get("depth")): return _north_invalid("invalid_body_source")
			required[str(layer.path)]=true
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return _north_invalid("missing_grip_or_tool")
		var sockets: Dictionary=frame.sockets
		var tool_pose: Dictionary=frame.tool
		if not _north_pair(sockets.get("primary_hand")) or not _north_pair(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return _north_invalid("invalid_grip")
		if not _north_pair(tool_pose.get("origin")) or not _north_number(tool_pose.get("rotation")) or not _north_integer(tool_pose.get("depth")) or tool_pose.get("visible")!=true or not tool_pose.get("view_id") is String: return _north_invalid("invalid_tool_pose")
		# Evidence describes the actual source, never promotes a requested
		# skeleton/occluded guide to an observed palm automatically.
		if not frame.get("palm_provenance") is Dictionary: return _north_invalid("missing_palm_provenance")
		var provenance: Dictionary=frame.palm_provenance
		if not provenance.get("primary_observed") is bool or not provenance.get("secondary_observed") is bool or not provenance.get("basis") is String or str(provenance.basis).is_empty(): return _north_invalid("explicit_palm_evidence_required")
		var view_id:=str(tool_pose.view_id)
		if not raw.equipment.get(view_id) is Dictionary: return _north_invalid("missing_starter_projection")
		used_views[view_id]=true
	if raw.equipment.size()!=used_views.size(): return _north_invalid("only_used_starter_views")
	var decoded_views: Dictionary={}
	for view_id: String in used_views:
		var view: Dictionary=raw.equipment[view_id]
		if not _north_source(view) or view.get("dataset_id")!=clip.dataset_id or not view.get("id") is String or str(view.id).is_empty() or view.get("scale_height")!=56: return _north_invalid("invalid_projection")
		for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
			if not _north_pair(view.get(anchor)): return _north_invalid("invalid_projection_anchor")
		if view.has("working_polygon"):
			if not view.working_polygon is Array: return _north_invalid("invalid_working_polygon")
			for point: Variant in view.working_polygon:
				if not _north_pair(point): return _north_invalid("invalid_polygon_point")
		if view.has("segments"):
			if not view.segments is Array or view.segments.is_empty(): return _north_invalid("invalid_segments")
			for segment_value: Variant in view.segments:
				if not segment_value is Dictionary: return _north_invalid("invalid_segment")
				var segment: Dictionary=segment_value
				if not _north_rect(segment.get("rect")) or not _north_integer(segment.get("depth_offset")): return _north_invalid("invalid_segment_geometry")
		decoded_views[view_id]=Semantic.decode_equipment(view)
		required[str(view.path)]=true
	var idle_path: String=str(raw.get("idle_path",""))
	if idle_path!="res://assets/art/motion_v3/hero/idle/up.png": return _north_invalid("expected_own_idle_required")
	required[idle_path]=true
	if required.size()!=raw.source_hashes.size(): return _north_invalid("source_index_mismatch")
	var textures: Dictionary={}
	for path: String in required:
		var digest: Variant=raw.source_hashes.get(path)
		if not digest is String or str(digest).length()!=64 or FileAccess.get_sha256(path)!=str(digest): return _north_invalid("source_hash_mismatch:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or image.is_empty(): return _north_invalid("unavailable_native_png:"+path)
		textures[path]=ImageTexture.create_from_image(image)
	var samples: Array[Dictionary]=[]
	var equipment_by_key: Array[Dictionary]=[]
	for index: int in range(5):
		var sample:=Semantic.decode_sample("hero","pickaxe","up",NORTH_STARTS[index]/0.475,clip)
		var view: Dictionary=decoded_views[str(sample.tool.view_id)]
		for layer: Dictionary in sample.layers:
			if not Rect2(Vector2.ZERO,textures[str(layer.path)].get_size()).encloses(layer.rect): return _north_invalid("body_rect_outside_png")
		if not Rect2(Vector2.ZERO,textures[str(view.path)].get_size()).encloses(view.rect): return _north_invalid("tool_rect_outside_png")
		var prepared:=Renderer.prepare(sample,view,Vector2(800.47,688.47),47.0)
		if not prepared.get("valid",false): return _north_invalid("invalid_native_composition:"+str(prepared.get("reason_code","")))
		samples.append(sample)
		equipment_by_key.append(view)
	return {"valid":true,"reason_code":"","fixture":raw.duplicate(true),"clip":clip.duplicate(true),"equipment":decoded_views,"equipment_by_key":equipment_by_key,"samples":samples,"textures":textures,"idle_path":idle_path,"source_hashes":raw.source_hashes.duplicate(true),"direction":"up","tier":"starter","keys":5}

static func _north_source(raw: Dictionary) -> bool:
	var path: Variant=raw.get("path")
	return path is String and str(path).begins_with(NORTH_SOURCE_PREFIX) and str(path).ends_with(".png") and not ".." in str(path) and not "\\" in str(path) and _north_rect(raw.get("rect"))

static func _north_rect(raw: Variant) -> bool:
	if not raw is Array or raw.size()!=4: return false
	for value: Variant in raw:
		if not _north_integer(value) or float(value)<0: return false
	return float(raw[2])>0 and float(raw[3])>0

static func _north_pair(raw: Variant) -> bool:
	return raw is Array and raw.size()==2 and _north_number(raw[0]) and _north_number(raw[1])

static func _north_numbers(raw: Variant, expected: Array) -> bool:
	if not raw is Array or raw.size()!=expected.size(): return false
	for index: int in range(expected.size()):
		if not _north_number(raw[index]) or float(raw[index])!=float(expected[index]): return false
	return true

static func _north_number(raw: Variant) -> bool:
	return typeof(raw) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(raw))

static func _north_integer(raw: Variant) -> bool:
	return _north_number(raw) and float(raw)==floorf(float(raw))

static func _north_invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
