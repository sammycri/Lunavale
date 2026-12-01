extends RefCounted
## Explicit complete8-view/four-tier authoring family. This script never loads
## a production catalog, changes Actions, searches a target or publishes art.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
const DIRECTIONS:=["right","down_right","down","down_left","left","up_left","up","up_right"]
const TIERS:=["starter","copper","iron","lunar"]
const DURATION_SECONDS:=0.475
const BODY_HEIGHT:=47.0
const CLOCK_EPSILON_SECONDS:=0.000000001
const PROJECTIONS:={"canonical_east":{"size":[40,56],"primary":[14,32],"secondary":[14,24],"edge":[24,9]},
	"north_long":{"size":[40,48],"primary":[18,35],"secondary":[20,28],"edge":[18,10]},
	"north_middle":{"size":[40,44],"primary":[17,29],"secondary":[20,23],"edge":[16,11]},
	"north_short":{"size":[40,40],"primary":[14,22],"secondary":[17,18],"edge":[13,11]}}
var _family_ready:=false
var _captured:=false
var _profile: Dictionary={}
var _clips: Dictionary={}
var _equipment: Dictionary={}
var _textures: Dictionary={}
var _hashes: Dictionary={}
var _pixel_hashes: Dictionary={}
var _intent: Dictionary={}
var _direction:=""
var _clip: Dictionary={}
var _views: Dictionary={}
var _family_id:=""

static func timing(direction: String) -> Dictionary:
	if direction not in DIRECTIONS: return {}
	# SE/SW use the southern cadence; NE/NW the lateral cadence. Those four
	# diagonals are an explicit Lunavale adaptation, not measured reference data.
	var southern: bool=direction in ["down_right","down","down_left"]
	return {"duration_seconds":0.475,"contact_seconds":0.190 if southern else 0.140,
		"key_starts_seconds":[0.0,0.150,0.190,0.230,0.400] if southern else [0.0,0.100,0.140,0.180,0.400],
		"key_durations_seconds":[0.150,0.040,0.040,0.170,0.075] if southern else [0.100,0.040,0.040,0.220,0.075]}

static func validate_profile(raw: Dictionary, resolver: Callable, require_approved: bool=false) -> Dictionary:
	var read:=_read_profile(raw,resolver,require_approved)
	return {"valid":read.valid,"reason_code":read.reason_code}

static func publication_gate(raw: Dictionary, resolver: Callable) -> Dictionary:
	# Structural/declared-approval gate only. Root/independent art QA own actual
	# acceptance and atomic publication; passing this function activates nothing.
	return validate_profile(raw,resolver,true)

func configure_family(raw: Dictionary, resolver: Callable, require_approved: bool=false) -> Dictionary:
	if _family_ready or _captured: return _invalid("already_configured")
	var read:=_read_profile(raw,resolver,require_approved)
	if not read.valid: return _invalid(str(read.reason_code))
	_family_id=str(raw.family_id)
	_profile=raw.duplicate(true);_clips=read.clips;_equipment=read.equipment
	_textures=read.textures;_hashes=raw.source_hashes.duplicate(true)
	_pixel_hashes=raw.source_pixel_hashes.duplicate(true);_family_ready=true
	return {"valid":true,"reason_code":"","family_id":_family_id,"directions":8,"tiers":4}

func family_snapshot() -> Dictionary: return _profile.duplicate(true)

func capture(intent: Dictionary) -> Dictionary:
	if not _family_ready or _captured: return _invalid("family_not_configured")
	if not Work.validate(intent) or intent.family!="pickaxe" or int(intent.tier)>=TIERS.size(): return _invalid("wrong_work_intent")
	var index: int=Work.DIRECTIONS.find(intent.heading)
	if index<0: return _invalid("wrong_work_heading")
	var direction: String=DIRECTIONS[index]
	var next: RefCounted=get_script().new()
	next._captured=true;next._family_id=_family_id;next._direction=direction
	next._intent=intent.duplicate(true);next._clip=_clips[direction].duplicate(true)
	next._views={}
	for frame: Dictionary in next._clip.frames:
		var view_id: String=frame.tool.view_id
		next._views[view_id]=_equipment[TIERS[int(intent.tier)]][view_id].duplicate(true)
	next._textures={};next._hashes={};next._pixel_hashes={}
	for frame: Dictionary in next._clip.frames:
		for layer: Dictionary in frame.layers:
			next._textures[str(layer.path)]=_textures[str(layer.path)]
			next._hashes[str(layer.path)]=_hashes[str(layer.path)]
			next._pixel_hashes[str(layer.path)]=_pixel_hashes[str(layer.path)]
	for view: Dictionary in next._views.values():
		next._textures[str(view.path)]=_textures[str(view.path)];next._hashes[str(view.path)]=_hashes[str(view.path)]
		next._pixel_hashes[str(view.path)]=_pixel_hashes[str(view.path)]
	return {"valid":true,"reason_code":"","capture":next}

func duration_seconds() -> float: return DURATION_SECONDS
func contact_seconds() -> float: return float(timing(_direction).get("contact_seconds",-1.0))
func snap_elapsed(elapsed: float) -> float:
	if not is_finite(elapsed) or not _captured: return elapsed
	var boundaries: Array=timing(_direction).key_starts_seconds.duplicate()
	boundaries.append(0.475)
	for boundary: float in boundaries:
		if absf(elapsed-boundary)<=CLOCK_EPSILON_SECONDS: return boundary
	return elapsed
func phase_for_elapsed(elapsed: float) -> float:
	return clampf(snap_elapsed(elapsed)/0.475,0.0,1.0) if is_finite(elapsed) and _captured else INF
func key_for_elapsed(elapsed: float) -> int:
	if not is_finite(elapsed) or not _captured: return -1
	var normalized: float=snap_elapsed(elapsed)
	var starts: Array=timing(_direction).key_starts_seconds
	var index:=0
	for candidate: int in range(1,5):
		if normalized>=float(starts[candidate]): index=candidate
	return index

func texture(path: String) -> Texture2D: return _textures.get(path) as Texture2D
func snapshot() -> Dictionary:
	if not _captured: return {}
	return {"family_id":_family_id,"direction":_direction,"intent":_intent.duplicate(true),"clip":_clip.duplicate(true),
		"views":_views.duplicate(true),"source_hashes":_hashes.duplicate(true),
		"source_pixel_hashes":_pixel_hashes.duplicate(true),"timing":timing(_direction)}
func resolve(phase: float, feet: Vector2, height: float, direction: String, tier: int, region: String) -> Dictionary:
	if not _captured: return _invalid("unconfigured_capture")
	if not is_finite(phase) or phase<0.0 or phase>1.0: return _invalid("invalid_visual_phase")
	if height!=47.0 or direction!=_direction or tier!=int(_intent.tier): return _invalid("capture_presentation_mismatch")
	var intent_status:=Work.revalidate(_intent,feet,region)
	if not intent_status.allowed: return _invalid(str(intent_status.reason_code))
	var sample:=Semantic.decode_sample("hero","pickaxe",direction,phase,_clip)
	if sample.is_empty(): return _invalid("unavailable_body_sample")
	var equipment: Dictionary=_views.get(str(sample.tool.view_id),{})
	var prepared:=Renderer.prepare(sample,equipment,feet,height)
	if not prepared.valid: return _invalid(str(prepared.reason_code))
	return {"valid":true,"reason_code":"","sample":sample,"equipment":equipment.duplicate(true),"prepared":prepared,
		"source_mode":"mining_family_review","family_id":_family_id}

static func _read_profile(raw: Dictionary, resolver: Callable, approved: bool) -> Dictionary:
	if not resolver.is_valid() or not _values_only(raw): return _invalid("invalid_family_context")
	if not _integer(raw.get("schema_version")) or int(raw.schema_version)!=1 or not _nonempty(raw.get("family_id")): return _invalid("invalid_schema")
	if raw.get("review_status") not in ["pending","approved"] or (approved and raw.review_status!="approved"): return _invalid("family_not_approved")
	if not raw.get("directions") is Dictionary or not _exact_keys(raw.directions,DIRECTIONS): return _invalid("incomplete_directions")
	if not raw.get("equipment") is Dictionary or not _exact_keys(raw.equipment,TIERS): return _invalid("incomplete_tiers")
	if not raw.get("source_hashes") is Dictionary: return _invalid("missing_source_index")
	if not raw.get("source_pixel_hashes") is Dictionary: return _invalid("missing_source_pixel_index")
	var clips: Dictionary={};var required: Dictionary={};var referenced: Dictionary={}
	for direction: String in DIRECTIONS:
		var entry: Variant=raw.directions[direction]
		var schedule:=timing(direction)
		if not entry is Dictionary or not _number(entry.get("duration_seconds")) or float(entry.duration_seconds)!=0.475 or not _number(entry.get("contact_seconds")) or float(entry.contact_seconds)!=float(schedule.contact_seconds): return _invalid("invalid_direction_clock:"+direction)
		if not entry.get("clip") is Dictionary or not _clip_shape(entry.clip,direction,approved): return _invalid("invalid_clip:"+direction)
		var clip: Dictionary=entry.clip.duplicate(true)
		clip.contact_phase=float(schedule.contact_seconds)/0.475
		for index: int in range(5):
			clip.frames[index].start_phase=float(schedule.key_starts_seconds[index])/0.475
			for layer: Dictionary in clip.frames[index].layers: required[str(layer.path)]=true
			referenced[str(clip.frames[index].tool.view_id)]=direction
		clips[direction]=clip
	var textures: Dictionary={};var equipment: Dictionary={};var starter_shapes: Dictionary={}
	for tier: String in TIERS:
		if not raw.equipment[tier] is Dictionary or raw.equipment[tier].is_empty(): return _invalid("missing_tier_views:"+tier)
		var tier_views: Dictionary={}
		for view_id: Variant in raw.equipment[tier]:
			if not view_id is String: return _invalid("invalid_view_id")
			var direction: String=_view_direction(view_id)
			var source: Variant=raw.equipment[tier][view_id]
			if direction.is_empty() or not source is Dictionary or not _view_shape(source,str(view_id),approved) or source.dataset_id!=clips[direction].dataset_id: return _invalid("invalid_view:"+tier+":"+str(view_id))
			var signature: Dictionary={"size":[source.rect[2],source.rect[3]],"primary":source.grip_primary,"secondary":source.grip_secondary,"edge":source.working_edge,"scale":source.scale_height,"segments":source.get("segments",[])}
			if tier=="starter": starter_shapes[str(view_id)]=signature.duplicate(true)
			elif not starter_shapes.has(str(view_id)) or starter_shapes[str(view_id)]!=signature: return _invalid("tier_geometry_mismatch:"+tier+":"+str(view_id))
			required[str(source.path)]=true;tier_views[str(view_id)]=Semantic.decode_equipment(source)
		for view_id: String in referenced:
			if not tier_views.has(view_id): return _invalid("missing_direction_tier_view:"+tier+":"+view_id)
		if tier_views.size()!=starter_shapes.size(): return _invalid("tier_view_set_mismatch")
		equipment[tier]=tier_views
	if required.size()!=raw.source_hashes.size(): return _invalid("source_index_mismatch")
	if required.size()!=raw.source_pixel_hashes.size(): return _invalid("source_pixel_index_mismatch")
	for path: String in required:
		if not _sha(raw.source_hashes.get(path)): return _invalid("invalid_source_hash:"+path)
		if not _sha(raw.source_pixel_hashes.get(path)): return _invalid("invalid_source_pixel_hash:"+path)
		if not FileAccess.file_exists(path) and not OS.has_feature("template"): return _invalid("missing_source:"+path)
		# Resolve and read each native texture once before accepting any of the8x4
		# family. The only production mode decision is the real engine feature;
		# no profile/CLI/test setting can override it.
		var texture_value: Variant=resolver.call(path)
		var checked:=source_check(path,str(raw.source_hashes[path]),str(raw.source_pixel_hashes[path]),texture_value,OS.has_feature("template"))
		if not checked.valid: return _invalid(str(checked.reason_code)+":"+path)
		textures[path]=texture_value
	for tier: String in TIERS:
		for view: Dictionary in equipment[tier].values():
			if not _load_region(view.path,view.rect,resolver,textures): return _invalid("unavailable_equipment_source")
	for direction: String in DIRECTIONS:
		for frame: Dictionary in clips[direction].frames:
			var sample:=Semantic.decode_sample("hero","pickaxe",direction,float(frame.start_phase),clips[direction])
			for layer: Dictionary in sample.layers:
				if not _load_region(layer.path,layer.rect,resolver,textures): return _invalid("unavailable_body_source")
			for tier: String in TIERS:
				var prepared:=Renderer.prepare(sample,equipment[tier][str(sample.tool.view_id)],Vector2.ZERO,47)
				if not prepared.valid: return _invalid("invalid_key:"+direction+":"+tier+":"+str(prepared.reason_code))
	return {"valid":true,"reason_code":"","clips":clips,"equipment":equipment,"textures":textures}

static func canonical_texture_hash(texture_value: Variant) -> Dictionary:
	# Godot fix_alpha_border may replace RGB in fully transparent texels. Only
	# those three invisible bytes are normalized; alpha and every visible or
	# partially transparent channel remain exact. Never mutate the native image.
	if not texture_value is Texture2D: return _invalid("invalid_imported_texture")
	var image: Image=(texture_value as Texture2D).get_image()
	if image==null or image.is_empty(): return _invalid("missing_imported_image")
	var canonical: Image=image.duplicate() as Image
	if canonical==null: return _invalid("missing_imported_image")
	if canonical.is_compressed() and canonical.decompress()!=OK: return _invalid("unreadable_imported_image")
	canonical.convert(Image.FORMAT_RGBA8)
	var pixels: PackedByteArray=canonical.get_data()
	if pixels.size()!=canonical.get_width()*canonical.get_height()*4: return _invalid("invalid_source_pixel_buffer")
	for offset: int in range(0,pixels.size(),4):
		if pixels[offset+3]==0:
			pixels[offset]=0;pixels[offset+1]=0;pixels[offset+2]=0
	var context:=HashingContext.new()
	if context.start(HashingContext.HASH_SHA256)!=OK or context.update(pixels)!=OK: return _invalid("source_pixel_hash_unavailable")
	return {"valid":true,"reason_code":"","sha256":context.finish().hex_encode(),
		"width":canonical.get_width(),"height":canonical.get_height(),"normalization":"rgba8_zero_rgb_only_when_alpha_zero"}

static func source_check(path: String, byte_sha: String, pixel_sha: String, texture_value: Variant, template_mode: bool) -> Dictionary:
	# Isolated branch probe for tests. Runtime callers above always derive mode
	# from OS.has_feature("template"); invoking true in a native cache test is a
	# simulation of this decision, never certification of a PCK or platform.
	if not _path(path): return _invalid("invalid_source_path")
	if not _sha(byte_sha): return _invalid("invalid_source_hash")
	if not _sha(pixel_sha): return _invalid("invalid_source_pixel_hash")
	var original_exists: bool=FileAccess.file_exists(path)
	if original_exists:
		if FileAccess.get_sha256(path)!=byte_sha.to_lower(): return _invalid("source_hash_mismatch")
	elif not template_mode: return _invalid("missing_source")
	var canonical:=canonical_texture_hash(texture_value)
	if not canonical.valid: return canonical
	if canonical.sha256!=pixel_sha.to_lower(): return _invalid("source_pixel_hash_mismatch")
	return {"valid":true,"reason_code":"","source_mode":"png_and_imported_texture" if original_exists else "imported_template_texture",
		"source_sha256":byte_sha.to_lower(),"source_pixel_sha256":canonical.sha256,"normalization":canonical.normalization}

static func _clip_shape(clip: Dictionary, direction: String, approved: bool) -> bool:
	var schedule:=timing(direction)
	if not _integer(clip.get("revision")) or int(clip.revision)<1 or not _nonempty(clip.get("dataset_id")): return false
	if clip.get("review_status") not in ["pending","approved"] or (approved and clip.review_status!="approved") or clip.get("rigid_trajectory")!="": return false
	if not _phase(clip.get("contact_phase"),float(schedule.contact_seconds)/0.475) or not _integer(clip.get("contact_frame")) or int(clip.contact_frame)!=2: return false
	if not _same(clip.get("canvas"),[64,64]) or not _same(clip.get("pivot"),[32,60]) or not _same(clip.get("registration_offset"),[0,0]) or not _number(clip.get("scale_height")) or float(clip.scale_height)!=56 or not _pair(clip.get("contact_native")): return false
	if not clip.get("frames") is Array or clip.frames.size()!=5: return false
	for index: int in range(5):
		var frame: Variant=clip.frames[index]
		if not frame is Dictionary or not _phase(frame.get("start_phase"),float(schedule.key_starts_seconds[index])/0.475): return false
		if not frame.get("layers") is Array or frame.layers.is_empty() or frame.layers.size()>8: return false
		for layer: Variant in frame.layers:
			if not layer is Dictionary or not _path(layer.get("path")) or not _rect(layer.get("rect")) or float(layer.rect[2])!=64 or float(layer.rect[3])!=64 or not _integer(layer.get("depth")): return false
		if not frame.get("sockets") is Dictionary or not frame.get("tool") is Dictionary: return false
		var sockets: Dictionary=frame.sockets;var tool: Dictionary=frame.tool
		if not _pair(sockets.get("primary_hand")) or not _pair(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return false
		if not tool.get("view_id") is String or _view_direction(tool.view_id)!=direction or not _pair(tool.get("origin")) or not _number(tool.get("rotation")) or not _integer(tool.get("depth")) or not tool.get("visible") is bool: return false
		if not tool.visible and tool.get("visibility_reason")!="authored_occluded": return false
	return true

static func _view_shape(view: Dictionary, view_id: String, approved: bool) -> bool:
	if not _nonempty(view.get("id")) or not _nonempty(view.get("dataset_id")) or not _path(view.get("path")) or not _rect(view.get("rect")): return false
	if view.get("review_status") not in ["pending","approved"] or (approved and view.review_status!="approved"): return false
	var direction:=_view_direction(view_id)
	var projection: String=view_id.trim_prefix(direction+"_")
	if not PROJECTIONS.has(projection): return false
	var anchors: Dictionary=PROJECTIONS[projection]
	if not _same([view.rect[2],view.rect[3]],anchors["size"]) or not _same(view.get("grip_primary"),anchors.primary) or not _same(view.get("grip_secondary"),anchors.secondary) or not _same(view.get("working_edge"),anchors.edge) or not _number(view.get("scale_height")) or float(view.scale_height)!=56: return false
	if view.has("working_polygon"):
		if not view.working_polygon is Array: return false
		for point: Variant in view.working_polygon:
			if not _pair(point): return false
	if view.has("segments"):
		if not view.segments is Array or view.segments.is_empty(): return false
		for segment: Variant in view.segments:
			if not segment is Dictionary or not _rect(segment.get("rect")) or not _integer(segment.get("depth_offset")): return false
	return true

static func _view_direction(view_id: String) -> String:
	# Long names precede their cardinal suffixes, so down_right is unambiguous.
	for direction: String in ["down_right","down_left","up_right","up_left","right","down","left","up"]:
		if view_id.begins_with(direction+"_"): return direction
	return ""
static func _load_region(path: String, rect: Rect2, resolver: Callable, textures: Dictionary) -> bool:
	if not textures.has(path):
		var value: Variant=resolver.call(path)
		if not value is Texture2D: return false
		textures[path]=value
	return Rect2(Vector2.ZERO,(textures[path] as Texture2D).get_size()).encloses(rect)
static func _exact_keys(value: Dictionary, keys: Array) -> bool:
	if value.size()!=keys.size(): return false
	for key: Variant in value:
		if not key is String or key not in keys: return false
	return true
static func _number(value: Variant) -> bool: return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))
static func _integer(value: Variant) -> bool: return _number(value) and float(value)==floorf(float(value)) and float(value)>=-9223372036854775808.0 and float(value)<9223372036854775808.0
static func _phase(value: Variant, expected: float) -> bool: return _number(value) and absf(float(value)-expected)<=0.000000000001
static func _nonempty(value: Variant) -> bool: return value is String and not str(value).strip_edges().is_empty()
static func _same(value: Variant, expected: Array) -> bool:
	if not value is Array or value.size()!=expected.size(): return false
	for index: int in range(expected.size()):
		if not _number(value[index]) or float(value[index])!=float(expected[index]): return false
	return true
static func _pair(value: Variant) -> bool: return value is Array and value.size()==2 and _number(value[0]) and _number(value[1])
static func _rect(value: Variant) -> bool:
	if not value is Array or value.size()!=4: return false
	for component: Variant in value:
		if not _integer(component) or float(component)<0: return false
	return float(value[2])>0 and float(value[3])>0
static func _path(value: Variant) -> bool: return value is String and str(value).begins_with("res://assets/art/") and str(value).ends_with(".png") and ".." not in str(value)
static func _sha(value: Variant) -> bool:
	if not value is String or str(value).length()!=64: return false
	for character: String in str(value).to_lower():
		if character not in "0123456789abcdef": return false
	return true
static func _values_only(value: Variant, depth: int=0) -> bool:
	if depth>20 or typeof(value) in [TYPE_OBJECT,TYPE_CALLABLE,TYPE_SIGNAL]: return false
	if value is Dictionary:
		for key: Variant in value:
			if not _values_only(key,depth+1) or not _values_only(value[key],depth+1): return false
	elif value is Array:
		for item: Variant in value:
			if not _values_only(item,depth+1): return false
	return true
static func _invalid(reason: String) -> Dictionary: return {"valid":false,"reason_code":reason}
