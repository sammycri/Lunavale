extends SceneTree
## PURE opt-in pilot: independent occupancy/BFS and frozen V1 quotas, no art,
## World/Game/save consumer or dispatcher. No test invents an approved variant.
const V2=preload("res://scripts/generation/dungeon_generator_v2.gd")
const V1=preload("res://scripts/generation/dungeon_generator_v1.gd")
const ALL_KEYS: Array[String]=["stone/1x1","stone/2x1","stone/1x2","stone/2x2","copper/1x1","copper/2x1","copper/1x2","copper/2x2","iron/1x1","iron/2x1","iron/1x2","iron/2x2","crystal/1x1","crystal/2x1","crystal/1x2","crystal/2x2"]
const ALL_SIZES: Array[Vector2i]=[Vector2i(1,1),Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]
const CORPUS: Array=[
	["0",1,false],["0",4,false],["81427",5,false],["-81427",7,false],["-81427",8,false],["2147483647",12,false],
	["-2147483648",0,false],["81427",-7,false],["81427",13,false],["9007199254740993",999,false],
	["-9007199254740993",1,false],["9223372036854775807",13,true],["-9223372036854775807",100,true],
	["81427",0,true],["81427",12,true],["81427",13,true],["81427",1000000,true],["81427",12,false],
	["1",1,false],["-1",4,true],["42",8,true],["104729",7,false],["-104729",5,true],["2147483646",100,true],
]
var checks:=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var sample: Dictionary={}
var boss_sample: Dictionary={}
var output_root:=""

func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		else: push_error("Only --evidence-root is supported; this is a fixed pure corpus");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/dungeon_v2_pure_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW local test-results directory");quit(1);return
	var before: Dictionary=_hashes()
	var started: int=Time.get_ticks_msec()
	_check(before["res://scripts/generation/dungeon_generator_v1.gd"]=="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d","Frozen V1 remains the original byte-exact body")
	_check(not _success_result({}) and not _success_result({"valid":true}) and not _failure_result({}),"Missing result envelopes cannot become a successful case or refusal")
	var reversed_keys: Array=ALL_KEYS.duplicate();reversed_keys.reverse()
	var reversed_sizes: Array=ALL_SIZES.duplicate();reversed_sizes.reverse()
	for spec: Array in CORPUS:
		var input_seed: int=String(spec[0]).to_int();var level: int=spec[1];var endless: bool=spec[2]
		var failed_before: int=failures.size()
		var result: Dictionary=V2.generate(input_seed,level,endless,ALL_KEYS,ALL_SIZES)
		_check(_success_result(result),"Required finite full-size corpus fits without fallback: "+str(spec)+" "+str(result.get("reason_code","")))
		if not _success_result(result): continue
		var data: Dictionary=result.data
		_oracle(data,input_seed,level,endless)
		_check(V2.validate_floor(data),"V2 validator accepts a floor ALSO checked by the independent oracle")
		var repeated: Dictionary=V2.generate(input_seed,level,endless,ALL_KEYS,ALL_SIZES)
		var reordered: Dictionary=V2.generate(input_seed,level,endless,reversed_keys,reversed_sizes)
		_check(_success_result(repeated) and repeated.data==data and repeated.digest==result.digest,"Repeat generation retains every native field and digest")
		_check(_success_result(reordered) and reordered.data==data and reordered.digest==result.digest,"Permuting either requested SET cannot change placement or identity")
		_check(data.capability_keys==ALL_KEYS and data.requested_sizes==ALL_SIZES,"Output explicitly stores canonical capacities and sizes")
		var canonical: String="lunavale:dungeon:v2:"+JSON.stringify(data,"",true,true)
		_check(result.digest==_sha(canonical.to_utf8_buffer()),"Independent canonical/prefix hash matches V2 digest")
		_check(int(result.placement_attempts)<=int(result.candidate_count)*(data.ores.size()+data.enemies.size()+data.chests.size()),"Candidate search has its finite declared bound")
		if sample.is_empty(): sample=data.duplicate(true)
		if boss_sample.is_empty() and int(data.floor_index)%4==0: boss_sample=data.duplicate(true)
		cases.append({"seed":str(input_seed),"requested_floor":level,"floor":data.floor_index,"endless":endless,"digest":result.digest,"ores":data.ores.size(),"enemies":data.enemies.size(),"chests":data.chests.size(),"protected_cells":data.protected_cells.size(),"placement_attempts":result.placement_attempts,"candidate_count":result.candidate_count,"passed":failed_before==failures.size()})
	_check(cases.size()==CORPUS.size(),"Every finite diverse corpus case succeeded")
	_capability_guards()
	_mutations()
	var dense: Dictionary=_bounded_dense_failure()
	var after: Dictionary=_hashes();_check(before==after,"All existing consumers, V1/active generator, catalogs and project remain immutable")
	var report: Dictionary={"checks":checks,"failures":failures,"logic_passed":failures.is_empty(),"cases":cases,"dense_failure_probe":dense,"elapsed_ms":Time.get_ticks_msec()-started,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Pure opt-in V2 data generation only.24finite seeds/floors/modes plus repeat and SET permutation checks, independent occupancy/flood oracle and mutated footprints. Symbolic capability strings are test inputs, never proof that PNG variants exist/are approved. V1 terrain/quotas remain unchanged; all enemies/chests/ores are conservative static generation blockers. No Game/World/Save4/dispatcher, real save migration, dynamic combat navigation, art, platform or normal publication is certified."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write pure V2 report")
	print("%s: %d pure V2 checks; %d finite corpus cases; %d failures"%["PASS_PURE_V2" if failures.is_empty() else "FAIL",checks,cases.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _oracle(data: Dictionary,input_seed: int,level: int,endless: bool) -> void:
	var old: Dictionary=V1.generate(input_seed,level,endless)
	_check(data.generator_version==2 and data.placement_policy_id=="lv_tiles_v2_access_park_miller_01" and data.terrain_generator_version==1 and data.terrain_source_sha256=="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d","V2 and immutable terrain/policy identities are explicit")
	_check(data.tiles==old.tiles and data.spawn==old.spawn and data.exit==old.exit and data.terrain_seed==old.seed,"Terrain/spawn/stair remain frozen V1, independently regenerated")
	_check(data.floor_index==(maxi(1,level) if endless else clampi(level,1,12)) and data.input_seed==str(input_seed) and data.endless==endless and data.navigation_model=="cardinal_all_entities_static_cell_blockers","Independent floor/mode/seed and conservative actor model")
	var blocked: Dictionary={};var records: Array[Dictionary]=[];var footprint_counts: Dictionary={}
	for group: String in ["ores","chests","enemies"]:
		_check(data[group].size()==old[group].size(),"Every mandatory V1 quantity is preserved:"+group)
		for index: int in range(data[group].size()):
			var entry: Dictionary=data[group][index]
			_check(entry.tile_origin is Vector2i and entry.tile_size is Vector2i and entry.tile_size in ALL_SIZES and not entry.has("id") and not entry.has("cell"),"Explicit integral footprint, no inherited save IDs or ambiguous single-cell field")
			var kind: String=old[group][index].kind if group!="chests" else "chest"
			var hp: Variant=old[group][index].hp if group!="chests" else 1
			_check(entry.kind==kind and entry.hp==hp and typeof(entry.hp)==typeof(hp),"Mandatory kind/HP/native type remains V1 exact")
			_check(entry.pos==Vector2((int(entry.tile_origin.x)*2+int(entry.tile_size.x))*16,(int(entry.tile_origin.y)*2+int(entry.tile_size.y))*16),"Independent integer-center formula handles rectangular occupancy")
			if group=="ores":
				var key: String="%s/%dx%d"%[entry.kind,entry.tile_size.x,entry.tile_size.y]
				_check(key in data.capability_keys,"Every requested mineral has an explicit matching capacity")
				footprint_counts[entry.tile_size]=int(footprint_counts.get(entry.tile_size,0))+1
			else: _check(entry.tile_size==Vector2i.ONE,"Dynamic actor/chest generation reservation is explicitly1x1")
			for dy: int in range(entry.tile_size.y):
				for dx: int in range(entry.tile_size.x):
					var cell: Vector2i=entry.tile_origin+Vector2i(dx,dy)
					_check(cell.x>0 and cell.y>0 and cell.x<39 and cell.y<25 and data.tiles[cell.y][cell.x]==1,"EVERY occupied cell stays on actual interior floor")
					_check(not blocked.has(cell) and cell!=data.spawn and cell!=data.exit and cell not in data.protected_route,"Footprints cannot overlap another entity, spawn, stairs or protected exit route")
					blocked[cell]=true
			records.append(entry)
	for size: Vector2i in data.requested_sizes: _check(int(footprint_counts.get(size,0))>=1,"Each requested footprint is present without silent shrink")
	var reached: Dictionary=_walk(data.tiles,data.spawn,blocked)
	_check(reached.has(data.exit),"Independent NESW flood reaches the staircase with ALL entities blocked")
	var protected_union: Dictionary={}
	_path_oracle(data.protected_route,data.spawn,data.exit,data.tiles,blocked)
	for cell: Vector2i in data.protected_route: protected_union[cell]=true
	for entry: Dictionary in records:
		var access: Vector2i=entry.access_cell
		var dx: int=maxi(int(entry.tile_origin.x)-access.x,0)+maxi(access.x-(int(entry.tile_origin.x)+int(entry.tile_size.x)-1),0)
		var dy: int=maxi(int(entry.tile_origin.y)-access.y,0)+maxi(access.y-(int(entry.tile_origin.y)+int(entry.tile_size.y)-1),0)
		_check(dx+dy==1 and reached.has(access) and not blocked.has(access),"Every ore/chest/enemy has a cardinal exterior access in the final reachable graph")
		_path_oracle(entry.access_path,data.spawn,access,data.tiles,blocked)
		for cell: Vector2i in entry.access_path: protected_union[cell]=true
	_check(data.protected_cells.size()==protected_union.size(),"Protected cells equal the exact route/access union")
	for cell: Vector2i in data.protected_cells: _check(protected_union.has(cell) and not blocked.has(cell),"No reserved entity occupies an access-path cell")

func _walk(tiles: Array,start: Vector2i,blocked: Dictionary) -> Dictionary:
	# Different traversal order and visited-only representation from V2._flood.
	var reached: Dictionary={start:true};var queue: Array[Vector2i]=[start]
	while not queue.is_empty():
		var at: Vector2i=queue.pop_front()
		for delta: Vector2i in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
			var cell: Vector2i=at+delta
			if cell.x>=0 and cell.y>=0 and cell.x<40 and cell.y<26 and tiles[cell.y][cell.x]==1 and not blocked.has(cell) and not reached.has(cell): reached[cell]=true;queue.append(cell)
	return reached

func _path_oracle(path: Array,start: Vector2i,end: Vector2i,tiles: Array,blocked: Dictionary) -> void:
	_check(not path.is_empty() and path.front()==start and path.back()==end,"Recorded path has exact declared endpoints")
	var seen: Dictionary={}
	for index: int in range(path.size()):
		var cell: Vector2i=path[index]
		_check(not seen.has(cell) and not blocked.has(cell) and tiles[cell.y][cell.x]==1,"Path stays simple, on floor and outside every occupied footprint")
		if index>0: _check(absi(cell.x-path[index-1].x)+absi(cell.y-path[index-1].y)==1,"Path uses cardinal connected cells")
		seen[cell]=true

func _capability_guards() -> void:
	var requests: Array=[
		[[],ALL_SIZES],[ALL_KEYS,[]],[["copper/1x1"],ALL_SIZES],[["wood/1x1"],ALL_SIZES],
		[["copper/1x1","copper/1x1"],[Vector2i.ONE]],[[0],[Vector2i.ONE]],
		[ALL_KEYS,[Vector2i(3,1)]],[ALL_KEYS,[[1,1]]],[ALL_KEYS,[Vector2.ONE]],[ALL_KEYS,[Vector2i.ONE,Vector2i.ONE]],
	]
	for request: Array in requests:
		var refusal: Dictionary=V2.generate(81427,1,false,request[0],request[1])
		_check(_failure_result(refusal),"Missing/unknown/duplicate capabilities/sizes fail without a partial floor")
	var minimal: Array[String]=["copper/1x1","copper/2x1","copper/1x2","copper/2x2"]
	var a: Dictionary=V2.generate(81427,1,false,minimal,ALL_SIZES)
	var b: Dictionary=V2.generate(81427,1,false,ALL_KEYS,ALL_SIZES)
	_check(_success_result(a) and _success_result(b),"Exact required capacity set and known extra capacities are both explicit valid requests")
	if _success_result(a) and _success_result(b):
		_check(a.data.ores==b.data.ores and a.data.enemies==b.data.enemies and a.data.chests==b.data.chests and a.data.tiles==b.data.tiles and a.digest!=b.digest,"Unused known capacities do not perturb placement but DO change the declared generation identity")
	var one: Dictionary=V2.generate(81427,1,false,["copper/1x1"],[Vector2i.ONE])
	_check(_success_result(one),"Explicit1x1-only request works without pretending that large art exists")
	if _success_result(one):
		for ore: Dictionary in one.data.ores: _check(ore.tile_size==Vector2i.ONE,"1x1 subset never introduces an undeclared large variant")

func _mutations() -> void:
	if not _check(not sample.is_empty() and not boss_sample.is_empty(),"Mutation corpus requires ordinary and guardian baselines"): return
	for size: Vector2i in [Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]:
		var ordinal: int=-1
		for index: int in range(sample.ores.size()):
			if sample.ores[index].tile_size==size: ordinal=index;break
		if not _check(ordinal>=0,"Each rectangular/large mutation has an actual source footprint"): continue
		var broken: Dictionary=sample.duplicate(true)
		broken.ores[ordinal].tile_origin=Vector2i.ZERO;_recenter(broken.ores[ordinal]);_reject(broken,"Entire "+str(size)+" footprint on wall with consistent center")
		broken=sample.duplicate(true)
		broken.ores[ordinal].tile_origin=Vector2i(sample.ores[0].tile_origin)-size+Vector2i.ONE;_recenter(broken.ores[ordinal])
		_check(Rect2i(broken.ores[ordinal].tile_origin,size).has_point(sample.ores[0].tile_origin),"Mutation overlaps another entity by the FAR cell, not just the origin")
		_reject(broken,"Non-origin-cell overlap "+str(size))
		broken=sample.duplicate(true)
		broken.ores[ordinal].tile_origin=Vector2i(sample.protected_route[floori(float(sample.protected_route.size())*0.5)])-Vector2i(size.x-1,0);_recenter(broken.ores[ordinal]);_reject(broken,"Only part of footprint crosses protected route "+str(size))
		broken=sample.duplicate(true);broken.ores[ordinal].pos+=Vector2(1,0);_reject(broken,"Draw/logical center diverges "+str(size))
		broken=sample.duplicate(true);broken.ores[ordinal].tile_size=Vector2i(3,1);_recenter(broken.ores[ordinal]);_reject(broken,"Unsupported footprint never falls back "+str(size))
		broken=sample.duplicate(true);broken.ores[ordinal].access_cell=broken.ores[ordinal].tile_origin;_reject(broken,"Access lies inside occupied footprint "+str(size))
	var edits: Array=[{"placement_policy_id":"another_policy"},{"generator_version":1},{"generator_version":2.0},{"terrain_generator_version":2},{"terrain_source_sha256":"0".repeat(64)},{"protected_route":[]},{"protected_cells":[]}]
	for edit: Dictionary in edits:
		var broken: Dictionary=sample.duplicate(true);broken.merge(edit,true);_reject(broken,"Invalid identity/route declaration "+str(edit.keys()))
	var broken: Dictionary=sample.duplicate(true);broken.ores[0].id="ore:1:1:false:0";_reject(broken,"Cannot smuggle a V1 persistence ID into V2")
	broken=sample.duplicate(true);broken.ores[0].cell=broken.ores[0].tile_origin;_reject(broken,"Cannot masquerade multi-cell geometry as V1 cell data")
	broken=sample.duplicate(true);broken.capability_keys.remove_at(broken.capability_keys.find("copper/1x1"));_reject(broken,"Used variant capacity removed")
	broken=sample.duplicate(true);broken.requested_sizes.reverse();_reject(broken,"Stored size declaration must be canonical even though INPUT set permutations are accepted")
	broken=boss_sample.duplicate(true)
	for index: int in range(broken.enemies.size()):
		if broken.enemies[index].kind=="guardian": broken.enemies.remove_at(index);break
	_reject(broken,"Mandatory guardian removed")
	broken=sample.duplicate(true);broken.chests.pop_back();_reject(broken,"Mandatory chest removed")
	broken=sample.duplicate(true);broken.ores[0].hp+=1;_reject(broken,"Required mineral HP changed")
	broken=sample.duplicate(true);broken.tiles[0][0]=0.0;_reject(broken,"Native integer terrain type changed without changing numeric value")
	broken=sample.duplicate(true);broken.ores[0].tile_origin=Vector2i(2147483647,1);_recenter(broken.ores[0]);_reject(broken,"Rect2i endpoint overflow cannot bypass bounds")

func _bounded_dense_failure() -> Dictionary:
	# Same V1 terrain as preserved reference home_endless_million (world81427,
	# day1 -> input82424). The dense all2x2 request exhausts this fixed greedy
	# policy. No random search, terrain regeneration, shrink or partial success.
	var dense: Dictionary=V2.generate(82424,1000000,true,ALL_KEYS,[Vector2i(2,2)])
	var expected_refusal: bool=_failure_result(dense) and dense.reason_code=="required_placement_does_not_fit"
	_check(expected_refusal,"Dense mandatory content refuses atomically with NO partial floor")
	var again: Dictionary=V2.generate(82424,1000000,true,ALL_KEYS,[Vector2i(2,2)])
	_check(_failure_result(again) and again==dense,"Refusal itself is deterministic and bounded")
	var bounded_details: bool=expected_refusal and typeof(dense.details.get("attempts"))==TYPE_INT and typeof(dense.details.get("candidate_count"))==TYPE_INT and dense.details.attempts>0 and dense.details.candidate_count>0
	if _check(bounded_details,"Dense refusal contains actual finite-search diagnostics before they are read"):
		var terrain: Dictionary=V1.generate(82424,1000000,true)
		_check(int(dense.details.attempts)<=int(dense.details.candidate_count)*(terrain.ores.size()+terrain.chests.size()+terrain.enemies.size()),"Even dense refusal has a finite one-pass-per-entity candidate bound")
	return {"seed":"82424","floor":1000000,"attempted_worlds":1,"reason":dense.get("reason_code",""),"details":dense.get("details",{}),"partial_data_returned":dense.get("data") is Dictionary and not dense.data.is_empty(),"expected_refusal":expected_refusal,"diagnostics_valid":bounded_details}

func _success_result(result: Dictionary) -> bool:
	# A script error may yield {}; never read a successful payload on that basis.
	return typeof(result.get("valid"))==TYPE_BOOL and result.valid and result.get("reason_code")=="" and result.get("data") is Dictionary and not result.data.is_empty() and result.get("digest") is String and result.digest.length()==64 and typeof(result.get("placement_attempts"))==TYPE_INT and result.placement_attempts>0 and typeof(result.get("candidate_count"))==TYPE_INT and result.candidate_count>0

func _failure_result(result: Dictionary) -> bool:
	return typeof(result.get("valid"))==TYPE_BOOL and not result.valid and result.get("reason_code") is String and not result.reason_code.is_empty() and result.get("details") is Dictionary and result.get("data") is Dictionary and result.data.is_empty() and result.get("digest")==""

func _recenter(entry: Dictionary) -> void: entry.pos=Vector2(entry.tile_origin)*32.0+Vector2(entry.tile_size)*16.0
func _reject(data: Dictionary,label: String) -> void: _check(not V2.validate_floor(data),"Mutation rejected: "+label)
func _sha(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/generation/dungeon_generator_v2.gd","res://tests/test_dungeon_v2_generation.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/dungeon_generator.gd","res://scripts/dungeon_persistence.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/main.gd","res://scripts/production_kit_catalog.gd","res://assets/art/kit_v1/manifest.json","res://assets/art/action_v6/mining_publication.json","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	return result
func _check(ok: bool,message: String) -> bool:
	checks+=1
	if not ok: failures.append(message);push_error(message)
	return ok
