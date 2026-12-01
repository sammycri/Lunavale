extends SceneTree
## Independent QA of public F32 geometry versus exact-rational closed-shape oracle.
## Does not invoke Main/Game/alpha or modify either candidate helper.
const Old=preload("res://scripts/review/melee_contact_e01.gd")
const Contact=preload("res://scripts/review/melee_contact_e03.gd")
const Previous=preload("res://scripts/review/melee_contact_e02.gd")
const FIXTURE="res://docs/evidence/e1_melee_contact_contract_20261030/independent_geometry_review01/native_cases03.json"
const FIXTURE_SHA="0cd9c06886aab76b82d7c28d1245e207ed85fbf79bab71b4bf0de1b1af14e9be"
var checks: int=0
var failures: Array[String]=[]
var output: String=""
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(p: Vector2) -> Array:return[p.x,p.y]
func vector(raw: Array) -> Vector2:return Vector2(float(raw[0]),float(raw[1]))
func pins() -> Dictionary:
	var result: Dictionary={}
	for path: String in[FIXTURE,"res://tests/test_melee_contact_e_independent_geometry03.gd","res://scripts/review/melee_contact_e01.gd","res://scripts/review/melee_contact_e02.gd","res://scripts/review/melee_contact_e03.gd","res://docs/evidence/e1_melee_contact_contract_20261030/independent_geometry_review01/review_math01.py","res://docs/evidence/e1_melee_contact_contract_20261030/independent_geometry_review01/prepare_native_cases03.py"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var before: Dictionary=pins()
	if FileAccess.get_sha256(FIXTURE)!=FIXTURE_SHA:push_error("Independent oracle fixture pin mismatch");quit(2);return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary or not raw.get("cases") is Array or raw.cases.size()!=41:push_error("Invalid independent oracle fixture");quit(2);return
	var rows: Array[Dictionary]=[]
	var disagreement: Array[Dictionary]=[]
	var p0: Dictionary=Old.capture("right",0)
	var p2: Dictionary=Contact.capture("right",0)
	check(Contact.valid_profile(p2) and not Old.valid_profile(p2),"Explicit03 revision cannot be interpreted as old01")
	# Negative control: reproduce the old bug, then demand that03 fixes the SAME input.
	var origin:=Vector2(100,14.5)
	var feet:=Vector2(124,14.50000095367431640625)
	var old: Dictionary=Old.evaluate(p0,origin,"slime",feet)
	var newer: Dictionary=Contact.evaluate(p2,origin,"slime",feet)
	check(old.valid and old.hit and not Old.closed_contains(old.body,old.impact_point),"Retained01 counterexample really puts witness outside public body")
	check(newer.valid and newer.hit and Contact.closed_contains(newer.body,newer.impact_point),"03 fixes world witness without removing the legitimate hit")
	var witness: Dictionary={"origin":xy(origin),"enemy_feet":xy(feet),"old_impact":xy(old.impact_point),"new_impact":xy(newer.impact_point),"public_body_position":xy(newer.body.position),"public_body_end":xy(newer.body.end),"old_inside":Old.closed_contains(old.body,old.impact_point),"new_inside":Contact.closed_contains(newer.body,newer.impact_point)}
	for row: Dictionary in raw.cases:
		var a: Vector2=vector(row.a)
		var b: Vector2=vector(row.b)
		var rect:=Rect2(vector(row.rect_min),vector(row.rect_size))
		check(rect.end==vector(row.rect_end),"Representable oracle rect roundtrip: "+str(row.id))
		var result: Dictionary=Contact.segment_rectangle(a,b,rect)
		var prior_numeric: Dictionary=Previous.segment_rectangle(a,b,rect)
		var native_hit: bool=float(result.distance_squared)<=9.0
		var exact_hit: bool=bool(row.expected_closed_hit)
		var item: Dictionary={"id":row.id,"label":row.label,"kind":row.kind,"a":xy(a),"b":xy(b),"rect_min":xy(rect.position),"rect_size":xy(rect.size),"rect_end":xy(rect.end),"native_distance_squared":result.distance_squared,"previous02_d2":prior_numeric.distance_squared,"previous02_hit":float(prior_numeric.distance_squared)<=9.0,"native_operational_F32_hit":native_hit,"exact_closed_math_hit":exact_hit,"exact_distance_squared":row.exact_d2,"exact_fraction":row.exact_fraction,"axis_point":xy(result.axis),"body_point":xy(result.target)}
		check(Contact.closed_contains(rect,result.target),"Native witness belongs to public input rectangle: "+str(row.id))
		if row.kind=="real_slime_body_from_feet":
			var actual: Dictionary=Contact.evaluate(p2,vector(row.origin),"slime",vector(row.enemy_feet))
			item["actual_public_geometry"]={"axis_a":xy(actual.axis_a),"axis_b":xy(actual.axis_b),"body_min":xy(actual.body.position),"body_size":xy(actual.body.size),"body_end":xy(actual.body.end),"origin":row.origin,"feet":row.enemy_feet}
			check(actual.valid and actual.axis_a==a and actual.axis_b==b and actual.body==rect,"Fixture is actual evaluate03 public F32 geometry: "+str(row.id))
			check(actual.hit==native_hit and actual.distance_squared==result.distance_squared,"evaluate and pure helper use SAME geometry/predicate: "+str(row.id))
			if actual.hit:check(Contact.closed_contains(actual.body,actual.impact_point),"evaluate03 hit witness is inside actual world body: "+str(row.id))
			if row.label=="public_world_endpoint_tangent_vs_old_relative_refusal":
				var prior: Dictionary=Old.evaluate(p0,vector(row.origin),"slime",vector(row.enemy_feet))
				check(not prior.hit and actual.hit and exact_hit,"1000.000183 public endpoint tangency separates01 relative and03 world contract")
		check(native_hit==exact_hit,"CLOSED_MATH_BOUNDARY at actual public F32 inputs: "+str(row.id))
		if native_hit!=exact_hit:disagreement.append(item.duplicate(true))
		rows.append(item)
	var after: Dictionary=pins()
	check(before==after,"Helpers/oracle/source files remain unchanged")
	var report: Dictionary={"schema":"lv_independent_melee_geometry_native03","checks":checks,"failures":failures,"cases":rows,"math_vs_operational_disagreements":disagreement,"witness_counterexample":witness,"semantics":"Closed Euclidean radius3 capsule on actual public F32 endpoints and actual F32 rectangle bounds. Exact rational oracle is independent; no epsilon added to either shape.","reporting_rule":"An operational F32 result that differs from the exact closed-shape oracle is a recorded failed boundary requirement, never silently waived. Generic Rect2 cases are labeled separately from actual slime-foot cases.","sources_before":before,"sources_after":after,"Main_executed":false,"Game_called":false,"source_changed":false,"publication":false}
	var file: FileAccess=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file==null:quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("INDEPENDENT MELEE GEOMETRY03 | checks=",checks," failures=",failures.size()," exactBoundaryDifferences=",disagreement.size())
	quit(0 if failures.is_empty() else 1)
