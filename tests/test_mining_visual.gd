extends SceneTree
## Synthetic opaque textures and authored value fixtures, not approved game art.
## Exercises action-local capture, exact seams and the shared physical guards.
const Visual=preload("res://scripts/mining_visual.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Pose=preload("res://scripts/mining_pose.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Work=preload("res://scripts/work_intent.gd")
const STARTER="res://synthetic/mining/starter.png"
const COPPER="res://synthetic/mining/copper.png"
const IRON="res://synthetic/mining/iron.png"
const LONG="res://synthetic/mining/long.png"
const BODY="res://synthetic/mining/body.png"
var checks:=0
var failures: Array[String]=[]
var textures: Dictionary={}
var resolver_calls:=0

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value: failures.append(label)

func _texture(width: int,height: int,color: Color) -> Texture2D:
	var image:=Image.create(width,height,false,Image.FORMAT_RGBA8)
	image.fill(color)
	return ImageTexture.create_from_image(image)

func _resolve(path: String) -> Texture2D:
	resolver_calls+=1
	return textures.get(path)

func _pair(vector: Vector2) -> Array: return [float(vector.x),float(vector.y)]

func _fixture(feet: Vector2,registration: Vector2=Vector2.ZERO,tier: int=1,path: String=COPPER) -> Dictionary:
	var canvas:=Vector2(40,56)
	var tool: Dictionary={"path":STARTER,"canvas":canvas,"grip_primary":Vector2(14,32),"grip_secondary":Vector2(14,24),"working_edge":Vector2(24,9)}
	var keys: Array=[{"phase":0.0,"tip":Vector2(12,-33),"rotation":deg_to_rad(30)},
		{"phase":.4,"tip":Vector2(20,-12),"rotation":PI/2},
		{"phase":.7,"tip":Vector2(20,-12),"rotation":PI/2}]
	var profile: Dictionary={"schema_version":1,"revision":"synthetic-preparation-01","duration":.42,"directions":{"0":{"keys":keys,"active_from":.4,"active_to":.7,"tool":tool}}}
	var stroke:=Stroke.capture(profile,Work.capture(feet,Vector2.RIGHT,"synthetic-mineral","pickaxe",tier,17))
	var pivot:=Vector2(32,60)
	# Authored local values are fixed once, never inverted from a world grip.
	var local_stroke:=stroke.duplicate(true);local_stroke.origin=Vector2.ZERO
	var rigid:=Stroke.sample(local_stroke,.4*.42)
	var primary:=pivot-registration+Vector2(rigid.origin)/Stroke.SCALE
	var secondary: Vector2=primary+(tool.grip_secondary-tool.grip_primary).rotated(rigid.rotation)
	var canonical: Dictionary={"start_phase":.3,"layers":[{"path":BODY,"rect":[0,0,64,64],"depth":0}],
		"sockets":{"primary_hand":_pair(primary),"secondary_hand":_pair(secondary),"secondary_active":true},
		"tool":{"view_id":"canonical","visible":true,"origin":_pair(primary),"rotation":rigid.rotation,"depth":10}}
	var first:=canonical.duplicate(true)
	first.start_phase=0.0;first.sockets.primary_hand=[20.0,45.0];first.sockets.secondary_hand=[20.0,45.0];first.sockets.secondary_active=false
	first.tool={"view_id":"preparation","visible":true,"origin":[20.0,45.0],"rotation":-.35,"depth":10}
	var boundary:=canonical.duplicate(true);boundary.start_phase=.4
	var final:=canonical.duplicate(true);final.start_phase=.7
	var clip: Dictionary={"authored_inert_preparation":true,"revision":1,"dataset_id":"synthetic-mining-set","review_status":"approved",
		"rigid_trajectory":stroke.revision,"canvas":[64,64],"pivot":_pair(pivot),"registration_offset":_pair(registration),"scale_height":56.0,
		"contact_phase":.4,"contact_frame":2,"contact_native":_pair(pivot-registration+Vector2(25,-12)/Stroke.SCALE),"frames":[first,canonical,boundary,final]}
	var view: Dictionary={"id":"canonical","dataset_id":clip.dataset_id,"path":path,"rect":[0,0,40,56],"grip_primary":[14,32],"grip_secondary":[14,24],"working_edge":[24,9],"scale_height":56,
		"segments":[{"rect":[0,0,40,33],"depth_offset":0},{"rect":[0,33,40,23],"depth_offset":-20}]}
	var prep:=view.duplicate(true)
	prep.id="preparation";prep.path=LONG;prep.rect=[0,0,48,64];prep.grip_primary=[14,40];prep.grip_secondary=[14,32];prep.working_edge=[24,9];prep.erase("segments")
	return {"sources":{"valid":true,"enabled":true,"reason_code":"","actor":"hero","family":"pickaxe","direction":"right","tier":tier,"clip":clip,"views":{"canonical":view,"preparation":prep}},"stroke":stroke}

func _configured(fixture: Dictionary,feet: Vector2) -> RefCounted:
	var capture:=Visual.new()
	var result:=capture.configure(fixture.sources,fixture.stroke,feet,_resolve)
	_check(result.valid,"Synthetic capture configures: "+str(result.get("reason_code")))
	return capture

func _reject_sources(fixture: Dictionary,feet: Vector2,label: String) -> void:
	var capture:=Visual.new()
	var result:=capture.configure(fixture.sources,fixture.stroke,feet,_resolve)
	_check(not result.valid and not str(result.reason_code).is_empty(),label)
	_check(capture.stroke_snapshot().is_empty() and not capture.resolve(.1,feet,47,"right",1).valid,"No partial capture survives: "+label)

func _displacement_contract() -> void:
	for registration: Vector2 in [Vector2.ZERO,Vector2(0,2)]:
		var local_author:=_fixture(Vector2.ZERO,registration)
		var raw_sources: Dictionary=local_author.sources.duplicate(true)
		for origin: Vector2 in [Vector2.ZERO,Vector2(200.25,200.75),Vector2(-52.125,-17.5),Vector2(1000.75,900.125)]:
			var fixture:=_fixture(origin,registration)
			_check(fixture.sources==raw_sources,"Authored local clip/views remain identical across world origins")
			fixture.sources=raw_sources.duplicate(true)
			for initial_delta: Vector2 in [Vector2(.009,0),Vector2(-.009,0),Vector2(.006,-.006)]:
				var feet:=origin+initial_delta
				var capture:=_configured(fixture,feet)
				var original:=fixture.duplicate(true)
				for phase: float in [.1,.4-1e-9,.4,.55,.7]:
					var resolved: Dictionary=capture.resolve(phase,feet,47,"right",1)
					_check(resolved.valid,"Small valid displacement configures and resolves both branches")
					if not resolved.valid:continue
					var authored:=Semantic.decode_sample("hero","pickaxe","right",phase,fixture.sources.clip)
					var expected_origin: Vector2
					if phase<.4:
						expected_origin=Vector2(authored.tool.origin)
						expected_origin+=(Vector2(fixture.stroke.origin)-feet)/Stroke.SCALE
						_check(resolved.sample.tool.rotation==authored.tool.rotation,"Inert displacement leaves authored rotation literal")
					else:
						var gear:=Semantic.decode_equipment(fixture.sources.views.canonical)
						var bound:=Pose.bind(authored,gear,fixture.stroke,phase,feet)
						expected_origin=bound.sample.tool.origin
						_check(bound.working_tip==Stroke.sample(fixture.stroke,phase*fixture.stroke.duration).tip,"Canonical correction never moves the original world working tip")
					_check(resolved.sample.tool.origin==expected_origin,"Captured-origin delta is applied once, in the binder order")
					_check(resolved.sample.sockets==authored.sockets and resolved.sample.layers==authored.layers,"Small displacement never moves drawn palms or layers")
				var before: Dictionary=capture.resolve(.4-1e-9,feet,47,"right",1)
				var boundary: Dictionary=capture.resolve(.4,feet,47,"right",1)
				if before.valid and boundary.valid:
					_check(Renderer.prepare(before.sample,before.equipment,feet).commands==Renderer.prepare(boundary.sample,boundary.equipment,feet).commands,"Compensated authored bridge matches the active boundary exactly")
				# A later query uses its new accepted feet, not a compensation baked
				# into the captured raw clip during configure.
				var later_feet:=origin+Vector2(-.006,.006)
				for elapsed: float in [.2,.31,.36,.419999,.42]:
					var phase: float=Stroke.visual_time(fixture.stroke,elapsed,.168)/fixture.stroke.duration
					var resolved: Dictionary=capture.resolve(phase,later_feet,47,"right",1)
					_check(resolved.valid,"Reverse visual clock still resolves with a different accepted displacement")
					if not resolved.valid:continue
					_check(resolved.source_mode==("authored_preparation" if phase<.4 else "canonical_stroke"),"Withdrawal selects by visual phase after compensation")
					if phase<.4:
						var authored:=Semantic.decode_sample("hero","pickaxe","right",phase,fixture.sources.clip)
						var expected: Vector2=authored.tool.origin
						expected+=(Vector2(fixture.stroke.origin)-later_feet)/Stroke.SCALE
						_check(resolved.sample.tool.origin==expected,"Returning inert pose receives only the current single delta")
				_check(fixture==original,"Configure, displacement and reverse queries preserve source/profile values")
			for phase: float in [.1,.4]:
				var capture:=_configured(fixture,origin)
				_check(capture.resolve(phase,origin+Vector2(.0105,0),47,"right",1).reason_code=="actor_moved","Existing movement limit remains active in both branches")
			_reject_sources(fixture,origin+Vector2(.0105,0),"Configure cannot bypass the original feet guard")

func _run() -> void:
	textures={BODY:_texture(64,64,Color.DARK_CYAN),STARTER:_texture(40,56,Color.GRAY),COPPER:_texture(40,56,Color.ORANGE),IRON:_texture(40,56,Color.SILVER),LONG:_texture(48,64,Color.BROWN)}
	Semantic.reload()
	var old_manifest:=Semantic._manifest.duplicate(true)
	var old_loaded:=Semantic._loaded
	var feet:=Vector2(200.25,200.75)
	var fixture:=_fixture(feet)
	var original:=fixture.duplicate(true)
	var capture:=_configured(fixture,feet)
	_check(fixture==original,"Capture never mutates source clip, views or physical input")
	var snapshot: Dictionary=capture.stroke_snapshot()
	var expected: Dictionary=fixture.stroke.duplicate(true)
	expected.profile_tool_path=STARTER;expected.tool.path=COPPER
	_check(snapshot==expected,"Only tier path is linked; original representative path remains provenance")
	_check(snapshot.keys==fixture.stroke.keys and snapshot.origin==feet,"Tier binding cannot alter physical keys or origin")
	var calls_after_capture:=resolver_calls
	for phase: float in [0.0,.08,.299999999,.3,.399999999,.4,.55,.7]:
		var resolved: Dictionary=capture.resolve(phase,feet,47,"right",1)
		_check(resolved.valid,"Selected phase remains drawable: %s (%s)"%[phase,resolved.get("reason_code")])
		if not resolved.valid: continue
		_check(resolved.source_mode==("authored_preparation" if phase<.4 else "canonical_stroke"),"Boundary equality uses canonical transform")
		_check(not resolved.has("physical_tip") and not resolved.has("physical_active"),"Visual diagnostics cannot authorize resource effects")
		var draw:=Renderer.prepare(resolved.sample,resolved.equipment,feet)
		_check(draw.valid and resolved.visual_edge==draw.working_edge,"Visual edge is the ordinary compositor's real rendered edge")
		if phase<.3:
			_check(resolved.equipment.path==LONG and not resolved.sample.sockets.secondary_active,"One-hand authored preparation retains its own view and real primary palm")
		else:
			_check(resolved.equipment.path==COPPER and draw.primary_error<=2 and draw.secondary_error<=2,"Canonical grip geometry remains valid")
	_check(resolver_calls==calls_after_capture,"Resolve never reloads textures or hashes files per frame")
	var left: Dictionary=capture.resolve(.4-1e-9,feet,47,"right",1)
	var right: Dictionary=capture.resolve(.4,feet,47,"right",1)
	_check(Renderer.prepare(left.sample,left.equipment,feet).commands==Renderer.prepare(right.sample,right.equipment,feet).commands,"Authored bridge and canonical boundary have the exact same effective draw")
	# Pending/contact consumption changes the clock's direction, not the source.
	for elapsed: float in [.05,.2,.3,.36,.419999,.42]:
		var phase: float=Stroke.visual_time(snapshot,elapsed,.168)/snapshot.duration
		var resolved: Dictionary=capture.resolve(phase,feet,47,"right",1)
		_check(resolved.valid,"Frozen clip survives contact hold and reverse extraction")
		_check(resolved.source_mode==("authored_preparation" if phase<.4 else "canonical_stroke"),"Withdrawal uses visual phase, not elapsed active state")
	# A returned dictionary, the inputs and the live catalog are all adversarially mutable.
	var baseline: Dictionary=capture.resolve(.1,feet,47,"right",1)
	var escaped: Dictionary=capture.resolve(.1,feet,47,"right",1)
	escaped.sample.layers[0].path="res://bad.png";escaped.equipment.grip_primary=Vector2.ZERO
	snapshot.tool.path="res://bad.png";snapshot.keys[0].tip=Vector2.INF
	fixture.sources.clip.frames[0].layers.clear();fixture.sources.views.preparation.path="res://bad.png";fixture.stroke.keys.clear()
	Semantic._manifest={};Semantic._loaded=true
	_check(capture.resolve(.1,feet,47,"right",1)==baseline,"Returned values, input edits and catalog removal cannot alter a captured preparation")
	Semantic.reload()
	_check(capture.resolve(.1,feet,47,"right",1)==baseline,"Reloading the production catalog cannot replace a captured preparation")
	_check(capture.stroke_snapshot()==expected,"Returned physical snapshots cannot poison later copies")
	for phase: float in [-.001,.70000001,1.0,INF,-INF,NAN]:
		_check(not capture.resolve(phase,feet,47,"right",1).valid,"Invalid phase is refused before any decoder clamp")
	for phase: float in [.1,.5]:
		_check(not capture.resolve(phase,feet+Vector2(1,0),47,"right",1).valid,"Movement guard applies to both authored and canonical branches")
		_check(not capture.resolve(phase,Vector2.INF,47,"right",1).valid,"Nonfinite actor cannot bypass inert-branch guard")
		_check(not capture.resolve(phase,feet,94,"right",1).valid,"Action cannot silently double its world scale")
		_check(not capture.resolve(phase,feet,NAN,"right",1).valid,"Nonfinite scale is refused")
		_check(not capture.resolve(phase,feet,47,"up",1).valid,"Direction cannot be retargeted after capture")
		_check(not capture.resolve(phase,feet,47,"right",0).valid,"Captured tier cannot fall back to starter")
	for registration: Vector2 in [Vector2.ZERO,Vector2(0,2)]:
		for origin: Vector2 in [Vector2.ZERO,Vector2(-52.125,-17.5),Vector2(1000.75,900.125)]:
			var registered:=_fixture(origin,registration,2,IRON)
			var local:=_configured(registered,origin)
			_check(local.resolve(.1,origin,47,"right",2).valid and local.resolve(.4,origin,47,"right",2).valid,"Fractional origin and registration are applied exactly once")
			_check(local.stroke_snapshot().tool.path==IRON,"Fresh action captures its own exact iron tier")
	_displacement_contract()
	fixture=_fixture(feet)
	var json_fixture:=fixture.duplicate(true)
	json_fixture.sources.clip=JSON.parse_string(JSON.stringify(fixture.sources.clip))
	json_fixture.sources.views=JSON.parse_string(JSON.stringify(fixture.sources.views))
	_check(json_fixture.sources.clip.revision is float and json_fixture.sources.clip.frames[0].layers[0].depth is float,"Raw fixture actually passed through Godot JSON numeric decoding")
	var json_capture:=_configured(json_fixture,feet)
	if not json_capture.resolve(.4,feet,47,"right",1).valid:
		var json_body:=Semantic.decode_sample("hero","pickaxe","right",.4,json_fixture.sources.clip)
		var json_gear:=Semantic.decode_equipment(json_fixture.sources.views.canonical)
		var json_bound:=Pose.bind(json_body,json_gear,json_fixture.stroke,.4,feet)
		var json_authored_draw:=Renderer.prepare(json_body,json_gear,feet)
		var json_bound_draw:=Renderer.prepare(json_bound.sample,json_gear,feet)
		var differences: Array=[]
		for index: int in json_authored_draw.commands.size():
			if json_authored_draw.commands[index]!=json_bound_draw.commands[index]:
				var authored_command: Dictionary=json_authored_draw.commands[index]
				var bound_command: Dictionary=json_bound_draw.commands[index]
				var authored_transform:=Transform2D(authored_command.rotation,Vector2.ONE*authored_command.factor,0.0,authored_command.origin)
				var bound_transform:=Transform2D(bound_command.rotation,Vector2.ONE*bound_command.factor,0.0,bound_command.origin)
				differences.append({"authored":authored_command,"bound":bound_command,"canvas_transform_exact_equal":authored_transform==bound_transform,"authored_transform":authored_transform,"bound_transform":bound_transform})
		DirAccess.make_dir_recursive_absolute("res://test-results")
		var debug:=FileAccess.open("res://test-results/mining_visual_json_seam_debug.json",FileAccess.WRITE)
		debug.store_string(JSON.stringify({"authored_rotation":json_body.tool.rotation,"bound_rotation":json_bound.sample.tool.rotation,"rotation_delta":json_body.tool.rotation-json_bound.sample.tool.rotation,"command_differences":differences},"\t",true,true));debug.close()
	_check(json_capture.resolve(.1,feet,47,"right",1)==baseline,"JSON numeric representation preserves the authored preparation")
	_check(json_capture.resolve(.4,feet,47,"right",1).valid,"JSON-decoded depths retain the exact canonical boundary")
	for value: Variant in [true,.5,"1",INF,NAN,9223372036854775808.0]:
		for field: String in ["revision","contact_frame"]:
			var malformed:=json_fixture.duplicate(true);malformed.sources.clip[field]=value
			_reject_sources(malformed,feet,"Raw JSON integral field never coerces non-integer/bool/text/overflow: "+field)
		var malformed:=json_fixture.duplicate(true);malformed.sources.clip.frames[0].layers[0].depth=value
		_reject_sources(malformed,feet,"Body depth refuses non-integral or unsafe raw value")
		malformed=json_fixture.duplicate(true);malformed.sources.clip.frames[0].tool.depth=value
		_reject_sources(malformed,feet,"Tool depth refuses non-integral or unsafe raw value")
		malformed=json_fixture.duplicate(true);malformed.sources.views.canonical.segments[0].depth_offset=value
		_reject_sources(malformed,feet,"Segment depth refuses non-integral or unsafe raw value")
	for field: String in ["authored_inert_preparation","revision","dataset_id","rigid_trajectory","review_status","canvas","pivot","registration_offset","scale_height","contact_native","contact_phase","contact_frame","frames"]:
		var invalid:=fixture.duplicate(true);invalid.sources.clip[field]=null
		_reject_sources(invalid,feet,"Malformed opt-in clip is refused atomically: "+field)
	for field: String in ["start_phase","layers","sockets","tool"]:
		var invalid:=fixture.duplicate(true);invalid.sources.clip.frames[0][field]=null
		_reject_sources(invalid,feet,"Malformed frame is refused before raw decoder: "+field)
	for field: String in ["primary_hand","secondary_hand","secondary_active"]:
		var invalid:=fixture.duplicate(true);invalid.sources.clip.frames[0].sockets[field]=null
		_reject_sources(invalid,feet,"Malformed palm metadata is refused before decoder: "+field)
	for field: String in ["view_id","visible","origin","rotation","depth"]:
		var invalid:=fixture.duplicate(true);invalid.sources.clip.frames[0].tool[field]=null
		_reject_sources(invalid,feet,"Malformed tool pose is refused before decoder: "+field)
	for field: String in ["id","dataset_id","path","rect","scale_height","grip_primary","grip_secondary","working_edge","segments"]:
		var invalid:=fixture.duplicate(true);invalid.sources.views.canonical[field]=null
		_reject_sources(invalid,feet,"Malformed equipment is refused before decoder: "+field)
	for field: String in ["revision","duration","origin","heading","active_from","active_to","keys","tool"]:
		var invalid:=fixture.duplicate(true);invalid.stroke[field]=null
		_reject_sources(invalid,feet,"Malformed physical capture returns typed refusal: "+field)
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		var invalid:=fixture.duplicate(true);invalid.sources.views.canonical[anchor][0]+=1
		_reject_sources(invalid,feet,"Tier geometry cannot be substituted silently: "+anchor)
	var invalid:=fixture.duplicate(true);invalid.sources.clip.frames.remove_at(2)
	_reject_sources(invalid,feet,"Canonical boundary requires an exact frame key")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames.remove_at(1)
	_reject_sources(invalid,feet,"Earlier unrelated preparation cannot serve as an exact bridge")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[1].sockets.primary_hand[0]+=.25
	_reject_sources(invalid,feet,"Bridge palms must literally match the canonical boundary")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[1].layers[0].depth=-1
	_reject_sources(invalid,feet,"Bridge body ordering cannot jump at activation")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[1].tool.depth=11
	_reject_sources(invalid,feet,"Bridge tool ordering cannot jump at activation")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[1].tool.origin[0]+=1;invalid.sources.clip.frames[2].tool.origin[0]+=1
	_reject_sources(invalid,feet,"Identical raw frames still need the canonical effective transform")
	invalid=fixture.duplicate(true)
	invalid.sources.clip.frames[1].tool.origin[0]+=.000004;invalid.sources.clip.frames[2].tool.origin[0]+=.000004
	var original_boundary:=Semantic.decode_sample("hero","pickaxe","right",.4,fixture.sources.clip)
	var changed_boundary:=Semantic.decode_sample("hero","pickaxe","right",.4,invalid.sources.clip)
	var canonical_gear:=Semantic.decode_equipment(fixture.sources.views.canonical)
	_check(original_boundary.tool.origin!=changed_boundary.tool.origin,"Adversarial native change survives Vector2 decoding")
	_check(Renderer.prepare(original_boundary,canonical_gear,feet).commands==Renderer.prepare(changed_boundary,canonical_gear,feet).commands,"One native ULP may be hidden at a convenient raster origin")
	var native_refusal:=Visual.new().configure(invalid.sources,invalid.stroke,feet,_resolve)
	_check(not native_refusal.valid and native_refusal.reason_code=="canonical_native_origin_mismatch","Canonical native equality refuses a hidden origin mismatch without epsilon")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[1].tool.rotation+=.0001;invalid.sources.clip.frames[2].tool.rotation+=.0001
	_reject_sources(invalid,feet,"A real matrix rotation change is refused even if palms stay within2px")
	var authored_origin:=Vector2(fixture.sources.clip.frames[2].tool.origin[0],fixture.sources.clip.frames[2].tool.origin[1])
	var authored_world: Vector2=feet+(authored_origin-Vector2(32,60))*Stroke.SCALE
	var subpixel_shift: float=roundf(authored_world.x)+.5001-authored_world.x
	_check(subpixel_shift>0 and subpixel_shift<1,"Adversarial input shift is subpixel in world space")
	invalid=fixture.duplicate(true)
	invalid.sources.clip.frames[1].tool.origin[0]+=subpixel_shift/Stroke.SCALE;invalid.sources.clip.frames[2].tool.origin[0]+=subpixel_shift/Stroke.SCALE
	_reject_sources(invalid,feet,"Subpixel change crossing a round threshold cannot be hidden by grip tolerance")
	invalid=fixture.duplicate(true);invalid.sources.views.alternate=invalid.sources.views.canonical.duplicate(true)
	invalid.sources.views.alternate.id="alternate";invalid.sources.views.alternate.segments[1].depth_offset=-19
	invalid.sources.clip.frames[1].tool.view_id="alternate"
	_reject_sources(invalid,feet,"An alternate rigid partition cannot replace the exact bridge view")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[3].tool.view_id="preparation"
	_reject_sources(invalid,feet,"An active frame cannot switch to a different tool view")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[3].tool.visible=false
	_reject_sources(invalid,feet,"An active tool cannot disappear while its physical stroke remains")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[0].sockets.primary_hand=[40,20]
	_reject_sources(invalid,feet,"A detached authored palm is refused by the shared compositor")
	invalid=fixture.duplicate(true);invalid.sources.clip.frames[0].layers[0].rect=[1,0,64,64]
	_reject_sources(invalid,feet,"Body atlas region outside the resolved texture fails before action commit")
	invalid=fixture.duplicate(true);invalid.sources.views.erase("preparation")
	_reject_sources(invalid,feet,"Missing authored view does not fall back to another tier or view")
	invalid=fixture.duplicate(true);invalid.sources.views.canonical.rect=[1,0,40,56]
	_reject_sources(invalid,feet,"Canonical physical tool cannot use an atlas offset")
	invalid=fixture.duplicate(true);invalid.sources.views.canonical.segments[1].rect=[0,34,40,22]
	_reject_sources(invalid,feet,"Rigid partitions cannot silently omit tool pixels")
	invalid=fixture.duplicate(true);invalid.sources.views.canonical.segments[1].rect=[0,32,40,24]
	_reject_sources(invalid,feet,"Rigid partitions cannot overlap")
	var copper_texture: Texture2D=textures[COPPER]
	textures[COPPER]=_texture(80,56,Color.ORANGE)
	_reject_sources(fixture,feet,"Canonical source must be the complete PNG, not a same-size crop of another canvas")
	textures[COPPER]=copper_texture
	var body_texture: Texture2D=textures[BODY]
	textures.erase(BODY)
	_reject_sources(fixture,feet,"Missing body layer fails capture atomically")
	textures[BODY]=body_texture
	# Out-of-domain phases declare sources only. Reachable poses are validated
	# exactly as resolve will compose them, rather than using unused raw tools.
	var outside:=fixture.duplicate(true)
	var unreachable: Dictionary=outside.sources.clip.frames[-1].duplicate(true)
	unreachable.start_phase=.9;unreachable.tool.origin=[1,1]
	outside.sources.clip.frames.append(unreachable)
	var outside_capture:=_configured(outside,feet)
	_check(outside_capture.resolve(.7,feet,47,"right",1).valid and not outside_capture.resolve(.9,feet,47,"right",1).valid,"Declared unreachable frame does not become a bindable visual phase")
	unreachable.layers[0].path="res://synthetic/mining/unavailable_outside.png"
	_reject_sources(outside,feet,"Even unreachable phases require available declared raster sources")
	var active:=fixture.duplicate(true);active.sources.clip.frames[-1].tool.origin=[1,1]
	var active_capture:=_configured(active,feet+Vector2(.009,0))
	_check(active_capture.resolve(.7,feet+Vector2(.009,0),47,"right",1).valid,"Active frame prevalidation uses its real bound representation")
	var clipped:=fixture.duplicate(true);clipped.stroke.keys[0].phase=.1
	var clipped_capture:=_configured(clipped,feet+Vector2(.009,0))
	_check(clipped_capture.resolve(.1,feet+Vector2(.009,0),47,"right",1).valid,"A frame beginning outside the domain is checked at its first reachable phase")
	_check(not clipped_capture.resolve(0,feet,47,"right",1).valid,"Clipped source coverage does not expand the physical phase domain")
	_check(not Visual.new().configure(fixture.sources,fixture.stroke,feet,Callable()).valid,"Missing resolver is a typed refusal")
	# A committed capture is write-once, including attempts with invalid inputs.
	invalid=fixture.duplicate(true);invalid.sources.enabled=false
	var stable_snapshot: Dictionary=capture.stroke_snapshot()
	var stable_pose: Dictionary=capture.resolve(.1,feet,47,"right",1)
	var recapture: Dictionary=capture.configure(invalid.sources,invalid.stroke,feet,_resolve)
	_check(not recapture.valid and recapture.reason_code=="already_configured","Invalid recapture is refused before changing an existing action")
	_check(capture.stroke_snapshot()==stable_snapshot and capture.resolve(.1,feet,47,"right",1)==stable_pose,"Invalid recapture cannot corrupt committed metadata or pose")
	var iron_fixture:=_fixture(feet,Vector2.ZERO,2,IRON)
	recapture=capture.configure(iron_fixture.sources,iron_fixture.stroke,feet,_resolve)
	_check(not recapture.valid and recapture.reason_code=="already_configured","Even a valid different tier cannot replace an action in place")
	_check(capture.stroke_snapshot()==stable_snapshot and capture.resolve(.1,feet,47,"right",1)==stable_pose,"Valid recapture leaves the original tier and pose intact")
	var retry:=Visual.new()
	_check(not retry.configure(invalid.sources,invalid.stroke,feet,_resolve).valid and retry.stroke_snapshot().is_empty(),"An initial failed capture commits nothing")
	_check(retry.configure(fixture.sources,fixture.stroke,feet,_resolve).valid,"A never-configured object may retry corrected initial sources")
	# Exercise source selection independently of disk artifacts or approved art.
	var tiers: Dictionary={"copper":fixture.sources.views.duplicate(true)}
	Semantic._manifest={"actors":{"hero":{"families":{"pickaxe":{"directions":{"right":fixture.sources.clip.duplicate(true)}}}}},"equipment":{"pickaxe":tiers}}
	Semantic._loaded=true
	var selected:=Semantic.capture_sources("hero","pickaxe","right",1)
	_check(selected.valid and selected.enabled,"Explicit opt-in captures referenced copper sources")
	_check(not Semantic.capture_sources("hero","pickaxe","right",0).valid,"Source selection cannot borrow copper for missing starter")
	Semantic._manifest.actors.hero.families.pickaxe.directions.right.authored_inert_preparation=false
	var legacy:=Semantic.capture_sources("hero","pickaxe","right",0)
	_check(legacy.valid and not legacy.enabled,"False flag preserves the separate legacy path")
	Semantic._manifest.actors.hero.families.pickaxe.directions.right.erase("authored_inert_preparation")
	_check(not Semantic.capture_sources("hero","pickaxe","right",0).enabled,"Absent flag also preserves legacy selection")
	Semantic._manifest=old_manifest;Semantic._loaded=old_loaded
	for failure: String in failures: push_error(failure)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/mining_visual.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"scope":"Synthetic action-local visual capture; no artwork, gesture, contact/input or production publication approval."},"\t"));output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d frozen mining-visual checks; synthetic fixtures only"%checks)
	quit(0 if failures.is_empty() else 1)
