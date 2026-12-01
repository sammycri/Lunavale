extends SceneTree
## E-only opt-in stroke hypothesis. Declared isolated fixtures, real keyboard
## walking/action input. This does not publish art, other views or a normal rig.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Proposal=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
var main: Node
var game: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var fixture_id:=0
var capture:=false
var capture_case:=false
var capture_accumulator:=0.0
var capture_index:=0
var frames: Array[Dictionary]=[]
var before_sources: Dictionary={}
var evidence_root:="res://test-results/mining_stroke_candidate"
var nominal_rate:=60
var partial_contact_times: Array[float]=[]

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message);push_error(message)

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): evidence_root=argument.trim_prefix("--evidence-root=")
	if capture and DisplayServer.get_name()=="headless": push_error("Capture requires graphical backend");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://stroke_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://tests/mining_stroke_review_main.gd").new() if capture else load("res://scenes/main.tscn").instantiate()
	root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	main.new_game();main.ui.close();main.music.set_volume(0)
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json"))
	_check(Geometry.configure_profiles({"copper":raw},true).valid,"Isolated candidate copper profile compiles")
	before_sources=_sources()
	for rate: int in [30,60,144]:
		nominal_rate=rate
		driver.dt=1.0/rate
		await _approaches(rate)
		await _partial_los(rate)
		await _adversaries(rate)
	await _large_delta()
	await _inert_preparation_reach()
	for failure: String in driver.failures: _check(false,"Driver: "+failure)
	var after_sources:=_sources()
	_check(before_sources==after_sources,"Watched sources stable throughout candidate run")
	var report: Dictionary={"checks":checks,"failures":failures,"scope":"E-only opt-in descending stroke hypothesis; actual keyboard input after declared fixture spawns. Overlay guide uses neutral ghost body as scale reference, not finished arms/depth. No normal production profile/art/anatomy/family/platform/usability approval.","observations":observations,"events":driver.event_count,"personal_save_accessed":false,"sources_before":before_sources,"sources_after":after_sources,"sources_stable":before_sources==after_sources,"frames":frames}
	if capture: report.render_samples=main.review_samples.duplicate(true)
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	report.teardown=await Shutdown.shutdown(self,main);main=null
	_check(report.teardown.released,"Scene/audio released")
	report.checks=checks;report.failures=failures
	DirAccess.make_dir_recursive_absolute(evidence_root)
	var output:=FileAccess.open(evidence_root+("/gpu_result.json" if capture else "/headless_result.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	game.save_override=""
	for path: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+path)
	DirAccess.remove_absolute(directory)
	print("%s: %d candidate mining-stroke input checks; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(label: String, at: Vector2, hp: int = 3) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();main.set_region("farm",at,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	# Every cut starts a fresh calibration fixture, including presentation. Do not
	# carry the preceding capacity-refusal toast or floating impact text into it.
	main.particles.clear();main.contact_marks.clear();main.ui.toast_timer=0
	main.ui.toast_label.text="";main.ui.toast_label.hide()
	main.facing=Vector2.RIGHT;main.tool=3;main.mining_stroke_review_profile=Proposal.profile()
	capture_case=false;capture_accumulator=0
	if capture: main.review_label=label
	fixture_id+=1
	var ore: Dictionary={"id":"stroke_%d"%fixture_id,"kind":"copper","pos":Vector2(800,700),"hp":hp}
	main.world.resources.append(ore)
	observations.append({"event":"fixture","label":label,"position":str(at),"rate":1.0/driver.dt,"ore":ore.duplicate(true)})
	return ore

func _begin() -> void:
	await driver.tap_key(KEY_SPACE)
	_check(main.pending_tool_action.has("stroke") and not main.active_mining_stroke.is_empty(),"Free input captures candidate trajectory without binding a resource")
	_check(not main.pending_tool_action.has("resource_id"),"No target ID authorizes the action")

func _advance(seconds: float) -> void:
	var remaining:=seconds
	var normal: float=driver.dt
	while remaining>0.0000001:
		driver.dt=minf(normal,remaining);driver.step();remaining-=driver.dt
		if capture and capture_case:
			capture_accumulator+=driver.dt
			if capture_accumulator>=1.0/30-0.0000001:
				capture_accumulator=maxf(0,capture_accumulator-1.0/30)
				await _record_frame()
	driver.dt=normal
	await driver.settle(2)

func _approaches(rate: int) -> void:
	var ore:=_fixture("natural base approach",Vector2(740,696))
	capture_case=true
	driver.press_key(KEY_D);await _advance(1);driver.release_key(KEY_D)
	var stopped: Vector2=main.hero
	_check(stopped.x>770 and stopped.x<790 and main.facing==Vector2.RIGHT,"Walking reaches actual base from west at%dHz"%rate)
	_check(not Geometry.blocks_actor(ore,stopped),"Natural stop is outside honest base")
	await _begin();await _advance(0.24)
	_check(ore.hp==2 and game.energy==96 and main.hero==stopped,"Near approach hits once without moving actor at%dHz"%rate)
	observations.append({"event":"natural_contact","rate":rate,"position":str(stopped),"contact":main.active_mining_contact.duplicate(true),"hp":ore.hp})
	await _advance(0.22);_check(ore.hp==2 and main.pending_tool_action.is_empty(),"Recovery is inert and finite")
	for variant: String in ["middle","far","outside","wall"]:
		ore=_fixture(variant,Vector2(777 if variant in ["middle","wall"] else (772 if variant=="far" else 755),696))
		capture_case=variant in ["far","outside"]
		if variant=="wall": main.world.obstacles.append(Rect2(788,677,2,30))
		await _begin();await _advance(0.46)
		var hit:=variant in ["middle","far"]
		_check(ore.hp==(2 if hit else 3) and game.energy==(96 if hit else 100),"Range/LOS contract: "+variant+" at%dHz"%rate)
	capture_case=false

func _sources() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["scripts/main.gd","scripts/resource_geometry.gd","scripts/mining_stroke.gd","scripts/work_intent.gd","scripts/world.gd","scripts/semantic_renderer.gd","scripts/game_state.gd","scripts/action_definitions.gd","tests/test_mining_stroke_flow.gd","tests/mining_stroke_review_main.gd","tests/real_input_driver.gd","tests/scene_shutdown.gd","project.godot","assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd","assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png","assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json","assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"]:
		if FileAccess.file_exists("res://"+path): result[path]=FileAccess.get_sha256("res://"+path)
	return result

func _record_frame() -> void:
	await process_frame;await RenderingServer.frame_post_draw
	var frame_root:=evidence_root+"/frames"
	DirAccess.make_dir_recursive_absolute(frame_root)
	root.get_texture().get_image().save_png(frame_root+"/%05d.png"%capture_index)
	if not frames.is_empty() and frames[-1].case==main.review_label and int(frames[-1].rate)==nominal_rate:
		_check(driver.simulated_seconds>float(frames[-1].simulated_seconds),"Every captured frame advances simulation time")
	# A deliberate .08/.16s world mutation can leave a fractional simulation step;
	# adjacent captured intervals then jitter around1/30s. Validate the cumulative
	# phase, not a false minimum fixed-rate gap. Films use the recorded timestamps.
	_check(capture_accumulator>=0 and capture_accumulator<=1.0/nominal_rate+0.000001,"Capture clock stays within one nominal simulation step of its30Hz target")
	frames.append({"frame":capture_index,"rate":nominal_rate,"dt":driver.dt,"capture_phase_error":capture_accumulator,"simulated_seconds":driver.simulated_seconds,"case":main.review_label,"hero":str(main.hero),"timer":main.tool_action_timer,"contact":main.active_mining_contact.duplicate(true),"confirmed_contact_elapsed":main.mining_stroke_contact_elapsed,"energy":game.energy,"focused":DisplayServer.window_is_focused()})
	capture_index+=1
	_check(not main._app_interrupted and DisplayServer.window_is_focused(),"Graphical run stays focused")

func _adversaries(rate: int) -> void:
	var ore:=_fixture("late introduction after active window",Vector2(777,696))
	main.world.resources.clear();await _begin();await _advance(0.25);main.world.resources.append(ore)
	await _advance(0.21);_check(ore.hp==3 and game.energy==100,"Recovery never replays a passed stroke")
	ore=_fixture("removed during windup",Vector2(777,696));capture_case=true;await _begin()
	await _advance(0.1);main.world.resources.clear();await _advance(0.36)
	_check(ore.hp==3 and game.energy==100,"Removed resource gets no deferred hit")
	_check(main.mining_stroke_contact_elapsed<0,"Future preview was never latched as a touch")
	ore=_fixture("moved target hits later than preview",Vector2(777,696));capture_case=true;await _begin()
	var predicted: float=main.active_mining_contact.get("contact_elapsed",-1)
	_check(predicted>=0 and main.mining_stroke_contact_elapsed<0,"Preview time and confirmed impact have distinct authority")
	await _advance(0.08);ore.pos+=Vector2(5,0);await _advance(0.16)
	_check(ore.hp==2 and main.mining_stroke_contact_elapsed>predicted+0.01,"Moved target touches current tip later, without visual freeze at obsolete preview")
	observations.append({"event":"moved_target_contact","rate":rate,"predicted":predicted,"confirmed":main.mining_stroke_contact_elapsed})
	await _advance(0.22)
	ore=_fixture("immutable profile and strength",Vector2(777,696));await _begin()
	main.mining_stroke_review_profile.clear();game.equipment=3;game.skills.mining=10000
	await driver.tap_key(KEY_1);driver.press_key(KEY_A);await _advance(0.24);driver.release_key(KEY_A)
	_check(ore.hp==2 and main.action_equipment_tier==0 and main.hero==Vector2(777,696),"Profile/slot/tier/movement changes cannot rewrite captured stroke")
	await _advance(0.22)
	ore=_fixture("inventory refusal consumes first touch",Vector2(777,696),1)
	game.inventory.copper=1000000000;await _begin();await _advance(0.16)
	_check(ore.hp==1 and main.pending_tool_action.is_empty() and game.energy==100,"Capacity refusal is atomic and consumes attempt")
	game.inventory.copper=0;await _advance(0.3)
	_check(ore.hp==1 and game.count("copper")==0 and game.energy==100,"Making capacity later cannot retry inside stroke or recovery")
	ore=_fixture("overlapping entities still obey LOS",Vector2(777,696))
	var twin:=ore.duplicate(true);twin.id="a_first";main.world.resources.push_front(twin)
	await _begin();await _advance(0.24)
	_check(twin.hp==3 and ore.hp==3 and game.energy==100,"Ignoring a target's own base cannot ignore another overlapping mineral")
	await _advance(0.22)
	ore=_fixture("pause freezes then resumes",Vector2(777,696));await _begin();await _advance(0.1)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	await _advance(0.4);_check(main.ui.modal and main.tool_action_timer==timer and ore.hp==3,"Pause freezes cursor and pending effect")
	_check(await driver.activate_button("Continuar"),"Resume through normal menu")
	await _advance(0.36);_check(ore.hp==2 and game.energy==96,"Resume reaches only remaining interval")
	ore=_fixture("map cancellation",Vector2(777,696));await _begin();await _advance(0.1)
	main.set_region("town",Vector2(700,650),false);await _advance(0.4)
	_check(ore.hp==3 and main.pending_tool_action.is_empty() and main.active_mining_stroke.is_empty(),"Map cancels stroke and presentation")

func _large_delta() -> void:
	var ore:=_fixture("single update crosses entire active window",Vector2(777,696),1)
	await _begin()
	var xp: int=game.skills.mining
	main._process(0.5)
	_check(ore.hp==0 and game.count("copper")==1 and game.skills.mining==xp+8 and game.energy==96,"Large dt crosses contact, charges/rewards once, then clears gesture")
	_check(main.tool_action_timer==0 and main.active_mining_stroke.is_empty(),"Large dt completes finite gesture")
	ore=_fixture("single update with partially exposed face",Vector2(777,696))
	main.world.obstacles.append(Rect2(796,690.9,0.5,0.25))
	await _begin()
	var predicted: Dictionary=main.mining_stroke_contact(main.active_mining_stroke,0,0.5)
	_check(not predicted.is_empty(),"Whole-window query finds later visible contact")
	if not predicted.is_empty():
		for time: float in partial_contact_times: _check(absf(time-float(predicted.contact_elapsed))<0.0000001,"Partial LOS has same contact time for whole window and every update rate")
	main._process(0.5)
	_check(ore.hp==2 and game.energy==96,"Large update preserves partially exposed hit and one charge")

func _inert_preparation_reach() -> void:
	# Adversarial geometry fixture, not an authored body/arm proposal. Deliberately
	# put a far face at the visible preparation point. Even a physical overlap
	# must never turn preparation or its reversed recovery into an extended hit.
	var ore:=_fixture("inert preparation overlaps an unreachable face",Vector2(777,696))
	ore.pos=Vector2(840,700)
	var face:=Geometry.surface(ore)
	var center:=Vector2.ZERO
	for point: Vector2 in face: center+=point
	center/=face.size()
	main.mining_stroke_review_profile.directions["0"].keys[0].tip=center-main.hero
	_check((center+Vector2(0,12)).distance_to(main.hero)>25,"Adversarial preparation face is beyond active reach")
	_check(Geometry.swept_head_contact(ore,main.hero,Vector2.RIGHT,center,center).allowed,"Preparation really overlaps the physical face in this fixture")
	await _begin()
	_check(main.mining_stroke_contact(main.active_mining_stroke,0,0.5).is_empty(),"Whole-window query excludes the far preparation overlap")
	await _advance(0.5)
	_check(ore.hp==3 and game.energy==100 and game.count("copper")==0,"Preparation and reversed recovery cause no far damage, cost or reward")
	_check(main.pending_tool_action.is_empty() and main.active_mining_stroke.is_empty(),"Inert visual path completes and clears normally")

func _partial_los(rate: int) -> void:
	var ore:=_fixture("partial wall, later exposed face",Vector2(777,696));capture_case=true
	main.world.obstacles.append(Rect2(796,690.9,0.5,0.25))
	var stroke:=Stroke.capture(main.mining_stroke_review_profile,main.work_intent("pickaxe"))
	var entry: Dictionary={}
	var entry_time:=-1.0
	for segment: Dictionary in Stroke.intervals(stroke,0,Stroke.end_time(stroke)):
		var candidate:=Geometry.swept_head_contact(ore,main.hero,Vector2.RIGHT,segment.full_head_from,segment.full_head_to)
		if candidate.allowed:
			entry=candidate;entry_time=lerpf(segment.full_from_time,segment.full_to_time,candidate.sweep_fraction);break
	_check(entry.allowed and not main.world.has_line_of_sight(entry.los_from,entry.los_to,str(ore.id)),"Partial-wall fixture actually obstructs first geometric touch")
	await _begin();await _advance(0.24)
	_check(ore.hp==2 and game.energy==96,"A later visible portion can be struck at%dHz"%rate)
	_check(main.mining_stroke_contact_elapsed>entry_time+0.000001,"Contact occurs after obstructed entry, not through an ignored wall")
	partial_contact_times.append(main.mining_stroke_contact_elapsed)
	observations.append({"event":"partial_los_contact","rate":rate,"contact_time":main.mining_stroke_contact_elapsed,"sampling_step_world":Stroke.VISIBILITY_STEP})
	await _advance(0.22)
