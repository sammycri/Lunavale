class_name BodyActionPublication
extends RefCounted
## Optional HERO seed publication. One bad selected member refuses the family.
## No Game, target lookup, input, cost, seed inventory or review-script dependency.
const Family=preload("res://scripts/body_action_family.gd")
const PUBLICATION_PATH="res://assets/art/body_actions_v1/publication.json"
const CLOCK=[0,20,50,80,120,160,190,220,250,280,300]
static var _seed_result: Dictionary={}

static func clear_cache() -> void:
	_seed_result.clear()

static func serializable_status(result: Dictionary) -> Dictionary:
	return {"selected":bool(result.get("selected",false)),"success":bool(result.get("success",false)),"reason_code":str(result.get("reason_code","unknown_result")),"sources":result.get("sources",{}).duplicate(true)}

static func _result(selected: bool,success: bool,reason: String,sources: Dictionary={},motion: RefCounted=null) -> Dictionary:
	return {"selected":selected,"success":success,"reason_code":reason,"motion":motion,"sources":sources.duplicate(true)}

static func _json_path(value: Variant) -> bool:
	return value is String and value.begins_with("res://") and value.ends_with(".json") and ".." not in value and "\\" not in value

static func _pointer_result(raw: Variant) -> Dictionary:
	if not raw is Dictionary:return {"success":false,"reason_code":"invalid_publication"}
	if raw.get("schema")!="lv_body_action_publication01" or raw.get("actor")!="hero" or raw.get("action")!="seed":return {"success":false,"reason_code":"unsupported_publication"}
	if raw.get("review_status")!="approved":return {"success":false,"reason_code":"unapproved_publication"}
	if not _json_path(raw.get("profile_path")) or not raw.get("profile_sha256") is String or not Family.source_hash_valid(raw.profile_sha256):return {"success":false,"reason_code":"invalid_profile_reference"}
	return {"success":true,"reason_code":"","path":str(raw.profile_path),"sha256":str(raw.profile_sha256)}

static func _seed_contract(profile: Dictionary) -> String:
	if profile.get("schema")!="lv_body_action_family01" or profile.get("status")!="approved" or not profile.get("normal_publication") is bool or not profile.normal_publication:return "unapproved_profile"
	var metadata: Variant=profile.get("publication")
	if not metadata is Dictionary or metadata.get("schema")!="lv_body_action_publication_profile01" or metadata.get("actor")!="hero" or metadata.get("action")!="seed" or metadata.get("review_status")!="approved":return "invalid_profile_publication_metadata"
	# Gate receipts remain provenance metadata. Runtime never opens docs/review files.
	var provenance: Variant=metadata.get("source_profile")
	if not provenance is Dictionary or not _json_path(provenance.get("path")) or not provenance.get("sha256") is String or not Family.source_hash_valid(provenance.sha256):return "invalid_profile_provenance"
	var directions: Variant=profile.get("directions")
	if not directions is Dictionary or directions.size()!=8:return "incomplete_seed_directions"
	for direction: String in Family.DIRECTIONS:
		if not directions.get(direction) is Dictionary:return "incomplete_seed_directions"
		var clip: Variant=directions[direction].get("clip")
		if not clip is Dictionary or clip.get("review_status")!="approved" or clip.get("equipment_mode")!="none":return "unapproved_or_equipped_clip:"+direction
		if not Family.number(clip.get("duration_ms")) or float(clip.duration_ms)!=320.0 or not Family.number(clip.get("contact_ms")) or float(clip.contact_ms)!=160.0:return "seed_clock:"+direction
		if not Family.number(clip.get("contact_frame")) or float(clip.contact_frame)!=5.0 or not Family.number(clip.get("contact_phase")) or float(clip.contact_phase)!=.5:return "seed_contact_key:"+direction
		if Family.vector(clip.get("canvas"))!=Vector2(64,64) or Family.vector(clip.get("pivot"))!=Vector2(32,60) or not Family.number(clip.get("scale_height")) or float(clip.scale_height)!=56.0:return "seed_canvas:"+direction
		var registration: Vector2=Vector2(0,2) if direction=="up" else Vector2.ZERO
		if Family.vector(clip.get("registration_offset"))!=registration:return "seed_registration:"+direction
		var frames: Variant=clip.get("frames")
		if not frames is Array or frames.size()!=11:return "seed_frame_count:"+direction
		for index: int in range(11):
			var frame: Variant=frames[index]
			if not frame is Dictionary or not Family.number(frame.get("start_ms")) or float(frame.start_ms)!=float(CLOCK[index]):return "seed_frame_clock:"+direction
			var endpoint: int=320 if index==10 else int(CLOCK[index+1])
			if not Family.number(frame.get("duration_ms")) or float(frame.duration_ms)!=float(endpoint-int(CLOCK[index])):return "seed_frame_duration:"+direction
	var hashes: Variant=profile.get("source_hashes")
	var sizes: Variant=profile.get("source_sizes")
	if not hashes is Dictionary or hashes.size()!=45 or not sizes is Dictionary or sizes.size()!=45:return "incomplete_seed_sources"
	# The presenter validates every source descriptor, PNG/import and source rect.
	return ""

static func _seed_profile_result(profile: Dictionary,resolver: Callable,sources: Dictionary={}) -> Dictionary:
	var reason: String=_seed_contract(profile)
	if not reason.is_empty():return _result(true,false,reason,sources)
	var family: RefCounted=Family.new()
	if not family.configure(profile,resolver):return _result(true,false,"profile_sources_or_geometry:"+str(family.error),sources)
	if family.clips.size()!=8 or family.textures.size()!=45:return _result(true,false,"incomplete_configured_seed_family",sources)
	var receipt: Dictionary=sources.duplicate(true)
	receipt["source_hashes"]=profile.source_hashes.duplicate(true)
	receipt["source_sizes"]=profile.source_sizes.duplicate(true)
	receipt["source_profile"]=profile.publication.source_profile.duplicate(true)
	receipt["reader_backend"]="template_resource" if OS.has_feature("template") else "development_original_png"
	return _result(true,true,"",receipt,family)

static func _read_seed_at(pointer_path: String,resolver: Callable) -> Dictionary:
	# Parameterized reader permits fresh, private test references. Normal API below
	# always uses PUBLICATION_PATH, with no production mode or feature override.
	if not FileAccess.file_exists(pointer_path):return _result(false,true,"not_selected",{"publication_path":pointer_path})
	var sources: Dictionary={"publication_path":pointer_path,"publication_sha256":FileAccess.get_sha256(pointer_path)}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(pointer_path))
	var pointer: Dictionary=_pointer_result(raw)
	if not pointer.success:return _result(true,false,pointer.reason_code,sources)
	sources["profile_path"]=pointer.path;sources["profile_sha256"]=pointer.sha256
	if not FileAccess.file_exists(pointer.path):return _result(true,false,"missing_profile",sources)
	if FileAccess.get_sha256(pointer.path)!=pointer.sha256:return _result(true,false,"profile_hash_mismatch",sources)
	var profile: Variant=JSON.parse_string(FileAccess.get_file_as_string(pointer.path))
	if not profile is Dictionary:return _result(true,false,"invalid_profile_json",sources)
	return _seed_profile_result(profile,resolver,sources)

static func load_seed(resolver: Callable) -> Dictionary:
	if _seed_result.is_empty():_seed_result=_read_seed_at(PUBLICATION_PATH,resolver)
	# Strong motion/textures are shared once; caller receives no mutable status map.
	return _seed_result.duplicate(true)
