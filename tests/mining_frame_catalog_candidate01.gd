extends RefCounted
## Atomic pointer with exact v1/v3/v4 dispatch. Cannot approve or publish a family.
const Family=preload("res://scripts/review/mining_family.gd")
const FamilyV3=preload("res://scripts/review/mining_family_v3.gd")
const FrameBundle=preload("res://scripts/mining_frame_bundle.gd")
const PATH:="res://assets/art/action_v6/mining_publication.json"

static func load_production(resolver: Callable) -> Dictionary:
	if not FileAccess.file_exists(PATH):return _invalid("missing_publication_pointer")
	var pointer: Variant=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not pointer is Dictionary:return _invalid("invalid_publication_pointer")
	return read_pointer(pointer,resolver)

static func read_pointer(pointer: Dictionary,resolver: Callable) -> Dictionary:
	var version: Variant=pointer.get("schema_version")
	if typeof(version) not in [TYPE_INT,TYPE_FLOAT] or float(version)!=1.0 or not pointer.get("enabled") is bool:return _invalid("invalid_publication_pointer")
	if not pointer.get("profile_path") is String or not pointer.get("profile_sha256") is String or not pointer.get("family_id") is String:return _invalid("invalid_publication_reference")
	if not pointer.enabled:
		if not str(pointer.profile_path).is_empty() or not str(pointer.profile_sha256).is_empty() or not str(pointer.family_id).is_empty():return _invalid("partial_disabled_pointer")
		return {"valid":true,"enabled":false,"reason_code":"","family":null,"profile_path":"","family_id":""}
	var path: String=pointer.profile_path
	var expected: String=str(pointer.profile_sha256).to_lower()
	if not path.begins_with("res://assets/art/action_v6/") or not path.ends_with(".json") or ".." in path or str(pointer.family_id).is_empty():return _invalid("invalid_publication_reference")
	if expected.length()!=64:return _invalid("invalid_profile_hash")
	for character: String in expected:
		if character not in "0123456789abcdef":return _invalid("invalid_profile_hash")
	if not FileAccess.file_exists(path):return _invalid("missing_publication_profile")
	if FileAccess.get_sha256(path)!=expected:return _invalid("publication_profile_hash_mismatch")
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return _read_verified_profile(raw,pointer.family_id,path,expected,resolver)

static func _read_verified_profile(raw: Variant,family_id: String,path: String,expected: String,resolver: Callable) -> Dictionary:
	if not raw is Dictionary or raw.get("family_id")!=family_id:return _invalid("publication_family_mismatch")
	var result := {"valid":true,"enabled":true,"reason_code":"","family":null,
		"family_id":family_id,"profile_path":path,"profile_sha256":expected}
	if raw.get("schema_version")==4 and raw.get("schema")=="mining_frame_bundle":
		var bundle:=FrameBundle.load_manifest(raw,resolver)
		if not bundle.valid:return _invalid("publication_"+str(bundle.reason_code))
		result.family=bundle.family
		result["frame_bundle"]={"variants":bundle.variants,"contact":bundle.contact}
		return result
	var family: RefCounted
	if raw.get("schema_version")==1 and not raw.has("reader_id"):
		family=Family.new()
	elif raw.get("schema_version")==3 and raw.get("schema")=="mining_family_sources_v3" and raw.get("reader_id")=="mining_family_v3":
		family=FamilyV3.new()
	else:
		return _invalid("unsupported_publication_reader")
	var checked: Dictionary=family.configure_family(raw,resolver,true)
	if not checked.valid:return _invalid("publication_"+str(checked.reason_code))
	result.family=family
	return result

static func _invalid(reason: String) -> Dictionary:
	# Corrupt enabled pointers remain enabled errors, without gesture fallback.
	return {"valid":false,"enabled":true,"reason_code":reason,"family":null,"profile_path":"","family_id":""}
