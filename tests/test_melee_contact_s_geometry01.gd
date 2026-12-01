extends SceneTree
## Focused own S/starter geometry only. No Main, GPU, alpha or action transaction.
const Contact=preload("res://scripts/review/melee_contact_s01.gd")
const Backend=preload("res://scripts/review/melee_contact_e05.gd")
const FIXTURE="res://docs/evidence/e1_sword_s_contact_20261030/pure01/fixture01.json"
const FIXTURE_SHA="7c42c6d53d11af827e8bf213fa4cac82b657ffdfa99d40747ca67a4446cec61d"
const FREEZE="res://docs/evidence/e1_sword_s_contact_20261030/pure01/source_freeze01.json"
var output: String=""
var checks: int=0
var failures: Array[String]=[]
var observed: Array[Dictionary]=[]
var before: Dictionary={}
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
static func v(raw: Array) -> Vector2:return Vector2(float(raw[0]),float(raw[1]))
static func rect(raw: Array) -> Rect2:return Rect2(float(raw[0]),float(raw[1]),float(raw[2]),float(raw[3]))
static func vector_json(raw: Vector2) -> Array:return [raw.x,raw.y]
func hashes() -> Dictionary:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE));var result: Dictionary={}
	for path: String in raw.pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE);return result
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:quit(2);return
	before=hashes()
	for path: String in frozen.pins:check(before[path]==str(frozen.pins[path]),"Source pin "+path)
	check(FileAccess.get_sha256(FIXTURE)==FIXTURE_SHA,"Independent publicF32 rational fixture pin")
	if not failures.is_empty():finish();return
	var fixture: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	check(fixture is Dictionary and fixture.get("schema")=="lv_sword_S_pure_geometry_cases01" and fixture.get("case_count")==41 and fixture.get("cases") is Array and fixture.cases.size()==41,"Finite41 case source schema")
	if not failures.is_empty():finish();return
	var profile: Dictionary=Contact.capture("down",0)
	check(Contact.valid_profile(profile) and profile.size()==4,"Strict own S/starter profile")
	check(Contact.A==Vector2(-47.0/14.0,-423.0/56.0) and Contact.B==Vector2(47.0/28.0,141.0/14.0) and Contact.RADIUS==47.0/14.0,"Source120 authored coefficients remain fixed")
	check(Contact.A!=Vector2(-Backend.A.y,Backend.A.x) and Contact.B!=Vector2(-Backend.B.y,Backend.B.x),"No automatic rotation of E volume")
	for row: Dictionary in fixture.cases:
		var label: String=str(row.species)+":"+str(row.id);var origin: Vector2=v(row.origin);var feet: Vector2=v(row.feet)
		var result: Dictionary=Contact.evaluate(profile,origin,str(row.species),feet)
		check(result.get("valid",false),"Valid own S evaluation "+label)
		if not result.get("valid",false):continue
		var target: Dictionary=Backend.body(str(row.species),feet)
		check(result.axis_a==v(row.axis_a) and result.axis_b==v(row.axis_b) and result.body==rect(row.body) and result.body.end==v(row.body_end),"Exact public F32 world carriers "+label)
		check(target.valid and target.rect==result.body and Contact.body(str(row.species),feet)==target,"Four stable native bodies literally reused "+label)
		check(result.radius==47.0/14.0 and result.profile==Contact.PROFILE_ID and result.revision==1,"Own S profile and radius, no target fitting "+label)
		check(result.hit==bool(row.expected_hit),"Exact rational public geometry admission; NO hit epsilon "+label)
		check(result.hit==(float(result.distance_squared)<=Contact.RADIUS*Contact.RADIUS),"Native scalar closed-radius decision "+label)
		# Tolerance is only an audit of double evaluation order, never an admission rule.
		check(absf(float(result.distance_squared)-float(row.distance_squared_float64))<=1.0e-10,"Independent rational distance numeric audit only "+label)
		var direct: Dictionary=Backend.segment_rectangle(result.axis_a,result.axis_b,result.body)
		check(result.distance_squared==direct.distance_squared and result.axis_point==direct.axis and result.body_point==direct.target,"Literal unchanged E05 backend result "+label)
		check(Backend.closed_contains(result.body,result.body_point),"Witness belongs to same public body before any knockback "+label)
		check((result.impact_point==result.body_point if result.hit else result.impact_point==Vector2.INF),"Only actual intersection exports impact witness "+label)
		observed.append({"id":row.id,"species":row.species,"origin":row.origin,"feet":row.feet,"axis_a":vector_json(result.axis_a),"axis_b":vector_json(result.axis_b),"body":row.body,"body_end":vector_json(result.body.end),"radius":result.radius,"distance_squared":result.distance_squared,"rational_distance_squared":row.distance_squared_rational,"hit":result.hit,"expected_hit":row.expected_hit,"body_point":vector_json(result.body_point),"before_knockback":true})
	check(observed.size()==41,"All finite native cases executed")
	check(not Contact.evaluate(profile,Vector2.ZERO,"slime",Vector2(0,32)).hit and not Contact.evaluate(profile,Vector2.ZERO,"slime",Vector2(0,60)).hit,"Own S refuses slime32/60 instead of growing reach")
	for bad: Variant in [-1,1,3,0.0,false,"0"]:check(Contact.capture("down",bad).is_empty(),"Unsupported strict tier "+str(bad))
	for bad: Variant in ["right","up","",&"down",false]:check(Contact.capture(bad,0).is_empty(),"Unsupported strict view "+str(bad))
	var invalid: Array[Dictionary]=[{},Backend.capture("right",0)]
	for field: String in ["id","revision","view","tier"]:
		var bad: Dictionary=profile.duplicate(true);bad.erase(field);invalid.append(bad)
	for pair: Array in [["id","family.E.impact05"],["revision",1.0],["revision",true],["view","right"],["view",&"down"],["tier",1],["tier",0.0],["tier",false]]:
		var bad: Dictionary=profile.duplicate(true);bad[pair[0]]=pair[1];invalid.append(bad)
	var extra: Dictionary=profile.duplicate(true);extra.cached_hit=true;invalid.append(extra)
	for bad: Dictionary in invalid:
		var result: Dictionary=Contact.evaluate(bad,Vector2.ZERO,"slime",Vector2(0,23))
		check(not Contact.valid_profile(bad) and not result.valid and not result.hit and result.reason=="unsupported_profile","Forged/stale/extra profile rejected "+str(bad))
	for bad: Vector2 in [Vector2.INF,Vector2(NAN,0)]:
		var origin_result: Dictionary=Contact.evaluate(profile,bad,"slime",Vector2(0,23));var enemy_result: Dictionary=Contact.evaluate(profile,Vector2.ZERO,"slime",bad)
		check(not origin_result.valid and origin_result.reason=="nonfinite_origin" and not origin_result.hit,"Nonfinite origin rejected")
		check(not enemy_result.valid and enemy_result.reason=="nonfinite_enemy" and not enemy_result.hit,"Nonfinite target rejected")
	var unknown: Dictionary=Contact.evaluate(profile,Vector2.ZERO,"unknown",Vector2(0,23))
	check(not unknown.valid and not unknown.hit and unknown.reason=="unsupported_body:unknown","Unknown body rejected")
	check(Contact.valid_profile(profile) and Contact.capture("down",0)==profile,"Pure evaluations do not mutate capture")
	finish()
func finish() -> void:
	var after: Dictionary=hashes();check(after==before,"All own/backend/body/normal witnesses unchanged")
	var result: Dictionary={"schema":"lv_sword_S_pure_geometry_native01","checks":checks,"failures":failures,"case_count":observed.size(),"cases":observed,"sources_before":before,"sources_after":after,"backend_rewritten":false,"native_Main_executed":false,"GPU_executed":false,"logical_S_pilot_only":true,"normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"cases":observed.size(),"report":output+"/report01.json"}));quit(0 if failures.is_empty() else 1)
