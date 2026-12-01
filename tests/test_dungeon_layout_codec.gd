extends SceneTree
## Pure codec/dispatch gate. No Game/World/Save4 consumer or personal files.
const Dispatch=preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec=preload("res://scripts/generation/dungeon_layout_codec.gd")
const Frozen=preload("res://scripts/generation/dungeon_generator_v1.gd")
const REFERENCE:="res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const REFERENCE_SHA:="9b34ff5114bd5a48284c35d6a5cfae3d48942bcb54326d10e5652e1521a8177b"
const ALL_KEYS:=["stone/1x1","stone/2x1","stone/1x2","stone/2x2","copper/1x1","copper/2x1","copper/1x2","copper/2x2","iron/1x1","iron/2x1","iron/1x2","iron/2x2","crystal/1x1","crystal/2x1","crystal/1x2","crystal/2x2"]
const ALL_SIZES:=[Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]
var checks:=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var rehashed_refusals:=0
var checksum_refusals:=0
var output_root:=""
var sample_v1: Dictionary={}
var sample_v2: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty(): output_root=argument.trim_prefix("--evidence-root=")
		else: push_error("Only one --evidence-root is supported");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/dungeon_layout_codec_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW bounded test-results directory");quit(1);return
	var before: Dictionary=_hashes()
	var reference: Variant=JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	if not _check(before[REFERENCE]==REFERENCE_SHA and reference is Dictionary and reference.get("cases") is Array and reference.cases.size()==18,"Preserved eighteen-case V1 reference bytes, not a newly generated expectation"):
		_finish(before);return
	_check(before["res://scripts/generation/dungeon_generator_v1.gd"]=="b72173c91403a7e8e37dd96eaaf4932c6853c5a03d9be00d4e88d6575a2abe9d" and before["res://scripts/generation/dungeon_generator_v2.gd"]=="d16e7e6f1a40bb955a186921e43c971a9d8e6b748d51db907976c3253a90799d","Previously validated V1/V2 bytes remain pinned")
	for row: Dictionary in reference.cases: _reference_case(row)
	_v2_cases()
	_seed_and_dispatch_guards()
	_mutations()
	_check(cases.size()==26,"All eighteen V1 references, six V2 configurations and two V1 int64 endpoints ran")
	_finish(before)

func _reference_case(row: Dictionary) -> void:
	var result: Dictionary=Dispatch.generate(1,row.effective_seed,int(row.effective_floor),row.endless)
	if not _check(_good(result),"Dispatch frozen V1: "+row.case_id): return
	_check(JSON.stringify(result.data,"",true,true)==row.canonical_layout_json and result.digest==row.layout_digest,"Entire V1 native layout/digest equals pre-existing reference: "+row.case_id)
	var encoded: Dictionary=Codec.encode(result.spec,int(row.day),row.example_record.resource_hp,row.example_record.removed)
	if not _check(encoded.get("valid",false),"Encode V1 reference with preserved ordinal deltas: "+row.case_id): return
	var decoded: Dictionary=_roundtrip(encoded.envelope,"V1:"+row.case_id)
	if not _good_decoded(decoded): return
	_check(decoded.identity==row.identity and decoded.digest==row.layout_digest,"Literal legacy namespace/digest from effective seed matches preserved reference: "+row.case_id)
	_check(JSON.stringify(decoded.data,"",true,true)==row.canonical_layout_json,"JSON roundtrip restores every V1 native type/value, not string vectors: "+row.case_id)
	_check(_number_maps(decoded.resource_hp,row.example_record.resource_hp) and decoded.removed==row.example_record.removed,"Partial HP and ore/chest/enemy removals retain exact IDs: "+row.case_id)
	var entities: Array[Dictionary]=_entities(decoded.data,int(row.day))
	_check(entities.size()==row.entities.size(),"Preserve complete ordinal roster: "+row.case_id)
	for index: int in range(mini(entities.size(),row.entities.size())):
		var actual: Dictionary=entities[index];var expected: Dictionary=row.entities[index]
		_check(actual.id==expected.id and actual.kind==expected.kind and actual.hp==int(expected.initial_hp) and actual.cell.x==int(expected.cell[0]) and actual.cell.y==int(expected.cell[1]),"Reference binds ordinal to original cell/kind/HP: "+row.case_id+":"+str(index))
	if sample_v1.is_empty(): sample_v1=encoded.envelope.duplicate(true)
	cases.append({"case":row.case_id,"version":1,"identity":decoded.identity,"digest":decoded.digest,"entities":entities.size(),"partial_ids":decoded.resource_hp.keys(),"removed_ids":decoded.removed.keys()})

func _v2_cases() -> void:
	var requests: Array=[
		["82424",1,false,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)]],
		["81427",5,false,["copper/1x1","copper/2x1","iron/1x1","iron/2x1"],[Vector2i.ONE,Vector2i(2,1)]],
		["-81427",8,false,["iron/1x1","iron/1x2","crystal/1x1","crystal/1x2"],[Vector2i.ONE,Vector2i(1,2)]],
		["81427",12,false,ALL_KEYS,ALL_SIZES],
		["9223372036854775807",13,true,ALL_KEYS,ALL_SIZES],
		["-9223372036854775808",100,true,["iron/1x1","crystal/1x1"],[Vector2i.ONE]],
	]
	for index: int in range(requests.size()):
		var request: Array=requests[index]
		var result: Dictionary=Dispatch.generate(2,request[0],int(request[1]),request[2],request[3],request[4])
		if not _check(_good(result),"Legitimate explicit V2 configuration fits: "+str(index)+":"+str(result.get("reason_code"))): continue
		var hp_id: String="ore:3:%d:%s:0"%[result.data.floor_index,str(result.data.endless)]
		var remove_id: String="ore:3:%d:%s:1"%[result.data.floor_index,str(result.data.endless)]
		var encoded: Dictionary=Codec.encode(result.spec,3,{hp_id:int(result.data.ores[0].hp)-1},{remove_id:true})
		if not _check(encoded.get("valid",false),"Encode explicit V2 with one partial and a distinct removed entity"): continue
		var decoded: Dictionary=_roundtrip(encoded.envelope,"V2:"+str(index))
		if not _good_decoded(decoded): continue
		_check(decoded.data==result.data and JSON.stringify(decoded.data,"",true,true)==JSON.stringify(result.data,"",true,true),"Every V2 native value/order/type roundtrips")
		_check(decoded.digest==("lunavale:dungeon:v2:"+JSON.stringify(decoded.data,"",true,true)).sha256_text(),"Independent literal prefix/native digest contract V2")
		_check(decoded.resource_hp=={hp_id:int(result.data.ores[0].hp)-1} and decoded.removed=={remove_id:true},"V2 keeps shared-entity deltas separate from layout identity")
		var reverse_keys: Array=request[3].duplicate();reverse_keys.reverse()
		var reverse_sizes: Array=request[4].duplicate();reverse_sizes.reverse()
		var permuted: Dictionary=Dispatch.generate(2,request[0],int(request[1]),request[2],reverse_keys,reverse_sizes)
		_check(_good(permuted) and permuted.spec==result.spec and permuted.data==result.data and permuted.digest==result.digest,"Dispatcher preserves canonical SET configuration under permutation")
		if sample_v2.is_empty(): sample_v2=encoded.envelope.duplicate(true)
		cases.append({"case":"v2_"+str(index),"version":2,"seed":request[0],"identity":decoded.identity,"digest":decoded.digest,"ores":decoded.data.ores.size(),"sizes":encoded.envelope.spec.requested_sizes})
	for seed_text: String in ["9223372036854775807","-9223372036854775808"]:
		var result: Dictionary=Dispatch.generate(1,seed_text,1,false)
		if not _check(_good(result),"Frozen V1 accepts exact int64 endpoint without JSON double: "+seed_text): continue
		var encoded: Dictionary=Codec.encode(result.spec,1)
		if not _check(encoded.get("valid",false),"Encode int64 V1 endpoint"): continue
		var decoded: Dictionary=_roundtrip(encoded.envelope,"int64:"+seed_text)
		if not _good_decoded(decoded): continue
		_check(decoded.spec.effective_seed==seed_text and decoded.data==result.data,"Exact signed endpoint survives encode/parse/decode")
		cases.append({"case":"v1_int64_"+seed_text,"version":1,"seed":seed_text,"digest":decoded.digest})

func _roundtrip(envelope: Dictionary,label: String) -> Dictionary:
	_check(_json_only(envelope),"Explicit JSON leaves contain no native vector/Variant stringification: "+label)
	var serialized: String=JSON.stringify(envelope,"",true,true)
	var parsed: Variant=JSON.parse_string(serialized)
	var decoded: Dictionary=Codec.decode(parsed)
	if not _check(_good_decoded(decoded),"Actual stringify/parse/decode: "+label+":"+str(decoded.get("reason_code"))): return {}
	_native_types(decoded.data,label)
	return decoded

func _native_types(data: Dictionary,label: String) -> void:
	_check(typeof(data.width)==TYPE_INT and typeof(data.height)==TYPE_INT and typeof(data.floor_index)==TYPE_INT and typeof(data.generator_version)==TYPE_INT and data.spawn is Vector2i and data.exit is Vector2i,"Restore integer dimensions/context and Vector2i spawn/exit: "+label)
	for row: Array in data.tiles:
		for cell: Variant in row: _check(typeof(cell)==TYPE_INT and cell in [0,1],"Restore native integer terrain tile")
	if data.generator_version==1:
		_check(typeof(data.seed)==TYPE_INT,"V1 local seed restores int64 type")
		for ore: Dictionary in data.ores: _check(ore.cell is Vector2i and typeof(ore.hp)==TYPE_INT,"V1 ore retains native cell/int HP")
		for enemy: Dictionary in data.enemies: _check(enemy.cell is Vector2i and typeof(enemy.hp)==TYPE_FLOAT,"V1 enemy retains native cell/float HP")
		for chest: Variant in data.chests: _check(chest is Vector2i,"V1 chest retains original scalar cell representation")
	else:
		_check(typeof(data.terrain_seed)==TYPE_INT and typeof(data.placement_seed)==TYPE_INT and data.input_seed is String,"V2 seed types retain their distinct meanings")
		for size: Variant in data.requested_sizes: _check(size is Vector2i,"V2 size is a native integral vector")
		for group: String in ["ores","chests","enemies"]:
			for entry: Dictionary in data[group]:
				_check(entry.tile_origin is Vector2i and entry.tile_size is Vector2i and entry.access_cell is Vector2i and entry.pos is Vector2 and typeof(entry.hp)==(TYPE_FLOAT if group=="enemies" else TYPE_INT),"V2 origin/area/pos/access and per-family HP native types")
				for cell: Variant in entry.access_path: _check(cell is Vector2i,"V2 path restores integral cells")
		for key: String in ["protected_route","protected_cells"]:
			for cell: Variant in data[key]: _check(cell is Vector2i,"V2 protected routes restore integral cells")

func _seed_and_dispatch_guards() -> void:
	for seed_text: String in ["0","-1","9007199254740993","-9007199254740993","9223372036854775807","-9223372036854775808"]:
		_check(Dispatch.valid_seed64(seed_text) and str(seed_text.to_int())==seed_text,"Literal valid canonical signed64 seed: "+seed_text)
	for seed_text: String in ["","+1","01","-0"," 1","1 ","1.0","1e3","9223372036854775808","-9223372036854775809","١"]:
		_check(not Dispatch.valid_seed64(seed_text) and _empty_dispatch(Dispatch.generate(1,seed_text,1,false)),"Refuse malformed/out-of-range seed without partial floor: "+seed_text)
	for version: int in [0,3,-1]: _check(_empty_dispatch(Dispatch.generate(version,"82424",1,false)),"Unknown generator never falls back to V1")
	_check(_empty_dispatch(Dispatch.generate(1,"82424",1,false,["copper/1x1"],[Vector2i.ONE])),"V1 refuses V2 configuration instead of dropping it")
	_check(_empty_dispatch(Dispatch.generate(2,"82424",1,false)),"V2 cannot infer current catalog capacities")
	_check(_empty_dispatch(Dispatch.generate(2,"82424",1,false,["copper/1x1"],[Vector2i(2,2)])),"Missing requested variant cannot shrink to1x1")
	_check(_empty_dispatch(Dispatch.generate(2,"82424",1,false,["copper/1x1","copper/1x1"],[Vector2i.ONE])),"Duplicate capacities refuse")
	_check(_empty_dispatch(Dispatch.generate(2,"82424",1,false,["copper/1x1"],[Vector2i.ONE,Vector2i.ONE])),"Duplicate sizes refuse")
	_check(_empty_dispatch(Dispatch.generate(1,"82424",13,false)) and _empty_dispatch(Dispatch.generate(1,"82424",0,false)) and _empty_dispatch(Dispatch.generate(2,"82424",1000001,true)),"Persisted floor context is canonical and bounded, not silently clamped")
	_check(not Codec.encode({},1).valid and not Codec.encode({"generator_version":1,"effective_seed":"82424","floor":1,"endless":false},0).valid,"Invalid native spec/day cannot encode a partial envelope")

func _mutations() -> void:
	if not _check(not sample_v1.is_empty() and not sample_v2.is_empty(),"Mutation fixtures come only from successful real codec cases"): return
	var bad: Dictionary=sample_v1.duplicate(true)
	bad.codec_schema="future";_reject(bad,"unknown codec schema")
	bad=sample_v1.duplicate(true);bad.spec.generator_version=3;_reject(bad,"unknown generator version")
	bad=sample_v1.duplicate(true);bad.spec.effective_seed="9223372036854775808";_reject(bad,"overflow seed")
	bad=sample_v1.duplicate(true);bad.spec.effective_seed="0997";_reject(bad,"noncanonical decimal seed")
	bad=sample_v1.duplicate(true);bad.day=1.5;_reject(bad,"fractional day")
	bad=sample_v1.duplicate(true);bad.identity="g2:s997:d1:story:f1";_reject(bad,"namespace version mismatch")
	bad=sample_v1.duplicate(true);bad.native_layout_digest="0".repeat(64);_reject(bad,"native digest mismatch")
	bad=sample_v1.duplicate(true);bad.layout.width=41;_reject(bad,"wrong dimension")
	bad=sample_v1.duplicate(true);bad.layout.spawn=[1.25,1];_reject(bad,"fractional cell")
	bad=sample_v1.duplicate(true);bad.layout.spawn=[2147483648,1];_reject(bad,"out-of-bounds integral cell")
	bad=sample_v1.duplicate(true);bad.layout.tiles[0][0]=1;_reject(bad,"wall changed")
	bad=sample_v1.duplicate(true);bad.layout.extra="ignored?";_reject(bad,"unknown layout field")
	bad=sample_v1.duplicate(true);bad.extra=true;_reject(bad,"unknown envelope field")
	bad=sample_v1.duplicate(true);bad.layout.ores[0].cell="(28, 18)";_reject(bad,"native vector string is not explicit cell JSON")
	# This keeps the same occupied cells/HP/quotas and is accepted structurally
	# by V1, yet changes the meaning of ordinal0/1. A re-hash must NOT admit it.
	var native: Dictionary=Codec.decode(sample_v1).data
	var temporary: Vector2i=native.ores[0].cell;native.ores[0].cell=native.ores[1].cell;native.ores[1].cell=temporary
	_check(Frozen.validate_floor(native),"Ordinal permutation fixture is structurally valid, so structural validation alone would miss it")
	bad=sample_v1.duplicate(true);var saved_cell: Array=bad.layout.ores[0].cell;bad.layout.ores[0].cell=bad.layout.ores[1].cell;bad.layout.ores[1].cell=saved_cell
	_reject(bad,"structurally valid re-hashed ordinal permutation")
	bad=sample_v2.duplicate(true);bad.spec.placement_policy_id="future_policy";_reject(bad,"unknown V2 policy")
	bad=sample_v2.duplicate(true);bad.spec.terrain_source_sha256="0".repeat(64);_reject(bad,"unrecognized frozen terrain")
	bad=sample_v2.duplicate(true);bad.spec.requested_sizes[1]=[3,1];_reject(bad,"unsupported size")
	bad=sample_v2.duplicate(true);bad.spec.requested_sizes[1]=[2.5,2];_reject(bad,"fractional size")
	bad=sample_v2.duplicate(true);bad.spec.capability_keys.reverse();_reject(bad,"noncanonical stored capability order")
	bad=sample_v2.duplicate(true);bad.spec.capability_keys.erase("copper/2x2");_reject(bad,"required capability removed")
	bad=sample_v2.duplicate(true);bad.layout.ores[1].tile_origin[0]+=1;_reject(bad,"large reservation shifted without matching canonical generation")
	bad=sample_v2.duplicate(true);bad.layout.ores[1].tile_size=[1,1];_reject(bad,"large area silently shrunk")
	bad=sample_v2.duplicate(true);bad.layout.ores[1].pos[0]+=0.5;_reject(bad,"raster/logical center mismatch")
	bad=sample_v2.duplicate(true);bad.layout.protected_route.reverse();_reject(bad,"protected access order changed")
	var hp_id: String=sample_v1.resource_hp.keys()[0]
	bad=sample_v1.duplicate(true);bad.resource_hp[hp_id]=2;_reject(bad,"delta cannot restore initial HP")
	bad=sample_v1.duplicate(true);bad.resource_hp[hp_id]=1.5;_reject(bad,"fractional partial HP")
	bad=sample_v1.duplicate(true);bad.resource_hp[hp_id]=0;_reject(bad,"zero belongs in removed, not partial HP")
	bad=sample_v1.duplicate(true);bad.removed[hp_id]=true;_reject(bad,"removed ID also has HP")
	bad=sample_v1.duplicate(true);bad.resource_hp={"chest:1:1:false:0":1};_reject(bad,"partial HP cannot target a chest")
	bad=sample_v1.duplicate(true);bad.resource_hp={"ore:2:1:false:0":1};_reject(bad,"HP from other day")
	bad=sample_v1.duplicate(true);bad.removed={"ore:1:2:false:0":true};_reject(bad,"removal from other floor")
	bad=sample_v1.duplicate(true);bad.removed={"ore:1:1:true:0":true};_reject(bad,"removal from other mode")
	bad=sample_v1.duplicate(true);bad.removed={"ore:1:1:false:999":true};_reject(bad,"unknown ordinal")
	bad=sample_v1.duplicate(true);bad.removed={"ore:1:1:false:1":false};_reject(bad,"removal must be true")
	bad=sample_v1.duplicate(true);bad.payload_sha256="0".repeat(64)
	_check(_empty_codec(Codec.decode(_parse(bad))),"Changed outer hash refuses even though all layout/deltas remain valid");checksum_refusals+=1
	_check(_empty_codec(Codec.decode({})) and _empty_codec(Codec.decode(null)),"Missing envelope has no partial native floor")
	var nonfinite: Dictionary=sample_v1.duplicate(true);nonfinite.layout.spawn[0]=INF
	_check(_empty_codec(Codec.decode(nonfinite)),"Nonfinite coordinate refuses before integer coercion")
	var decoded: Dictionary=Codec.decode(sample_v1)
	var without_deltas: Dictionary=Codec.encode(decoded.spec,int(sample_v1.day))
	_check(without_deltas.valid and without_deltas.envelope.native_layout_digest==sample_v1.native_layout_digest and without_deltas.envelope.payload_sha256!=sample_v1.payload_sha256,"Deltas affect envelope integrity, never immutable layout digest")

func _reject(envelope: Dictionary,label: String) -> void:
	# Independent literal hash, not Codec._hash. Corruption is not refused only
	# because an attacker forgot to update the checksum.
	envelope.erase("payload_sha256")
	envelope["payload_sha256"]=("lunavale:dungeon:layout-envelope:1:"+JSON.stringify(envelope,"",true,true)).sha256_text()
	_check(_empty_codec(Codec.decode(_parse(envelope))),"Re-hashed corruption refuses without partial data: "+label)
	rehashed_refusals+=1
func _parse(value: Dictionary) -> Variant: return JSON.parse_string(JSON.stringify(value,"",true,true))
func _good(value: Dictionary) -> bool: return value.get("valid")==true and value.get("data") is Dictionary and not value.data.is_empty() and value.get("spec") is Dictionary and not value.spec.is_empty() and value.get("digest") is String and value.digest.length()==64
func _good_decoded(value: Dictionary) -> bool: return _good(value) and value.get("identity") is String and value.get("resource_hp") is Dictionary and value.get("removed") is Dictionary
func _empty_dispatch(value: Dictionary) -> bool: return value.get("valid")==false and value.get("reason_code") is String and not value.reason_code.is_empty() and value.get("data")=={} and value.get("spec")=={} and value.get("digest")==""
func _empty_codec(value: Dictionary) -> bool: return _empty_dispatch(value) and value.get("resource_hp")=={} and value.get("removed")=={} and value.get("identity")==""
func _number_maps(actual: Dictionary,expected: Dictionary) -> bool:
	if actual.size()!=expected.size(): return false
	for key: String in actual:
		if not expected.has(key) or typeof(actual[key])!=TYPE_INT or float(actual[key])!=float(expected[key]): return false
	return true
func _entities(data: Dictionary,day: int) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	for group: String in ["ores","chests","enemies"]:
		var family: String="ore" if group=="ores" else "chest" if group=="chests" else "enemy"
		for index: int in range(data[group].size()):
			var entry: Variant=data[group][index]
			result.append({"id":"%s:%d:%d:%s:%d"%[family,day,data.floor_index,str(data.endless),index],"kind":"chest" if group=="chests" else entry.kind,"hp":1 if group=="chests" else int(entry.hp),"cell":entry if group=="chests" else entry.cell})
	return result
func _json_only(value: Variant) -> bool:
	if typeof(value) in [TYPE_BOOL,TYPE_STRING]: return true
	if typeof(value) in [TYPE_INT,TYPE_FLOAT]: return is_finite(float(value))
	if value is Array:
		for child: Variant in value:
			if not _json_only(child): return false
		return true
	if value is Dictionary:
		for key: Variant in value:
			if not key is String or not _json_only(value[key]): return false
		return true
	return false
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/generation/dungeon_generator_dispatch.gd","res://scripts/generation/dungeon_layout_codec.gd","res://tests/test_dungeon_layout_codec.gd",REFERENCE,"res://scripts/dungeon_generator.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/generation/dungeon_generator_v2.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/dungeon_persistence.gd","res://scripts/main.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	return result
func _finish(before: Dictionary) -> void:
	var after: Dictionary=_hashes();_check(before==after,"Codec/test and all existing consumers/sources/pointer remain unchanged during run")
	var report: Dictionary={"checks":checks,"failures":failures,"logic_passed":failures.is_empty(),"cases":cases,"case_count":cases.size(),"rehashed_refusals":rehashed_refusals,"checksum_refusals":checksum_refusals,"reference_path":REFERENCE,"reference_sha256":REFERENCE_SHA,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Pure verified-regenerating JSON codec/dispatcher only.18preserved V1 reference layouts/IDs/HP/removals,6V2configs and2V1int64 endpoints. Decode compares every JSON leaf with canonical regeneration before returning exact native types; this is NOT arbitrary authored-layout replay. Effective seed is supplied; no Game world_seed+day bridge, actual save migration/load, World/Main consumer, art/capacity approval, publication or Full05 coverage is certified. No existing save file or production source is written."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write new codec report")
	print("%s: %d checks; %d cases; %d rehashed refusals; %d bad-checksum refusal; %d failures"%["PASS_LAYOUT_CODEC" if failures.is_empty() else "FAIL",checks,cases.size(),rehashed_refusals,checksum_refusals,failures.size()])
	quit(0 if failures.is_empty() else 1)
