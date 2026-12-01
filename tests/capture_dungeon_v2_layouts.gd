extends SceneTree
## Separate read-only native data probe for external BFS/occupancy review.
## No baseline update, Game/World/save consumer or publication is introduced.
const V2=preload("res://scripts/generation/dungeon_generator_v2.gd")
const V1=preload("res://scripts/generation/dungeon_generator_v1.gd")
const Contract=preload("res://tests/test_dungeon_v2_generation.gd")
const OUTPUT:="res://docs/evidence/e1_tile_alignment_20261022/dungeon_v2_layout_probe03.json"
const PRODUCER_SHA:="d16e7e6f1a40bb955a186921e43c971a9d8e6b748d51db907976c3253a90799d"
var checks:=0
var failures: Array[String]=[]

func _check(ok: bool,message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)

func _sources() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["scripts/generation/dungeon_generator_v1.gd","scripts/generation/dungeon_generator_v2.gd","tests/test_dungeon_v2_generation.gd","tests/capture_dungeon_v2_layouts.gd","scripts/dungeon_generator.gd","scripts/game_state.gd","scripts/world.gd","scripts/dungeon_persistence.gd","project.godot"]:
		result[path]=FileAccess.get_sha256("res://"+path)
	return result

func _types(data: Dictionary,is_v2: bool) -> Dictionary:
	var result: Dictionary={"seed":type_string(typeof(data.get("terrain_seed" if is_v2 else "seed"))),"spawn":type_string(typeof(data.spawn)),"exit":type_string(typeof(data.exit)),"tiles_first":type_string(typeof(data.tiles[0][0])),"groups":{}}
	for group: String in ["ores","chests","enemies"]:
		var entries: Array=[]
		for entry: Variant in data[group]:
			var row: Dictionary={"entry_type":type_string(typeof(entry))}
			if entry is Dictionary:
				row["hp"]=type_string(typeof(entry.get("hp")));row["kind"]=type_string(typeof(entry.get("kind")))
				for name: String in (["tile_origin","tile_size","pos"] if is_v2 else ["cell"]): row[name]=type_string(typeof(entry.get(name)))
			elif not is_v2 and entry is Vector2i:
				# V1 chests are literal Vector2i cells, not invented HP dictionaries.
				row["cell"]=type_string(typeof(entry));row["hp"]="absent_in_v1"
			else: _check(false,"Unexpected native entity representation in the actual exported layout")
			entries.append(row)
		result.groups[group]=entries
	return result

func _initialize() -> void:
	if not OS.get_cmdline_user_args().is_empty() or FileAccess.file_exists(OUTPUT): push_error("Read-only probe requires its new fixed output; refuse arguments/overwrite");quit(1);return
	var before: Dictionary=_sources()
	_check(before["scripts/generation/dungeon_generator_v2.gd"]==PRODUCER_SHA,"Export the exact reviewed freeze02 producer")
	_check(before["tests/test_dungeon_v2_generation.gd"]=="0466742a10a7bf65b4c459cfa9605583af2f2daef4b873ae792cf991d59f3cdb","Use the preserved fixed24-case contract")
	var rows: Array=[]
	for spec: Array in Contract.CORPUS:
		var input_seed: int=String(spec[0]).to_int();var requested_floor: int=spec[1];var endless: bool=spec[2]
		var generated: Dictionary=V2.generate(input_seed,requested_floor,endless,Contract.ALL_KEYS,Contract.ALL_SIZES)
		_check(generated.get("valid")==true and generated.get("data") is Dictionary,"Finite case exports a successful native layout: "+str(spec))
		if generated.get("valid")!=true or not generated.get("data") is Dictionary: continue
		var data: Dictionary=generated.data;var terrain: Dictionary=V1.generate(input_seed,requested_floor,endless)
		var canonical: String=JSON.stringify(data,"",true,true);var terrain_json: String=JSON.stringify(terrain,"",true,true)
		_check(("lunavale:dungeon:v2:"+canonical).sha256_text()==generated.digest,"Literal nativeJSON prefix independently matches declared digest")
		_check(data.tiles==terrain.tiles and data.spawn==terrain.spawn and data.exit==terrain.exit and data.terrain_seed==terrain.seed,"Export preserves literal terrain/spawn/exit/seed from frozenV1")
		rows.append({"input_seed":str(input_seed),"requested_floor":requested_floor,"endless":endless,"effective_floor":data.floor_index,"digest_v2":generated.digest,"canonical_v2_json":canonical,"canonical_v1_json":terrain_json,"canonical_v2_utf8_sha256":canonical.sha256_text(),"canonical_v1_utf8_sha256":terrain_json.sha256_text(),"native_v2_types":_types(data,true),"native_v1_types":_types(terrain,false),"placement_attempts":generated.placement_attempts,"candidate_count":generated.candidate_count})
	_check(rows.size()==24,"All24 native layouts are exported without partial success")
	var after: Dictionary=_sources();_check(before==after,"Probe preserves producer/test/consumer/project bytes")
	if failures.is_empty():
		var report: Dictionary={"probe_schema":"lunavale_pure_v2_native_layouts_03","scope":"Separate finite native export for external audit. CanonicalJSON is stored as literal strings; native types are separately observed before serialization. Not a save codec or approved production baseline; V1reference18 is untouched. No art/canonical-layout authenticity beyond this exact producer/corpus, migration, devices or normal publication.","checks":checks,"failures":failures,"case_count":rows.size(),"cases":rows,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"godot_version":Engine.get_version_info()}
		var file:=FileAccess.open(OUTPUT,FileAccess.WRITE)
		_check(file!=null,"Create new external native layout proof")
		if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	print("%s: %d native V2 export checks; %d layouts; %d failures"%["PASS_V2_LAYOUT_PROBE" if failures.is_empty() else "FAIL",checks,rows.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
