extends RefCounted
## Optional atomic HERO Water32 selection. No review/ancestor file is read.
## An installed invalid family remains selected and reports failure, never legacy.
const Family=preload("res://scripts/rigid_action_family.gd")
const PUBLICATION_PATH="res://assets/art/rigid_actions_v1/watering/publication.json"
const SOURCE_GATE_SHA="ce0bc6445d67c2f3d816eeac7364ece58b210b180edb914e10a5b126fe9873f5"
const SOURCE_PROFILE_SHA="644c05f704d0a6a3ff90c21b40117c619b6c02bd3e90d121a29fb2baaffe28dd"
static var _watering_result: Dictionary={}

static func clear_cache() -> void:_watering_result.clear()
static func serializable_status(result: Dictionary) -> Dictionary:
	return {"selected":bool(result.get("selected",false)),"success":bool(result.get("success",false)),"reason_code":str(result.get("reason_code","unknown_result")),"sources":result.get("sources",{}).duplicate(true)}
static func _result(selected: bool,success: bool,reason: String,sources: Dictionary={},motion: RefCounted=null) -> Dictionary:
	return {"selected":selected,"success":success,"reason_code":reason,"motion":motion,"sources":sources.duplicate(true)}
static func _json_path(value: Variant) -> bool:
	return value is String and value.begins_with("res://") and value.ends_with(".json") and ".." not in value and "\\" not in value
static func _reference(value: Variant,expected: String) -> bool:
	return value is Dictionary and _json_path(value.get("path")) and Family.digest(value.get("sha256")) and value.sha256==expected
static func _pointer_result(raw: Variant) -> Dictionary:
	if not raw is Dictionary:return {"success":false,"reason_code":"invalid_publication"}
	if raw.get("schema")!="lv_watering_publication01" or raw.get("actor")!="hero" or raw.get("action")!="watering":return {"success":false,"reason_code":"unsupported_publication"}
	if raw.get("review_status")!="approved":return {"success":false,"reason_code":"unapproved_publication"}
	if not _json_path(raw.get("profile_path")) or not Family.digest(raw.get("profile_sha256")):return {"success":false,"reason_code":"invalid_profile_reference"}
	return {"success":true,"reason_code":"","path":str(raw.profile_path),"sha256":str(raw.profile_sha256)}

static func _watering_contract(profile: Dictionary) -> String:
	if profile.get("schema")!="lv_rigid_action_family01" or profile.get("action")!="watering" or profile.get("status")!="approved" or not profile.get("normal_publication") is bool or not profile.normal_publication:return "unapproved_profile"
	var publication: Variant=profile.get("publication")
	if not publication is Dictionary or publication.get("schema")!="lv_rigid_action_publication_profile01" or publication.get("actor")!="hero" or publication.get("action")!="watering" or publication.get("review_status")!="approved":return "invalid_profile_publication_metadata"
	# Provenance is a gate binding in approved metadata, not a runtime doc dependency.
	if not _reference(publication.get("source_profile"),SOURCE_PROFILE_SHA):return "invalid_source_profile_provenance"
	if not _reference(publication.get("source_gate"),SOURCE_GATE_SHA):return "invalid_source_gate_provenance"
	var issues: Array[String]=Family.schema_issues(profile)
	if not issues.is_empty():return "family_schema:"+issues[0]
	return ""

static func _watering_profile_result(profile: Dictionary,resolver: Callable,sources: Dictionary={}) -> Dictionary:
	var reason: String=_watering_contract(profile)
	if not reason.is_empty():return _result(true,false,reason,sources)
	var family: RefCounted=Family.new()
	if not family.configure(profile,resolver):return _result(true,false,"profile_sources_or_geometry:"+str(family.error),sources)
	var configured: Dictionary=family.snapshot()
	if family.samples.size()!=8 or family.gears.size()!=4 or family.textures.size()!=93 or int(configured.sample_decodes)!=100 or int(configured.gear_decodes)!=64:return _result(true,false,"incomplete_configured_watering_family",sources)
	var receipt: Dictionary=sources.duplicate(true)
	receipt["source_hashes"]=profile.source_hashes.duplicate(true)
	receipt["source_sizes"]=profile.source_sizes.duplicate(true)
	receipt["source_profile"]=profile.publication.source_profile.duplicate(true)
	receipt["source_gate"]=profile.publication.source_gate.duplicate(true)
	receipt["reader_backend"]=configured.reader_backend
	return _result(true,true,"",receipt,family)

static func _read_watering_at(pointer_path: String,resolver: Callable) -> Dictionary:
	# Private test entry point. The production API below has one fixed path.
	if not _json_path(pointer_path):return _result(true,false,"invalid_publication_path")
	if not FileAccess.file_exists(pointer_path):return _result(false,true,"not_selected",{"publication_path":pointer_path})
	var sources: Dictionary={"publication_path":pointer_path,"publication_sha256":FileAccess.get_sha256(pointer_path)}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(pointer_path))
	var pointer: Dictionary=_pointer_result(raw)
	if not pointer.success:return _result(true,false,str(pointer.reason_code),sources)
	sources["profile_path"]=pointer.path;sources["profile_sha256"]=pointer.sha256
	if not FileAccess.file_exists(pointer.path):return _result(true,false,"missing_profile",sources)
	if FileAccess.get_sha256(pointer.path)!=pointer.sha256:return _result(true,false,"profile_hash_mismatch",sources)
	var profile: Variant=JSON.parse_string(FileAccess.get_file_as_string(pointer.path))
	if not profile is Dictionary:return _result(true,false,"invalid_profile_json",sources)
	return _watering_profile_result(profile,resolver,sources)

static func load_watering(resolver: Callable) -> Dictionary:
	if _watering_result.is_empty():_watering_result=_read_watering_at(PUBLICATION_PATH,resolver)
	return _watering_result.duplicate(true)
