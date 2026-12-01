extends SceneTree
## Frozen V1 versus a preserved native reference, never versus the active
## generator/Persistence helpers. No Game, save mutation or V2 consumer.
const Frozen=preload("res://scripts/generation/dungeon_generator_v1.gd")
const ORIGIN_SHA256:="505e0b88757d8fada44c646f3dcce376c6a6ce1073f9fdef2ce40416efc07b0e"
const FROZEN_SHA256:="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d"
const DEFAULT_REFERENCE:="res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const REQUESTS: Dictionary={
	"zero_story1":["0",1,1,false],"home_story4":["81427",1,4,false],"home_story5":["81427",17,5,false],
	"negative_story7":["-81427",3,7,false],"negative_story8":["-81427",3,8,false],
	"modulo_positive_story12":["2147483647",12,12,false],"modulo_negative_lower_clamp":["-2147483648",1,0,false],
	"home_negative_floor_clamp":["81427",2,-7,false],"home_upper_clamp":["81427",2,13,false],
	"beyond_double_positive_clamp":["9007199254740993",1,999,false],"beyond_double_negative_story1":["-9007199254740993",365,1,false],
	"near_int64_positive_endless13":["9223372036854000000",2,13,true],"near_int64_negative_endless100":["-9223372036854000000",2,100,true],
	"home_endless_lower_clamp":["81427",12,0,true],"home_endless12":["81427",1,12,true],
	"home_endless13":["81427",1,13,true],"home_endless_million":["81427",1,1000000,true],"home_story12":["81427",1,12,false],
}
var checks:=0
var failures: Array[String]=[]
var results: Array[Dictionary]=[]
var evidence_root:=""

func _initialize() -> void:
	var reference_path: String=DEFAULT_REFERENCE
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--reference="): reference_path=argument.trim_prefix("--reference=")
		if argument.begins_with("--evidence-root="): evidence_root=argument.trim_prefix("--evidence-root=")
	if evidence_root.is_empty(): evidence_root="res://test-results/dungeon_v1_compatibility_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not _local_path(reference_path) or not reference_path.ends_with(".json") or not evidence_root.begins_with("res://test-results/") or ".." in evidence_root or "\\" in evidence_root or DirAccess.dir_exists_absolute(evidence_root): push_error("Use a local preserved reference and NEW test-results directory");quit(1);return
	var before: Dictionary={}
	for path: String in ["res://scripts/generation/dungeon_generator_v1.gd","res://tests/test_dungeon_v1_compatibility.gd",reference_path]: before[path]=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
	_check(before["res://scripts/generation/dungeon_generator_v1.gd"]==FROZEN_SHA256 and Frozen.GENERATOR_VERSION==1,"Frozen module is the byte-exact original body, with only class_name removed")
	if not _check(FileAccess.file_exists(reference_path),"Preserved reference must exist; run capture_dungeon_v1_reference separately, never regenerate it from Frozen"):
		_finish(reference_path,before,{},"");return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(reference_path))
	if not _check(parsed is Dictionary,"Reference is a JSON object"):
		_finish(reference_path,before,{},"");return
	var reference: Dictionary=parsed
	var header_ok: bool=reference.get("reference_schema")=="lunavale_dungeon_v1_reference_1" and reference.get("source_path")=="res://scripts/dungeon_generator.gd" and reference.get("source_sha256")==ORIGIN_SHA256 and reference.get("source_body_sha256")==FROZEN_SHA256 and reference.get("removed_source_line")=="class_name DungeonGenerator" and _integer(reference.get("generator_version"),1,1) and reference.get("capture_passed")==true and reference.get("failures") is Array and reference.failures.is_empty() and reference.get("cases") is Array and _integer(reference.get("case_count"),18,18)
	if not _check(header_ok,"Reference has the exact V1 origin/provenance, successful native capture and eighteen-case contract"):
		_finish(reference_path,before,{},str(reference.get("godot_version","")));return
	_check(reference.cases.size()==REQUESTS.size(),"No reference case is omitted or added")
	var seen: Dictionary={}
	for entry: Variant in reference.cases:
		if not _check(entry is Dictionary,"Reference case is an object"): continue
		var row: Dictionary=entry
		var id: String=str(row.get("case_id",""))
		if not _check(REQUESTS.has(id) and not seen.has(id),"Reference case has its unique frozen corpus identity: "+id): continue
		seen[id]=true
		_case(row,REQUESTS[id])
	_check(seen.size()==REQUESTS.size(),"All eighteen frozen requests were exercised")
	var after: Dictionary={}
	for path: String in before: after[path]=FileAccess.get_sha256(path) if FileAccess.file_exists(path) else ""
	_check(before==after,"Frozen module, compatibility test and preserved reference remain unchanged")
	_finish(reference_path,before,after,str(reference.get("godot_version","")))

func _case(row: Dictionary,spec: Array) -> void:
	var id: String=row.case_id
	var failed_before: int=failures.size()
	var request_ok: bool=row.get("world_seed") is String and row.world_seed==spec[0] and row.world_seed.is_valid_int() and str(String(row.world_seed).to_int())==row.world_seed and _integer(row.get("day"),int(spec[1]),int(spec[1])) and _integer(row.get("requested_floor"),int(spec[2]),int(spec[2])) and row.get("endless") is bool and row.endless==spec[3]
	if not _check(request_ok,"Fixed corpus inputs preserve decimal int64 seed/day/floor/mode: "+id): return
	var world_seed: int=String(row.world_seed).to_int()
	var day: int=int(spec[1])
	var requested: int=int(spec[2])
	var endless: bool=spec[3]
	var effective_seed: int=world_seed+day*997
	var level: int=maxi(1,requested) if endless else clampi(requested,1,12)
	_check(row.get("effective_seed")==str(effective_seed) and _integer(row.get("effective_floor"),level,level),"Independent effective seed and story/endless floor normalization: "+id)
	var data: Dictionary=Frozen.generate(effective_seed,requested,endless)
	_check(Frozen.validate_floor(data),"Frozen V1 validates its reconstructed floor: "+id)
	_check(typeof(data.seed)==TYPE_INT and str(data.seed)==row.get("local_seed") and data.floor_index==level and data.endless==endless and data.generator_version==1,"Native generated identity fields retain integer/mode/version meanings: "+id)
	var canonical: String=JSON.stringify(data,"",true,true)
	var digest: String=_sha(canonical.to_utf8_buffer())
	_check(row.get("canonical_layout_json") is String and canonical==row.canonical_layout_json,"Entire canonical layout matches preserved bytes, including array order and native types: "+id)
	_check(row.get("layout_digest")==digest,"Existing layout digest matches the preserved reference: "+id)
	var identity: String="g1:s%d:d%d:%s:f%d"%[effective_seed,day,"endless" if endless else "story",level]
	_check(row.get("identity")==identity,"Namespace identity is independently reconstructed with V1 prefix/effective floor: "+id)
	var entities: Array[Dictionary]=_literal_entities(data,day,level,endless)
	var hp: Dictionary={};var kinds: Dictionary={}
	for entity: Dictionary in entities:
		hp[entity.id]=entity.initial_hp
		if entity.family!="enemy": kinds[entity.id]=entity.kind
	_check(_integer_map_matches(hp,row.get("initial_hp_by_id")),"All ordinal IDs retain their initial HP meaning: "+id)
	_check(row.get("resource_kind_by_id") is Dictionary and kinds==row.resource_kind_by_id,"Resource IDs retain copper/iron/crystal/chest meaning: "+id)
	if _check(row.get("entities") is Array and row.entities.size()==entities.size(),"Complete entity roster is preserved: "+id):
		for index: int in range(entities.size()): _check(_entity_matches(entities[index],row.entities[index]),"ID/cell/kind/HP/source-type binding "+id+" #"+str(index))
	_check(row.get("example_state_valid")==true and row.get("example_state_compatible")==true,"Active V1 captured the example delta state as valid/compatible: "+id)
	if _check(row.get("example_record") is Dictionary,"Captured sample record exists: "+id):
		var record: Dictionary=row.example_record
		_check(record.size()==7 and record.get("seed")==str(effective_seed) and _integer(record.get("day"),day,day) and _integer(record.get("floor"),level,level) and record.get("endless")==endless and record.get("layout_digest")==digest,"Record metadata still identifies this same layout, not a new ordinal interpretation: "+id)
		var partial: String="ore:%d:%d:%s:0"%[day,level,str(endless)]
		var expected_partial: Dictionary={partial:int(hp[partial])-1}
		var expected_removed: Dictionary={}
		for removed: String in ["ore:%d:%d:%s:1"%[day,level,str(endless)],"chest:%d:%d:%s:0"%[day,level,str(endless)],"enemy:%d:%d:%s:0"%[day,level,str(endless)]]: expected_removed[removed]=true
		_check(_integer_map_matches(expected_partial,record.get("resource_hp")),"Partial HP remains bound to ore ordinal0's original cell/material: "+id)
		_check(record.get("removed") is Dictionary and record.removed==expected_removed,"Removed ore/chest/enemy IDs keep their original distinct meanings: "+id)
		for removed: String in expected_removed: _check(hp.has(removed) and not expected_partial.has(removed),"Removed IDs exist in this exact roster and cannot also have partial HP: "+id)
	results.append({"case_id":id,"passed":failed_before==failures.size(),"layout_digest":digest,"identity":identity,"entity_count":entities.size(),"effective_seed":str(effective_seed),"effective_floor":level})

func _literal_entities(data: Dictionary,day: int,level: int,endless: bool) -> Array[Dictionary]:
	# These literal persistence contracts are intentionally independent of the
	# active Persistence. No current Generator/Persistence helper is imported.
	var result: Array[Dictionary]=[]
	for index: int in range(data.ores.size()):
		var ore: Dictionary=data.ores[index]
		result.append({"id":"ore:%d:%d:%s:%d"%[day,level,str(endless),index],"family":"ore","ordinal":index,"cell":ore.cell,"kind":str(ore.kind),"initial_hp":int(ore.hp),"source_hp_type":"int" if typeof(ore.hp)==TYPE_INT else "float"})
	for index: int in range(data.chests.size()): result.append({"id":"chest:%d:%d:%s:%d"%[day,level,str(endless),index],"family":"chest","ordinal":index,"cell":data.chests[index],"kind":"chest","initial_hp":1,"source_hp_type":"implicit_int"})
	for index: int in range(data.enemies.size()):
		var enemy: Dictionary=data.enemies[index]
		result.append({"id":"enemy:%d:%d:%s:%d"%[day,level,str(endless),index],"family":"enemy","ordinal":index,"cell":enemy.cell,"kind":str(enemy.kind),"initial_hp":int(enemy.hp),"source_hp_type":"float" if typeof(enemy.hp)==TYPE_FLOAT else "int"})
	return result

func _entity_matches(actual: Dictionary,reference: Variant) -> bool:
	if not reference is Dictionary or reference.size()!=7: return false
	for name: String in ["id","family","kind","source_hp_type"]:
		if reference.get(name)!=actual[name]: return false
	if not _integer(reference.get("ordinal"),actual.ordinal,actual.ordinal) or not _integer(reference.get("initial_hp"),actual.initial_hp,actual.initial_hp): return false
	var cell: Variant=reference.get("cell")
	return cell is Array and cell.size()==2 and _integer(cell[0],actual.cell.x,actual.cell.x) and _integer(cell[1],actual.cell.y,actual.cell.y)

func _integer_map_matches(actual: Dictionary,reference: Variant) -> bool:
	if not reference is Dictionary or reference.size()!=actual.size(): return false
	for id: String in actual:
		if not _integer(reference.get(id),int(actual[id]),int(actual[id])): return false
	return true

func _integer(value: Variant,low: int,high: int) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value)) and float(value)==floor(float(value)) and float(value)>=low and float(value)<=high

func _local_path(path: String) -> bool:
	return (path.begins_with("res://docs/evidence/") or path.begins_with("res://test-results/")) and ".." not in path and "\\" not in path

func _sha(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()

func _finish(reference_path: String,before: Dictionary,after: Dictionary,reference_engine: String) -> void:
	DirAccess.make_dir_recursive_absolute(evidence_root)
	var report: Dictionary={"checks":checks,"failures":failures,"logic_passed":failures.is_empty(),"reference_path":reference_path,"reference_sha256":before.get(reference_path,""),"origin_source_sha256":ORIGIN_SHA256,"frozen_body_sha256":FROZEN_SHA256,"cases":results,"reference_godot":reference_engine,"current_godot":Engine.get_version_info().string,"sources_before":before,"sources_after":after,"scope":"Finite pure V1 reconstruction against preserved native reference. This test does not import active Generator/Persistence, generate its own baseline, change consumers or certify V1/V2 save migration, generator routing, all seeds/engines/platforms, or publication. New files were not part of Full03."}
	var file:=FileAccess.open(evidence_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write compatibility report")
	print("%s: %d V1-compatibility checks; %d finite cases; no consumer changes"%["PASS_V1_REFERENCE" if failures.is_empty() else "FAIL",checks,results.size()])
	quit(0 if failures.is_empty() else 1)

func _check(ok: bool,message: String) -> bool:
	checks+=1
	if not ok: failures.append(message);push_error(message)
	return ok
