extends RefCounted
## Pure identity/validation for the existing generator. Ordinal IDs are retained
## only under their exact effective seed, day, mode, floor and layout digest.
const Generator = preload("res://scripts/generation/dungeon_generator_v1.gd")
const MAX_INSTANCES := 512

static func empty() -> Dictionary:
	return {"schema_version":1,"generator_version":Generator.GENERATOR_VERSION,"instances":{}}

static func identity(world_seed: int, day: int, floor_index: int, endless: bool) -> String:
	return "g%d:s%d:d%d:%s:f%d"%[Generator.GENERATOR_VERSION,world_seed+day*997,day,"endless" if endless else "story",floor_index]

static func digest(data: Dictionary) -> String:
	return JSON.stringify(data,"",true,true).sha256_text()

static func make_record(world_seed: int, day: int, floor_index: int, endless: bool, data: Dictionary) -> Dictionary:
	return {"seed":str(world_seed+day*997),"day":day,"floor":floor_index,"endless":endless,"layout_digest":digest(data),"resource_hp":{},"removed":{}}

static func integer(value: Variant, low: int, high: int) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==floor(float(value)) and float(value)>=low and float(value)<=high

static func legacy_ids(data: Dictionary, day: int, floor_index: int, endless: bool) -> Dictionary:
	var ids: Dictionary={}
	for i in range(data.ores.size()): ids["ore:%d:%d:%s:%d"%[day,floor_index,str(endless),i]]=int(data.ores[i].hp)
	for i in range(data.chests.size()): ids["chest:%d:%d:%s:%d"%[day,floor_index,str(endless),i]]=1
	for i in range(data.enemies.size()): ids["enemy:%d:%d:%s:%d"%[day,floor_index,str(endless),i]]=int(data.enemies[i].hp)
	return ids

static func resource_kinds(data: Dictionary, day: int, floor_index: int, endless: bool) -> Dictionary:
	var result: Dictionary={}
	for i in range(data.ores.size()): result["ore:%d:%d:%s:%d"%[day,floor_index,str(endless),i]]=str(data.ores[i].kind)
	for i in range(data.chests.size()): result["chest:%d:%d:%s:%d"%[day,floor_index,str(endless),i]]="chest"
	return result

static func is_dungeon_id(id: String) -> bool:
	return id.begins_with("ore:") or id.begins_with("chest:") or id.begins_with("enemy:")

static func valid(value: Variant, world_seed: int, current_day: int) -> bool:
	if not value is Dictionary or value.size()!=3: return false
	if not integer(value.get("schema_version"),1,1) or not integer(value.get("generator_version"),1,1000000): return false
	if not value.get("instances") is Dictionary or value.instances.size()>MAX_INSTANCES: return false
	var supported: bool=int(value.generator_version)==Generator.GENERATOR_VERSION
	for name: Variant in value.instances:
		if not name is String or name.length()>200: return false
		var record: Variant=value.instances[name]
		if not record is Dictionary or record.size()!=7: return false
		if not integer(record.get("day"),1,current_day) or not integer(record.get("floor"),1,1000000): return false
		if not record.get("endless") is bool or (not record.endless and int(record.floor)>12): return false
		if not record.get("seed") is String or record.seed!=str(world_seed+int(record.day)*997): return false
		# A foreign generator version is structurally validated, then recovered
		# by the loader. Its ordinal meanings are never inferred here.
		if supported and name!=identity(world_seed,int(record.day),int(record.floor),record.endless): return false
		if not record.get("layout_digest") is String or record.layout_digest.length()!=64 or not record.layout_digest.is_valid_hex_number(false): return false
		if not record.get("resource_hp") is Dictionary or not record.get("removed") is Dictionary: return false
		if record.resource_hp.size()>2000 or record.removed.size()>2000: return false
		var known: Dictionary={}
		var same_layout:=false
		if supported:
			var generated: Dictionary=Generator.generate(int(record.seed),int(record.floor),record.endless)
			same_layout=record.layout_digest==digest(generated)
			if same_layout: known=legacy_ids(generated,int(record.day),int(record.floor),record.endless)
		for id: Variant in record.resource_hp:
			if not id is String or id.length()>200 or not id.begins_with("ore:"): return false
			if not integer(record.resource_hp[id],1,1000000) or record.removed.has(id): return false
			if same_layout and (not known.has(id) or int(record.resource_hp[id])>=int(known[id])): return false
		for id: Variant in record.removed:
			if not id is String or not is_dungeon_id(id) or not record.removed[id] is bool or not record.removed[id]: return false
			if same_layout and not known.has(id): return false
	return true

static func compatible(value: Dictionary) -> bool:
	if int(value.generator_version)!=Generator.GENERATOR_VERSION: return false
	for record: Dictionary in value.instances.values():
		var generated: Dictionary=Generator.generate(int(record.seed),int(record.floor),record.endless)
		if record.layout_digest!=digest(generated): return false
	return true
