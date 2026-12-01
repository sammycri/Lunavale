extends SceneTree
## Real N03 static geometry + synthetic timeline contracts. No animation/art
## approval, canvas calls, world input or production catalog publication.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Bind=preload("res://scripts/mining_pose.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Profile=preload("res://assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd")
const FIXTURE="res://assets/art/action_v5/pickaxe_north/rig_candidate03/fixture.json"
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures.append(label)

func _run() -> void:
	Motion.reload()
	var production:=Motion._manifest.duplicate(true)
	var source_sha:=FileAccess.get_sha256(Motion.MANIFEST_PATH)
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	fixture.actors.hero.families.pickaxe.directions.up.rigid_trajectory=Profile.profile().revision
	Motion._manifest=fixture.duplicate(true);Motion._loaded=true
	var body:=Motion.sample("hero","pickaxe","up",.45)
	var gear:=Motion.equipment("pickaxe",0,"north")
	var original_body:=body.duplicate(true)
	var original_gear:=gear.duplicate(true)
	for feet: Vector2 in [Vector2.ZERO,Vector2(365.25,350.25),Vector2(-52.125,-17.5),Vector2(1000.75,900.125)]:
		var stroke:=Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.UP,"fixture","pickaxe",0))
		var before:=stroke.duplicate(true)
		var bound:=Bind.bind(body,gear,stroke,.45,feet)
		_check(bound.valid,"Actual N03 .45 binds at fractional origin")
		if not bound.valid: continue
		var pose:=Renderer.prepare(bound.sample,gear,feet)
		_check(pose.valid,"Ordinary compositor accepts actual N03 palms")
		_check(pose.primary_error<=2 and pose.secondary_error<=2,"Raster palms stay on the rigid source grips")
		_check(pose.working_edge.distance_to(Stroke.sample(stroke,.189).tip)<.708,"Working edge is the physical tip within raster rounding")
		_check(pose.contact_expected.distance_to(feet+Vector2(0,-37))<.001,"Canonical Q25 reference remains separate from dynamic tip")
		var expected:=body.duplicate(true);expected.tool.origin=bound.sample.tool.origin;expected.tool.rotation=bound.sample.tool.rotation
		_check(bound.sample==expected,"Binding changes only tool transform, never real sockets/layers")
		_check(body==original_body and gear==original_gear and stroke==before,"Binding never mutates its captured inputs")
	# A single authored native rig must not change with the magnitude or fraction
	# of its captured world position. Keep the PNG sockets and profile fixed.
	var reference_stroke:=Stroke.capture(Profile.profile(),Work.capture(Vector2.ZERO,Vector2.UP,"fixture","pickaxe",0))
	var reference:=Bind.bind(body,gear,reference_stroke,.45,Vector2.ZERO)
	for origin: Vector2 in [Vector2(.467564,.229841),Vector2(200.46756,200.22983),Vector2(1000.75,900.125),Vector2(-52.125,-17.5)]:
		var fixed:=Stroke.capture(Profile.profile(),Work.capture(origin,Vector2.UP,"fixture","pickaxe",0))
		var anchored:=Bind.bind(body,gear,fixed,.45,origin)
		_check(anchored.valid and anchored.sample.tool.origin==reference.sample.tool.origin,"Fixed local rig is independent of captured world rounding")
		var physical_tip: Vector2=Stroke.sample(fixed,.189).tip
		for offset: Vector2 in [Vector2(.005,0),Vector2(0,-.005),Vector2(.006,.006)]:
			var shifted_feet:=origin+offset
			var shifted:=Bind.bind(body,gear,fixed,.45,shifted_feet)
			_check(shifted.valid,"Small actor displacement remains inside the original guard")
			if not shifted.valid: continue
			_check(shifted.working_tip==physical_tip,"Accepted actor displacement never moves the captured physical working tip")
			var delta: Vector2=shifted.sample.tool.origin-anchored.sample.tool.origin
			_check(delta.distance_to((origin-shifted_feet)/Stroke.SCALE)<.00001,"Native compensation keeps the tool anchored instead of following moved feet")
	var feet:=Vector2(365.25,350.25)
	var stroke:=Stroke.capture(Profile.profile(),Work.capture(feet,Vector2.UP,"fixture","pickaxe",0))
	for key: String in ["grip_primary","grip_secondary","working_edge"]:
		var incompatible:=gear.duplicate(true);incompatible[key]+=Vector2(1,0)
		_check(Bind.bind(body,incompatible,stroke,.45,feet).reason_code=="tool_anchor_mismatch","New tool geometry cannot move the physical edge: "+key)
	var palette_variant:=gear.duplicate(true);palette_variant.path="res://synthetic/copper-palette.png"
	_check(Bind.bind(body,palette_variant,stroke,.45,feet).valid,"Appearance may change with the same immutable tool geometry")
	var wrong_size:=gear.duplicate(true);wrong_size.rect.size+=Vector2.ONE
	_check(Bind.bind(body,wrong_size,stroke,.45,feet).reason_code=="tool_canvas_mismatch","Other tool dimensions cannot borrow this trajectory")
	_check(Bind.bind(body,gear,stroke,.45,feet+Vector2(1,0)).reason_code=="actor_moved","Binding never drags a captured stroke to a moved actor")
	for value: float in [-.1,.51,INF,NAN]:
		_check(not Bind.bind(body,gear,stroke,value,feet).valid,"Invalid visual time never produces a tool transform")
	for key: String in ["rigid_trajectory","actor","family","direction"]:
		var invalid:=body.duplicate(true);invalid[key]="other"
		_check(not Bind.bind(invalid,gear,stroke,.45,feet).valid,"Another identity cannot borrow captured work: "+key)
	for value: Variant in [null,{},[],[0],"bad",Vector2.INF]:
		var invalid:=body.duplicate(true);invalid.registration_offset=value
		_check(not Bind.bind(invalid,gear,stroke,.45,feet).valid,"Malformed body registration is refused")
	for value: Variant in [null,{},[],"bad",[{},{}]]:
		var invalid:=stroke.duplicate(true);invalid.keys=value
		_check(not Bind.bind(body,gear,invalid,.45,feet).valid,"Malformed captured path is refused without canvas calls")
	for value: Variant in [null,{},[],true,3,INF,""]:
		var invalid:=stroke.duplicate(true);invalid.revision=value
		_check(not Bind.bind(body,gear,invalid,.45,feet).valid,"Malformed captured revision returns a typed refusal")
	for key: String in ["valid","actor","family","direction","dataset_id","rigid_trajectory","scale_height"]:
		for value: Variant in [null,{},[],true]:
			var invalid:=body.duplicate(true);invalid[key]=value
			if key=="valid" and value is bool: continue
			_check(not Bind.bind(invalid,gear,stroke,.45,feet).valid,"Malformed body field returns a typed refusal: "+key)
	for key: String in ["valid","dataset_id","scale_height"]:
		for value: Variant in [null,{},[],true]:
			var invalid:=gear.duplicate(true);invalid[key]=value
			if key=="valid" and value is bool: continue
			_check(not Bind.bind(body,invalid,stroke,.45,feet).valid,"Malformed equipment field returns a typed refusal: "+key)
	var detached:=body.duplicate(true);detached.sockets.primary_hand+=Vector2(10,0)
	var unchanged:=Bind.bind(detached,gear,stroke,.45,feet)
	_check(unchanged.valid and unchanged.sample.sockets==detached.sockets,"Binder cannot fake a drawn palm to make a deficient body pass")
	_check(Renderer.prepare(unchanged.sample,gear,feet).reason_code=="detached_grip","Existing compositor still refuses the deficient body")
	var main: Node=load("res://scripts/main.gd").new()
	main.hero=feet;main.semantic_motion_preview=true;main.active_mining_stroke=stroke.duplicate(true)
	var authored: Dictionary=main.semantic_action_pose("hero",feet,Vector2.UP,"pickaxe",.45,47,0,true)
	_check(not authored.is_empty() and Renderer.prepare(authored.sample,authored.equipment,feet).valid,"Main uses the shared binder before its ordinary compositor")
	_check(main.semantic_action_pose("hero",feet,Vector2.UP,"pickaxe",.45,94,0,true).is_empty(),"Physical world binding cannot silently scale its reach for another size")
	main.tool_action="pickaxe";main.tool_action_facing=Vector2.UP
	main.tool_action_timer=.42-.189
	_check(absf(main.motion_snapshot().phase-.45)<.000001,"Empty swing advances the body on the real path clock")
	main.mining_stroke_contact_elapsed=.1664920718;main.tool_action_timer=.42-.2
	_check(absf(main.motion_snapshot().phase-.3964096948)<.000001,"Confirmed contact holds its actual reached phase")
	main.tool_action_timer=.42-.315
	_check(absf(main.motion_snapshot().phase-.1982048474)<.000001,"Halfway recovery traverses half the reached prefix")
	main.cancel_tool_action()
	_check(main.active_mining_stroke.is_empty() and main.motion_snapshot().equipment_kind.is_empty(),"Cancellation clears the physical and visual stroke together")
	_check(main.semantic_action_pose("hero",feet,Vector2.UP,"pickaxe",.45,47,0,true).is_empty(),"A selected trajectory requires its captured stroke and cannot invent one")
	main.free()
	fixture.actors.hero.families.pickaxe.directions.up.erase("rigid_trajectory")
	Motion._manifest=fixture.duplicate(true)
	_check(Motion.sample("hero","pickaxe","up",.45).rigid_trajectory=="","Older static clips keep ordinary composition")
	fixture.actors.hero.families.pickaxe.directions.up.rigid_trajectory=[]
	Motion._manifest=fixture.duplicate(true)
	_check(Motion.sample("hero","pickaxe","up",.45).is_empty(),"Malformed path declaration cannot become an ordinary pose")
	Motion._manifest=production;Motion._loaded=true
	_check(FileAccess.get_sha256(Motion.MANIFEST_PATH)==source_sha,"Production manifest is never rewritten")
	for failure: String in failures: push_error(failure)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var file:=FileAccess.open("res://test-results/mining_pose.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"failures":failures,"scope":"Pure N03 static body and synthetic clock contracts; no cycle, draw/input or artwork acceptance."},"\t"));file.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d captured mining-pose binding checks; no animation approval"%checks)
	quit(0 if failures.is_empty() else 1)
