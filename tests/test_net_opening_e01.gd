extends SceneTree
## Pure authored opening contract only. No Main, Game, PNG, input, AI or capture.
const Opening = preload("res://scripts/review/net_opening_e01.gd")
const FREEZE := "res://docs/evidence/e1_net_opening_contract_20261030/source_freeze01.json"
var output_root := ""
var checks := 0
var failures: Array[String] = []
var rows: Array[Dictionary] = []
var before_sources: Dictionary = {}

func _initialize() -> void: _run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok: failures.append(label);push_error(label)

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	var freeze: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.pins: result[path] = FileAccess.get_sha256(path)
	result[FREEZE] = FileAccess.get_sha256(FREEZE)
	return result

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty(): output_root=arg.trim_prefix("--evidence-root=")
		else: push_error("Exactly one --evidence-root is required");quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK: quit(2);return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary: quit(2);return
	before_sources = _hashes()
	for path: String in freeze.pins: check(before_sources[path] == str(freeze.pins[path]),"Finite source pin " + path)
	if not failures.is_empty(): _finish("setup_failed");return
	_profiles()
	_geometry()
	_invalid_inputs()
	_selection()
	_mutation()
	_old_counterexamples()
	_finish("completed")

func _profiles() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	check(profile == {"id":"net.E.starter.opening01","revision":1,"view":"right","tier":0},"Explicit independent versioned E/starter profile")
	check(Opening.valid_profile(profile),"Fresh canonical profile valid")
	for heading: String in ["down_right","down","down_left","left","up_left","up","up_right",""]:
		check(Opening.capture(heading,0).is_empty(),"Other directions remain unsupported: " + heading)
	for tier: Variant in [-1,1,2,3,4,0.0,false,null,"0"]:
		check(Opening.capture("right",tier).is_empty(),"Only integer starter0 captures: " + str(tier))
	for view: Variant in [null,0,true,[],{},&"right"]:
		check(Opening.capture(view,0).is_empty(),"Only String view accepted")
	var bad_profiles: Array = [null,0,[],{},false]
	for field: String in ["id","revision","view","tier"]:
		var missing: Dictionary = profile.duplicate(true);missing.erase(field);bad_profiles.append(missing)
	for patch: Dictionary in [{"id":"net.E.starter.opening00"},{"revision":2},{"revision":1.0},{"revision":true},{"view":"left"},{"tier":0.0},{"tier":false},{"extra":1}]:
		var wrong: Dictionary = profile.duplicate(true);wrong.merge(patch,true);bad_profiles.append(wrong)
	for malformed: Variant in bad_profiles:
		check(not Opening.valid_profile(malformed),"Malformed/partial/foreign profile rejected")
		var evaluated: Dictionary = Opening.evaluate(malformed,Vector2.ZERO,Vector2.ZERO)
		check(not evaluated.valid and not evaluated.hit and evaluated.reason_code == "unsupported_profile","Selected invalid profile cannot fall back to old68/12")
	profile.id = "mutated"
	check(Opening.valid_profile(Opening.capture("right",0)),"Capture returns a fresh independent dictionary")

func _geometry() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	var actors: Array[Vector2] = [Vector2.ZERO,Vector2(0.25,-0.375),Vector2(-123.125,-456.875),Vector2(640.25,544.375),Vector2(4096.125,2048.25),Vector2(-4096.5,4096.75)]
	var axes: Array[Vector2] = [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]
	for actor: Vector2 in actors:
		var expected_center: Vector2 = actor + Vector2(58.75,-94.0/7.0)
		var volume: Dictionary = Opening.opening(profile,actor)
		check(volume.valid and volume.center == expected_center,"One authoritative F32 world center at " + str(actor))
		check(volume.opening_radius == 10.0 and volume.insect_radius == 3.0 and volume.closed_limit_squared == 169.0,"Authored fixed10+3, no alpha/range padding")
		var at_center: Dictionary = Opening.evaluate(profile,actor,expected_center)
		check(at_center.valid and at_center.hit and at_center.distance_squared == 0.0,"Coincident centers intersect")
		for axis: Vector2 in axes:
			for radius: float in [13.0-1.0/64.0,13.0,13.0+1.0/64.0]:
				var target: Vector2 = expected_center + axis*radius
				var actual: Dictionary = Opening.evaluate(profile,actor,target)
				var dx: float = float(target.x)-float(expected_center.x)
				var dy: float = float(target.y)-float(expected_center.y)
				check(actual.valid and actual.distance_squared == dx*dx+dy*dy,"Distance uses world scalar64 components")
				check(actual.hit == (radius <= 13.0),"Cardinal closed contact13 and bracket±1/64")
				rows.append({"actor":[actor.x,actor.y],"target":[target.x,target.y],"axis":[axis.x,axis.y],"requested_radius":radius,"expected_hit":radius<=13.0,"center_F32":[actual.center.x,actual.center.y],"actual":actual})
		for direction: Vector2 in [Vector2(1,1).normalized(),Vector2(-1,1).normalized(),Vector2(1,-1).normalized(),Vector2(-1,-1).normalized()]:
			for radius: float in [13.0-1.0/64.0,13.0+1.0/64.0]:
				var target: Vector2 = expected_center + direction*radius
				var actual: Dictionary = Opening.evaluate(profile,actor,target)
				check(actual.valid and actual.hit == (radius<13.0),"Diagonal brackets clear F32 world quantization without epsilon")
				rows.append({"actor":[actor.x,actor.y],"target":[target.x,target.y],"requested_radius":radius,"expected_hit":radius<13.0,"center_F32":[actual.center.x,actual.center.y],"actual":actual})
		check(not Opening.evaluate(profile,actor,actor).hit,"Feet/shaft proximity is not net capture authority")
		check(not Opening.evaluate(profile,actor,actor+Vector2(-6,0)).hit,"Near-behind6 is not an exception")
	# Finite extreme inputs follow declared F32 world carriers. This is not a
	# promise that subpixel offsets survive at huge unsupported map coordinates.
	for actor: Vector2 in [Vector2(1048576,-1048576),Vector2(1e20,-1e20)]:
		var volume: Dictionary = Opening.opening(profile,actor)
		check(volume.valid and volume.center.is_finite(),"Finite large world carrier remains explicit")
		check(Opening.evaluate(profile,actor,volume.center).hit,"Large-domain coincident world centers intersect")

func _invalid_inputs() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	for malformed: Variant in [null,0,false,[],{},Vector2i.ZERO,Vector3.ZERO,"(0,0)",RefCounted.new(),Vector2(INF,0),Vector2(0,-INF),Vector2(NAN,0)]:
		var bad_actor: Dictionary = Opening.evaluate(profile,malformed,Vector2.ZERO)
		var bad_target: Dictionary = Opening.evaluate(profile,Vector2.ZERO,malformed)
		check(not bad_actor.valid and not bad_actor.hit,"Wrong/nonfinite actor refuses presentation eligibility")
		check(not bad_target.valid and not bad_target.hit,"Wrong/nonfinite insect refuses eligibility")
	for malformed: Variant in [null,0,{},false,RefCounted.new()]:
		check(not Opening.choose(profile,Vector2.ZERO,malformed).valid,"Selector requires current value array")
	var center: Vector2 = Opening.opening(profile,Vector2.ZERO).center
	var baseline: Dictionary = _candidate("real_shape",center)
	var bad_candidates: Array = [null,0,[],false,RefCounted.new()]
	for field: String in ["id","position","LOS","removed"]:
		var missing: Dictionary = baseline.duplicate(true);missing.erase(field);bad_candidates.append(missing)
	for patch: Dictionary in [{"id":""},{"id":0},{"id":"a".repeat(201)},{"position":Vector2i.ZERO},{"position":Vector2(INF,0)},{"position":Vector2(NAN,0)},{"LOS":1},{"removed":0},{"object":RefCounted.new()}]:
		var wrong: Dictionary = baseline.duplicate(true);wrong.merge(patch,true);bad_candidates.append(wrong)
	for malformed: Variant in bad_candidates:
		var actual: Dictionary = Opening.choose(profile,Vector2.ZERO,[_candidate("valid_first",center),malformed])
		check(not actual.valid,"Malformed second row invalidates entire batch, never partial selection")
	check(not Opening.choose(profile,Vector2.ZERO,[baseline,baseline.duplicate(true)]).valid,"Duplicate IDs rejected before any selection")
	check(not Opening.choose({},Vector2.ZERO,[]).valid,"Invalid selected profile cannot produce an empty success")

func _candidate(id: String,position: Vector2,LOS: bool=true,removed: bool=false) -> Dictionary:
	return {"id":id,"position":position,"LOS":LOS,"removed":removed}

func _selection() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	var actor := Vector2(321.125,-209.375)
	var center: Vector2 = Opening.opening(profile,actor).center
	var none: Dictionary = Opening.choose(profile,actor,[])
	check(none.valid and not none.found and none.index == -1 and none.id == "" and none.distance_squared == -1.0,"Empty current set has no target or stale identity")
	var values: Array = [_candidate("removed",center,true,true),_candidate("blocked",center,false),_candidate("outside",center+Vector2(20,0)),_candidate("first",center+Vector2(10,0)),_candidate("nearest",center+Vector2(3,0)),_candidate("tie_later",center-Vector2(3,0))]
	var snapshot: Array = values.duplicate(true)
	var actual: Dictionary = Opening.choose(profile,actor,values)
	check(actual.valid and actual.found and actual.id == "nearest" and actual.index == 4 and actual.distance_squared == 9.0,"Current LOS/removal/intersection then nearest opening, exact tie keeps declaration order")
	check(values == snapshot,"Selection never mutates current value snapshot")
	var reversed_tie: Array = [_candidate("negative_first",center-Vector2(3,0)),_candidate("positive_second",center+Vector2(3,0))]
	check(Opening.choose(profile,actor,reversed_tie).id == "negative_first","Exact tie follows array order rather than ID lexical order")
	var inverse_rank: Array = [_candidate("near_feet",center-Vector2(10,0)),_candidate("near_mouth",center-Vector2(1,0))]
	check(Vector2(inverse_rank[0].position).distance_squared_to(actor)<Vector2(inverse_rank[1].position).distance_squared_to(actor),"Rank-inversion fixture is nearer to feet in first row")
	check(Opening.choose(profile,actor,inverse_rank).id == "near_mouth","Explicit new contract ranks mouth, not legacy foot distance")
	var no_eligible: Dictionary = Opening.choose(profile,actor,[_candidate("dead",center,true,true),_candidate("wall",center,false),_candidate("outside",center+Vector2(14,0))])
	check(no_eligible.valid and not no_eligible.found,"No eligible current bug never falls back to near-feet capture")
	var begun_values: Array = [_candidate("A",center),_candidate("B",center+Vector2(20,0))]
	check(Opening.choose(profile,actor,begun_values).id == "A","First independent snapshot chooses A")
	var contact_values: Array = [_candidate("A",center+Vector2(20,0)),_candidate("B",center)]
	check(Opening.choose(profile,actor,contact_values).id == "B","Later independent current snapshot chooses B; no retained target")

func _mutation() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	var actor := Vector2(0.25,-0.75)
	var center: Vector2 = Opening.opening(profile,actor).center
	var candidate: Dictionary = _candidate("original",center+Vector2(1,0))
	var values: Array = [candidate]
	var result: Dictionary = Opening.choose(profile,actor,values)
	var preserved: Dictionary = result.duplicate(true)
	candidate.id = "mutated";candidate.position = Vector2(999,999);candidate.LOS = false;values.clear();profile.view = "left"
	check(result == preserved and result.id == "original" and result.geometry.insect == center+Vector2(1,0),"Output contains no aliases to input dictionaries, array or profile")
	result.geometry.center = Vector2(1234,5678)
	var fresh: Dictionary = Opening.evaluate(Opening.capture("right",0),actor,center)
	check(fresh.center == center and fresh.hit and fresh.distance_squared == 0.0,"Mutating old result cannot alter static profile or next evaluation")
	var object := RefCounted.new()
	var reference: WeakRef = weakref(object)
	var refused: Dictionary = Opening.choose(Opening.capture("right",0),actor,[{"id":"bad","position":center,"LOS":true,"removed":false,"payload":object}])
	object = null
	check(not refused.valid and reference.get_ref() == null,"RefCounted payload rejected and not retained by helper")

func _old_counterexamples() -> void:
	var profile: Dictionary = Opening.capture("right",0)
	var actor := Vector2(829.8662109375,544.0)
	var current: Dictionary = {"front24":Vector2(851.2062377929688,543.9360961914062),"front60":Vector2(887.2062377929688,543.9360961914062),"side6":Vector2(827.2062377929688,549.9360961914062),"behind6":Vector2(821.2062377929688,543.9360961914062)}
	for label: String in current:
		var actual: Dictionary = Opening.evaluate(profile,actor,current[label])
		check(actual.valid and not actual.hit and actual.distance_squared>169.0,"Preserved real legacy " + label + " is a counterexample MISS, never mandatory success")
		rows.append({"legacy_counterexample":label,"actor":[actor.x,actor.y],"current_insect":[current[label].x,current[label].y],"center_F32":[actual.center.x,actual.center.y],"actual":actual,"pixels_used_for_admission":false})

func _finish(status: String) -> void:
	var after: Dictionary = _hashes()
	check(after == before_sources,"Finite sources and normal files unchanged")
	var report: Dictionary = {"schema":"lv_net_E_opening_pure_test01","passed":failures.is_empty() and status=="completed","status":status,"checks":checks,"failures":failures,"rows":rows,"sources_before":before_sources,"sources_after":after,"scope":"Pure E/starter profile geometry and value-only selector; no Main/current insect integration, source optical or gameplay gate. Fixed authored opening10/insect3. Existing four legacy observations are counterexample misses.","engine_world_or_Main_instantiated":false,"Game_used":false,"PNG_used":false,"personal_save_accessed":false,"normal_publication":false,"E1_complete":false,"large_coordinate_limit":"F32 world carriers are authoritative. No guarantee that subpixel offsets survive unsupported huge map coordinates."}
	var file := FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file == null: push_error("Cannot write pure report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)
