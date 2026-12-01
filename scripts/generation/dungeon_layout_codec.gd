extends RefCounted
## Verified regenerating codec, not an arbitrary authored-layout importer.
## JSON stores every layout value explicitly. Decode matches every value to
## the pinned generator, then returns its exact native types. No live state.
const Dispatch=preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const SCHEMA:="lv_dungeon_layout_json_1"
const HASH_PREFIX:="lunavale:dungeon:layout-envelope:1:"
const MAX_DAY:=10000000
const BASE_SPEC:=["generator_version","effective_seed","floor","endless"]
const V2_SPEC:=["generator_version","effective_seed","floor","endless","placement_policy_id","terrain_source_sha256","capability_keys","requested_sizes"]
const ENVELOPE_KEYS:=["codec_schema","spec","day","identity","native_layout_digest","layout","resource_hp","removed","payload_sha256"]

static func encode(spec: Dictionary,day: int,resource_hp: Dictionary={},removed: Dictionary={}) -> Dictionary:
	if day<1 or day>MAX_DAY: return _error("invalid_day")
	var generated: Dictionary=_generate_json_spec(_spec_json(spec))
	if not generated.valid: return _error(generated.reason_code)
	var deltas: Dictionary=_deltas(resource_hp,removed,generated.data,day)
	if not deltas.valid: return _error("invalid_deltas")
	var envelope: Dictionary=_canonical_envelope(generated,day,deltas)
	envelope["payload_sha256"]=_hash(envelope)
	return {"valid":true,"reason_code":"","envelope":envelope}

static func decode(value: Variant) -> Dictionary:
	if not _keys(value,ENVELOPE_KEYS): return _error("invalid_envelope_fields")
	var envelope: Dictionary=value
	if not envelope.codec_schema is String or envelope.codec_schema!=SCHEMA or not _integer(envelope.day,1,MAX_DAY): return _error("invalid_schema_or_day")
	if not _sha256(envelope.native_layout_digest) or not _sha256(envelope.payload_sha256) or not envelope.identity is String: return _error("invalid_identity_or_digest")
	var generated: Dictionary=_generate_json_spec(envelope.spec)
	if not generated.valid: return _error(generated.reason_code)
	var day: int=int(envelope.day)
	if envelope.identity!=_identity(generated.spec,day) or envelope.native_layout_digest!=generated.digest: return _error("identity_or_native_digest_mismatch")
	# Comparing every JSON value also checks cells/dimensions/ordinals/bounds.
	# Native vectors are never inferred by parsing Godot's '(x, y)' strings.
	if not _json_same(envelope.layout,_layout_json(generated.data)): return _error("noncanonical_layout")
	var deltas: Dictionary=_deltas(envelope.resource_hp,envelope.removed,generated.data,day)
	if not deltas.valid: return _error("invalid_deltas")
	# Normalize numbers by the schema BEFORE hashing. JSON.parse may represent
	# an int as float; native enemy HP remains float, ore HP remains int.
	var canonical: Dictionary=_canonical_envelope(generated,day,deltas)
	if envelope.payload_sha256!=_hash(canonical): return _error("envelope_digest_mismatch")
	return {"valid":true,"reason_code":"","spec":generated.spec.duplicate(true),"identity":canonical.identity,"data":generated.data.duplicate(true),"digest":generated.digest,"resource_hp":deltas.resource_hp,"removed":deltas.removed}

static func _generate_json_spec(value: Variant) -> Dictionary:
	if not value is Dictionary or not _integer(value.get("generator_version"),1,3): return _error("unsupported_or_missing_generator_version")
	var version: int=int(value.generator_version)
	if not _keys(value,V2_SPEC if version==2 else BASE_SPEC): return _error("invalid_spec_fields")
	if not Dispatch.valid_seed64(value.effective_seed) or not _integer(value.floor,1,1000000) or not value.endless is bool: return _error("invalid_spec_context")
	var capabilities: Array=[];var sizes: Array[Vector2i]=[]
	if version==2:
		if not value.placement_policy_id is String or not value.terrain_source_sha256 is String: return _error("unsupported_v2_policy_or_terrain")
		if value.placement_policy_id!="lv_tiles_v2_access_park_miller_01" or value.terrain_source_sha256!=Dispatch.V1_SOURCE_SHA256: return _error("unsupported_v2_policy_or_terrain")
		if not value.capability_keys is Array or value.capability_keys.size()>16 or not value.requested_sizes is Array or value.requested_sizes.size()>4: return _error("invalid_v2_configuration")
		for capability: Variant in value.capability_keys:
			if not capability is String: return _error("invalid_v2_capability_type")
			capabilities.append(capability)
		for size: Variant in value.requested_sizes:
			if not size is Array or size.size()!=2 or not _integer(size[0],1,2) or not _integer(size[1],1,2): return _error("invalid_v2_size")
			sizes.append(Vector2i(int(size[0]),int(size[1])))
	var generated: Dictionary=Dispatch.generate(version,value.effective_seed,int(value.floor),value.endless,capabilities,sizes)
	if not generated.valid: return _error(generated.reason_code)
	if not _json_same(value,_spec_json(generated.spec)): return _error("noncanonical_spec")
	return generated

static func _spec_json(spec: Dictionary) -> Dictionary:
	var result: Dictionary=spec.duplicate(true)
	if result.has("requested_sizes"):
		if not result.requested_sizes is Array: return {}
		var sizes: Array=[]
		for size: Variant in result.requested_sizes:
			if not size is Vector2i: return {}
			sizes.append([size.x,size.y])
		result.requested_sizes=sizes
	return result

static func _layout_json(data: Dictionary) -> Dictionary:
	# Explicit schemas; no generic Variant-to-string conversion of a vector.
	var result: Dictionary={"width":data.width,"height":data.height,"tiles":data.tiles.duplicate(true),"spawn":_pair(data.spawn),"exit":_pair(data.exit),"floor_index":data.floor_index,"endless":data.endless,"generator_version":data.generator_version,"ores":[],"chests":[],"enemies":[]}
	if data.generator_version!=2:
		result["seed"]=str(data.seed)
		for ore: Dictionary in data.ores: result.ores.append({"cell":_pair(ore.cell),"kind":ore.kind,"hp":int(ore.hp)})
		for enemy: Dictionary in data.enemies: result.enemies.append({"cell":_pair(enemy.cell),"kind":enemy.kind,"hp":float(enemy.hp)})
		for chest: Vector2i in data.chests: result.chests.append(_pair(chest))
		if data.generator_version==3:
			result["biome"]=data.biome
			result["intensity"]=data.intensity
			result["return_cell"]=_pair(data.return_cell)
			result["chest_rewards"]=data.chest_rewards.duplicate(true)
	else:
		for key: String in ["placement_policy_id","navigation_model","terrain_generator_version","terrain_source_sha256","input_seed"]: result[key]=data[key]
		result["terrain_seed"]=str(data.terrain_seed);result["placement_seed"]=str(data.placement_seed)
		result["capability_keys"]=data.capability_keys.duplicate()
		result["requested_sizes"]=_pairs(data.requested_sizes)
		result["protected_route"]=_pairs(data.protected_route)
		result["protected_cells"]=_pairs(data.protected_cells)
		for group: String in ["ores","chests","enemies"]:
			for entry: Dictionary in data[group]:
				result[group].append({"kind":entry.kind,"hp":float(entry.hp) if group=="enemies" else int(entry.hp),"tile_origin":_pair(entry.tile_origin),"tile_size":_pair(entry.tile_size),"pos":[float(entry.pos.x),float(entry.pos.y)],"access_cell":_pair(entry.access_cell),"access_path":_pairs(entry.access_path)})
	return result

static func _pair(value: Vector2i) -> Array: return [value.x,value.y]
static func _pairs(values: Array) -> Array:
	var result: Array=[]
	for value: Vector2i in values: result.append(_pair(value))
	return result

static func _deltas(hp_value: Variant,removed_value: Variant,data: Dictionary,day: int) -> Dictionary:
	if not hp_value is Dictionary or not removed_value is Dictionary or hp_value.size()>2000 or removed_value.size()>2000: return {"valid":false}
	var known: Dictionary={};var hp: Dictionary={};var removed: Dictionary={}
	for group: String in ["ores","chests","enemies"]:
		var family: String="ore" if group=="ores" else "chest" if group=="chests" else "enemy"
		for index: int in range(data[group].size()):
			var initial: int=1 if group=="chests" else int(data[group][index].hp)
			known["%s:%d:%d:%s:%d"%[family,day,data.floor_index,str(data.endless),index]]=initial
	for id: Variant in hp_value:
		if not id is String or not id.begins_with("ore:") or not known.has(id) or removed_value.has(id) or not _integer(hp_value[id],1,1000000): return {"valid":false}
		if int(hp_value[id])>=int(known[id]): return {"valid":false}
		hp[id]=int(hp_value[id])
	for id: Variant in removed_value:
		if not id is String or not known.has(id) or not removed_value[id] is bool or not removed_value[id]: return {"valid":false}
		removed[id]=true
	return {"valid":true,"resource_hp":hp,"removed":removed}

static func _canonical_envelope(generated: Dictionary,day: int,deltas: Dictionary) -> Dictionary:
	return {"codec_schema":SCHEMA,"spec":_spec_json(generated.spec),"day":day,"identity":_identity(generated.spec,day),"native_layout_digest":generated.digest,"layout":_layout_json(generated.data),"resource_hp":deltas.resource_hp.duplicate(true),"removed":deltas.removed.duplicate(true)}

static func _identity(spec: Dictionary,day: int) -> String:
	return "g%d:s%s:d%d:%s:f%d"%[spec.generator_version,spec.effective_seed,day,"endless" if spec.endless else "story",spec.floor]

static func _hash(content: Dictionary) -> String: return (HASH_PREFIX+JSON.stringify(content,"",true,true)).sha256_text()
static func _sha256(value: Variant) -> bool: return value is String and value.length()==64 and value.is_valid_hex_number(false)
static func _integer(value: Variant,low: int,high: int) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==floor(float(value)) and float(value)>=low and float(value)<=high
static func _keys(value: Variant,expected: Array) -> bool:
	if not value is Dictionary or value.size()!=expected.size(): return false
	for key: Variant in value:
		if not key is String or key not in expected: return false
	return true
static func _json_same(value: Variant,expected: Variant) -> bool:
	# JSON's int/float ambiguity is normalized by the explicit expected schema.
	# This compares every leaf, not just a digest or validator boolean.
	match typeof(expected):
		TYPE_INT: return _integer(value,int(expected),int(expected))
		TYPE_FLOAT: return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==expected
		TYPE_BOOL: return value is bool and value==expected
		TYPE_STRING: return value is String and value==expected
		TYPE_ARRAY:
			if not value is Array or value.size()!=expected.size(): return false
			for index: int in range(expected.size()):
				if not _json_same(value[index],expected[index]): return false
			return true
		TYPE_DICTIONARY:
			if not _keys(value,expected.keys()): return false
			for key: String in expected:
				if not _json_same(value[key],expected[key]): return false
			return true
	return false

static func _error(code: String) -> Dictionary:
	return {"valid":false,"reason_code":code,"envelope":{},"spec":{},"identity":"","data":{},"digest":"","resource_hp":{},"removed":{}}
