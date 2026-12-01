extends SceneTree
## Fixed native endpoint metadata through JSON + synthetic opaque textures.
## No Canvas, Main/input, artwork or complete preparation/cycle approval.
const Visual=preload("res://scripts/mining_visual.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const North=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const East=preload("res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd")
const FIXTURE="res://tests/mining_visual_precision_fixture.json"
const SELF="res://tests/test_mining_visual_precision.gd"
const WATCHED=[SELF,FIXTURE,"res://scripts/mining_pose.gd","res://scripts/mining_visual.gd","res://scripts/mining_stroke.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://project.godot",
	"res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd","res://assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json",
	"res://assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd","res://assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json"]
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var textures: Dictionary={}
var resolver_calls:=0
var report_path:="res://test-results/mining_visual_precision.json"

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures.append(label)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in WATCHED: result[path]=FileAccess.get_sha256(path)
	return result

func _resolve(path: String) -> Texture2D:
	resolver_calls+=1
	return textures.get(path)

func _texture(width: int,height: int) -> Texture2D:
	var image:=Image.create(width,height,false,Image.FORMAT_RGBA8)
	image.fill(Color.DARK_CYAN)
	return ImageTexture.create_from_image(image)

func _pair(v: Vector2) -> Array: return [float(v.x),float(v.y)]

func _fixture(raw: Dictionary,origin: Vector2) -> Dictionary:
	# The physical profile is independent of this fixed authored JSON fixture.
	# Only the texture path changes to the declared synthetic resolver.
	var profile: Dictionary=North.profile() if raw.name=="north" else East.profile()
	var heading:=Vector2.UP if raw.direction=="up" else Vector2.RIGHT
	var index:=Work.DIRECTIONS.find(heading)
	var view_id: String=raw.clip.frames[2].tool.view_id
	profile.directions[str(index)].tool.path=raw.views[view_id].path
	var intent:=Work.capture(origin,heading,"precision_fixture","pickaxe",0,41)
	var stroke:=Stroke.capture(profile,intent)
	return {"sources":{"valid":true,"enabled":true,"actor":"hero","family":"pickaxe","direction":raw.direction,"tier":0,"clip":raw.clip.duplicate(true),"views":raw.views.duplicate(true)},"stroke":stroke,"intent":intent}

func _body(fixture: Dictionary,phase: float) -> Dictionary:
	return Semantic.decode_sample("hero","pickaxe",fixture.sources.direction,phase,fixture.sources.clip)

func _equipment(fixture: Dictionary,body: Dictionary) -> Dictionary:
	return Semantic.decode_equipment(fixture.sources.views[body.tool.view_id])

func _same_draw(a: Dictionary,b: Dictionary) -> bool:
	if not a.get("valid",false) or not b.get("valid",false): return false
	if a.commands.size()!=b.commands.size(): return false
	for i: int in a.commands.size():
		var left: Dictionary=a.commands[i].duplicate(true)
		var right: Dictionary=b.commands[i].duplicate(true)
		if left.kind=="equipment" and right.kind=="equipment":
			var lt:=Transform2D(left.rotation,Vector2.ONE*left.factor,0.0,left.origin)
			var rt:=Transform2D(right.rotation,Vector2.ONE*right.factor,0.0,right.origin)
			if lt!=rt: return false
			left.erase("rotation");right.erase("rotation")
		if left!=right: return false
	return true

func _prepared(resolved: Dictionary,feet: Vector2) -> Dictionary:
	if not resolved.get("valid",false): return {}
	return Renderer.prepare(resolved.sample,resolved.equipment,feet)

func _origins() -> Array[Vector2]:
	# Explicit regression positions from N's observed failures/new raster and E's
	# half-pixel neighbours. None changes or reconstructs the authored origin.
	return [Vector2.ZERO,Vector2(.46756431460380554,.2298412322998047),
		Vector2(200.46755981445312,200.22982788085938),Vector2(-51.53243637084961,-17.770158767700195),
		Vector2(200.17855834960938,200.80355834960938),Vector2(200.1785888671875,200.8035888671875),
		Vector2(-52.125,-17.5),Vector2(1000.75,900.125)]

func _case(raw: Dictionary,origin: Vector2,offset: Vector2) -> void:
	var label: String="%s origin%s offset%s"%[raw.name,origin,offset]
	var fixture:=_fixture(raw,origin)
	var before:=fixture.duplicate(true)
	var feet:=origin+offset
	var phase: float=fixture.stroke.active_from
	var body:=_body(fixture,phase)
	var equipment:=_equipment(fixture,body)
	var expected:=Vector2(raw.expected_native_origin[0],raw.expected_native_origin[1])
	_check(body.tool.origin==expected,"Constant JSON-native origin: "+label)
	var native:=Pose.bind(body,equipment,fixture.stroke,phase,origin)
	_check(native.valid and native.sample.tool.origin==expected,"Canonical native transform is fixed before compensation: "+label)
	if not native.valid: return
	var bound:=Pose.bind(body,equipment,fixture.stroke,phase,feet)
	_check(bound.valid,"Actor drift inside radial0.01 guard remains valid: "+label)
	if not bound.valid: return
	var delta: Vector2=(origin-feet)/Stroke.SCALE
	_check(bound.sample.tool.origin==expected+delta,"Separate displacement preserves the captured world anchor: "+label)
	var physical_before:=Stroke.sample(fixture.stroke,phase*fixture.stroke.duration)
	_check(bound.working_tip==physical_before.tip,"Physical tip remains the original world sample: "+label)
	var expected_body:=body.duplicate(true)
	expected_body.tool.origin=bound.sample.tool.origin;expected_body.tool.rotation=bound.sample.tool.rotation
	_check(bound.sample==expected_body,"No real palm/layer/registration edits accompany compensation: "+label)
	var capture:=Visual.new()
	var configured:=capture.configure(fixture.sources,fixture.stroke,feet,_resolve)
	_check(configured.valid,"Capture at a displaced actor remains atomic and valid: "+label+" "+str(configured.get("reason_code")))
	if not configured.valid: return
	var calls:=resolver_calls
	var pre_phase:=phase-1e-10
	var left: Dictionary=capture.resolve(pre_phase,feet,47,raw.direction,0)
	var right: Dictionary=capture.resolve(phase,feet,47,raw.direction,0)
	_check(left.get("source_mode")=="authored_preparation" and right.get("source_mode")=="canonical_stroke","Boundary chooses its exact branch: "+label)
	_check(left.valid and right.valid and left.sample.tool.origin==right.sample.tool.origin,"Both branches apply displacement exactly once: "+label)
	var left_draw:=_prepared(left,feet)
	var right_draw:=_prepared(right,feet)
	_check(_same_draw(left_draw,right_draw),"Effective seam is exact at this actual feet, without comparing the old N raster: "+label)
	# A confirmed first-node hit holds the same pose and reverses into authored
	# preparation. These are value-only clock queries, not a contact simulation.
	var end: float=Stroke.end_time(fixture.stroke)
	var held_phase: float=Stroke.visual_time(fixture.stroke,end,phase*fixture.stroke.duration)/fixture.stroke.duration
	var returned_phase: float=Stroke.visual_time(fixture.stroke,end+1e-8,phase*fixture.stroke.duration)/fixture.stroke.duration
	var held: Dictionary=capture.resolve(held_phase,feet,47,raw.direction,0)
	var returned: Dictionary=capture.resolve(returned_phase,feet,47,raw.direction,0)
	_check(returned_phase<phase and held.valid and returned.valid,"Reverse extraction crosses back into the authored branch: "+label)
	_check(_same_draw(_prepared(held,feet),_prepared(returned,feet)),"Withdrawal at the bridge has no one-pixel origin jump: "+label)
	var zero: Dictionary=capture.resolve(0.0,feet,47,raw.direction,0)
	_check(zero.valid and zero.sample.tool.origin==expected+delta,"The complete inert prefix shares the captured displacement: "+label)
	_check(resolver_calls==calls,"Precision resolution does not reload source textures: "+label)
	_check(fixture==before and Stroke.sample(fixture.stroke,phase*fixture.stroke.duration)==physical_before,"No source, intent or physical sample mutation: "+label)
	_check(fixture.intent.work_point==origin+fixture.stroke.heading*25.0,"Q25 remains the captured world reference: "+label)
	observations.append({"name":raw.name,"origin":_pair(origin),"actual_offset":_pair(feet-origin),"native":_pair(expected),"compensated":_pair(right.sample.tool.origin),"working_tip":_pair(bound.working_tip),"exact_seam":_same_draw(left_draw,right_draw)})

func _one_ulp(raw: Dictionary) -> void:
	var fixture:=_fixture(raw,Vector2.ZERO)
	var invalid:=fixture.duplicate(true)
	for frame: Dictionary in invalid.sources.clip.frames: frame.tool.origin[1]+=float(raw.ulp_y)
	var boundary: float=fixture.stroke.active_from
	var valid_body:=_body(fixture,boundary)
	var bad_body:=_body(invalid,boundary)
	var gear:=_equipment(fixture,valid_body)
	_check(bad_body.tool.origin!=valid_body.tool.origin,"One ULP is a distinct native Vector2: "+raw.name)
	_check(_same_draw(Renderer.prepare(valid_body,gear,Vector2.ZERO),Renderer.prepare(bad_body,gear,Vector2.ZERO)),"One-ULP witness has the same rounded commands, so the native guard is independently necessary: "+raw.name)
	var capture:=Visual.new()
	var status:=capture.configure(invalid.sources,invalid.stroke,Vector2(.009,0),_resolve)
	_check(not status.valid and status.reason_code=="canonical_native_origin_mismatch","A one-ULP canonical origin fails exact native validation even at displaced capture: "+raw.name)
	_check(capture.stroke_snapshot().is_empty() and not capture.resolve(.1,Vector2.ZERO,47,raw.direction,0).valid,"Rejected canonical metadata never partly commits: "+raw.name)
	_check(capture.configure(fixture.sources,fixture.stroke,Vector2(.009,0),_resolve).valid,"An initially refused object can retry the corrected fixed metadata: "+raw.name)

func _movement_guard(raw: Dictionary) -> void:
	var fixture:=_fixture(raw,Vector2.ZERO)
	var phase: float=fixture.stroke.active_from
	var body:=_body(fixture,phase);var gear:=_equipment(fixture,body)
	var capture:=Visual.new()
	_check(capture.configure(fixture.sources,fixture.stroke,Vector2.ZERO,_resolve).valid,"Movement guard setup: "+raw.name)
	for feet: Vector2 in [Vector2(.01,0),Vector2(-.01,0),Vector2(0,.01),Vector2(0,-.01)]:
		_check(feet.distance_squared_to(Vector2.ZERO)<=.0001,"Nominal0.01 fixture is represented inside the existing guard")
		_check(Pose.bind(body,gear,fixture.stroke,phase,feet).valid,"The existing inclusive actor threshold remains usable: "+raw.name)
	for feet: Vector2 in [Vector2(.010001,0),Vector2(-.010001,0),Vector2(0,.010001),Vector2(.009,.009)]:
		_check(Pose.bind(body,gear,fixture.stroke,phase,feet).reason_code=="actor_moved","The radial0.01 guard does not become per-axis or grow: "+raw.name)
		for time: float in [0.0,phase-1e-10,phase]:
			var refused: Dictionary=capture.resolve(time,feet,47,raw.direction,0)
			_check(not refused.valid and refused.reason_code=="actor_moved","Preparation and canonical branches both retain the actor guard: "+raw.name)
	var snapshot:=capture.stroke_snapshot()
	var refused:=capture.configure(fixture.sources,fixture.stroke,Vector2(1,0),_resolve)
	_check(refused.reason_code=="already_configured" and capture.stroke_snapshot()==snapshot,"Rejected reconfiguration cannot erase a committed physical capture: "+raw.name)

func _displaced_prevalidation(raw: Dictionary) -> void:
	# Fixed adversarial PREPARATION pose, independent of the canonical endpoint.
	# At feet(-.009,0) its uncompensated origin rounds to x2 and is drawable;
	# compensating back to captured origin rounds to x3 and detaches the palm.
	# This catches a configure loop validating a different pose than resolve.
	var fixture:=_fixture(raw,Vector2.ZERO)
	var invalid:=fixture.duplicate(true)
	invalid.sources.clip.frames[0].tool.origin=[34.97872543334961,24.960193634033203]
	invalid.sources.clip.frames[0].sockets={"primary_hand":[32,24.88888888888889],"secondary_hand":[32,24.88888888888889],"secondary_active":false}
	var feet:=Vector2(-.009,0)
	var authored:=_body(invalid,0.0);var gear:=_equipment(invalid,authored)
	var corrected:=authored.duplicate(true)
	corrected.tool.origin=Vector2(corrected.tool.origin)+(Vector2.ZERO-feet)/Stroke.SCALE
	var uncompensated_draw:=Renderer.prepare(authored,gear,feet)
	var compensated_draw:=Renderer.prepare(corrected,gear,feet)
	_check(uncompensated_draw.valid,"Adversarial early frame really passes if drift compensation is omitted")
	_check(not compensated_draw.valid and compensated_draw.reason_code=="detached_grip","The actual compensated early frame is not drawable")
	var capture:=Visual.new()
	var status:=capture.configure(invalid.sources,invalid.stroke,feet,_resolve)
	_check(not status.valid and status.reason_code=="detached_grip","Configure prevalidates the same compensated preparation as resolve")
	_check(capture.stroke_snapshot().is_empty() and not capture.resolve(0.0,feet,47,"up",0).valid,"A later prevalidation failure commits no snapshot or pose")
	_check(capture.configure(fixture.sources,fixture.stroke,feet,_resolve).valid,"Failed displaced configure can retry valid fixed sources")
	var committed: Dictionary=capture.resolve(0.0,feet,47,"up",0)
	var snapshot:=capture.stroke_snapshot()
	_check(capture.configure(invalid.sources,invalid.stroke,feet,_resolve).reason_code=="already_configured" and capture.resolve(0.0,feet,47,"up",0)==committed and capture.stroke_snapshot()==snapshot,"A subsequent invalid source cannot corrupt a committed displaced action")

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--report-path="):
			report_path=argument.trim_prefix("--report-path=")
			if FileAccess.file_exists(report_path): push_error("A fresh explicit precision report is required");quit(1);return
	var before:=_hashes()
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	textures={"res://synthetic/mining_precision/body.png":_texture(64,64),"res://synthetic/mining_precision/north.png":_texture(40,40),"res://synthetic/mining_precision/east.png":_texture(40,56)}
	_check(data.cases.size()==2,"The suite uses two fixed endpoint datasets, not generated per-origin authorship")
	for raw: Dictionary in data.cases:
		_check(raw.clip.revision is float and raw.clip.frames[0].layers[0].depth is float,"Native metadata actually passed through JSON.parse_string: "+raw.name)
		var untouched:=raw.duplicate(true)
		for origin: Vector2 in _origins():
			for offset: Vector2 in [Vector2.ZERO,Vector2(.009,0),Vector2(-.009,0),Vector2(0,.009),Vector2(0,-.009),Vector2(.006,.006),Vector2(-.006,.006)]:
				_case(raw,origin,offset)
		_one_ulp(raw)
		_movement_guard(raw)
		if raw.name=="north": _displaced_prevalidation(raw)
		_check(raw==untouched,"All origin/offset cases leave fixed authored metadata intact: "+raw.name)
	_check(before==_hashes(),"Runtime/profile/project and fixed test sources remain byte-identical")
	DirAccess.make_dir_recursive_absolute(report_path.get_base_dir())
	var file:=FileAccess.open(report_path,FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations,"sources_before":before,"sources_after":_hashes(),"scope":data.scope+" Value-only fixed endpoint/compensation/native-guard tests. No world solver, contact, Main/input, pixels or cycle approval."},"\t",true,true));file.close()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d fixed mining-visual precision checks; synthetic textures, no artwork approval"%checks)
	quit(0 if failures.is_empty() else 1)
