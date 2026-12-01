extends SceneTree
## One-time pure reference capture from the untouched ACTIVE V1 generator.
## Does not preload/execute the frozen module or load/save any player state.
const Current=preload("res://scripts/dungeon_generator.gd")
const Persistence=preload("res://scripts/dungeon_persistence.gd")
const ORIGIN_SHA256:="505e0b88757d8fada44c646f3dcce376c6a6ce1073f9fdef2ce40416efc07b0e"
const BODY_SHA256:="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d"
const DEFAULT_OUTPUT:="res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const CORPUS: Array=[
	["zero_story1","0",1,1,false],
	["home_story4","81427",1,4,false],
	["home_story5","81427",17,5,false],
	["negative_story7","-81427",3,7,false],
	["negative_story8","-81427",3,8,false],
	["modulo_positive_story12","2147483647",12,12,false],
	["modulo_negative_lower_clamp","-2147483648",1,0,false],
	["home_negative_floor_clamp","81427",2,-7,false],
	["home_upper_clamp","81427",2,13,false],
	["beyond_double_positive_clamp","9007199254740993",1,999,false],
	["beyond_double_negative_story1","-9007199254740993",365,1,false],
	["near_int64_positive_endless13","9223372036854000000",2,13,true],
	["near_int64_negative_endless100","-9223372036854000000",2,100,true],
	["home_endless_lower_clamp","81427",12,0,true],
	["home_endless12","81427",1,12,true],
	["home_endless13","81427",1,13,true],
	["home_endless_million","81427",1,1000000,true],
	["home_story12","81427",1,12,false],
]
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:
	var output: String=DEFAULT_OUTPUT
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output=argument.trim_prefix("--output=")
	if not output.ends_with(".json") or ".." in output or "\\" in output or not (output.begins_with("res://docs/evidence/") or output.begins_with("res://test-results/")) or FileAccess.file_exists(output): push_error("Use a NEW project evidence/test-results JSON; reference capture never overwrites");quit(1);return
	var source_paths: Array[String]=["res://scripts/dungeon_generator.gd","res://scripts/dungeon_persistence.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://project.godot","res://tests/capture_dungeon_v1_reference.gd"]
	var before: Dictionary=_hashes(source_paths)
	_check(before[source_paths[0]]==ORIGIN_SHA256 and Current.GENERATOR_VERSION==1,"Capture only the exact original active V1 source")
	var source: PackedByteArray=FileAccess.get_file_as_bytes(source_paths[0])
	var first_lf: int=source.find(10)
	_check(first_lf>=0 and source.slice(0,first_lf+1).get_string_from_utf8().strip_edges()=="class_name DungeonGenerator","Only the first class_name line is excluded from the frozen module")
	var body_hash: String=_sha(source.slice(first_lf+1)) if first_lf>=0 else ""
	_check(body_hash==BODY_SHA256,"The captured algorithm body has its declared byte-exact origin")
	if not failures.is_empty(): quit(1);return
	var cases: Array[Dictionary]=[]
	for spec: Array in CORPUS:
		var seed_text: String=spec[1]
		var world_seed: int=seed_text.to_int()
		var day: int=spec[2]
		var requested_floor: int=spec[3]
		var endless: bool=spec[4]
		_check(seed_text.is_valid_int() and str(world_seed)==seed_text,"Seed string round-trips without JSON double precision: "+str(spec[0]))
		# The finite near-int64 corpus leaves enough headroom for this CURRENT
		# effective-seed operation. It deliberately does not exercise overflow.
		var effective_seed: int=world_seed+day*997
		var data: Dictionary=Current.generate(effective_seed,requested_floor,endless)
		_check(Current.validate_floor(data),"Active V1 validates captured floor: "+str(spec[0]))
		var floor_index: int=data.floor_index
		var identity: String=Persistence.identity(world_seed,day,floor_index,endless)
		var record: Dictionary=Persistence.make_record(world_seed,day,floor_index,endless,data)
		var ids: Dictionary=Persistence.legacy_ids(data,day,floor_index,endless)
		var kinds: Dictionary=Persistence.resource_kinds(data,day,floor_index,endless)
		var entities: Array[Dictionary]=_entities(data,day,floor_index,endless,ids)
		# Representative deltas preserve one damaged ore and remove ANOTHER ore,
		# one chest and one enemy. No Game/save schema/migration is exercised.
		var partial_id: String="ore:%d:%d:%s:0"%[day,floor_index,str(endless)]
		record.resource_hp[partial_id]=int(ids[partial_id])-1
		for id: String in ["ore:%d:%d:%s:1"%[day,floor_index,str(endless)],"chest:%d:%d:%s:0"%[day,floor_index,str(endless)],"enemy:%d:%d:%s:0"%[day,floor_index,str(endless)]]: record.removed[id]=true
		var state: Dictionary={"schema_version":1,"generator_version":1,"instances":{identity:record}}
		var valid: bool=Persistence.valid(state,world_seed,day)
		var compatible: bool=Persistence.compatible(state)
		_check(valid and compatible,"Current identity/HP/removed-ID example is valid and layout-compatible: "+str(spec[0]))
		var canonical: String=JSON.stringify(data,"",true,true)
		_check(canonical.sha256_text()==record.layout_digest,"Current persistence digest uses the captured canonical layout")
		cases.append({"case_id":spec[0],"world_seed":seed_text,"effective_seed":str(effective_seed),"day":day,"requested_floor":requested_floor,"effective_floor":floor_index,"endless":endless,"local_seed":str(data.seed),"generator_version":data.generator_version,"canonical_layout_json":canonical,"layout_digest":record.layout_digest,"identity":identity,"initial_hp_by_id":ids,"resource_kind_by_id":kinds,"entities":entities,"example_record":record,"example_state_valid":valid,"example_state_compatible":compatible})
	var after: Dictionary=_hashes(source_paths)
	_check(before==after,"Active generator, persistence, consumers, project and capture source stay byte-identical")
	var reference: Dictionary={"reference_schema":"lunavale_dungeon_v1_reference_1","generator_version":1,"source_path":source_paths[0],"source_sha256":ORIGIN_SHA256,"source_body_sha256":body_hash,"removed_source_line":"class_name DungeonGenerator","capture_path":"res://tests/capture_dungeon_v1_reference.gd","capture_sha256":before["res://tests/capture_dungeon_v1_reference.gd"],"godot_version":Engine.get_version_info().string,"checks":checks,"failures":failures,"capture_passed":failures.is_empty(),"case_count":cases.size(),"cases":cases,"sources_before":before,"sources_after":after,"scope":"Finite native reference of active V1 only. Seeds are decimal strings; canonical layout is stored as a string to preserve the existing digest and native Vector/int/float serialization. Clamped requests are generated directly; saved-record identity uses the generated effective floor, not an invalid story floor13. HP/removal examples are pure persistence contracts, not player-save migration or V2 publication."}
	DirAccess.make_dir_recursive_absolute(output.get_base_dir())
	var file:=FileAccess.open(output,FileAccess.WRITE)
	if file==null: push_error("Cannot create new V1 reference JSON");quit(1);return
	file.store_string(JSON.stringify(reference,"\t"));file.close()
	print("%s: %d V1-reference checks; %d finite cases; active consumers unchanged"%["PASS_REFERENCE_CAPTURE" if failures.is_empty() else "FAIL",checks,cases.size()])
	quit(0 if failures.is_empty() else 1)

func _entities(data: Dictionary,day: int,floor_index: int,endless: bool,ids: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for group: String in ["ores","chests","enemies"]:
		var family: String={"ores":"ore","chests":"chest","enemies":"enemy"}[group]
		for index: int in range(data[group].size()):
			var entry: Variant=data[group][index]
			var cell: Vector2i=entry if group=="chests" else entry.cell
			var id: String="%s:%d:%d:%s:%d"%[family,day,floor_index,str(endless),index]
			result.append({"id":id,"family":family,"ordinal":index,"cell":[cell.x,cell.y],"kind":"chest" if group=="chests" else str(entry.kind),"initial_hp":ids[id],"source_hp_type":"implicit_int" if group=="chests" else ("float" if typeof(entry.hp)==TYPE_FLOAT else "int")})
	return result

func _hashes(paths: Array[String]) -> Dictionary:
	var result: Dictionary={}
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
	return result

func _sha(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()

func _check(ok: bool,message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
