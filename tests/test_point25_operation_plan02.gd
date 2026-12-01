extends SceneTree
## DATA only. No normal action/consumer, image, rig, save or live gameplay.
const Plan=preload("res://scripts/review/point25_operation_plan02.gd")
const Legacy=preload("res://scripts/review/point25_operation_plan01.gd")
const FREEZE="res://docs/evidence/e1_point25_selection_proposal_20261030/source_freeze02.json"
const NAMES=["right","down_right","down","down_left","left","up_left","up","up_right"]
const SIGNS=[Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]
var checks:=0
var failures: Array[String]=[]
var output:=""
var before: Dictionary={}
var expected_pins: Dictionary={}
var cases:=0
var legacy_valid_cases:=0
var legacy_recovered_cases:=0
var pointers:=0
var refused_effects:=0
var tier_cases:=0
var min_distance:=INF
var max_distance:=0.0
var transitions: Array[Dictionary]=[]
var observed_relative_cells: Dictionary={}

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok
func _request(origin: Vector2,view: String="right") -> Dictionary:
	return {"input_schema":Plan.INPUT_SCHEMA,"origin":origin,"view":view,"region":"review_open_floor","family":"pickaxe","tier":0,"sequence":17}
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in expected_pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func _oracle(origin: Vector2,index: int) -> Dictionary:
	# Independent direct-world scalar oracle; module selects by bounded local
	# remainders. No Plan._axis/_offset/_geometry/Grid call in this oracle.
	var sign: Vector2i=SIGNS[index]
	var norm: float=sqrt(float(sign.x*sign.x+sign.y*sign.y))
	var ux: float=25.0*float(sign.x)/norm
	var uy: float=25.0*float(sign.y)/norm
	var px: float=float(origin.x)+ux
	var py: float=float(origin.y)+uy
	var cell:=Vector2i(floori(px/32.0),floori(py/32.0))
	var fx: float=px
	var fy: float=py
	if fx<float(cell.x)*32.0+6.0:fx=float(cell.x)*32.0+6.0
	elif fx>float(cell.x)*32.0+26.0:fx=float(cell.x)*32.0+26.0
	if fy<float(cell.y)*32.0+6.0:fy=float(cell.y)*32.0+6.0
	elif fy>float(cell.y)*32.0+26.0:fy=float(cell.y)*32.0+26.0
	return {"cell":cell,"ux":ux,"uy":uy,"px":px,"py":py,"fx":fx,"fy":fy,"dx":fx-float(origin.x),"dy":fy-float(origin.y)}


func _differential(plan: Dictionary,request: Dictionary,label: String) -> void:
	var legacy: Dictionary=Legacy.capture(request)
	if legacy.get("valid",false):
		var normalized: Dictionary=legacy.duplicate(true)
		normalized["schema"]=Plan.SCHEMA;normalized["revision"]=Plan.REVISION
		normalized["visual_plan"].erase("point_local_x")
		normalized["visual_plan"].erase("point_local_y")
		check(normalized==plan,"Every remaining field literal to valid predecessor01 "+label)
		legacy_valid_cases+=1
	else:
		check(legacy.get("reason_code","")=="internal_geometry_representation","Only diagnosed predecessor numerical refusal recovered "+label)
		legacy_recovered_cases+=1

func _check_plan(request: Dictionary,label: String) -> Dictionary:
	var original: Dictionary=request.duplicate(true)
	var plan: Dictionary=Plan.capture(request)
	if not check(plan.get("valid",false),"Valid DATA plan "+label):return {}
	_differential(plan,request,label)
	check(Plan.validate(plan,request) and Plan.capture(request)==plan and Plan.snapshot(plan,request)==plan,"Deterministic authenticated capture/snapshot "+label)
	var visual: Dictionary=plan["visual_plan"]
	var index: int=NAMES.find(visual["view"])
	var origin: Vector2=request["origin"]
	var expected: Dictionary=_oracle(origin,index)
	check(visual["cell"]==expected["cell"] and visual["origin"]==origin,"Direct scalar cell oracle "+label)
	check(visual["offset_x"]==expected["ux"] and visual["offset_y"]==expected["uy"] and visual["point_x"]==expected["px"] and visual["point_y"]==expected["py"],"Canonical normalized scalar25point "+label)
	check(visual["focus_x"]==expected["fx"] and visual["focus_y"]==expected["fy"] and visual["effort_x"]==expected["dx"] and visual["effort_y"]==expected["dy"],"Clamp P, never clamp origin "+label)
	var distance: float=sqrt(float(expected["dx"])*float(expected["dx"])+float(expected["dy"])*float(expected["dy"]))
	var low: float=19.0 if index%2==0 else 25.0-6.0*sqrt(2.0)
	var high: float=sqrt(997.0) if index%2==0 else 25.0+6.0*sqrt(2.0)
	check(visual["distance"]==distance and distance>=low and distance<=high,"Strict declared envelope, no epsilon admission "+label)
	var sector: int=posmod(roundi(atan2(float(expected["dy"]),float(expected["dx"]))/(PI/4.0)),8)
	check(sector==index and visual["sector"]==index and distance>0.0,"Nonzero same-sector8 effort "+label)
	check(visual["point_projected"]==Vector2(expected["px"],expected["py"]) and visual["focus_projected"]==Vector2(expected["fx"],expected["fy"]) and visual["effort_projected"]==Vector2(expected["dx"],expected["dy"]) and visual["projections_representation_only"],"Vector2 projections are representation only "+label)
	var relative: Vector2i=Vector2i(visual["cell"])-Vector2i(visual["origin_cell"])
	check(absi(relative.x)<=1 and absi(relative.y)<=1,"Self or neighbour, no old diagonal promise "+label)
	observed_relative_cells[str(relative)]=true
	if not request.has("pointer_world"):
		check(plan["effect_selection"]["accepted"] and plan["effect_selection"]["cell"]==visual["cell"] and not plan["pointer_request"]["present"] and visual["view"]==request["view"],"Directional effect selection uses actual point cell "+label)
	check(plan["data_only"] and not plan["gameplay_authority"] and not plan["publication"] and request==original,"No gameplay permission/publication/input mutation "+label)
	min_distance=minf(min_distance,distance);max_distance=maxf(max_distance,distance);cases+=1
	return plan

func _domain() -> void:
	var locals: Array[Vector2]=[Vector2.ZERO,Vector2(.125,.125),Vector2(6,6),Vector2(7,7),Vector2(16,16),Vector2(25,25),Vector2(26,26),Vector2(31.875,31.875),Vector2(.125,31.875),Vector2(31.875,.125),Vector2(0,16),Vector2(16,0),Vector2(14.322330475,14.322330475),Vector2(17.677669525,17.677669525)]
	for base: Vector2i in [Vector2i(-1,-1),Vector2i.ZERO]:
		for local: Vector2 in locals:
			var origin:=Vector2(base)*32.0+local
			for index: int in range(8):
				var request: Dictionary=_request(origin,NAMES[index])
				var plan: Dictionary=_check_plan(request,str([origin,index]))
				if plan.is_empty():return
				for tier: int in [1,2,3]:
					var changed: Dictionary=request.duplicate(true);changed["tier"]=tier
					var other: Dictionary=Plan.capture(changed)
					check(other.get("valid",false) and other["visual_plan"]==plan["visual_plan"] and other["pointer_request"]==plan["pointer_request"] and other["effect_selection"]==plan["effect_selection"] and other["captured_input"]["tier"]==tier,"Tier provenance only "+str([origin,index,tier]))
					tier_cases+=1
				var extras: Dictionary=request.duplicate(true)
				extras["occupant"]={"id":"ore","alpha":[1,0],"footprint":[2,2],"kind":"copper"}
				check(Plan.capture(extras)==plan,"Occupancy/art/ID extras do not enter geometry or snapshot "+str([origin,index]))
	for origin: Vector2 in [Vector2(-4096,-4096),Vector2(4096,4096),Vector2(-4096,4096),Vector2(4096,-4096),Vector2(1600,1088),Vector2(1280,832),Vector2(1024,704)]:
		for index: int in range(8):_check_plan(_request(origin,NAMES[index]),"bounded map/domain edge "+str([origin,index]))
	check(observed_relative_cells.has("(0, 0)") and observed_relative_cells.size()==9,"Domain includes own and all eight relative cells")
	var own: Dictionary=_check_plan(_request(Vector2.ZERO,"down_right"),"own tile nonzero focus")
	check(not own.is_empty() and own["visual_plan"]["cell"]==Vector2i.ZERO and own["visual_plan"]["focus_x"]==25.0/sqrt(2.0) and own["visual_plan"]["focus_y"]==25.0/sqrt(2.0),"Own cell uses P inside interior, not feet at origin")

func _next_f32(value: float,up: bool) -> float:
	var bytes:=PackedByteArray();bytes.resize(4);bytes.encode_float(0,value)
	var bits: int=bytes.decode_u32(0)
	if value==0.0:bits=1 if up else 2147483649
	elif (value>0.0)==up:bits+=1
	else:bits-=1
	bytes.encode_u32(0,bits)
	return bytes.decode_float(0)

func _boundaries() -> void:
	for value: float in [-32.0,-25.0,-7.0,0.0,7.0,25.0,32.0]:
		for x: float in [_next_f32(value,false),value,_next_f32(value,true)]:
			for index: int in [0,2,4,6]:
				var request: Dictionary=_request(Vector2(x,x),NAMES[index])
				var plan: Dictionary=_check_plan(request,"F32 neighbour "+str([value,x,index]))
				if not plan.is_empty():transitions.append({"origin":request["origin"],"view":request["view"],"cell":plan["visual_plan"]["cell"],"point_x":plan["visual_plan"]["point_x"],"point_y":plan["visual_plan"]["point_y"]})
	var boundary: float=float(Vector2(32.0-25.0/sqrt(2.0),0).x)
	for value: float in [_next_f32(boundary,false),boundary,_next_f32(boundary,true)]:
		for index: int in [1,3,5,7]:_check_plan(_request(Vector2(value,value),NAMES[index]),"diagonal F32 boundary "+str([value,index]))
	var lower: Dictionary=Plan.capture(_request(Vector2(_next_f32(7.0,false),0),"right"))
	var exact: Dictionary=Plan.capture(_request(Vector2(7,0),"right"))
	check(lower.get("valid",false) and exact.get("valid",false) and lower["visual_plan"]["cell"]==Vector2i.ZERO and exact["visual_plan"]["cell"]==Vector2i(1,0),"Exact half-open P32 boundary changes cell once")

func _pointer_cases() -> void:
	for origin: Vector2 in [Vector2.ZERO,Vector2(16,16),Vector2(31.875,.125),Vector2(-.125,-31.875)]:
		var current:=Vector2i(floori(origin.x/32.0),floori(origin.y/32.0))
		for cy: int in range(-2,3):
			for cx: int in range(-2,3):
				var target: Vector2i=current+Vector2i(cx,cy)
				var request: Dictionary=_request(origin,"up")
				request["pointer_world"]=Vector2(target)*32.0+Vector2(16,16)
				var plan: Dictionary=_check_plan(request,"pointer "+str([origin,target]))
				if plan.is_empty():return
				var witnesses: Array=[]
				var winner: int=-1
				var best_dot: float=-INF
				for index: int in range(8):
					var candidate: Dictionary=_oracle(origin,index)
					if candidate["cell"]!=target:continue
					witnesses.append(str(NAMES[index]))
					var dot: float=(float(candidate["ux"])/25.0)*(float(target.x)*32.0+16.0-float(origin.x))+(float(candidate["uy"])/25.0)*(float(target.y)*32.0+16.0-float(origin.y))
					if winner<0 or dot>best_dot:winner=index;best_dot=dot
				check(plan["pointer_request"]["requested_cell"]==target and plan["pointer_request"]["witness_views"]==witnesses,"Independent pointer cell witnesses "+str([origin,target]))
				var provenance: Dictionary=request.duplicate(true)
				provenance["region"]="other_review_context";provenance["tier"]=3;provenance["sequence"]=91
				provenance["occupant"]={"id":"other_ore","alpha":[0,1],"footprint":[1,2]}
				var provenance_plan: Dictionary=Plan.capture(provenance)
				check(provenance_plan.get("valid",false) and provenance_plan["visual_plan"]==plan["visual_plan"] and provenance_plan["effect_selection"]==plan["effect_selection"] and provenance_plan["pointer_request"]==plan["pointer_request"] and not Plan.validate(provenance_plan,request),"Pointer context/tier/occupancy provenance cannot alter geometry or original authentication "+str([origin,target]))
				if witnesses.is_empty():
					check(not plan["effect_selection"]["accepted"] and plan["effect_selection"]["cell"]==null and plan["effect_selection"]["reason_code"]=="pointer_cell_unreachable" and not plan["pointer_request"]["accepted"] and plan["visual_plan"]["view"]=="up" and plan["visual_plan"]["mode"]=="free_gesture_effect_refused","Refused effect has NO replacement damage cell; free original gesture only "+str([origin,target]))
					refused_effects+=1
				else:
					check(plan["effect_selection"]["accepted"] and plan["effect_selection"]["cell"]==target and plan["pointer_request"]["accepted"] and plan["pointer_request"]["chosen_view"]==NAMES[winner] and plan["visual_plan"]["view"]==NAMES[winner],"Accepted whole cell uses deterministic best witness "+str([origin,target]))
					var corner: Dictionary=request.duplicate(true);corner["pointer_world"]=Vector2(target)*32.0+Vector2(.125,31.875)
					var corner_plan: Dictionary=Plan.capture(corner)
					check(corner_plan.get("valid",false) and corner_plan["visual_plan"]==plan["visual_plan"] and corner_plan["pointer_request"]==plan["pointer_request"] and corner_plan["effect_selection"]==plan["effect_selection"],"Whole-cell geometry independent of pointer pixel "+str([origin,target]))
				pointers+=1
	# Synthetic equal-score policy tests are explicitly NOT invented world ties.
	var es: Array[int]=[2,0]
	var nw: Array[int]=[6,4]
	var empty: Array[int]=[]
	check(Plan._best_witness(es,16.0,16.0)==0 and Plan._best_witness(nw,-16.0,-16.0)==4,"Exact score ties use fixed VIEWS order even for reversed input; isolated policy test")
	check(Plan._best_witness(empty,0.0,0.0)==-1 and Plan._best_witness(es,INF,0.0)==-1,"No witness/nonfinite policy input refuses")

func _adversarial() -> void:
	var request: Dictionary=_request(Vector2.ZERO,"down_right")
	request["pointer_world"]=Vector2(16,16)
	var original: Dictionary=request.duplicate(true)
	var plan: Dictionary=Plan.capture(request)
	if not check(plan.get("valid",false),"Adversarial fixture valid"):return
	for key: String in ["origin","view","region","family","tier","sequence","pointer_world","input_schema"]:
		var changed: Dictionary=original.duplicate(true)
		match key:
			"origin":changed[key]=Vector2(.125,0)
			"view":changed[key]="right"
			"region":changed[key]="elsewhere"
			"family":changed[key]="hoe"
			"tier":changed[key]=1
			"sequence":changed[key]=18
			"pointer_world":changed[key]=Vector2(48,48)
			"input_schema":changed[key]="work-intent-3-tile-aim"
		check(not Plan.validate(plan,changed),"Cannot validate against altered actual capture input "+key)
	var forged_input: Dictionary=original.duplicate(true);forged_input["tier"]=1
	var forged: Dictionary=Plan.capture(forged_input)
	check(not Plan.validate(forged,original),"Self-consistent forged context is not original capture authority")
	var no_pointer: Dictionary=original.duplicate(true);no_pointer.erase("pointer_world")
	check(not Plan.validate(plan,no_pointer),"Pointer request cannot disappear from actual capture")
	for key: String in plan:
		var changed: Dictionary=plan.duplicate(true);changed.erase(key)
		check(not Plan.validate(changed,original),"Missing schema field rejects "+key)
	var extra: Dictionary=plan.duplicate(true);extra["extra"]=RefCounted.new()
	check(not Plan.validate(extra,original),"Unknown Object output field refuses before snapshot")
	var wrong_float: Dictionary=plan.duplicate(true);wrong_float["visual_plan"]["offset_y"]=0
	check(not Plan.validate(wrong_float,original),"Strict type/value check rejects altered float field")
	var zero_request: Dictionary=_request(Vector2.ZERO,"right")
	var zero_plan: Dictionary=Plan.capture(zero_request)
	zero_plan["visual_plan"]["offset_y"]=0
	check(not Plan.validate(zero_plan,zero_request),"Equal numeric int0 cannot replace float0")
	var wrong_cell: Dictionary=plan.duplicate(true);wrong_cell["effect_selection"]["cell"]=Vector2i(9,9)
	check(not Plan.validate(wrong_cell,original),"Adulterated effect cell cannot redirect selection")
	var wrong_focus: Dictionary=plan.duplicate(true);wrong_focus["visual_plan"]["focus_x"]=0.0
	check(not Plan.validate(wrong_focus,original),"Adulterated geometry rejects")
	var wrong_names: Dictionary=plan.duplicate(true);wrong_names["pointer_request"]["witness_views"].reverse()
	check(not Plan.validate(wrong_names,original),"Witness order is authenticated")
	var named: Dictionary=plan.duplicate(true);named.erase("schema");named[StringName("schema")]=Plan.SCHEMA
	check(not Plan.validate(named,original),"Output StringName key cannot alias String schema")
	var copied: Dictionary=Plan.snapshot(plan,original)
	copied["effect_selection"]["cell"]=Vector2i(9,9);copied["captured_input"]["region"]="changed"
	check(Plan.validate(plan,original) and not Plan.validate(copied,original) and not Plan.snapshot(copied,original).get("valid",true),"Snapshots are independent and invalid snapshots refuse")
	request["region"]="caller_changed"
	check(Plan.validate(plan,original) and not Plan.validate(plan,request),"Caller mutation cannot change captured context")
	var held: RefCounted=RefCounted.new()
	var weak: WeakRef=weakref(held)
	var extras: Dictionary=original.duplicate(true);extras["occupant_object"]=held;extras["unrelated"]={"resource":held}
	var safe: Dictionary=Plan.capture(extras)
	extras.clear();held=null
	check(Plan.validate(safe,original) and weak.get_ref()==null,"Caller Object/extras are not retained by captured values")
	var invalids: Array[Dictionary]=[]
	var missing: Dictionary=original.duplicate(true);missing.erase("input_schema");invalids.append(missing)
	for pair: Array in [["tier",0.0],["sequence",-1],["region",""],["family","rod"],["view",StringName("right")],["origin",Vector2i.ZERO],["origin",Vector2(INF,0)],["origin",Vector2(NAN,0)],["pointer_world",Vector2.INF],["pointer_world",Vector2(_next_f32(4096.0,true),0)],["origin",Vector2(_next_f32(4096.0,true),0)],["origin",Vector2(_next_f32(-4096.0,false),0)]]:
		var bad: Dictionary=original.duplicate(true);bad[pair[0]]=pair[1];invalids.append(bad)
	var nontext: Dictionary=original.duplicate(true);nontext[1]="extra";invalids.append(nontext)
	for index: int in range(invalids.size()):check(not Plan.capture(invalids[index]).get("valid",true) and not Plan.validate(plan,invalids[index]),"Malformed/outside declared domain refuses DATA "+str(index))

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output) or FileAccess.file_exists(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not freeze is Dictionary or freeze.get("schema")!="lv_point25_operation_source_freeze01" or not freeze.get("pins") is Dictionary:quit(2);return
	expected_pins=freeze["pins"].duplicate(true);before=_hashes()
	for path: String in expected_pins:check(before[path]==str(expected_pins[path]),"Frozen source before "+path)
	if failures.is_empty():
		_domain();_boundaries();_pointer_cases();_adversarial()
	check(cases==477 and legacy_valid_cases==473 and legacy_recovered_cases==4,"All477 original geometry cases preserved:473 literal and four diagnosed subnormal recoveries")
	var after: Dictionary=_hashes()
	check(after==before,"All source bytes unchanged after pure DATA tests")
	var report: Dictionary={"schema":"lv_point25_operation_pure_test02","checks":checks,"failures":failures,"passed":failures.is_empty(),"domain_cases":cases,"legacy_valid_cases":legacy_valid_cases,"legacy_recovered_cases":legacy_recovered_cases,"pointer_cases":pointers,"pointer_effect_refusals":refused_effects,"tier_comparisons":tier_cases,"observed_relative_cells":observed_relative_cells.keys(),"min_distance_observed":min_distance,"max_distance_observed":max_distance,"boundary_rows":transitions,"source_before":before,"source_after":after,"scope":"New scalar64 point25 DATA selection/planning only, not a WorkIntent3 or action consumer. Pointer without witness has null effect cell plus free visual gesture. Synthetic tie-policy tests are isolated and not invented gameplay captures.","normal_rule_changed":false,"action_or_save_executed":false,"art_or_native_contact_accepted":false,"publication":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write point25 DATA report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":cases,"pointer_cases":pointers,"report":output+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
