extends "res://scripts/review/mining_family_v2.gd"
## Explicit partial/full real equipment collection. No catalog/pointer dispatch.
## Frozen v1 storage/clock/resolve and SemanticRenderer are intentionally reused.
const STARTER_PINS_V3:={
	"manifest":{"path":"res://docs/evidence/e1_closure_20261023/starter_family_review02/manifest_ready04.json","sha256":"daabdfde1a589dffe203ef642609ad2ba5427140da2f87c9d151ef3fb0c0aa1a"},
	"master_gate":{"path":"res://docs/evidence/e1_closure_20261023/starter_family_review02/GPU_QA01/review01.json","sha256":"17b7fe418395c182c7e3cc7a90ca833c14b6594b6fd759e822b467616554a66c"}}
const STARTER_SOURCE_CONTRACT_V3:={"path":"res://assets/art/action_v6/mining_lunavale_family02/starter_partial01/authority01.json","sha256":"9faab67dc37d089f354edc6d165c829ebc19c15cd861da95621b6174d31e029c"}
var _available_pairs: Dictionary={}

static func load_collection(path: String,digest: String,resolver: Callable,complete: bool=false,approved: bool=false) -> Dictionary:
	var pinned:=_pinned_json({"path":path,"sha256":digest})
	if not pinned.valid:return pinned
	return validate_collection_v3(pinned.value,resolver,complete,approved)

static func validate_collection_v3(raw: Dictionary,resolver: Callable,complete: bool=false,approved: bool=false) -> Dictionary:
	var read:=_read_v3(raw,resolver,complete,approved)
	if not read.valid:return _invalid(str(read.reason_code))
	return {"valid":true,"reason_code":"","pairs":read.pairs.keys(),"pair_count":read.pairs.size(),"directions":8,"complete_four_tiers":read.pairs.size()==32,"publication":false}

static func validate_profile_v3(raw: Dictionary,resolver: Callable,require_approved: bool=false) -> Dictionary:
	return validate_collection_v3(raw,resolver,true,require_approved)

static func publication_gate_v3(raw: Dictionary,resolver: Callable) -> Dictionary:
	return validate_profile_v3(raw,resolver,true)

func configure_collection(raw: Dictionary,resolver: Callable) -> Dictionary:
	return _configure_v3(raw,resolver,false,false)

func configure_family(raw: Dictionary,resolver: Callable,require_approved: bool=false) -> Dictionary:
	return _configure_v3(raw,resolver,true,require_approved)

func _configure_v3(raw: Dictionary,resolver: Callable,complete: bool,approved: bool) -> Dictionary:
	var busy:=_family_ready or _captured
	invalidate_review()
	if busy:return _invalid("already_configured_reset")
	var read:=_read_v3(raw,resolver,complete,approved)
	if not read.valid:return _invalid(str(read.reason_code))
	_family_id=str(raw.family_id);_profile=raw.duplicate(true);_clips=read.clips
	_equipment=read.equipment;_textures=read.textures
	_hashes=raw.source_hashes.duplicate(true);_pixel_hashes=raw.source_pixel_hashes.duplicate(true)
	_available_pairs=read.pairs;_family_ready=true
	return {"valid":true,"reason_code":"","family_id":_family_id,"pair_count":_available_pairs.size(),"complete_four_tiers":_available_pairs.size()==32,"publication":false}

func invalidate_review() -> void:
	super.invalidate_review();_available_pairs={}

func available_pairs() -> Array:return _available_pairs.keys().duplicate()

func capture(intent: Dictionary) -> Dictionary:
	if not _family_ready or _captured:return _invalid("family_not_configured")
	if not Work.validate(intent) or intent.family!="pickaxe" or int(intent.tier)<0 or int(intent.tier)>=TIERS.size():return _invalid("wrong_work_intent")
	var index: int=Work.DIRECTIONS.find(intent.heading)
	if index<0:return _invalid("wrong_work_heading")
	var direction: String=DIRECTIONS[index];var tier: String=TIERS[int(intent.tier)]
	if not _available_pairs.has(direction+"/"+tier):return _invalid("unavailable_direction_tier")
	# Same immutable captured state as v1; no tier clamp or starter fallback.
	var next: RefCounted=get_script().new()
	next._captured=true;next._family_id=_family_id;next._direction=direction
	next._intent=intent.duplicate(true);next._clip=_clips[direction].duplicate(true)
	next._views={};next._textures={};next._hashes={};next._pixel_hashes={}
	for frame: Dictionary in next._clip.frames:
		var id: String=frame.tool.view_id;next._views[id]=_equipment[tier][id].duplicate(true)
		for layer: Dictionary in frame.layers:
			var path: String=layer.path;next._textures[path]=_textures[path];next._hashes[path]=_hashes[path];next._pixel_hashes[path]=_pixel_hashes[path]
	for view: Dictionary in next._views.values():
		var path: String=view.path;next._textures[path]=_textures[path];next._hashes[path]=_hashes[path];next._pixel_hashes[path]=_pixel_hashes[path]
	return {"valid":true,"reason_code":"","capture":next}

static func _read_v3(raw: Dictionary,resolver: Callable,complete: bool,approved: bool) -> Dictionary:
	if not resolver.is_valid() or not _json_values(raw):return _invalid("invalid_v3_context")
	if raw.get("schema_version")!=3 or raw.get("schema")!="mining_family_sources_v3" or raw.get("reader_id")!="mining_family_v3" or raw.get("family_id")!="Lunavale_family_review03" or not raw.get("publication") is bool or raw.publication:return _invalid("invalid_v3_schema")
	if not raw.get("authority") is Dictionary:return _invalid("authority_required")
	var canonical:=_pinned_json(raw.authority)
	if not canonical.valid:return _invalid("authority_pin_mismatch")
	var payload:=raw.duplicate(true);payload.erase("authority");payload.erase("family_gate")
	if not _json_equal(payload,canonical.value):return _invalid("authority_data_mismatch")
	if not _json_equal(raw.get("starter_pins"),STARTER_PINS_V3):return _invalid("starter_pins_mismatch")
	var manifest:=_pinned_json(STARTER_PINS_V3.manifest);var master:=_pinned_json(STARTER_PINS_V3.master_gate)
	if not manifest.valid or not master.valid:return _invalid("starter_evidence_changed")
	if not _json_equal(master.value.get("approved_starter_master_visual"),true) or master.value.get("manifest_sha256")!=STARTER_PINS_V3.manifest.sha256 or not _json_equal(raw.get("fixture_refs"),manifest.value.get("entries")):return _invalid("starter_master_required")
	if not raw.get("directions") is Dictionary or not _exact_keys(raw.directions,DIRECTIONS) or not raw.get("equipment") is Dictionary or not raw.get("materials") is Dictionary or not raw.get("available_pairs") is Array or not raw.get("source_hashes")is Dictionary or not raw.get("source_pixel_hashes")is Dictionary:return _invalid("missing_v3_maps")
	var starter_sources:=_pinned_json(STARTER_SOURCE_CONTRACT_V3)
	if not starter_sources.valid:return _invalid("starter_source_contract_changed")
	for path: String in starter_sources.value.source_pixel_hashes:
		if raw.source_pixel_hashes.get(path)!=starter_sources.value.source_pixel_hashes[path]:return _invalid("starter_pixel_contract_mismatch")
	var pairs: Dictionary={};var expected_views: Dictionary={};var mapping: Dictionary={};var fixtures: Dictionary={};var clips: Dictionary={};var expected_hashes: Dictionary={};var required: Dictionary={}
	for value: Variant in raw.available_pairs:
		if not value is String:return _invalid("invalid_pair_id")
		var bits: PackedStringArray=value.split("/")
		if bits.size()!=2 or bits[0]not in DIRECTIONS or bits[1]not in TIERS or pairs.has(value):return _invalid("duplicate_or_invalid_pair")
		pairs[value]=true
	if pairs.size()>8 and not _json_equal(master.value.get("approved_for_next_tier_derivation"),true):return _invalid("starter_tier_derivation_gate_required")
	for direction: String in DIRECTIONS:
		if not pairs.has(direction+"/starter"):return _invalid("all_starters_required")
		var ref: Dictionary=raw.fixture_refs[DIRECTIONS.find(direction)]
		var f:=_pinned_json({"path":ref.fixture,"sha256":ref.fixture_sha256});var main_gate:=_pinned_json({"path":ref.Main_gate,"sha256":ref.Main_gate_sha256})
		if not f.valid or not main_gate.valid:return _invalid("fixture_Main_pin_mismatch")
		if not _json_equal(main_gate.value.get("approved_focal_Main"),true) or main_gate.value.get("direction")!=direction or main_gate.value.get("tier")!="starter" or main_gate.value.get("fixture_sha256")!=ref.fixture_sha256:return _invalid("fixture_Main_identity")
		var fixture: Dictionary=f.value;fixtures[direction]=fixture
		var literal: Dictionary={"duration_seconds":fixture.duration_seconds,"contact_seconds":fixture.contact_seconds,"clip":fixture.clip}
		if not _json_equal(raw.directions[direction],literal) or not _clip_geometry(fixture.clip,direction):return _invalid("literal_body_clock_mismatch:"+direction)
		clips[direction]=fixture.clip.duplicate(true)
		for frame: Dictionary in fixture.clip.frames:
			var id: String=frame.tool.view_id
			if mapping.has(id):return _invalid("view_id_collision")
			mapping[id]=direction
			for layer: Dictionary in frame.layers:
				required[str(layer.path)]=true;expected_hashes[str(layer.path)]=fixture.source_hashes[str(layer.path)]
	var material_pairs: Array=[];var equipment: Dictionary={};var ids: Dictionary={};var material_pixels: Dictionary={};var material_canvases: Dictionary={}
	for pair: String in pairs:
		var bits:=pair.split("/");var direction: String=bits[0];var tier: String=bits[1];var fixture: Dictionary=fixtures[direction]
		if not raw.equipment.get(tier)is Dictionary:return _invalid("missing_equipment_tier")
		if not equipment.has(tier):equipment[tier]={};expected_views[tier]={}
		var source: Dictionary={}
		if tier!="starter":
			material_pairs.append(pair)
			if not raw.materials.get(pair)is Dictionary:return _invalid("material_record_required")
			if raw.materials[pair].get("direction")!=direction or raw.materials[pair].get("tier")!=tier:return _invalid("material_pair_identity_mismatch")
			var checked:=_material_source(raw.materials[pair],fixture,raw.fixture_refs[DIRECTIONS.find(direction)])
			if not checked.valid:return checked
			source=checked.source
			if material_canvases.has(str(source.PNG_path)) and not _json_equal(material_canvases[str(source.PNG_path)],source.canvas):return _invalid("conflicting_material_canvas")
			material_canvases[str(source.PNG_path)]=source.canvas
			var starter_path: String=fixture.equipment[fixture.clip.frames[0].tool.view_id].path
			if source.PNG_sha256==fixture.source_hashes[starter_path] or raw.source_pixel_hashes.get(source.PNG_path)==raw.source_pixel_hashes.get(starter_path):return _invalid("starter_alias_for_upgrade")
			var pixel_id: String=direction+"/"+str(raw.source_pixel_hashes.get(source.PNG_path,""))
			if material_pixels.has(pixel_id):return _invalid("duplicate_tier_pixels")
			material_pixels[pixel_id]=true
		for key: int in range(5):
			var frame: Dictionary=fixture.clip.frames[key];var id: String=frame.tool.view_id;var original: Dictionary=fixture.equipment[id]
			if not raw.equipment[tier].get(id)is Dictionary:return _invalid("missing_direction_tier_key")
			var view: Dictionary=raw.equipment[tier][id]
			if not _view_geometry(view) or ids.has(str(view.get("id",""))):return _invalid("invalid_or_colliding_equipment_id")
			ids[str(view.id)]=true
			var expected:=original.duplicate(true)
			if tier!="starter":expected.path=source.PNG_path;expected.id=raw.materials[pair].equipment_ids[key]
			if not _json_equal(view,expected):return _invalid("literal_equipment_geometry_mismatch:"+pair)
			equipment[tier][id]=Semantic.decode_equipment(view);expected_views[tier][id]=true
			var path: String=view.path;var digest: String=source.PNG_sha256 if tier!="starter"else fixture.source_hashes[path]
			if expected_hashes.has(path)and expected_hashes[path]!=digest:return _invalid("conflicting_source_hash")
			expected_hashes[path]=digest;required[path]=true
	if not _exact_keys(raw.materials,material_pairs) or not _exact_keys(raw.equipment,equipment.keys()):return _invalid("extra_material_or_tier")
	for tier: String in equipment:
		if not _exact_keys(raw.equipment[tier],expected_views[tier].keys()):return _invalid("extra_or_colliding_views")
	if not raw.get("source_hashes")is Dictionary or not _json_equal(raw.source_hashes,expected_hashes) or not raw.get("source_pixel_hashes")is Dictionary or not _exact_keys(raw.source_pixel_hashes,required.keys()):return _invalid("source_index_mismatch")
	var is_complete: bool=pairs.size()==32
	if not raw.get("complete_four_tiers")is bool or raw.complete_four_tiers!=is_complete or(complete and not is_complete):return _invalid("incomplete_family")
	if is_complete:
		if not raw.get("family_gate")is Dictionary:return _invalid("full_family_review_gate_required")
		var gate:=_pinned_json(raw.family_gate)
		if not gate.valid or gate.value.get("schema")!="mining_family_review_gate_v3" or gate.value.get("family_id")!=raw.family_id or gate.value.get("authority_sha256")!=raw.authority.sha256 or not _json_equal(gate.value.get("available_pairs"),raw.available_pairs) or not _json_equal(gate.value.get("approved_for_full_family_review"),true):return _invalid("full_family_review_gate_mismatch")
		if approved and(not _json_equal(gate.value.get("approved_complete_family"),true) or not _json_equal(gate.value.get("publication_ready"),true)):return _invalid("complete_family_publication_gate_required")
	elif approved or raw.get("family_gate")!=null:return _invalid("partial_collection_not_publishable")
	if OS.has_feature("template") and pairs.size()>8 and not is_complete:return _invalid("template_partial_materials_not_supported")
	var textures: Dictionary={}
	for path: String in required:
		# Native diagnostics also bind the canonical index to original PNG bytes.
		# Full template families instead carry that index in the gated authority.
		if FileAccess.file_exists(path):
			var image:=Image.new()
			if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return _invalid("native_PNG_unavailable")
			var native_pixels:=Legacy.canonical_texture_hash(ImageTexture.create_from_image(image))
			if not native_pixels.valid or native_pixels.sha256!=raw.source_pixel_hashes[path]:return _invalid("native_pixel_index_mismatch")
		var value: Variant=resolver.call(path)
		var checked:=Legacy.source_check(path,str(raw.source_hashes[path]),str(raw.source_pixel_hashes[path]),value,OS.has_feature("template"))
		if not checked.valid:return _invalid(str(checked.reason_code)+":"+path)
		if material_canvases.has(path):
			var declared: Array=material_canvases[path]
			if (value as Texture2D).get_size()!=Vector2(float(declared[0]),float(declared[1])):return _invalid("material_full_canvas_texture_mismatch")
		textures[path]=value
	for pair: String in pairs:
		var bits:=pair.split("/");var direction: String=bits[0];var tier: String=bits[1]
		for frame: Dictionary in clips[direction].frames:
			var sample:=Semantic.decode_sample("hero","pickaxe",direction,float(frame.start_phase),clips[direction]);var view: Dictionary=equipment[tier][str(frame.tool.view_id)]
			for layer: Dictionary in sample.layers:
				if not _load_region(layer.path,layer.rect,resolver,textures):return _invalid("body_crop_outside_source")
			if not _load_region(view.path,view.rect,resolver,textures):return _invalid("equipment_crop_outside_source")
			var prepared:=Renderer.prepare(sample,view,Vector2(800.47,688.47),47.0)
			if not prepared.valid:return _invalid("invalid_v3_composition:"+str(prepared.reason_code))
	return {"valid":true,"reason_code":"","pairs":pairs,"clips":clips,"equipment":equipment,"textures":textures}

static func _material_source(record: Dictionary,fixture: Dictionary,fixture_ref: Dictionary) -> Dictionary:
	if not record.get("source")is Dictionary or not record.get("bytes_gate")is Dictionary or not record.get("native_contract")is Dictionary or not record.get("equipment_ids")is Array or record.equipment_ids.size()!=5:return _invalid("incomplete_material_contract")
	var source: Dictionary=record.source
	if source.get("direction")!=fixture.direction or source.get("tier")!=record.get("tier") or source.get("tier")not in ["copper","iron","lunar"] or source.get("native_view_id")!=record.get("native_view_id") or not _integer(record.get("revision")) or source.get("revision")!=record.revision:return _invalid("material_identity_mismatch")
	if source.get("body_fixture_sha256")!=fixture_ref.fixture_sha256 or source.get("body_dataset_id")!=fixture.clip.dataset_id or source.get("compositor_dataset_id")!=fixture.clip.dataset_id or not _nonempty(source.get("material_dataset_id")) or source.material_dataset_id==fixture.clip.dataset_id:return _invalid("material_body_binding_mismatch")
	var gate:=_pinned_json(record.bytes_gate);var contract:=_pinned_json(record.native_contract)
	if not gate.valid or not contract.valid:return _invalid("material_evidence_pin_mismatch")
	if gate.value.get("schema")!="mining_material_bytes_QA01" or not _json_equal(gate.value.get("approved_for_diagnostic_body_composition"),true) or not gate.value.get("allowed_sources")is Array:return _invalid("material_bytes_gate_required")
	var count:=0
	for allowed: Variant in gate.value.allowed_sources:
		if _json_equal(allowed,source):count+=1
	if count!=1:return _invalid("material_not_exactly_allowed")
	if contract.value.get("direction")!=fixture.direction or contract.value.get("fixture_sha256")!=fixture_ref.fixture_sha256 or not contract.value.get("keys")is Array:return _invalid("native_contract_body_mismatch")
	# canvas is the complete native atlas, not one local equipment crop. N uses
	#240x64; the current40px slots use200x56 while local crops may be shorter.
	if not _path(source.get("PNG_path")) or not _sha(source.get("PNG_sha256")) or source.get("frame_count")!=5 or source.get("layout")!="horizontal_explicit_rects" or not _ints(source.get("canvas"),2) or float(source.canvas[0])<=0 or float(source.canvas[1])<=0 or not source.get("keys")is Array or source["keys"].size()!=5:return _invalid("material_layout_mismatch")
	for key: int in range(5):
		var frame: Dictionary=fixture.clip.frames[key];var id: String=frame.tool.view_id;var original: Dictionary=fixture.equipment[id];var allowed: Variant=source["keys"][key]
		if not allowed is Dictionary or allowed.get("key")!=key or allowed.get("view_id")!=id or not _json_equal(allowed.get("rect"),original.rect) or not _sha(allowed.get("crop_RGBA_sha256")) or not _nonempty(record.equipment_ids[key]):return _invalid("material_key_binding_mismatch")
		if not _rect(allowed.rect) or float(allowed.rect[0])+float(allowed.rect[2])>float(source.canvas[0]) or float(allowed.rect[1])+float(allowed.rect[3])>float(source.canvas[1]):return _invalid("material_crop_outside_declared_canvas")
		var matches: Array=[]
		for value: Variant in contract.value["keys"]:
			if value is Dictionary and value.get("tier")==record.tier and value.get("native_view_id")==record.native_view_id and value.get("key")==key:matches.append(value)
		if matches.size()!=1 or not _json_equal(matches[0].get("body_frame_literal"),frame) or not matches[0].get("starter_equipment_literal")is Dictionary:return _invalid("native_key_body_mismatch")
		var literal: Dictionary=matches[0].starter_equipment_literal
		var expected: Dictionary={"equipment_id":original.id,"equipment_dataset_id":original.dataset_id,"source":original.path,"rect":original.rect,"grip_primary":original.grip_primary,"grip_secondary":original.grip_secondary,"working_edge":original.working_edge,"scale_height":original.scale_height,"segments_present":original.has("segments"),"segments_literal":original.get("segments")}
		for field: String in expected:
			if not literal.has(field) or not _json_equal(literal[field],expected[field]):return _invalid("native_key_geometry_mismatch:"+field)
	return {"valid":true,"reason_code":"","source":source}
