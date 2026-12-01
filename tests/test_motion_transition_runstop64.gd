extends SceneTree
## Authored transition coverage and real controller lifecycle, not art approval.
## Explicit successor: first check complete normal64, then isolate the historical
## E6 pending pilot in test memory for all original negative/controller guards.
const Transitions=preload("res://scripts/actor_transitions.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const CANDIDATE="res://assets/art/motion_v5/stop_east/candidate_settle_02.json"
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var game: Node
var main: Node
var driver: RefCounted
var capture:=false
var output_directory:=""
var frame_index:=0
var accumulator:=0.0
var frames: Array[Dictionary]=[]

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [CANDIDATE,"res://scripts/main.gd","res://scripts/actor_transitions.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/world.gd","res://scripts/pixel_camera.gd","res://scripts/production_kit_catalog.gd",Motion.MANIFEST_PATH,Motion.REFINEMENTS_PATH,Motion.PRODUCTION_PATH,"res://tests/test_motion_transition.gd","res://tests/test_motion_transition_runstop64.gd","res://tests/real_input_driver.gd"]:
		result[path]=FileAccess.get_sha256(path)
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	for frame: Dictionary in candidate.clip.frames:result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _install() -> void:
	# Clear only run-origin transition clips from the TEST-MEMORY catalog.
	# Keep every ordinary state and every unrelated transition intact.
	var states: Dictionary=Motion.visual("hero").states
	for state: String in states.keys():
		var views: Dictionary=states[state]
		var removed:=false
		for direction: String in views.keys():
			var published_clip: Dictionary=views[direction]
			if published_clip.get("transition_from",{}).get("state","")=="run":
				views.erase(direction);removed=true
		if removed and views.is_empty():states.erase(state)
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	var clip: Dictionary=candidate.clip.duplicate(true)
	clip.transition_from={"state":"run","frames":[6]}
	clip.duration_seconds=candidate.duration_seconds
	clip.review_status="candidate_controller_only"
	Motion.visual("hero").states["run_stop6"]={"right":clip}

func _catalog_contract() -> void:
	Motion.reload()
	var actor: Dictionary=Motion.visual("hero").duplicate(true)
	var normal_choices: Dictionary={}
	for direction: String in Motion.DIRECTIONS:
		for frame: int in range(8):
			var choice:=Transitions.choose(actor,"run",direction,frame)
			_check(choice.available,"Complete normal stop family is available without pending opt-in: "+direction+str(frame))
			if not choice.available:continue
			var identity: String=str(choice.state)+"/"+direction
			_check(not normal_choices.has(identity),"Normal stop identities are unique across64 selections")
			normal_choices[identity]=true
			_check(actor.states[str(choice.state)][direction].get("review_status","")=="approved","Normal selected stop is approved")
	_check(normal_choices.size()==64,"Full64 normal selections precede historical isolated E6 negative tests")
	_install(); actor=Motion.visual("hero").duplicate(true)
	_check(Transitions.choose(actor,"run","right",6).reason_code=="unapproved_transition","Pending art needs explicit authoring opt-in")
	var selected:=Transitions.choose(actor,"run","right",6,true)
	_check(selected.available and selected.state=="run_stop6" and selected.duration_seconds==0.18,"Exact outgoing run frame selects its authored finite transition")
	var decoded: Dictionary=JSON.parse_string(JSON.stringify(actor))
	_check(Transitions.choose(decoded,"run","right",6,true).available,"JSON numeric decoding preserves whole-frame coverage")
	for frame: int in [0,1,2,3,4,5,7]:
		_check(Transitions.choose(actor,"run","right",frame,true).reason_code=="not_authored","Uncovered foot pose never borrows source6")
	_check(not Transitions.choose(actor,"run","up",6,true).available,"Uncovered direction never borrows right")
	_check(Transitions.choose(actor,"run","right",-1,true).reason_code=="invalid_source_frame","Unknown source frame refuses before lookup")
	var changed:=actor.duplicate(true)
	changed.states.run_stop6.right.frames[0].registration_offset=[0,0]
	_check(Transitions.choose(changed,"run","right",6,true).reason_code=="entry_pose_mismatch","Matching bitmap with a different register cannot enter")
	changed=actor.duplicate(true);changed.states.run_stop6.right.duration_seconds=NAN
	_check(Transitions.choose(changed,"run","right",6,true).reason_code=="invalid_duration","Nonfinite clock refuses")
	changed=actor.duplicate(true);changed.states.run_stop6.right.phase_starts=[0]
	_check(Transitions.choose(changed,"run","right",6,true).reason_code=="invalid_transition_timing","Broken authored timing cannot enter")
	changed=actor.duplicate(true);changed.states.run_stop_other=changed.states.run_stop6.duplicate(true)
	_check(Transitions.choose(changed,"run","right",6,true).reason_code=="ambiguous_transition","Ambiguous coverage refuses instead of depending on iteration order")
	for coverage: Variant in [[6,6.0],[8],[6.5],"6"]:
		changed=actor.duplicate(true);changed.states.run_stop6.right.transition_from.frames=coverage
		_check(Transitions.choose(changed,"run","right",6,true).reason_code=="invalid_source_coverage","Malformed coverage refuses explicitly")
	Motion.reload()

func _step() -> void:
	driver.step()
	if not capture: return
	accumulator+=driver.dt
	if accumulator+0.0000001<1.0/30.0: return
	accumulator=maxf(0,accumulator-1.0/30.0)
	await process_frame; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output_directory+"frames/%05d.png"%frame_index)
	var snapshot: Dictionary=main.motion_snapshot()
	frames.append({"frame":frame_index,"seconds":driver.simulated_seconds,"rate":roundi(1.0/driver.dt),"state":snapshot.state,"phase":snapshot.phase,"position":str(main.hero),"modal":main.ui.modal})
	frame_index+=1
	_check(not main._app_interrupted,"Capture focus stays active")

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds/driver.dt): await _step()

func _ground(canvas: CanvasItem) -> void:
	canvas.draw_rect(Rect2(0,0,1280,960),Color("48513d"))
	for y: int in range(0,960,32):
		for x: int in range(0,1280,32):
			if (x/32+y/32)%2==0:canvas.draw_rect(Rect2(x,y,32,32),Color("4b5540"))

func _stop_at_frame6() -> Dictionary:
	driver.press_key(KEY_SHIFT);driver.steer(Vector2.RIGHT)
	var source: Dictionary={}
	for index: int in 144:
		await _step()
		var snapshot: Dictionary=main.motion_snapshot()
		source=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
		if snapshot.state=="run" and source.frame==6: break
	_check(source.get("state","")=="run" and source.get("frame",-1)==6,"Normal movement reaches the exact authored release frame")
	var position: Vector2=main.hero
	driver.release_all()
	await _step()
	var snapshot: Dictionary=main.motion_snapshot()
	var entry:=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
	_check(snapshot.state=="run_stop6" and snapshot.phase==0,"Release starts at the first authored transition pose")
	_check(main.hero==position,"Settling never slides the actor after input release")
	for key: String in ["path","rect","pivot","registration_offset"]:
		_check(entry.get(key)==source.get(key),"Outgoing and entry preserve "+key+" at fractional world coordinates")
	observations.append({"position":str(position),"rate":roundi(1.0/driver.dt),"entry_path":entry.get("path"),"source_frame":6,"registration":str(entry.get("registration_offset"))})
	return snapshot

func _rate(rate: int) -> void:
	_install()
	var directory: String="user://transition_%d_%d"%[OS.get_process_id(),rate]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();main.motion_transition_preview=true
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/rate)
	if capture: DisplayServer.window_move_to_foreground();await driver.settle(8)
	_check(await driver.activate_button("Nova história"),"Start through title input")
	_check(await driver.activate_button("Abrir a porta"),"Close prologue through normal input")
	main.music.set_volume(0)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear()
	main.world.bounds=Vector2(1280,960)
	main.world.set_visual_terrain(_ground,func(_point: Vector2):return false)
	# Sole explicit calibration spawn per rate; subsequent displacement is input.
	main.hero=Vector2(550.25,350.25);game.player_pos=main.hero;main.update_camera(0,true)
	accumulator=0
	await _advance(0.2)
	await _stop_at_frame6()
	await _advance(0.3)
	_check(main.motion_snapshot().state=="idle" and main.motion_transition.is_empty(),"Finite settle returns to normal idle")
	await _stop_at_frame6();await _advance(0.03)
	await driver.tap_key(KEY_ESCAPE)
	var paused: Dictionary=main.motion_snapshot();var position: Vector2=main.hero
	await _advance(0.3)
	_check(main.ui.modal and main.motion_snapshot().state==paused.state and main.motion_snapshot().phase==paused.phase and main.hero==position,"Pause freezes pose, clock and body")
	_check(await driver.activate_button("Continuar"),"Resume through normal menu input")
	await _advance(0.3)
	_check(main.motion_transition.is_empty(),"Settling completes after resume")
	await _stop_at_frame6()
	driver.steer(Vector2.UP);await _step();driver.release_all()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="walk","New movement interrupts settling immediately")
	await _advance(0.2)
	await _stop_at_frame6()
	driver.press_key(KEY_CTRL);driver.release_key(KEY_CTRL);await _step()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="dash","Dash interrupts settling immediately")
	await _advance(0.5)
	await _stop_at_frame6()
	main.set_region("farm",Vector2(800,700),false)
	_check(main.motion_transition.is_empty(),"Map transfer clears old settling state")
	for failure: String in driver.failures:_check(false,"Input: "+failure)
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	_check(teardown.released,"Scene and audio release")
	main=null;game.save_override=""
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory);Motion.reload()

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:
		output_directory="res://test-results/motion_transition_runstop64_capture_%d_%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
		DirAccess.make_dir_recursive_absolute(output_directory+"frames")
	game=root.get_node("Game")
	var before:=_hashes()
	_catalog_contract()
	for rate: int in [30,60,144]:await _rate(rate)
	var after:=_hashes()
	_check(before==after,"Runtime/candidate/harness sources stay stable")
	var report: Dictionary={"checks":checks,"failures":failures,"observations":observations,"capture":capture,"frames":frames,"frame_count":frame_index,"sources_before":before,"sources_after":after,"scope":"First normal64 selections without pending opt-in. Then run-origin transitions removed ONLY from test memory and historical E6 pending pilot installed for every original negative guard and lifecycle. No normal files mutated. Test-memory run_stop6/right for source6 only; real Main and keyboard input on an explicit dry32px calibration map/spawn per rate, no subsequent position assignment before the explicit final map-transfer lifecycle check. Title/prologue use normal input outside the film. Thirty/sixty/144 simulation updates with30fps captures when requested; rate boundaries and menu-button wall time are cuts. No personal save or artwork/other directions/other release phases approval."}
	var output:=FileAccess.open("res://test-results/motion_transition_runstop64.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	if capture:
		output=FileAccess.open(output_directory+"result.json",FileAccess.WRITE);output.store_string(JSON.stringify(report,"\t"));output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d authored transition checks; capture=%s"%[checks,str(capture)])
	quit(0 if failures.is_empty() else 1)
