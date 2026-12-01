extends SceneTree
## Dedicated E/run0 controller fixture, derived from the existing E/run2 harness.
## Candidate only in memory; normal runtime/tests/runner remain untouched.
const Transitions=preload("res://scripts/actor_transitions.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const CANDIDATE="res://assets/art/motion_v5/stop_east/pose0/sequence_01/candidate.json"
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var game: Node
var main: Node
var driver: RefCounted
var capture:=false
var output_directory:="res://assets/art/motion_v5/evidence/stop_east_pose0_controller01/"
var frame_index:=0
var accumulator:=0.0
var frames: Array[Dictionary]=[]
var edges: Array[Dictionary]=[]
var case_name:="initial"
var total_events:=0
var total_updates:=0
var settling_origin:=Vector2.ZERO

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [CANDIDATE,"res://scripts/main.gd","res://scripts/actor_transitions.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/world.gd","res://scripts/pixel_camera.gd","res://scripts/production_kit_catalog.gd",Motion.MANIFEST_PATH,Motion.REFINEMENTS_PATH,Motion.PRODUCTION_PATH,"res://project.godot","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://assets/art/motion_v5/stop_east/pose0/controller_01/controller.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd"]:
		result[path]=FileAccess.get_sha256(path)
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	for frame: Dictionary in candidate.clip.frames:result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	for state: String in ["idle","run","dash"]:
		var clip: Dictionary=Motion.visual("hero").states[state].right
		for frame: Dictionary in clip.frames: result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _install() -> void:
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	var clip: Dictionary=candidate.clip.duplicate(true)
	clip.transition_from={"state":"run","frames":[0]}
	clip.duration_seconds=candidate.duration_seconds
	clip.review_status="candidate_controller_only"
	Motion.visual("hero").states["run_stop0"]={"right":clip}

func _catalog_contract() -> void:
	Motion.reload()
	_check(not Transitions.choose(Motion.visual("hero"),"run","right",0).available,"Production keeps partial stop artwork unpublished")
	_install()
	var actor: Dictionary=Motion.visual("hero")
	_check(Transitions.choose(actor,"run","right",0).reason_code=="unapproved_transition","Candidate requires explicit authoring fixture opt-in")
	_check(Transitions.choose(actor,"run","right",0,true).state=="run_stop0","Only exact authored release0 selects this candidate")
	for other: int in [1,2,3,4,5,6,7]:
		_check(not Transitions.choose(actor,"run","right",other,true).available,"Other release%d must not borrow source0"%other)
	for direction: String in ["down","up","left","down_right","down_left","up_right","up_left"]:
		_check(not Transitions.choose(actor,"run",direction,0,true).available,"Other direction %s must not borrow E/source0"%direction)
	Motion.reload()

func _step() -> void:
	driver.step()
	if main.motion_snapshot().state=="run_stop0":
		_check(main.hero==settling_origin,"Each settling update keeps the original world position")
	if not capture: return
	accumulator+=driver.dt
	if accumulator+0.0000001<1.0/30.0: return
	accumulator=maxf(0,accumulator-1.0/30.0)
	await process_frame; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output_directory+"frames/%05d.png"%frame_index)
	var snapshot: Dictionary=main.motion_snapshot()
	frames.append({"frame":frame_index,"seconds":driver.simulated_seconds,"rate":roundi(1.0/driver.dt),"state":snapshot.state,"phase":snapshot.phase,"position":str(main.hero),"modal":main.ui.modal,"case":case_name,"canvas_origin":str(root.get_canvas_transform().origin),"focused":DisplayServer.window_is_focused()})
	frame_index+=1
	_check(not main._app_interrupted and DisplayServer.window_is_focused(),"Capture focus stays active")

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds/driver.dt): await _step()

func _ground(canvas: CanvasItem) -> void:
	canvas.draw_rect(Rect2(0,0,1280,960),Color("48513d"))
	for y: int in range(0,960,32):
		for x: int in range(0,1280,32):
			if (x/32+y/32)%2==0:canvas.draw_rect(Rect2(x,y,32,32),Color("4b5540"))

func _edge(label: String) -> void:
	var snapshot: Dictionary=main.motion_snapshot()
	var sampled:=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
	var name: String="%d_%s_%s"%[roundi(1.0/driver.dt),case_name,label]
	if capture:
		await process_frame;await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(output_directory+"seams")
		root.get_texture().get_image().save_png(output_directory+"seams/"+name+".png")
	edges.append({"name":name,"rate":roundi(1.0/driver.dt),"case":case_name,"event":label,"time":driver.simulated_seconds,"position":str(main.hero),"canvas_origin":str(root.get_canvas_transform().origin),"motion":snapshot,"sample_path":sampled.get("path",""),"sample_frame":sampled.get("frame",-1),"registration":str(sampled.get("registration_offset",Vector2.ZERO))})

func _stop_at_frame0(label: String) -> Dictionary:
	case_name=label
	driver.press_key(KEY_SHIFT);driver.steer(Vector2.RIGHT)
	var source: Dictionary={}
	var saw_other_source:=false
	for index: int in 288:
		await _step()
		var snapshot: Dictionary=main.motion_snapshot()
		source=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
		if snapshot.state=="run" and source.frame!=0: saw_other_source=true
		if snapshot.state=="run" and source.frame==0 and saw_other_source: break
	_check(saw_other_source and source.get("state","")=="run" and source.get("frame",-1)==0,"Normal movement reaches the exact authored release frame")
	var position: Vector2=main.hero
	settling_origin=position
	await _edge("outgoing")
	driver.release_all()
	await _step()
	var snapshot: Dictionary=main.motion_snapshot()
	var entry:=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
	_check(snapshot.state=="run_stop0" and snapshot.phase==0,"Release starts at the first authored transition pose")
	_check(main.hero==position,"Settling never slides the actor after input release")
	for key: String in ["path","rect","pivot","registration_offset"]:
		_check(entry.get(key)==source.get(key),"Outgoing and entry preserve "+key+" at fractional world coordinates")
	await _edge("entry")
	observations.append({"position":str(position),"rate":roundi(1.0/driver.dt),"entry_path":entry.get("path"),"source_frame":0,"registration":str(entry.get("registration_offset"))})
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
	await _stop_at_frame0("finite")
	await _advance(0.3)
	await _edge("idle")
	_check(main.motion_snapshot().state=="idle" and main.motion_transition.is_empty(),"Finite settle returns to normal idle")
	await _stop_at_frame0("pause");await _advance(0.03)
	await driver.tap_key(KEY_ESCAPE)
	var paused: Dictionary=main.motion_snapshot();var position: Vector2=main.hero
	await _advance(0.3)
	_check(main.ui.modal and main.motion_snapshot().state==paused.state and main.motion_snapshot().phase==paused.phase and main.hero==position,"Pause freezes pose, clock and body")
	_check(await driver.activate_button("Continuar"),"Resume through normal menu input")
	await _advance(0.3)
	_check(main.motion_transition.is_empty(),"Settling completes after resume")
	await _stop_at_frame0("movement")
	driver.steer(Vector2.UP);await _step();driver.release_all()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="walk","New movement interrupts settling immediately")
	await _edge("movement_interrupt")
	await _advance(0.2)
	await _stop_at_frame0("dash")
	driver.press_key(KEY_CTRL);driver.release_key(KEY_CTRL);await _step()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="dash","Dash interrupts settling immediately")
	await _edge("dash_interrupt")
	await _advance(0.5)
	await _stop_at_frame0("map")
	main.set_region("farm",Vector2(800,700),false)
	_check(main.motion_transition.is_empty(),"Map transfer clears old settling state")
	await _edge("map_interrupt")
	total_events+=driver.event_count;total_updates+=driver.frame_count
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
	if capture:DirAccess.make_dir_recursive_absolute(output_directory+"frames")
	game=root.get_node("Game")
	var before:=_hashes()
	_catalog_contract()
	for rate: int in [30,60,144]:await _rate(rate)
	var after:=_hashes()
	_check(before==after,"Runtime/candidate/harness sources stay stable")
	var report: Dictionary={"checks":checks,"failures":failures,"observations":observations,"capture":capture,"frames":frames,"frame_count":frame_index,"sources_before":before,"sources_after":after,"edges":edges,"input_events":total_events,"updates":total_updates,"personal_save_accessed":false,"scope":"Test-memory run_stop0/right for source0 only; real Main and keyboard input on an explicit dry32px calibration map/spawn per rate, no subsequent position assignment before the explicit final map-transfer lifecycle check. Each outgoing run0 follows a previous nonzero run pose, so the fixture does not release only at the initial run entry. Title/prologue use normal input outside the film. Thirty/sixty/144 simulation updates with30fps captures when requested; rate boundaries and menu-button wall time are cuts. No personal save or artwork/other directions/other release phases approval."}
	DirAccess.make_dir_recursive_absolute(output_directory)
	var output:=FileAccess.open(output_directory+("result.json" if capture else "headless_result.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d authored transition checks; capture=%s"%[checks,str(capture)])
	quit(0 if failures.is_empty() else 1)
