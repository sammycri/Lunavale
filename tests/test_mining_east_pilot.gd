extends SceneTree
## Logical profile/capture checks. Default fixture is explicitly NOT mining art.
const Pilot=preload("res://scripts/review/mining_east_pilot.gd")
const Fixture=preload("res://tests/mining_east_pilot_fixture.gd")
const Work=preload("res://scripts/work_intent.gd")
const Actions=preload("res://scripts/action_definitions.gd")
var checks:=0
var failures: Array[String]=[]
var textures: Dictionary={}
var samples: Array[Dictionary]=[]
var output_root:="res://test-results/mining_east_pilot_logic"

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)

func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures.get(path) as Texture2D

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/review/mining_east_pilot.gd","res://scripts/action_definitions.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://tests/mining_east_pilot_fixture.gd","res://tests/test_mining_east_pilot.gd",Fixture.BODY,Fixture.TOOL,"res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	var before:=_hashes()
	var raw:=Fixture.build()
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Published clock remains420/210ms")
	_check(Pilot.validate_profile(raw,Callable(self,"_texture")).valid,"Synthetic profile passes structural/source validation, without artistic claim")
	var parsed: Variant=JSON.parse_string(JSON.stringify(raw))
	_check(parsed is Dictionary and Pilot.validate_profile(parsed,Callable(self,"_texture")).valid,"Real JSON numeric roundtrip remains accepted without truncating schema/anchors")
	_clock()
	_capture(raw)
	_rejections()
	_translation(raw)
	var after:=_hashes()
	_check(before==after,"Code, fixture, own source pixels and user config stay byte-identical")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report: Dictionary={"checks":checks,"failures":failures,"samples":samples,"sources_before":before,"sources_after":after,
		"scope":"Logical clock/profile/immutable source checks only. Synthetic five repeated idle rasters and numeric sockets are not mining animation, anatomical palms or artistic approval. Finite adversarial translations are not proof over all origins."}
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write logical pilot report")
	print("%s: %d east-mining pilot logical checks; %d failures; synthetic geometry only"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _clock() -> void:
	for entry: Array in [[-1.0,0],[0.0,0],[0.099999,0],[0.100,1],[0.139999,1],[0.140,2],[0.179999,2],[0.180,3],[0.399999,3],[0.400,4],[0.475,4],[1.0,4]]:
		_check(Pilot.key_for_elapsed(float(entry[0]))==int(entry[1]),"Five nominal hold boundaries: "+str(entry))
	_check(Pilot.phase_for_elapsed(-1)==0.0 and Pilot.phase_for_elapsed(0.475)==1.0 and Pilot.phase_for_elapsed(1.0)==1.0,"One-shot raw phase clamps without looping")
	for invalid: float in [INF,-INF,NAN]:
		_check(Pilot.phase_for_elapsed(invalid)==INF and Pilot.key_for_elapsed(invalid)==-1,"Nonfinite clock rejected")
	for rate: int in [30,60,144]:
		var contacts:=0
		for tick: int in range(1,ceili(0.55*float(rate))+1):
			var previous: float=float(tick-1)/float(rate)
			var elapsed: float=float(tick)/float(rate)
			if previous<0.14 and elapsed>=0.14: contacts+=1
			var expected:=0 if elapsed<0.1 else 1 if elapsed<0.14 else 2 if elapsed<0.18 else 3 if elapsed<0.4 else 4
			_check(Pilot.key_for_elapsed(elapsed)==expected,"Raw key follows nominal time at%dHz"%rate)
		_check(contacts==1,"Single nominal contact crossing at%dHz"%rate)

func _capture(raw: Dictionary) -> void:
	var origin:=Vector2(800.25,688.75)
	var intent:=Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",0,1)
	var pilot:=Pilot.new()
	_check(pilot.configure(raw,intent,Callable(self,"_texture")).valid,"Capture source/value copy for one explicit east gesture")
	var original:=pilot.snapshot()
	var changed:=raw.duplicate(true)
	changed.clip.frames[0].tool.origin=[0,0]
	changed.duration_seconds=0.1
	_check(not pilot.configure(changed,intent,Callable(self,"_texture")).valid,"Configured capture cannot be replaced")
	var outward:=pilot.snapshot()
	outward.clip.frames[0].tool.origin=[0,0]
	outward.intent.origin=Vector2.ZERO
	_check(pilot.snapshot()==original,"Returned snapshot has no mutable alias")
	_check(pilot.duration_seconds()==0.475 and pilot.contact_seconds()==0.14,"Clock belongs to the capture")
	var texture_before:=pilot.texture(Fixture.BODY)
	textures[Fixture.BODY]=null
	_check(pilot.texture(Fixture.BODY)==texture_before,"Resolver replacement after capture cannot swap a retained raster")
	textures.erase(Fixture.BODY)
	for index: int in range(5):
		var phase: float=float(Pilot.KEY_STARTS[index])/Pilot.DURATION_SECONDS
		var resolved:=pilot.resolve(phase,origin,47,"right",0,"stone")
		_check(resolved.valid and resolved.sample.frame==index,"Capture selects declared key"+str(index))
	_check(pilot.resolve(1.0,origin,47,"right",0,"stone").sample.frame==4,"Phase1 stays at final key, never wraps")
	_check(not pilot.resolve(0,origin+Vector2(1,0),47,"right",0,"stone").valid,"Moved actor refused rather than pose compensation")
	_check(not pilot.resolve(0,origin,47,"right",0,"farm").valid,"Changed region refused")
	_check(not pilot.resolve(0,origin,46,"right",0,"stone").valid,"Scale substitution refused")
	_check(not pilot.resolve(0,origin,47,"left",0,"stone").valid,"Direction substitution refused")
	_check(not pilot.resolve(0,origin,47,"right",3,"stone").valid,"Tier substitution refused")
	_check(not pilot.resolve(INF,origin,47,"right",0,"stone").valid,"Nonfinite sample refused")
	for bad_intent: Dictionary in [Work.capture(origin,Vector2.DOWN,"stone","pickaxe",0,1),Work.capture(origin,Vector2.RIGHT,"stone","rod",0,1),Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",3,1)]:
		var denied:=Pilot.new()
		_check(not denied.configure(raw,bad_intent,Callable(self,"_texture")).valid,"Unassigned direction/family/tier cannot silently use the starter east pilot")

func _rejections() -> void:
	var cases: Array[Dictionary]=[]
	for key: String in ["duration_seconds","contact_seconds"]:
		var bad:=Fixture.build();bad[key]=0.42;cases.append(bad)
	for schema: Variant in [true,1.5,"1"]:
		var bad:=Fixture.build();bad.schema_version=schema;cases.append(bad)
	var bad:=Fixture.build();bad.clip.frames.pop_back();cases.append(bad)
	bad=Fixture.build();bad.clip.frames[2].start_phase+=0.000001;cases.append(bad)
	bad=Fixture.build();bad.clip.contact_phase=0.5;cases.append(bad)
	bad=Fixture.build();bad.clip.contact_frame=2.5;cases.append(bad)
	bad=Fixture.build();bad.clip.revision=0.5;cases.append(bad)
	bad=Fixture.build();bad.clip.canvas=[65,64];cases.append(bad)
	bad=Fixture.build();bad.clip.pivot=[32,59];cases.append(bad)
	bad=Fixture.build();bad.clip.registration_offset=[0,1];cases.append(bad)
	bad=Fixture.build();bad.clip.rigid_trajectory="old_physical_sweep";cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].layers[0].rect=[0,0,63,64];cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].layers[0].path="res://assets/art/../not_allowed.png";cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].tool.origin=[0,0];cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].sockets.secondary_hand=[0,0];cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].tool.visible=false;cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].tool.view_id="absent";cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].tool.depth=0;cases.append(bad)
	bad=Fixture.build();bad.source_hashes[Fixture.BODY]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.source_hashes.erase(Fixture.BODY);cases.append(bad)
	bad=Fixture.build();bad.source_hashes["res://assets/art/unreferenced.png"]="0".repeat(64);cases.append(bad)
	bad=Fixture.build();bad.equipment.starter.canonical_east.grip_primary=[14,33];cases.append(bad)
	bad=Fixture.build();bad.equipment.starter.canonical_east.scale_height=47;cases.append(bad)
	bad=Fixture.build();bad.equipment.starter.canonical_east.segments[0].rect=[0,0,40,34];cases.append(bad)
	bad=Fixture.build();bad.equipment["steel"]=bad.equipment.starter.duplicate(true);cases.append(bad)
	bad=Fixture.build();bad.clip.frames[0].tool.rotation=NAN;cases.append(bad)
	bad=Fixture.build();bad.hidden_callable=Callable(self,"_texture");cases.append(bad)
	for index: int in range(cases.size()):
		var checked:=Pilot.validate_profile(cases[index],Callable(self,"_texture"))
		_check(not checked.valid and not str(checked.reason_code).is_empty(),"Malformed profile refused with reason: case"+str(index))

func _translation(raw: Dictionary) -> void:
	for origin: Vector2 in [Vector2.ZERO,Vector2(0.25,0.25),Vector2(0.47,0.47),Vector2(0.49999,0.49999),Vector2(0.50001,0.50001),Vector2(0.75,0.75),Vector2(0.99,0.99),Vector2(800.47,688.47)]:
		var pilot:=Pilot.new()
		var intent:=Work.capture(origin,Vector2.RIGHT,"stone","pickaxe",0,1)
		var captured:=pilot.configure(raw,intent,Callable(self,"_texture"))
		_check(captured.valid,"Same geometry captured at finite adversarial origin: "+str(origin))
		if not captured.valid: continue
		for index: int in range(5):
			var phase: float=float(Pilot.KEY_STARTS[index])/Pilot.DURATION_SECONDS
			var resolved:=pilot.resolve(phase,origin,47,"right",0,"stone")
			_check(resolved.valid,"Same fixed pose resolves without world-position variants: "+str(origin)+" key"+str(index))
			if not resolved.valid: continue
			_check(resolved.prepared.primary_error<=2 and resolved.prepared.secondary_error<=2,"Existing grip bound, not expanded for the pilot")
			samples.append({"origin":[origin.x,origin.y],"key":index,"primary_error":resolved.prepared.primary_error,"secondary_error":resolved.prepared.secondary_error})
