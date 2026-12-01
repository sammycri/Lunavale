extends RefCounted
## Pure explicit dispatch. No Game/World/files/current-content fallback.
const V1=preload("res://scripts/generation/dungeon_generator_v1.gd")
const V2=preload("res://scripts/generation/dungeon_generator_v2.gd")
const V3=preload("res://scripts/generation/dungeon_generator_v3.gd")
const V1_SOURCE_SHA256:="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d"
const V2_SOURCE_SHA256:="d16e7e6f1a40bb955a186921e43c971a9d8e6b748d51db907976c3253a90799d"

static func valid_seed64(value: Variant) -> bool:
	if not value is String or value.is_empty(): return false
	var text: String=value
	var negative: bool=text.begins_with("-")
	var digits: String=text.substr(1) if negative else text
	if digits.is_empty() or (digits.length()>1 and digits.begins_with("0")) or (negative and digits=="0"): return false
	for index: int in range(digits.length()):
		if digits.unicode_at(index)<48 or digits.unicode_at(index)>57: return false
	var limit: String="9223372036854775808" if negative else "9223372036854775807"
	if digits.length()>19 or (digits.length()==19 and digits.casecmp_to(limit)>0): return false
	return str(text.to_int())==text

static func generate(version: int,effective_seed: String,floor_index: int,endless: bool,capabilities: Array=[],sizes: Array=[]) -> Dictionary:
	if version not in [1,2,3]: return _error("unsupported_generator_version")
	if not valid_seed64(effective_seed): return _error("invalid_effective_seed64")
	if floor_index<1 or floor_index>1000000 or (not endless and floor_index>12): return _error("noncanonical_floor")
	var spec: Dictionary={"generator_version":version,"effective_seed":effective_seed,"floor":floor_index,"endless":endless}
	var data: Dictionary={}
	if version==1:
		if not capabilities.is_empty() or not sizes.is_empty(): return _error("v1_has_no_capability_configuration")
		data=V1.generate(effective_seed.to_int(),floor_index,endless)
		if not V1.validate_floor(data): return _error("invalid_frozen_v1_floor")
	elif version==2:
		var result: Dictionary=V2.generate(effective_seed.to_int(),floor_index,endless,capabilities,sizes)
		if not result.get("valid",false): return _error("v2:"+str(result.get("reason_code","generation_failed")))
		data=result.data
		spec["placement_policy_id"]=V2.PLACEMENT_POLICY_ID
		spec["terrain_source_sha256"]=V1_SOURCE_SHA256
		spec["capability_keys"]=data.capability_keys.duplicate()
		spec["requested_sizes"]=data.requested_sizes.duplicate()
	else:
		if not endless or floor_index>V3.MAX_FLOOR: return _error("noncanonical_v3_floor")
		if not capabilities.is_empty() or not sizes.is_empty(): return _error("v3_has_no_capability_configuration")
		data=V3.generate(effective_seed.to_int(),floor_index)
		if not V3.validate_floor(data): return _error("invalid_v3_floor")
	return {"valid":true,"reason_code":"","data":data,"digest":layout_digest(version,data),"spec":spec}

static func layout_digest(version: int,data: Dictionary) -> String:
	if version==1: return JSON.stringify(data,"",true,true).sha256_text()
	if version==2: return V2.digest(data)
	if version==3: return V3.digest(data)
	return ""

static func _error(code: String) -> Dictionary:
	return {"valid":false,"reason_code":code,"data":{},"digest":"","spec":{}}
