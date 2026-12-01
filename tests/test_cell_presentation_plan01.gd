extends SceneTree
## Independent domain/branch oracle. No Main, World, image, rig or native action.
const Plan = preload("res://scripts/review/cell_presentation_plan01.gd")
const Work = preload("res://scripts/work_intent.gd")
const FREEZE := "res://docs/evidence/e1_cell_presentation_plan_20261030/source_freeze01.json"
const DIRECTIONS := [Vector2.RIGHT,Vector2(.7071067811865476,.7071067811865476),Vector2.DOWN,Vector2(-.7071067811865476,.7071067811865476),Vector2.LEFT,Vector2(-.7071067811865476,-.7071067811865476),Vector2.UP,Vector2(.7071067811865476,-.7071067811865476)]
const STEPS := [Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]
const NAMES := ["right","down_right","down","down_left","left","up_left","up","up_right"]
const GEOMETRY_KEYS := ["origin","cell","tile_size","inset","interior_size","interior","focus","effort","effort_x","effort_y","distance","effort_direction","visual_heading","view","native_heading","native_view","view_differs_from_native"]
var checks := 0
var failures: Array[String] = []
var output := ""
var expected_pins: Dictionary = {}
var before: Dictionary = {}
var domain_cases := 0
var pointer_cases := 0
var tier_comparisons := 0
var precision_rows: Array[Dictionary] = []
var counterexamples: Array[Dictionary] = []
var min_distance := INF
var max_distance := 0.0
var observed_views: Dictionary = {}

func _initialize() -> void: _run.call_deferred()
func check(ok: bool,label: String) -> bool:
	checks+=1
	if not ok:failures.append(label);push_error(label)
	return ok
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in expected_pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func _oracle_focus(origin: Vector2,cell: Vector2i) -> Vector2:
	# Scalar branch oracle, not Plan._build/clampf/Grid.rect.
	var low_x: float=int(cell.x)*32+6
	var low_y: float=int(cell.y)*32+6
	var high_x: float=int(cell.x)*32+26
	var high_y: float=int(cell.y)*32+26
	var x: float=origin.x
	var y: float=origin.y
	if x<low_x:x=low_x
	elif x>high_x:x=high_x
	if y<low_y:y=low_y
	elif y>high_y:y=high_y
	return Vector2(x,y)

func _oracle_sector(vector: Vector2) -> int:
	return posmod(roundi(atan2(float(vector.y),float(vector.x))/(PI/4.0)),8)

func _geometry(plan: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for key: String in GEOMETRY_KEYS:result[key]=plan[key]
	return result

func _check_plan(intent: Dictionary,target: Vector2i,label: String) -> Dictionary:
	var frozen: Dictionary=intent.duplicate(true)
	var plan: Dictionary=Plan.capture(intent)
	if not check(Work.validate(intent) and plan.get("valid",false),"Valid native and presentation "+label):return {}
	check(Plan.validate(plan,intent) and Plan.capture(intent)==plan and Plan.snapshot(plan,intent)==plan,"Deterministic bound capture/validation/snapshot "+label)
	var origin: Vector2=intent.origin
	var focus: Vector2=_oracle_focus(origin,target)
	var effort: Vector2=focus-origin
	var dx: float=float(focus.x)-float(origin.x)
	var dy: float=float(focus.y)-float(origin.y)
	var sector: int=posmod(roundi(atan2(dy,dx)/(PI/4.0)),8)
	check(plan.cell==target and plan.origin==origin and plan.native_context.cell==intent.cell,"Captured cell/origin never retargeted "+label)
	check(plan.focus==focus and plan.effort==effort and plan.view==NAMES[sector] and plan.visual_heading==DIRECTIONS[sector],"Independent branch/vector/sector oracle "+label)
	check(plan.effort_x==dx and plan.effort_y==dy and plan.distance==sqrt(dx*dx+dy*dy),"Public scalar double delta/norm are exact from captured native feet/focus "+label)
	check(plan.focus.x>=int(target.x)*32+6 and plan.focus.x<=int(target.x)*32+26 and plan.focus.y>=int(target.y)*32+6 and plan.focus.y<=int(target.y)*32+26,"Closed20x20 focus remains inside target tile "+label)
	# Vector2.length uses native real_t precision. This tolerance compares norms
	# only; no focus, bounds, admission or source geometry receives an epsilon.
	check(absf(float(plan.distance)-effort.length())<.00001 and plan.distance>=6.0 and plan.distance<=sqrt(2888.0),"Finite declared6..sqrt2888 norm, local rounding only "+label)
	check(plan.native_heading==intent.heading and plan.native_view==NAMES[_oracle_sector(intent.heading)] and plan.view_differs_from_native==(plan.view!=plan.native_view),"Separate native selection heading and captured visual view "+label)
	check(not plan.gameplay_authority and plan.presentation_only and not plan.publication and intent==frozen,"Read-only presentation never approves damage or mutates input "+label)
	min_distance=minf(min_distance,float(plan.distance));max_distance=maxf(max_distance,float(plan.distance))
	observed_views[plan.view]=true
	return plan

func _domain() -> void:
	# Representative corners, exact inset sides, axial and mixed fractions;
	# the clamp envelope is proved analytically rather than by a huge campaign.
	var locals: Array[Vector2]=[Vector2.ZERO,Vector2(.125,.125),Vector2(6,6),Vector2(16,16),Vector2(26,26),Vector2(31.875,31.875),Vector2(31.999,.125),Vector2(.125,31.999),Vector2(6,26),Vector2(26,6),Vector2(0,16),Vector2(16,0)]
	for base: Vector2i in [Vector2i(-1,-1),Vector2i.ZERO]:
		for local: Vector2 in locals:
			var origin:=Vector2(base)*32.0+local
			var current:=Vector2i(floori(origin.x/32.0),floori(origin.y/32.0))
			for index: int in range(8):
				var target: Vector2i=current+STEPS[index]
				var native: Dictionary=Work.capture(origin,DIRECTIONS[index],"mine","pickaxe",0,17)
				var plan: Dictionary=_check_plan(native,target,str([origin,index]))
				if plan.is_empty():return
				domain_cases+=1
				for tier: int in [1,2,3]:
					var other: Dictionary=Work.capture(origin,DIRECTIONS[index],"mine","pickaxe",tier,17)
					var shown: Dictionary=Plan.capture(other)
					check(shown.get("valid",false) and _geometry(shown)==_geometry(plan) and shown.native_context.tier==tier,"Tier is provenance only, identical body plan "+str([index,tier]))
					tier_comparisons+=1
				var extras: Dictionary=native.duplicate(true)
				extras["occupied"]=true;extras["resource"]={"id":"irrelevant","tile_size":[2,2],"alpha":"ignored"};extras["stone_kind"]="copper"
				check(Plan.capture(extras)==plan,"No occupant/alpha/material input is read or captured")
	check(absf(min_distance-6.0)<1e-12 and absf(max_distance-sqrt(2888.0))<1e-12,"Domain includes exact minimum6 and maximumsqrt2888")
	check(observed_views.size()==8,"All eight presentation sectors exercised")

func _pointers() -> void:
	for origin: Vector2 in [Vector2.ZERO,Vector2(16,16),Vector2(-.125,-.125),Vector2(-32,31.875)]:
		var current:=Vector2i(floori(origin.x/32),floori(origin.y/32))
		for index: int in range(8):
			var target: Vector2i=current+STEPS[index]
			for local: Vector2 in [Vector2(.125,.125),Vector2(16,16),Vector2(31.875,31.875)]:
				var pointer:=Vector2(target)*32.0+local
				# Native direction deliberately differs from the pointer target.
				var native: Dictionary=Work.capture(origin,Vector2.DOWN,"mine","pickaxe",2,5,pointer)
				var plan: Dictionary=_check_plan(native,target,"explicit pointer "+str([origin,index,local]))
				check(not plan.is_empty() and native.has("pointer_point") and plan.native_context.pointer_point==pointer,"Literal eligible pointer provenance is frozen")
				pointer_cases+=1
		var fallback: Dictionary=Work.capture(origin,Vector2.RIGHT,"mine","pickaxe",0,1,origin+Vector2(500,500))
		check(not fallback.has("pointer_point") and Plan.capture(fallback)==Plan.capture(Work.capture(origin,Vector2.RIGHT,"mine","pickaxe",0,1)),"Native far-pointer fallback retained without fake visual target")

func _mutations() -> void:
	var native: Dictionary=Work.capture(Vector2(16,16),Vector2.RIGHT,"mine","pickaxe",0,42)
	var actual: Dictionary=native.duplicate(true)
	var plan: Dictionary=Plan.capture(native)
	var snapshot: Dictionary=Plan.snapshot(plan,actual)
	native.origin=Vector2(99,99);native.cell=Vector2i(8,8);native.tier=3;native.heading=Vector2.UP
	check(plan.native_context==actual and Plan.validate(plan,actual) and not Plan.validate(plan,native),"Mutating caller input cannot retarget a captured plan")
	snapshot.native_context.tier=3;snapshot.focus+=Vector2.ONE
	check(Plan.validate(plan,actual) and not Plan.validate(snapshot,actual),"Snapshot is independent, mutable copy never aliases original")
	var mutations: Dictionary={"schema":"future","revision":2,"valid":false,"reason_code":"fake","presentation_only":false,"gameplay_authority":true,"publication":true,"origin":Vector2(17,16),"cell":Vector2i(2,0),"tile_size":64,"inset":7,"interior_size":18,"interior":Rect2(39,6,20,20),"focus":Vector2(39,16),"effort":Vector2(23,0),"distance":23.0,"effort_direction":Vector2.LEFT,"visual_heading":Vector2.LEFT,"view":"left","native_heading":Vector2.LEFT,"native_view":"left","view_differs_from_native":true,"native_context":{}}
	for key: String in mutations:
		var forged: Dictionary=plan.duplicate(true);forged[key]=mutations[key]
		check(not Plan.validate(forged,actual) and not Plan.snapshot(forged,actual).get("valid",true),"Forged captured field refuses "+key)
	for key: String in plan:
		var missing: Dictionary=plan.duplicate(true);missing.erase(key)
		check(not Plan.validate(missing,actual),"Missing plan field refuses "+key)
	var extra: Dictionary=plan.duplicate(true);extra["resource_id"]="not_authority"
	check(not Plan.validate(extra,actual),"Unexpected output fields cannot impersonate canonical plan")
	for key: String in ["focus","distance","interior","native_context","valid"]:
		for wrong: Variant in [null,[],{},"bad",Vector2.INF,NAN,INF]:
			var forged: Dictionary=plan.duplicate(true);forged[key]=wrong
			check(not Plan.validate(forged,actual),"Typed/nonfinite plan refuses "+key)
	var float_tier: Dictionary=plan.duplicate(true);float_tier.native_context.tier=0.0
	check(not Plan.validate(float_tier,actual),"Float tier cannot exploit numeric equality in nested provenance")
	var changed_tier: Dictionary=plan.duplicate(true);changed_tier.native_context.tier=3
	check(not Plan.validate(changed_tier,actual),"Another valid native tier context cannot authenticate against original intent")
	for field: String in ["tier","sequence","region"]:
		var other: Dictionary=actual.duplicate(true)
		if field=="region":other[field]="forest"
		else:other[field]=int(other[field])+1
		check(Work.validate(other) and not Plan.validate(plan,other),"Another valid current native context cannot authenticate old capture "+field)
	for key: String in ["effort_x","effort_y"]:
		var forged: Dictionary=plan.duplicate(true);forged[key]=float(forged[key])+.000001
		check(not Plan.validate(forged,actual),"Forged exact scalar delta refuses "+key)
	var held: RefCounted=RefCounted.new()
	var weak: WeakRef=weakref(held)
	var enriched: Dictionary=actual.duplicate(true)
	enriched["resource"]=held;enriched["alpha"]={"texture":held}
	var clean: Dictionary=Plan.capture(enriched)
	var clean_snapshot: Dictionary=Plan.snapshot(clean,enriched)
	check(clean==plan and clean_snapshot==plan and not clean.native_context.has("resource") and not clean.native_context.has("alpha"),"Object/occupant extras are whitelisted out of both capture and snapshot")
	enriched.clear();held=null
	check(weak.get_ref()==null,"Plan and snapshot retain no ignored Object reference")
	for key: String in actual:
		var missing: Dictionary=actual.duplicate(true);missing.erase(key)
		check(not Plan.capture(missing).get("valid",true),"Missing native input refuses "+key)
	for field: String in ["origin","heading","work_point"]:
		var bad: Dictionary=actual.duplicate(true);bad[field]=Vector2.INF
		check(not Plan.capture(bad).get("valid",true),"Nonfinite native value refuses "+field)
	var other_family: Dictionary=Work.capture(Vector2(16,16),Vector2.RIGHT,"farm","hoe",0,1)
	check(Work.validate(other_family) and not Plan.capture(other_family).get("valid",true),"Opt-in mining scope refusal leaves other valid native family unchanged")

func _precision() -> void:
	for record: Dictionary in [
		{"origin":Vector2(1048576.125,-1048575.75),"heading":Vector2.RIGHT,"accepted":true},
		{"origin":Vector2(16777184,0),"heading":Vector2.RIGHT,"accepted":true},
		{"origin":Vector2(33554400,0),"heading":Vector2.RIGHT,"accepted":false},
		{"origin":Vector2(-33554432,0),"heading":Vector2.LEFT,"accepted":false},
		{"origin":Vector2(1e10,0),"heading":Vector2.RIGHT,"accepted":false}]:
		var native: Dictionary=Work.capture(record.origin,record.heading,"mine","pickaxe",0,19)
		var frozen: Dictionary=native.duplicate(true)
		var plan: Dictionary=Plan.capture(native)
		check(Work.validate(native),"Large-coordinate test remains an actual valid native intent")
		check(bool(plan.get("valid",false))==bool(record.accepted),"Per-cell F32 exact inset representability is explicit "+str(record.origin))
		if not record.accepted:check(plan.get("reason_code","")=="unrepresentable_F32_interior" and not plan.gameplay_authority,"Precision refusal is presentation-only, no native damage veto")
		check(native==frozen and Work.validate(native),"Representability cannot rewrite or invalidate native context")
		precision_rows.append({"native_origin":record.origin,"native_cell":native.cell,"native_valid":true,"presentation":plan,"expected_presentation_available":record.accepted,"input_unchanged":native==frozen})
	var outside: Dictionary=Plan.capture(Work.capture(Vector2(1e30,1e30),Vector2.RIGHT,"mine","pickaxe",0,1))
	check(not outside.get("valid",true),"Grid-unrepresentable input is distinct from a valid-native/F32-presentation refusal")
	for small: Vector2 in [Vector2(-31.99937,-.000123),Vector2(-15.123456,31.456789),Vector2(.000123,-1.234567)]:
		var native: Dictionary=Work.capture(small,DIRECTIONS[1],"mine","pickaxe",0,1)
		var shown: Dictionary=Plan.capture(native)
		check(shown.get("valid",false),"Ordinary F32 delta rounding does not produce an artificial precision refusal")
		if shown.get("valid",false):
			check(shown.effort_x==float(shown.focus.x)-float(small.x) and shown.effort_y==float(shown.focus.y)-float(small.y),"Ordinary mixed-magnitude input preserves double delta rather than reconstructing through Vector2")

func _old_counterexamples() -> void:
	for record: Dictionary in [
		{"origin":Vector2(959.875,320.125),"cell":Vector2i(30,11),"focus":Vector2(966,358),"view":"down"},
		{"origin":Vector2(896.125,383.875),"cell":Vector2i(29,12),"focus":Vector2(934,390),"view":"right"}]:
		var native: Dictionary=Work.capture(record.origin,DIRECTIONS[1],"mine","pickaxe",0,7)
		var plan: Dictionary=_check_plan(native,record.cell,"previous transversal counterexample")
		check(plan.focus==record.focus and plan.view==record.view and plan.native_view=="down_right" and plan.view_differs_from_native,"Counterexample changes visual effort view explicitly, native heading/cell remain literal")
		counterexamples.append({"native":native,"presentation":plan,"anatomy_or_contact_accepted":false})

func _sector_boundaries() -> void:
	var y_on_boundary: float=38.0-38.0*tan(PI/8.0)
	for offset: float in [-.0001,.0001]:
		var origin:=Vector2(0,y_on_boundary+offset)
		var native: Dictionary=Work.capture(origin,DIRECTIONS[1],"mine","pickaxe",0,3)
		var plan: Dictionary=_check_plan(native,Vector2i(1,1),"visual sector side of22.5degree boundary")
		check(plan.view==("down_right" if offset<0 else "right"),"Visual sector follows continuous scalar effort, not native selection heading")

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output) or FileAccess.file_exists(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or frozen.get("schema")!="lv_cell_presentation_plan_source_freeze01" or not frozen.get("pins") is Dictionary:quit(2);return
	expected_pins=frozen.pins.duplicate(true);before=_hashes()
	for path: String in expected_pins:check(before[path]==str(expected_pins[path]),"Frozen source before "+path)
	if failures.is_empty():
		_domain();_pointers();_mutations();_precision();_old_counterexamples();_sector_boundaries()
	var after: Dictionary=_hashes()
	check(after==before,"All source bytes stable after pure data-domain test")
	var report: Dictionary={"schema":"lv_cell_presentation_plan_domain_test01","scope":"Pure opt-in data/envelope only. No Main, World, resource/alpha, actor movement, rig, damage or visual acceptance.","checks":checks,"failures":failures,"passed":failures.is_empty(),"domain_cases":domain_cases,"pointer_cases":pointer_cases,"tier_geometry_comparisons":tier_comparisons,"observed_min_distance":min_distance,"observed_max_distance":max_distance,"observed_views":observed_views,"theoretical_max":sqrt(2888.0),"precision":precision_rows,"old_counterexamples":counterexamples,"snapshot_binding":"validate/snapshot require the preserved native intent; no claim of authenticity from self-consistency alone","F32_scope":"The input is the already-represented native Vector2. Every exact int64 tile-inset boundary must survive F32, or presentation is refused. Public effort_x/effort_y, distance and sector use scalar double deltas, Vector2 effort/direction are normal F32 representations. Original pre-Vector2 fractions cannot be recovered or certified.","sources_before":before,"sources_after":after,"Main_executed":false,"native_contract_edited":false,"anatomy_or_contact_accepted":false,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"domain":domain_cases,"pointers":pointer_cases,"report":output+"/report01.json"}))
	quit(0 if failures.is_empty() else 1)
