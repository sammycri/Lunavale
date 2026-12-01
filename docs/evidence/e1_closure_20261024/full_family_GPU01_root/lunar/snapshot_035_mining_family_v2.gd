extends "res://scripts/review/mining_family.gd"
## REVIEW ONLY: eight real starters. No production dispatch or synthetic tiers.
## Inherits capture/snapshot/clock/resolve; SemanticRenderer remains compositor.
const Legacy=preload("res://scripts/review/mining_family.gd")
const STARTER_PIXEL_CONTRACT:={"path":"res://assets/art/action_v6/mining_lunavale_family01/starter_sources01.json","sha256":"74bd47b08422bb42d710c789fe703b4be419827e98297cffc6fe63fdedda554a"}
const REVIEW_PINS:={
	"master_gate":{"path":"res://docs/evidence/e1_closure_20261023/starter_family_review01/GPU_QA02/review01.json","sha256":"caa70897bcfac9c7dba6c3dfbf6e26fdd1f08a9de96a2da0ff0a5073fa644325"},
	"manifest":{"path":"res://docs/evidence/e1_closure_20261023/starter_family_review01/manifest_ready03.json","sha256":"4805e80d41befdcc82531623e14bce0d118dee4df3e34022755f736d3c89478a"},
	"inventory":{"path":"res://docs/evidence/e1_closure_20261023/Starter_family_tiers_inventory02.json","sha256":"220d0fc1089f61acce51647fb6194f382044ebcb70dc61d2605cecbbfb353649"}}

static func load_starter_collection(path: String, expected_sha: String, resolver: Callable) -> Dictionary:
	var loaded:=_pinned_json({"path":path,"sha256":expected_sha})
	if not loaded.valid: return loaded
	return validate_starter_collection(loaded.value,resolver)

static func validate_starter_collection(raw: Dictionary, resolver: Callable) -> Dictionary:
	var result:=_read_starters(raw,resolver)
	return {"valid":result.valid,"reason_code":result.reason_code,"directions":8 if result.valid else 0,"tiers":1 if result.valid else 0,"complete_four_tiers":false,"publication":false}

static func validate_profile_v2(raw: Dictionary, _resolver: Callable, _require_approved: bool=false) -> Dictionary:
	if not _json_values(raw) or not _integer(raw.get("schema_version")) or int(raw.schema_version)!=2 or raw.get("reader_id")!="mining_family_v2": return _invalid("invalid_v2_schema")
	if raw.get("schema")=="mining_starter_sources_v2" or not raw.get("equipment") is Dictionary or not _exact_keys(raw.equipment,TIERS): return _invalid("incomplete_tiers")
	# No real upgrade receipts/contracts exist yet. Four aliases of the starter
	# are never evidence of a complete family. A future revision must add the
	# separately reviewed complete-family contract before this entry can accept.
	return _invalid("complete_family_review_contract_unavailable")

static func publication_gate_v2(raw: Dictionary, resolver: Callable) -> Dictionary:
	return validate_profile_v2(raw,resolver,true)

func configure_family(raw: Dictionary, resolver: Callable, require_approved: bool=false) -> Dictionary:
	invalidate_review()
	return validate_profile_v2(raw,resolver,require_approved)

func configure_starter_collection(raw: Dictionary, resolver: Callable) -> Dictionary:
	var was_configured: bool=_family_ready or _captured
	invalidate_review()
	if was_configured: return _invalid("already_configured_reset")
	var result:=_read_starters(raw,resolver)
	if not result.valid: return _invalid(str(result.reason_code))
	# Explicit coupling to frozen v1 storage, tested by inherited captures.
	_family_id=str(raw.family_id);_profile=raw.duplicate(true);_clips=result.clips
	_equipment={"starter":result.equipment};_textures=result.textures
	_hashes=raw.source_hashes.duplicate(true);_pixel_hashes=raw.source_pixel_hashes.duplicate(true)
	_family_ready=true
	return {"valid":true,"reason_code":"","family_id":_family_id,"directions":8,"tiers":1,"complete_four_tiers":false,"publication":false}

func invalidate_review() -> void:
	# Failed reconfiguration never leaves stale selection usable on this token.
	# Previously returned captures own their values; revoke them explicitly on
	# that captured instance when cancellation/invalidation is intended.
	_family_ready=false;_captured=false;_profile={};_clips={};_equipment={}
	_textures={};_hashes={};_pixel_hashes={};_intent={};_direction=""
	_clip={};_views={};_family_id=""

func capture(intent: Dictionary) -> Dictionary:
	# This guard also runs on get_script().new() captures. There is no tier
	# clamp/fallback and no implicit filling of copper/iron/lunar maps.
	if not Work.validate(intent) or intent.family!="pickaxe" or int(intent.tier)!=0: return _invalid("starter_review_intent_required")
	return super.capture(intent)

static func _read_starters(raw: Dictionary, resolver: Callable) -> Dictionary:
	if not resolver.is_valid() or not _json_values(raw): return _invalid("invalid_collection_context")
	if not _integer(raw.get("schema_version")) or int(raw.schema_version)!=2 or raw.get("schema")!="mining_starter_sources_v2" or raw.get("reader_id")!="mining_family_v2": return _invalid("invalid_collection_schema")
	if raw.get("family_id")!="Lunavale_starter_review02" or raw.get("review_status")!="starter_master_visual_only" or not _json_equal(raw.get("available_tiers"),["starter"]) or not raw.get("complete_four_tiers") is bool or raw.complete_four_tiers or not raw.get("publication") is bool or raw.publication: return _invalid("starter_review_scope_required")
	if not raw.get("evidence_pins") is Dictionary or not _json_equal(raw.evidence_pins,REVIEW_PINS): return _invalid("review_pin_mismatch")
	var evidence: Dictionary={}
	for key: String in REVIEW_PINS:
		var pinned:=_pinned_json(raw.evidence_pins[key])
		if not pinned.valid: return _invalid(str(pinned.reason_code)+":"+key)
		evidence[key]=pinned.value
	if evidence.master_gate.get("approved_starter_master_visual")!=true or evidence.master_gate.get("publication")!=false or evidence.master_gate.get("manifest_sha256")!=REVIEW_PINS.manifest.sha256: return _invalid("starter_master_gate_required")
	if not raw.get("fixture_refs") is Array or not _json_equal(raw.fixture_refs,evidence.manifest.get("entries")) or raw.fixture_refs.size()!=8: return _invalid("fixture_reference_set_mismatch")
	if not raw.get("directions") is Dictionary or not _exact_keys(raw.directions,DIRECTIONS): return _invalid("incomplete_directions")
	if not raw.get("equipment") is Dictionary or not _exact_keys(raw.equipment,["starter"]) or not raw.equipment.starter is Dictionary or raw.equipment.starter.size()!=40: return _invalid("forty_starter_views_required")
	if not raw.get("view_contract") is Dictionary or raw.view_contract.size()!=40: return _invalid("forty_explicit_view_ids_required")
	var required: Dictionary={};var expected_hashes: Dictionary={};var mapping: Dictionary={}
	var clips: Dictionary={};var equipment: Dictionary={}
	for index: int in range(8):
		var direction: String=DIRECTIONS[index]
		var ref: Dictionary=raw.fixture_refs[index]
		if ref.get("direction")!=direction or ref.get("tier")!="starter": return _invalid("fixture_direction_mismatch")
		var loaded:=_pinned_json({"path":ref.get("fixture"),"sha256":ref.get("fixture_sha256")})
		var main_gate:=_pinned_json({"path":ref.get("Main_gate"),"sha256":ref.get("Main_gate_sha256")})
		if not loaded.valid or not main_gate.valid: return _invalid("fixture_or_Main_pin_mismatch:"+direction)
		var fixture: Dictionary=loaded.value
		if fixture.get("direction")!=direction or fixture.get("tier")!="starter" or not fixture.get("clip") is Dictionary or not fixture.get("equipment") is Dictionary: return _invalid("fixture_identity_mismatch")
		var inv: Dictionary={}
		for record: Dictionary in evidence.inventory.get("fixtures",[]):
			if record.get("direction")==direction: inv=record
		if inv.get("fixture_sha256")!=ref.fixture_sha256 or not inv.get("keys") is Array or inv["keys"].size()!=5: return _invalid("inventory_fixture_mismatch")
		var entry: Variant=raw.directions[direction]
		var expected: Dictionary={"duration_seconds":fixture.duration_seconds,"contact_seconds":fixture.contact_seconds,"clip":fixture.clip}
		if not entry is Dictionary or not _json_equal(entry,expected): return _invalid("literal_body_or_clock_mismatch:"+direction)
		if not _clip_geometry(entry.clip,direction): return _invalid("invalid_v2_clip_geometry:"+direction)
		clips[direction]=entry.clip.duplicate(true)
		for key: int in range(5):
			var frame: Dictionary=entry.clip.frames[key]
			var view_id: String=frame.tool.view_id
			if mapping.has(view_id) or not raw.equipment.starter.get(view_id) is Dictionary: return _invalid("duplicate_or_missing_view_id")
			mapping[view_id]={"direction":direction,"key":key,"body_dataset_id":entry.clip.dataset_id}
			if inv["keys"][key].get("view_id")!=view_id: return _invalid("inventory_view_id_mismatch")
			var view: Dictionary=raw.equipment.starter[view_id]
			if not _view_geometry(view) or not _json_equal(view,fixture.equipment.get(view_id)) or view.dataset_id!=entry.clip.dataset_id: return _invalid("literal_equipment_contract_mismatch:"+view_id)
			equipment[view_id]=Semantic.decode_equipment(view)
			required[str(view.path)]=true
			for layer: Dictionary in frame.layers: required[str(layer.path)]=true
		for path: String in required:
			if fixture.source_hashes.has(path):
				if expected_hashes.has(path) and expected_hashes[path]!=fixture.source_hashes[path]: return _invalid("conflicting_source_hash")
				expected_hashes[path]=fixture.source_hashes[path]
	if not _json_equal(raw.view_contract,mapping): return _invalid("explicit_view_contract_mismatch")
	if not raw.get("source_hashes") is Dictionary or not _json_equal(raw.source_hashes,expected_hashes) or not _exact_keys(raw.source_hashes,required.keys()): return _invalid("source_index_mismatch")
	if not raw.get("source_pixel_hashes") is Dictionary or not _exact_keys(raw.source_pixel_hashes,required.keys()): return _invalid("source_pixel_index_mismatch")
	# A caller may pass a mutable dictionary. Do not let it replace both an
	# imported texture AND its expected pixel hash while retaining PNG byte pins.
	# The metadata-only assembly computed this canonical index from native PNGs.
	var pixel_contract:=_pinned_json(STARTER_PIXEL_CONTRACT)
	if not pixel_contract.valid or not _json_equal(raw.source_pixel_hashes,pixel_contract.value.get("source_pixel_hashes")): return _invalid("pinned_pixel_contract_mismatch")
	var textures: Dictionary={}
	for path: String in required:
		var value: Variant=resolver.call(path)
		var checked:=Legacy.source_check(path,str(raw.source_hashes[path]),str(raw.source_pixel_hashes[path]),value,OS.has_feature("template"))
		if not checked.valid: return _invalid(str(checked.reason_code)+":"+path)
		textures[path]=value
	for direction: String in DIRECTIONS:
		for frame: Dictionary in clips[direction].frames:
			var sample:=Semantic.decode_sample("hero","pickaxe",direction,float(frame.start_phase),clips[direction])
			for layer: Dictionary in sample.layers:
				if not _load_region(layer.path,layer.rect,resolver,textures): return _invalid("body_rect_outside_png")
			var view: Dictionary=equipment[str(sample.tool.view_id)]
			if not _load_region(view.path,view.rect,resolver,textures): return _invalid("tool_rect_outside_png")
			var prepared:=Renderer.prepare(sample,view,Vector2(800.47,688.47),47.0)
			if not prepared.valid: return _invalid("invalid_v2_composition:"+str(prepared.reason_code))
	return {"valid":true,"reason_code":"","clips":clips,"equipment":equipment,"textures":textures}

static func _clip_geometry(clip: Dictionary, direction: String) -> bool:
	if not _integer(clip.get("revision")) or not _nonempty(clip.get("dataset_id")) or not _ints(clip.get("canvas"),2) or not _json_equal(clip.canvas,[64,64]) or not _ints(clip.get("pivot"),2) or not _json_equal(clip.pivot,[32,60]) or not _ints(clip.get("registration_offset"),2) or not _json_equal(clip.registration_offset,[0,0]): return false
	if not _number(clip.get("scale_height")) or float(clip.scale_height)!=56 or not _pair(clip.get("contact_native")) or not _integer(clip.get("contact_frame")) or int(clip.contact_frame)!=2: return false
	var schedule:=timing(direction)
	if not _phase(clip.get("contact_phase"),float(schedule.contact_seconds)/.475) or not clip.get("frames") is Array or clip.frames.size()!=5: return false
	for key: int in range(5):
		var frame: Variant=clip.frames[key]
		if not frame is Dictionary or not _phase(frame.get("start_phase"),float(schedule.key_starts_seconds[key])/.475) or not frame.get("layers") is Array or frame.layers.is_empty(): return false
		for layer: Variant in frame.layers:
			if not layer is Dictionary or not _path(layer.get("path")) or not _rect(layer.get("rect")) or not _json_equal([layer.rect[2],layer.rect[3]],[64,64]) or not _integer(layer.get("depth")): return false
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return false
		if not _ints(frame.sockets.get("primary_hand"),2) or not _ints(frame.sockets.get("secondary_hand"),2) or not frame.sockets.get("secondary_active") is bool: return false
		if not _nonempty(frame.tool.get("view_id")) or not _ints(frame.tool.get("origin"),2) or not _number(frame.tool.get("rotation")) or not _integer(frame.tool.get("depth")) or not frame.tool.get("visible") is bool: return false
	return true

static func _view_geometry(view: Dictionary) -> bool:
	if not _nonempty(view.get("id")) or not _nonempty(view.get("dataset_id")) or not _path(view.get("path")) or not _rect(view.get("rect")) or not _number(view.get("scale_height")) or float(view.scale_height)!=56: return false
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not _ints(view.get(anchor),2): return false
	if view.has("working_polygon"):
		if not view.working_polygon is Array: return false
		for point: Variant in view.working_polygon:
			if not _ints(point,2): return false
	if view.has("segments"):
		if not view.segments is Array or view.segments.is_empty(): return false
		for segment: Variant in view.segments:
			if not segment is Dictionary or not _exact_keys(segment,["rect","depth_offset"]) or not _rect(segment.get("rect")) or not _integer(segment.get("depth_offset")): return false
	return true

static func _pinned_json(ref: Dictionary) -> Dictionary:
	if not _exact_keys(ref,["path","sha256"]) or not ref.get("path") is String or not _sha(ref.get("sha256")): return _invalid("invalid_JSON_pin")
	var path: String=ref.path
	if not path.begins_with("res://") or not path.ends_with(".json") or ".." in path or "\\" in path or not FileAccess.file_exists(path) or FileAccess.get_sha256(path)!=ref.sha256: return _invalid("JSON_pin_mismatch")
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not value is Dictionary or not _json_values(value): return _invalid("invalid_pinned_JSON")
	return {"valid":true,"reason_code":"","value":value}

static func _ints(value: Variant, count: int) -> bool:
	if not value is Array or value.size()!=count: return false
	for component: Variant in value:
		if not _integer(component): return false
	return true

static func _json_values(value: Variant, depth: int=0) -> bool:
	if depth>30: return false
	match typeof(value):
		TYPE_NIL,TYPE_BOOL,TYPE_STRING: return true
		TYPE_INT,TYPE_FLOAT: return _number(value)
		TYPE_ARRAY:
			for item: Variant in value:
				if not _json_values(item,depth+1): return false
			return true
		TYPE_DICTIONARY:
			for key: Variant in value:
				if not key is String or not _json_values(value[key],depth+1): return false
			return true
	return false

static func _json_equal(a: Variant, b: Variant) -> bool:
	# JSON decodes all numbers as float in Godot4.7.2. Compare numeric VALUES
	# exactly after finite checks, never Array[int] against Array[float] directly.
	# Geometry additionally passes _integer/_ints/_rect before decoding.
	if typeof(a) in [TYPE_INT,TYPE_FLOAT] or typeof(b) in [TYPE_INT,TYPE_FLOAT]: return _number(a) and _number(b) and float(a)==float(b)
	if typeof(a)!=typeof(b): return false
	if a is Array:
		if a.size()!=b.size(): return false
		for index: int in range(a.size()):
			if not _json_equal(a[index],b[index]): return false
		return true
	if a is Dictionary:
		if a.size()!=b.size(): return false
		for key: Variant in a:
			if not b.has(key) or not _json_equal(a[key],b[key]): return false
		return true
	return a==b
