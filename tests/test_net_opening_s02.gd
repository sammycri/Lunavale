extends SceneTree
## Pure authored opening contract only. No Main, Game, PNG, input, AI or capture.
const Opening = preload("res://scripts/review/net_opening_s01.gd")
const FREEZE := "res://docs/evidence/e1_net_s_opening_contract_20261030/source_freeze02.json"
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
	var profile: Dictionary = Opening.capture("down",0)
	check(profile == {"id":"net.S.starter.opening01","revision":1,"view":"down","tier":0},"Explicit own versioned S/starter polygon profile")
	check(Opening.valid_profile(profile),"Fresh canonical profile valid")
	for heading: String in ["down_right","right","down_left","left","up_left","up","up_right",""]:
		check(Opening.capture(heading,0).is_empty(),"Other directions remain unsupported: " + heading)
	for tier: Variant in [-1,1,2,3,4,0.0,false,null,"0"]:
		check(Opening.capture("down",tier).is_empty(),"Only integer starter0 captures: " + str(tier))
	for view: Variant in [null,0,true,[],{},&"down"]:
		check(Opening.capture(view,0).is_empty(),"Only String view accepted")
	var bad_profiles: Array = [null,0,[],{},false]
	for field: String in ["id","revision","view","tier"]:
		var missing: Dictionary = profile.duplicate(true);missing.erase(field);bad_profiles.append(missing)
	for patch: Dictionary in [{"id":"net.E.starter.opening00"},{"revision":2},{"revision":1.0},{"revision":true},{"view":"left"},{"tier":0.0},{"tier":false},{"extra":1}]:
		var wrong: Dictionary = profile.duplicate(true);wrong.merge(patch,true);bad_profiles.append(wrong)
	for malformed: Variant in bad_profiles:
		check(not Opening.valid_profile(malformed),"Malformed/partial/foreign profile rejected")
		var evaluated: Dictionary = Opening.evaluate(malformed,Vector2.ZERO,Vector2.ZERO)
		check(not evaluated.valid and not evaluated.hit and evaluated.reason_code == "unsupported_profile","Selected invalid profile cannot fall back to E or old68/12")
	profile.id = "mutated"
	check(Opening.valid_profile(Opening.capture("down",0)),"Capture returns a fresh independent dictionary")

func _geometry() -> void:
	var profile: Dictionary=Opening.capture("down",0)
	var actors: Array[Vector2]=[Vector2.ZERO,Vector2(.25,-.375),Vector2(-123.125,-456.875),Vector2(640.25,544.375),Vector2(-4000,4000)]
	var face_indices: Array[int]=[0,3,6,9]
	var normals: Array[Vector2]=[Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
	for actor: Vector2 in actors:
		var volume: Dictionary=Opening.opening(profile,actor)
		var center: Vector2=actor+(Vector2(34,85)-Vector2(32,60))*(47.0/56.0)
		check(volume.valid and volume.center==center and volume.polygon.size()==12,"World F32 center and12 own south vertices")
		var at_center: Dictionary=Opening.evaluate(profile,actor,center)
		check(at_center.valid and at_center.hit and at_center.inside_polygon and at_center.polygon_distance_squared==0 and at_center.distance_squared==0,"Authored center lies inside flattened convex mouth")
		check(volume.insect_radius==3 and volume.closed_limit_squared==9,"Only logical insect3 expands polygon")
		for face: int in range(4):
			var index: int=face_indices[face]
			var a: Vector2=volume.polygon[index]
			var b: Vector2=volume.polygon[(index+1)%12]
			var midpoint: Vector2=(a+b)*.5
			var on: Dictionary=Opening.evaluate(profile,actor,midpoint)
			check(on.valid and on.hit and on.inside_polygon and on.polygon_distance_squared==0,"Closed straight polygon face included; authoritative distance to polygon is zero")
			rows.append({"kind":"closed_face_carriers","actor":actor,"face":face,"a":a,"b":b,"midpoint_F32":midpoint,"actual":on})
			for radius: float in [3.0-1.0/64.0,3.0,3.0+1.0/64.0]:
				var target: Vector2=midpoint+normals[face]*radius
				var actual: Dictionary=Opening.evaluate(profile,actor,target)
				check(actual.valid and not actual.inside_polygon and actual.hit==(radius<=3),"Four analytic face distances3 closed and bracketsÃ‚Â±1/64")
				check(absf(actual.polygon_distance_squared-radius*radius)<.000000001,"Analytic scalar face distance preserved")
				rows.append({"kind":"face_bracket","actor":actor,"face":face,"target":target,"radius":radius,"actual":actual})
		# These vectors lie strictly inside the respective vertex outward normal cones.
		for corner: Dictionary in [{"index":0,"normal":Vector2(-.25,-1).normalized()},{"index":2,"normal":Vector2(.5,-1).normalized()},{"index":5,"normal":Vector2(.5,1).normalized()},{"index":8,"normal":Vector2(-.5,1).normalized()}]:
			var vertex: Vector2=volume.polygon[int(corner.index)]
			for radius: float in [3.0-1.0/64.0,3.0+1.0/64.0]:
				var target: Vector2=vertex+Vector2(corner.normal)*radius
				var actual: Dictionary=Opening.evaluate(profile,actor,target)
				var dx: float=float(target.x)-float(vertex.x)
				var dy: float=float(target.y)-float(vertex.y)
				check(actual.valid and actual.hit==(radius<3),"Rounded corner brackets remain distinct under actual F32 target quantization")
				check(absf(actual.polygon_distance_squared-(dx*dx+dy*dy))<.000000001,"Vertex normal-cone distance uses endpoint, not infinite line/AABB")
				rows.append({"kind":"corner_bracket","actor":actor,"vertex":vertex,"target":target,"requested_radius":radius,"actual":actual})
		for edge_index: int in [1,7]:
			var a: Vector2=volume.polygon[edge_index]
			var b: Vector2=volume.polygon[(edge_index+1)%12]
			var midpoint: Vector2=(a+b)*.5
			var outward: Vector2=Vector2(float(b.y)-float(a.y),float(a.x)-float(b.x)).normalized()
			for radius: float in [3.0-1.0/64.0,3.0+1.0/64.0]:
				var target: Vector2=midpoint+outward*radius
				var actual: Dictionary=Opening.evaluate(profile,actor,target)
				check(actual.valid and actual.hit==(radius<3),"Oblique finite-segment brackets distinct without an admission epsilon")
				rows.append({"kind":"oblique_edge_bracket","actor":actor,"edge":edge_index,"target":target,"requested_radius":radius,"actual":actual})
		# Expanded AABB is only an envelope; its corner is farther than3 from polygon.
		var left: Vector2=volume.polygon[9]
		var top: Vector2=volume.polygon[0]
		var outside_corner: Vector2=Vector2(left.x-3,top.y-3)
		check(not Opening.evaluate(profile,actor,outside_corner).hit,"Expanded AABB corner is correctly a MISS")
	for actor: Vector2 in [Vector2(-4096,-4096),Vector2(4096,4096)]:
		check(Opening.opening(profile,actor).valid,"Declared map actor boundary accepted without astronomical-domain claim")
	check(not Opening.opening(profile,Vector2(4096.015625,0)).valid,"Actor beyond declared4096 map domain rejected")
	check(not Opening.evaluate(profile,Vector2.ZERO,Vector2(0,-4096.015625)).valid,"Insect beyond declared domain rejected")

func _invalid_inputs() -> void:
	var profile: Dictionary = Opening.capture("down",0)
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
	for patch: Dictionary in [{"id":""},{"id":0},{"id":"a".repeat(201)},{"position":Vector2i.ZERO},{"position":Vector2(4097,0)},{"position":Vector2(INF,0)},{"position":Vector2(NAN,0)},{"LOS":1},{"removed":0},{"object":RefCounted.new()}]:
		var wrong: Dictionary = baseline.duplicate(true);wrong.merge(patch,true);bad_candidates.append(wrong)
	for malformed: Variant in bad_candidates:
		var actual: Dictionary = Opening.choose(profile,Vector2.ZERO,[_candidate("valid_first",center),malformed])
		check(not actual.valid,"Malformed second row invalidates entire batch, never partial selection")
	check(not Opening.choose(profile,Vector2.ZERO,[baseline,baseline.duplicate(true)]).valid,"Duplicate IDs rejected before any selection")
	check(not Opening.choose({},Vector2.ZERO,[]).valid,"Invalid selected profile cannot produce an empty success")
	for flags: Dictionary in [{"LOS":false,"removed":false},{"LOS":true,"removed":true}]:
		var outside: Dictionary=_candidate("outside_domain",Vector2(4097,0),bool(flags.LOS),bool(flags.removed))
		check(not Opening.choose(profile,Vector2.ZERO,[_candidate("valid",center),outside]).valid,"Whole snapshot domain checked even for blocked/removed rows")

func _candidate(id: String,position: Vector2,LOS: bool=true,removed: bool=false) -> Dictionary:
	return {"id":id,"position":position,"LOS":LOS,"removed":removed}

func _selection() -> void:
	var profile: Dictionary = Opening.capture("down",0)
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
	var inverse_rank: Array = [_candidate("near_feet",center-Vector2(0,6)),_candidate("near_mouth",center-Vector2(0,1))]
	check(Vector2(inverse_rank[0].position).distance_squared_to(actor)<Vector2(inverse_rank[1].position).distance_squared_to(actor),"Rank-inversion fixture is nearer to feet in first row")
	check(Opening.choose(profile,actor,inverse_rank).id == "near_mouth","Explicit new contract ranks mouth, not legacy foot distance")
	var no_eligible: Dictionary = Opening.choose(profile,actor,[_candidate("dead",center,true,true),_candidate("wall",center,false),_candidate("outside",center+Vector2(14,0))])
	check(no_eligible.valid and not no_eligible.found,"No eligible current bug never falls back to near-feet capture")
	var begun_values: Array = [_candidate("A",center),_candidate("B",center+Vector2(20,0))]
	check(Opening.choose(profile,actor,begun_values).id == "A","First independent snapshot chooses A")
	var contact_values: Array = [_candidate("A",center+Vector2(20,0)),_candidate("B",center)]
	check(Opening.choose(profile,actor,contact_values).id == "B","Later independent current snapshot chooses B; no retained target")

func _mutation() -> void:
	var profile: Dictionary = Opening.capture("down",0)
	var actor := Vector2(0.25,-0.75)
	var center: Vector2 = Opening.opening(profile,actor).center
	var candidate: Dictionary = _candidate("original",center+Vector2(1,0))
	var values: Array = [candidate]
	var result: Dictionary = Opening.choose(profile,actor,values)
	var preserved: Dictionary = result.duplicate(true)
	candidate.id = "mutated";candidate.position = Vector2(999,999);candidate.LOS = false;values.clear();profile.view = "left"
	check(result == preserved and result.id == "original" and result.geometry.insect == center+Vector2(1,0),"Output contains no aliases to input dictionaries, array or profile")
	result.geometry.center = Vector2(1234,5678)
	result.geometry.polygon[0]=Vector2(999,999);result.geometry.polygon.clear()
	var fresh: Dictionary = Opening.evaluate(Opening.capture("down",0),actor,center)
	check(fresh.center == center and fresh.hit and fresh.distance_squared == 0.0 and fresh.polygon.size()==12,"Mutating old result cannot alter static profile or next evaluation")
	var object := RefCounted.new()
	var reference: WeakRef = weakref(object)
	var refused: Dictionary = Opening.choose(Opening.capture("down",0),actor,[{"id":"bad","position":center,"LOS":true,"removed":false,"payload":object}])
	object = null
	check(not refused.valid and reference.get_ref() == null,"RefCounted payload rejected and not retained by helper")

func _old_counterexamples() -> void:
	var profile: Dictionary=Opening.capture("down",0)
	var actor:=Vector2(829.875,544)
	for entry: Dictionary in [{"label":"feet","offset":Vector2.ZERO,"hit":false},{"label":"behind6","offset":Vector2(0,-6),"hit":false},{"label":"side6","offset":Vector2(6,0),"hit":false},{"label":"front6","offset":Vector2(0,6),"hit":false},{"label":"front24","offset":Vector2(0,24),"hit":true},{"label":"front60","offset":Vector2(0,60),"hit":false}]:
		var target: Vector2=actor+Vector2(entry.offset)
		var actual: Dictionary=Opening.evaluate(profile,actor,target)
		check(actual.valid and actual.hit==bool(entry.hit),"Own S approach distance contract "+str(entry.label))
		rows.append({"kind":"authored_S_approach_not_legacy_readback","label":entry.label,"actor":actor,"target":target,"actual":actual,"pixels_used_for_admission":false})

func _finish(status: String) -> void:
	var after: Dictionary = _hashes()
	check(after == before_sources,"Finite sources and normal files unchanged")
	var report: Dictionary = {"schema":"lv_net_S_convex_opening_pure_test01","passed":failures.is_empty() and status=="completed","status":status,"checks":checks,"failures":failures,"rows":rows,"sources_before":before_sources,"sources_after":after,"scope":"Pure own S/starter convex polygon+insect3 and value-only selector. No Main/current insect integration, source optics/fluency/contact or normal gate. Own approach examples are synthetic diagnostics, not old E readbacks.","engine_world_or_Main_instantiated":false,"Game_used":false,"PNG_used":false,"personal_save_accessed":false,"normal_publication":false,"E1_complete":false,"large_coordinate_limit":"Actor/insect finite F32 components limited to[-4096,4096]. No universal huge-map claim."}
	var file := FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file == null: push_error("Cannot write pure report");quit(2);return
	file.store_string(JSON.stringify(_json(report),"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"report":output_root+"/report01.json"}))
	quit(0 if report.passed else 1)

func _json(value: Variant) -> Variant:
	if value is Vector2:return [value.x,value.y]
	if value is Dictionary:
		var result: Dictionary={}
		for key: Variant in value:result[str(key)]=_json(value[key])
		return result
	if value is Array:
		var result: Array=[]
		for item: Variant in value:result.append(_json(item))
		return result
	return value
