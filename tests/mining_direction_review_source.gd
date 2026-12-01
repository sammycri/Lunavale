extends RefCounted
## One literal starter direction, five authored keys. Not an8x4 family reader.
## Composition/source validity never means art, palm, contact or Main approval.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const VIEW_NAMES:={"right":"E","down_right":"SE","down":"S","down_left":"SW","left":"W","up_left":"NW","up":"N","up_right":"NE"}

static func read(path: String, expected_sha: String) -> Dictionary:
	if not _path(path,".json") or expected_sha.length()!=64 or FileAccess.get_sha256(path)!=expected_sha: return _invalid("fixture_hash_or_path_mismatch")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary: return _invalid("invalid_fixture_json")
	return validate_fixture(parsed)

static func validate_fixture(raw: Dictionary) -> Dictionary:
	var direction: String=str(raw.get("direction",""))
	if raw.get("schema_version")!=1 or direction not in VIEW_NAMES or raw.get("tier")!="starter" or raw.get("tier_index",0)!=0 or raw.get("actor","hero")!="hero" or raw.get("family","pickaxe")!="pickaxe": return _invalid("one_starter_direction_required")
	var south: bool=direction in ["down_right","down","down_left"]
	var contact: float=0.190 if south else 0.140
	var starts: Array[float]=[]
	starts.assign([0.0,0.150,0.190,0.230,0.400] if south else [0.0,0.100,0.140,0.180,0.400])
	if raw.get("review_status","pending")!="pending" or not _number(raw.get("duration_seconds")) or float(raw.duration_seconds)!=0.475 or not _number(raw.get("contact_seconds")) or float(raw.contact_seconds)!=contact: return _invalid("invalid_pilot_identity_or_clock")
	if not raw.get("clip") is Dictionary or not raw.get("equipment") is Dictionary or not raw.get("source_hashes") is Dictionary: return _invalid("missing_pilot_data")
	var clip: Dictionary=raw.clip
	if not _numbers(clip.get("canvas"),[64,64]) or not _numbers(clip.get("pivot"),[32,60]) or not _numbers(clip.get("registration_offset"),[0,0]) or not _number(clip.get("scale_height")) or float(clip.scale_height)!=56.0: return _invalid("invalid_registration")
	if clip.get("review_status")!="pending" or clip.get("rigid_trajectory","")!="" or not clip.get("dataset_id") is String or str(clip.dataset_id).is_empty() or raw.get("dataset_id",clip.dataset_id)!=clip.dataset_id: return _invalid("invalid_clip_identity")
	if not _integer(clip.get("revision")) or float(clip.revision)<1: return _invalid("invalid_revision")
	if not _pair(clip.get("contact_native")) or not _number(clip.get("contact_phase")) or absf(float(clip.contact_phase)-contact/0.475)>0.000000000001 or clip.get("contact_frame")!=2: return _invalid("invalid_contact_metadata")
	if not clip.get("frames") is Array or clip.frames.size()!=5: return _invalid("five_authored_keys_required")
	var required: Dictionary={}
	var used_views: Dictionary={}
	for index: int in range(5):
		if not clip.frames[index] is Dictionary: return _invalid("invalid_frame")
		var frame: Dictionary=clip.frames[index]
		if not _number(frame.get("start_phase")) or absf(float(frame.start_phase)-starts[index]/0.475)>0.000000000001: return _invalid("invalid_key_clock")
		if not frame.get("layers") is Array or frame.layers.is_empty() or frame.layers.size()>8: return _invalid("invalid_body_layers")
		for layer_value: Variant in frame.layers:
			if not layer_value is Dictionary: return _invalid("invalid_body_layer")
			var layer: Dictionary=layer_value
			if not _source(layer) or float(layer.rect[2])!=64.0 or float(layer.rect[3])!=64.0 or not _integer(layer.get("depth")): return _invalid("invalid_body_source")
			required[str(layer.path)]=true
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return _invalid("missing_grip_or_tool")
		var sockets: Dictionary=frame.sockets
		var tool: Dictionary=frame.tool
		if not _pair(sockets.get("primary_hand")) or not _pair(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return _invalid("invalid_grip")
		if not _pair(tool.get("origin")) or not _number(tool.get("rotation")) or not _integer(tool.get("depth")) or tool.get("visible")!=true or not tool.get("view_id") is String: return _invalid("invalid_tool_pose")
		# N has explicit observed booleans; older authored directions retain
		# per-palm witnesses. Both remain literal evidence, not optical approval.
		if not frame.get("palm_provenance") is Dictionary or frame.palm_provenance.is_empty(): return _invalid("explicit_palm_evidence_required")
		for observed: String in ["primary_observed","secondary_observed"]:
			if frame.palm_provenance.has(observed) and not frame.palm_provenance[observed] is bool: return _invalid("invalid_palm_evidence")
		var view_id: String=str(tool.view_id)
		if not raw.equipment.get(view_id) is Dictionary: return _invalid("missing_starter_projection")
		used_views[view_id]=true
	if raw.equipment.size()!=used_views.size(): return _invalid("only_used_starter_views")
	var equipment: Dictionary={}
	for view_id: String in used_views:
		var view: Dictionary=raw.equipment[view_id]
		if not _source(view) or view.get("dataset_id")!=clip.dataset_id or not view.get("id") is String or str(view.id).is_empty() or not _number(view.get("scale_height")) or float(view.scale_height)!=56.0: return _invalid("invalid_projection")
		for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
			if not _pair(view.get(anchor)): return _invalid("invalid_projection_anchor")
		if view.has("working_polygon"):
			if not view.working_polygon is Array: return _invalid("invalid_working_polygon")
			for point: Variant in view.working_polygon:
				if not _pair(point): return _invalid("invalid_polygon_point")
		if view.has("segments"):
			if not view.segments is Array or view.segments.is_empty(): return _invalid("invalid_segments")
			for segment_value: Variant in view.segments:
				if not segment_value is Dictionary: return _invalid("invalid_segment")
				var segment: Dictionary=segment_value
				if not _rect(segment.get("rect")) or not _integer(segment.get("depth_offset")): return _invalid("invalid_segment_geometry")
		equipment[view_id]=Semantic.decode_equipment(view)
		required[str(view.path)]=true
	var idle_path: String=str(raw.get("idle_path",""))
	if idle_path!="res://assets/art/motion_v3/hero/idle/"+direction+".png": return _invalid("expected_own_idle_required")
	required[idle_path]=true
	if required.size()!=raw.source_hashes.size(): return _invalid("source_index_mismatch")
	var textures: Dictionary={}
	for path: String in required:
		var digest: Variant=raw.source_hashes.get(path)
		if not digest is String or str(digest).length()!=64 or FileAccess.get_sha256(path)!=str(digest): return _invalid("source_hash_mismatch:"+path)
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or image.is_empty(): return _invalid("unavailable_native_png:"+path)
		textures[path]=ImageTexture.create_from_image(image)
	var samples: Array[Dictionary]=[]
	var equipment_by_key: Array[Dictionary]=[]
	for index: int in range(5):
		var sample: Dictionary=Semantic.decode_sample("hero","pickaxe",direction,starts[index]/0.475,clip)
		if not sample.get("valid",false): return _invalid("sample_decode_failed")
		var view: Dictionary=equipment[str(sample.tool.view_id)]
		for layer: Dictionary in sample.layers:
			if not Rect2(Vector2.ZERO,textures[str(layer.path)].get_size()).encloses(layer.rect): return _invalid("body_rect_outside_png")
		if not Rect2(Vector2.ZERO,textures[str(view.path)].get_size()).encloses(view.rect): return _invalid("tool_rect_outside_png")
		var prepared: Dictionary=Renderer.prepare(sample,view,Vector2(800.47,688.47),47.0)
		if not prepared.get("valid",false): return _invalid("invalid_native_composition:"+str(prepared.get("reason_code","")))
		samples.append(sample);equipment_by_key.append(view)
	return {"valid":true,"reason_code":"","fixture":raw.duplicate(true),"clip":clip.duplicate(true),"equipment":equipment,"equipment_by_key":equipment_by_key,"samples":samples,"textures":textures,"idle_path":idle_path,"source_hashes":raw.source_hashes.duplicate(true),"direction":direction,"view_name":str(VIEW_NAMES[direction]),"tier":"starter","keys":5,"key_starts":starts,"duration_seconds":0.475,"contact_seconds":contact}

static func _path(path: String, suffix: String) -> bool:
	return path.begins_with("res://") and path.ends_with(suffix) and not ".." in path and not "\\" in path

static func _source(raw: Dictionary) -> bool:
	return raw.get("path") is String and str(raw.path).begins_with("res://assets/art/") and _path(str(raw.path),".png") and _rect(raw.get("rect"))

static func _rect(raw: Variant) -> bool:
	if not raw is Array or raw.size()!=4: return false
	for value: Variant in raw:
		if not _integer(value) or float(value)<0: return false
	return float(raw[2])>0 and float(raw[3])>0

static func _pair(raw: Variant) -> bool:
	return raw is Array and raw.size()==2 and _number(raw[0]) and _number(raw[1])

static func _numbers(raw: Variant, expected: Array) -> bool:
	if not raw is Array or raw.size()!=expected.size(): return false
	for index: int in range(expected.size()):
		if not _number(raw[index]) or float(raw[index])!=float(expected[index]): return false
	return true

static func _number(raw: Variant) -> bool:
	return typeof(raw) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(raw))

static func _integer(raw: Variant) -> bool:
	return _number(raw) and float(raw)==floorf(float(raw))

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
