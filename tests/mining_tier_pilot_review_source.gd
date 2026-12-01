extends RefCounted
## Twelve diagnostic panels from a pinned cohort. No production/family8x4 API.
const Source=preload("res://tests/mining_direction_review_source.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const DIRECTIONS: Array[String]=["right","down","up"]
const TIERS: Array[String]=["starter","copper","iron","lunar"]
const LEGACY_GATE_SHA="546de54fa2c3f56d2e0fe2b476d528c90c615524064ff0e8c7c006b9e2359ab1"
const LEGACY_HANDOFF_SHA="d069eee2527c5503fe72a3a40e4dd45477603034ceadfa802d215ec878bd6ce4"
const SCRIPTS: Array[String]=["res://tests/playtest_mining_tier_pilots.gd","res://tests/mining_tier_pilot_review_source.gd","res://tests/playtest_starter_mining_family.gd","res://tests/mining_direction_review_source.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd"]
const MATERIAL_FIELDS: Array[String]=["direction","tier","revision","body_ref","png_path","png_sha256","canvas","material_dataset_id","native_view_id","keys","refs"]
const MATERIAL_REFS: Array[String]=["handoff","contract","witness","recipe","receipt","gate"]

static func read(path: String,expected_sha: String) -> Dictionary:
	var frozen: Dictionary={}
	var manifest:=_json(path,expected_sha,frozen)
	if manifest.get("schema")!="mining_tier_pilot_composition02" or not _true(manifest.get("diagnostic_only")) or not _false(manifest.get("publication")):return _invalid("invalid_diagnostic_manifest")
	if not manifest.get("script_refs") is Dictionary or manifest.script_refs.size()!=SCRIPTS.size():return _invalid("explicit_script_pins_required")
	for script: String in SCRIPTS:
		if not _pin(script,str(manifest.script_refs.get(script,"")),".gd",frozen):return _invalid("script_pin:"+script)
	var cohort:=_reference(manifest.get("cohort_ref"),frozen)
	if cohort.get("schema")!="mining_material_pilot_cohort01" or not _true(cohort.get("diagnostic_only")) or not _false(cohort.get("publication")) or not _id(cohort.get("cohort_id")):return _invalid("invalid_cohort")
	if not cohort.get("refs") is Dictionary or cohort.refs.size()!=2:return _invalid("cohort_master_refs")
	var master:=_reference(cohort.refs.get("master_gate"),frozen)
	var starters:=_reference(cohort.refs.get("starter_manifest"),frozen)
	if starters.is_empty() or not _true(master.get("approved_starter_master_visual")) or not _true(master.get("approved_for_tier_derivation")) or not _false(master.get("publication")) or master.get("manifest_sha256")!=cohort.refs.starter_manifest.get("sha256") or not starters.get("entries") is Array:return _invalid("starter_master_scope")
	if not cohort.get("body_refs") is Array or cohort.body_refs.size()!=3 or not cohort.get("materials") is Array or cohort.materials.size()!=9:return _invalid("three_bodies_nine_materials_required")
	var bases: Dictionary={};var bodies: Dictionary={};var materials: Dictionary={};var identities: Dictionary={}
	for body_value: Variant in cohort.body_refs:
		if not body_value is Dictionary or not _fields(body_value,["id","direction","fixture","Main_gate","body_dataset_id"]):return _invalid("invalid_body_ref")
		var body: Dictionary=body_value
		var direction: String=str(body.get("direction",""))
		if direction not in DIRECTIONS or bodies.has(direction) or not _id(body.get("id")) or identities.has(body.id):return _invalid("unique_body_refs_required")
		var baseline: Dictionary={}
		for value: Variant in starters.entries:
			if value is Dictionary and value.get("direction")==direction:baseline=value
		if baseline.is_empty() or body.get("fixture")!={"path":baseline.fixture,"sha256":baseline.fixture_sha256} or body.get("Main_gate")!={"path":baseline.Main_gate,"sha256":baseline.Main_gate_sha256}:return _invalid("wrong_starter_binding")
		var gate:=_reference(body.Main_gate,frozen)
		if not _true(gate.get("approved_focal_Main")) or gate.get("direction")!=direction or gate.get("tier")!="starter" or gate.get("fixture_path")!=str(baseline.fixture).trim_prefix("res://") or gate.get("fixture_sha256")!=baseline.fixture_sha256:return _invalid("starter_Main_gate_binding")
		var base:=Source.read(str(baseline.fixture),str(baseline.fixture_sha256))
		if not _true(base.get("valid")) or base.direction!=direction or body.get("body_dataset_id")!=base.clip.dataset_id:return _invalid("invalid_starter_body_source")
		if not _pin(str(baseline.fixture),str(baseline.fixture_sha256),".json",frozen):return _invalid("body_fixture_pin")
		for source: String in base.source_hashes:
			if not _pin(source,str(base.source_hashes[source]),"."+source.get_extension(),frozen):return _invalid("body_source_pin")
		bases[direction]=base;bodies[direction]=body;identities[body.id]=true
		for original: Dictionary in base.fixture.equipment.values():identities[str(original.id)]=true
	for value: Variant in cohort.materials:
		if not value is Dictionary or not _fields(value,MATERIAL_FIELDS):return _invalid("material_record_fields")
		var material: Dictionary=value
		var direction: String=str(material.direction);var tier: String=str(material.tier)
		var pair:=direction+":"+tier
		if direction not in DIRECTIONS or tier not in ["copper","iron","lunar"] or materials.has(pair):return _invalid("unique_direction_tier_required")
		if material.body_ref!=bodies[direction].id or not _integer(material.revision) or int(material.revision)<1:return _invalid("material_body_or_revision")
		if not _id(material.material_dataset_id) or identities.has(material.material_dataset_id) or material.material_dataset_id==bases[direction].clip.dataset_id or not _id(material.native_view_id):return _invalid("separate_material_identity_required")
		identities[material.material_dataset_id]=true;materials[pair]=material
	var entries: Array[Dictionary]=[]
	for direction: String in DIRECTIONS:
		var base: Dictionary=bases[direction]
		for tier: String in TIERS:
			var material: Dictionary={} if tier=="starter" else materials[direction+":"+tier]
			var made:=_entry(base,bodies[direction],material,entries.size(),frozen,identities)
			if not _true(made.get("valid")):return made
			entries.append(made.entry)
	for source: String in frozen:
		if FileAccess.get_sha256(source)!=frozen[source]:return _invalid("source_changed_during_load")
	return {"valid":true,"reason_code":"","entries":entries,"frozen":frozen,"cohort_id":cohort.cohort_id,"diagnostic_only":true,"publication":false,"material_identity_final":false}

static func _entry(base: Dictionary,body: Dictionary,material: Dictionary,index: int,frozen: Dictionary,identities: Dictionary) -> Dictionary:
	var starter:=material.is_empty()
	var tier: String="starter" if starter else str(material.tier)
	var material_id: String=str(base.clip.dataset_id) if starter else str(material.material_dataset_id)
	var textures: Dictionary=base.textures.duplicate()
	var equipment_by_key: Array[Dictionary]=[];var equipment: Dictionary={}
	var refs: Dictionary={};var contract: Dictionary={};var witness_view: Dictionary={};var image: Image
	var png_path: String="";var png_sha: String=""
	if not starter:
		if not material.refs is Dictionary or not _fields(material.refs,MATERIAL_REFS) or not material.keys is Array or material.keys.size()!=5 or not _ivec(material.canvas,2):return _invalid("material_refs_keys_canvas")
		for name: String in MATERIAL_REFS:
			refs[name]=_reference(material.refs[name],frozen)
			if refs[name].is_empty():return _invalid("material_reference_pin:"+name)
		if not refs.handoff.get("refs") is Array:return _invalid("handoff_member_refs_required")
		for name: String in ["contract","witness","recipe","receipt"]:
			if not _member(refs.handoff,material.refs[name]):return _invalid("handoff_member:"+name)
		png_path=str(material.png_path);png_sha=str(material.png_sha256)
		if not _member(refs.handoff,{"path":png_path,"sha256":png_sha}) or not _pin(png_path,png_sha,".png",frozen):return _invalid("material_png_pin_or_member")
		contract=refs.contract
		if contract.get("direction")!=base.direction or contract.get("fixture_sha256")!=body.fixture.sha256 or not contract.get("keys") is Array:return _invalid("native_contract_binding")
		if not _integer(refs.witness.get("failed")) or int(refs.witness.failed)!=0 or not refs.witness.get("views") is Array:return _invalid("native_integrity_not_available")
		for value: Variant in refs.witness.views:
			if value is Dictionary and value.get("view")==material.native_view_id and value.get("tier")==tier:
				if not witness_view.is_empty():return _invalid("duplicate_witness_view")
				witness_view=value
		if witness_view.is_empty() or _res(witness_view.get("PNG_path"))!=png_path or witness_view.get("PNG_sha256")!=png_sha or not witness_view.get("frames") is Array or witness_view.frames.size()!=5:return _invalid("native_witness_binding")
		image=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(png_path))!=OK or image.is_empty() or not _same(material.canvas,[image.get_width(),image.get_height()]):return _invalid("material_canvas")
		image.convert(Image.FORMAT_RGBA8)
		textures[png_path]=ImageTexture.create_from_image(image)
	for key: int in range(5):
		var frame: Dictionary=base.fixture.clip.frames[key]
		var view_id: String=str(frame.tool.view_id)
		var original: Dictionary=base.fixture.equipment[view_id]
		var overlay: Dictionary=original.duplicate(true)
		if not starter:
			var binding: Variant=material.keys[key]
			if not binding is Dictionary or not _fields(binding,["key","view_id","equipment_id"]) or not _integer(binding.get("key")) or int(binding.key)!=key or binding.get("view_id")!=view_id or not _id(binding.get("equipment_id")) or identities.has(binding.equipment_id):return _invalid("explicit_unique_key_binding")
			identities[binding.equipment_id]=true
			if not _native_key(contract,material,key,original,frame):return _invalid("native_key_contract")
			if not _witness_key(witness_view.frames[key],key,view_id,original,image):return _invalid("native_crop_or_geometry")
			overlay.path=png_path;overlay.id=binding.equipment_id
		var decoded:=Semantic.decode_equipment(overlay)
		var prepared:=Renderer.prepare(base.samples[key],decoded,Vector2(800.47,688.47),47.0)
		if not _true(prepared.get("valid")):return _invalid("composition:"+str(prepared.get("reason_code","")))
		equipment_by_key.append(decoded);equipment[view_id]=decoded
	if not starter and not _material_gate(refs.gate,material,body,witness_view):return _invalid("material_gate_scope_or_bytes")
	var entry: Dictionary=base.duplicate(true)
	entry.textures=textures;entry.equipment_by_key=equipment_by_key;entry.equipment=equipment
	entry.tier=tier;entry.tier_index=TIERS.find(tier);entry.material_dataset_id=material_id
	entry.body_dataset_id=base.clip.dataset_id;entry.panel_index=index
	entry.source_hashes=base.source_hashes.duplicate()
	if not starter:entry.source_hashes[png_path]=png_sha
	return {"valid":true,"entry":entry}

static func _native_key(contract: Dictionary,material: Dictionary,key: int,original: Dictionary,frame: Dictionary) -> bool:
	var found: Dictionary={}
	for value: Variant in contract["keys"]:
		if value is Dictionary and value.get("tier")==material.tier and value.get("native_view_id")==material.native_view_id and _integer(value.get("key")) and int(value.key)==key:
			if not found.is_empty():return false
			found=value
	if found.is_empty() or not _same(found.get("body_frame_literal"),frame) or not found.get("starter_equipment_literal") is Dictionary:return false
	var literal: Dictionary=found.starter_equipment_literal
	for field: String in ["rect","grip_primary","grip_secondary","working_edge","scale_height"]:
		if not _same(literal.get(field),original.get(field)):return false
	if literal.get("equipment_id")!=original.id or literal.get("equipment_dataset_id")!=original.dataset_id or literal.get("source")!=original.path:return false
	return _same(literal.get("segments_present"),original.has("segments")) and _same(literal.get("segments_literal"),original.get("segments"))

static func _witness_key(value: Variant,key: int,view_id: String,original: Dictionary,image: Image) -> bool:
	if not value is Dictionary or not _integer(value.get("key")) or int(value.key)!=key or value.get("view_id")!=view_id:return false
	for field: String in ["rect","grip_primary","grip_secondary","working_edge"]:
		if not _same(value.get(field),original.get(field)):return false
	if not _same(value.get("segments_present"),original.has("segments")) or not _ivec(original.rect,4):return false
	var r: Array=original.rect
	var region:=Rect2i(int(r[0]),int(r[1]),int(r[2]),int(r[3]))
	if region.size.x<1 or region.size.y<1 or not Rect2i(Vector2i.ZERO,image.get_size()).encloses(region):return false
	var digest:=HashingContext.new();digest.start(HashingContext.HASH_SHA256);digest.update(image.get_region(region).get_data())
	return value.get("crop_RGBA_sha256")==digest.finish().hex_encode()

static func _material_gate(gate: Dictionary,material: Dictionary,body: Dictionary,witness: Dictionary) -> bool:
	if gate.get("source_handoff_sha256")!=material.refs.handoff.sha256 or not _false(gate.get("publication")):return false
	if gate.get("schema")=="tier9_material_pilots_independent_QA01":
		# Historical gate only authorizes its actual source01 handoff, never revision02.
		return int(material.revision)==1 and material.refs.gate.sha256==LEGACY_GATE_SHA and material.refs.handoff.sha256==LEGACY_HANDOFF_SHA and _true(gate.get("approved_for_isolated_body_composition_pilot")) and gate.get("composition_directions") is Array and material.direction in gate.composition_directions and gate.get("composition_tiers") is Array and material.tier in gate.composition_tiers
	if gate.get("schema")!="mining_material_bytes_QA01" or not _true(gate.get("approved_for_diagnostic_body_composition")) or not _false(gate.get("material_identity_final")) or not _false(gate.get("tier_expansion")) or not gate.get("allowed_sources") is Array:return false
	var keys: Array[Dictionary]=[]
	for value: Dictionary in witness.frames:
		keys.append({"key":value.key,"view_id":value.view_id,"rect":value.rect,"crop_RGBA_sha256":value.crop_RGBA_sha256})
	var expected: Dictionary={"direction":material.direction,"tier":material.tier,"revision":material.revision,"PNG_path":material.png_path,"PNG_sha256":material.png_sha256,"body_fixture_sha256":body.fixture.sha256,"body_dataset_id":body.body_dataset_id,"compositor_dataset_id":body.body_dataset_id,"material_dataset_id":material.material_dataset_id,"native_view_id":material.native_view_id,"canvas":material.canvas,"frame_count":5,"layout":"horizontal_explicit_rects","keys":keys}
	var matches:=0
	for value: Variant in gate.allowed_sources:
		if _same(value,expected):matches+=1
	return matches==1

static func _member(handoff: Dictionary,ref: Dictionary) -> bool:
	var matches:=0
	for value: Variant in handoff.refs:
		if value is Dictionary and _res(value.get("path"))==ref.get("path") and value.get("sha256")==ref.get("sha256"):matches+=1
	return matches==1

static func _reference(value: Variant,frozen: Dictionary) -> Dictionary:
	if not value is Dictionary or not _fields(value,["path","sha256"]):return {}
	return _json(str(value.path),str(value.sha256),frozen)

static func _json(path: String,digest: String,frozen: Dictionary) -> Dictionary:
	if not _pin(path,digest,".json",frozen):return {}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return raw if raw is Dictionary else {}

static func _pin(path: String,digest: String,suffix: String,frozen: Dictionary) -> bool:
	if not path.begins_with("res://") or not path.ends_with(suffix) or ".." in path or "\\" in path or digest.length()!=64 or FileAccess.get_sha256(path)!=digest:return false
	if frozen.has(path) and frozen[path]!=digest:return false
	frozen[path]=digest;return true

static func _res(value: Variant) -> String:
	if not value is String:return ""
	return value if value.begins_with("res://") else "res://"+value

static func _fields(value: Dictionary,fields: Array) -> bool:
	if value.size()!=fields.size():return false
	for field: String in fields:
		if not value.has(field):return false
	return true

static func _id(value: Variant) -> bool:
	return value is String and not value.is_empty() and value.length()<=160 and not ".." in value and not "/" in value and not "\\" in value

static func _integer(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==floorf(float(value))

static func _ivec(value: Variant,size: int) -> bool:
	if not value is Array or value.size()!=size:return false
	for component: Variant in value:
		if not _integer(component):return false
	return true

static func _same(a: Variant,b: Variant) -> bool:
	# Exact numeric JSON semantics; no rounding, epsilon, coercion from bool, or fitting.
	if typeof(a) in [TYPE_INT,TYPE_FLOAT] and typeof(b) in [TYPE_INT,TYPE_FLOAT]:return is_finite(float(a)) and is_finite(float(b)) and a==b
	if typeof(a)!=typeof(b):return false
	if a is Array:
		if a.size()!=b.size():return false
		for index: int in range(a.size()):
			if not _same(a[index],b[index]):return false
		return true
	if a is Dictionary:
		if a.size()!=b.size():return false
		for key: Variant in a:
			if not b.has(key) or not _same(a[key],b[key]):return false
		return true
	return a==b

static func _true(value: Variant) -> bool:return typeof(value)==TYPE_BOOL and value==true
static func _false(value: Variant) -> bool:return typeof(value)==TYPE_BOOL and value==false
static func _invalid(reason: String) -> Dictionary:return {"valid":false,"reason_code":reason}
