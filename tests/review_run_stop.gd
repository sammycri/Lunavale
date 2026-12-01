extends SceneTree
## Direction-parameterized run-stop review. Acceptance never transfers between sources/views.
## Candidate only in memory; normal runtime/tests/runner remain untouched.
const Transitions=preload("res://scripts/actor_transitions.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
var candidate_path:=""
var direction_name:=""
var heading:=Vector2.ZERO
var source_frame:=-1
var settle_duration:=0.0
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
var edges: Array[Dictionary]=[]
var case_name:="initial"
var total_events:=0
var total_updates:=0
var settling_origin:=Vector2.ZERO

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [candidate_path,"res://scripts/main.gd","res://scripts/actor_transitions.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/world.gd","res://scripts/pixel_camera.gd","res://scripts/production_kit_catalog.gd",Motion.MANIFEST_PATH,Motion.REFINEMENTS_PATH,Motion.PRODUCTION_PATH,"res://project.godot","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://tests/review_run_stop.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd"]:
		result[path]=FileAccess.get_sha256(path)
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(candidate_path))
	for frame: Dictionary in candidate.clip.frames:result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	for state: String in ["idle","run","dash"]:
		var clip: Dictionary=Motion.visual("hero").states[state][direction_name]
		for frame: Dictionary in clip.frames: result[str(frame.path)]=FileAccess.get_sha256(str(frame.path))
	return result

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _install() -> void:
	var candidate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(candidate_path))
	var clip: Dictionary=candidate.clip.duplicate(true)
	clip.transition_from={"state":"run","frames":[source_frame]}
	clip.duration_seconds=candidate.duration_seconds
	clip.review_status="candidate_controller_only"
	Motion.visual("hero").states["run_stop_review"]={}
	Motion.visual("hero").states["run_stop_review"][direction_name]=clip

func _catalog_contract() -> void:
	Motion.reload()
	_check(not Transitions.choose(Motion.visual("hero"),"run",direction_name,source_frame).available,"Production keeps partial stop artwork unpublished")
	_install()
	var actor: Dictionary=Motion.visual("hero")
	_check(Transitions.choose(actor,"run",direction_name,source_frame).reason_code=="unapproved_transition","Candidate requires explicit authoring fixture opt-in")
	_check(Transitions.choose(actor,"run",direction_name,source_frame,true).state=="run_stop_review","Only the exact declared release selects this candidate")
	for other: int in range(8):
		if other==source_frame: continue
		_check(not Transitions.choose(actor,"run",direction_name,other,true).available,"Other release%d must not borrow the declared source"%other)
	for direction: String in Motion.DIRECTIONS:
		if direction==direction_name: continue
		_check(not Transitions.choose(actor,"run",direction,source_frame,true).available,"Other direction %s must not borrow this view/source"%direction)
	Motion.reload()

func _step() -> void:
	driver.step()
	if main.motion_snapshot().state=="run_stop_review":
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
	canvas.draw_rect(Rect2(0,0,4096,4096),Color("48513d"))
	for y: int in range(1024,3072,64):
		for x: int in range(1024,3072,64):
			if (x/64+y/64)%2==0:canvas.draw_rect(Rect2(x,y,64,64),Color("4b5540"))

func _edge(label: String) -> void:
	var snapshot: Dictionary=main.motion_snapshot()
	var sampled:=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
	var name: String="%d_%s_%s"%[roundi(1.0/driver.dt),case_name,label]
	if capture:
		await process_frame;await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(output_directory+"seams")
		root.get_texture().get_image().save_png(output_directory+"seams/"+name+".png")
	edges.append({"name":name,"rate":roundi(1.0/driver.dt),"case":case_name,"event":label,"time":driver.simulated_seconds,"position":str(main.hero),"canvas_origin":str(root.get_canvas_transform().origin),"motion":snapshot,"sample_path":sampled.get("path",""),"sample_frame":sampled.get("frame",-1),"registration":str(sampled.get("registration_offset",Vector2.ZERO))})

func _stop_at_source(label: String) -> Dictionary:
	case_name=label
	driver.press_key(KEY_SHIFT);driver.steer(heading)
	var source: Dictionary={}
	var saw_other_source:=false
	for index: int in 288:
		await _step()
		var snapshot: Dictionary=main.motion_snapshot()
		source=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
		if snapshot.state=="run" and source.frame!=source_frame: saw_other_source=true
		if snapshot.state=="run" and source.frame==source_frame and saw_other_source: break
	_check(saw_other_source and source.get("state","")=="run" and source.get("frame",-1)==source_frame,"Normal movement reaches the exact authored release frame")
	var position: Vector2=main.hero
	settling_origin=position
	await _edge("outgoing")
	driver.release_all()
	await _step()
	var snapshot: Dictionary=main.motion_snapshot()
	var entry:=Motion.sample("hero",str(snapshot.state),str(snapshot.direction),float(snapshot.phase))
	_check(snapshot.state=="run_stop_review" and snapshot.phase==0,"Release starts at the first authored transition pose")
	_check(main.hero==position,"Settling never slides the actor after input release")
	for key: String in ["path","rect","pivot","registration_offset"]:
		_check(entry.get(key)==source.get(key),"Outgoing and entry preserve "+key+" at fractional world coordinates")
	await _edge("entry")
	observations.append({"position":str(position),"rate":roundi(1.0/driver.dt),"entry_path":entry.get("path"),"source_frame":source_frame,"registration":str(entry.get("registration_offset"))})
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
	main.world.bounds=Vector2(4096,4096)
	main.world.set_visual_terrain(_ground,func(_point: Vector2):return false)
	# Sole explicit calibration spawn per rate; subsequent displacement is input.
	main.hero=Vector2(2048.25,2048.25);game.player_pos=main.hero;main.update_camera(0,true)
	accumulator=0
	await _advance(0.2)
	await _stop_at_source("finite")
	await _advance(settle_duration+0.12)
	await _edge("idle")
	_check(main.motion_snapshot().state=="idle" and main.motion_transition.is_empty(),"Finite settle returns to normal idle")
	await _stop_at_source("pause");await _advance(0.03)
	await driver.tap_key(KEY_ESCAPE)
	var paused: Dictionary=main.motion_snapshot();var position: Vector2=main.hero
	await _advance(0.3)
	_check(main.ui.modal and main.motion_snapshot().state==paused.state and main.motion_snapshot().phase==paused.phase and main.hero==position,"Pause freezes pose, clock and body")
	_check(await driver.activate_button("Continuar"),"Resume through normal menu input")
	await _advance(settle_duration+0.12)
	_check(main.motion_transition.is_empty(),"Settling completes after resume")
	await _stop_at_source("movement")
	driver.steer(heading.rotated(-PI/2.0));await _step();driver.release_all()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="walk","New movement interrupts settling immediately")
	await _edge("movement_interrupt")
	await _advance(0.2)
	await _stop_at_source("dash")
	driver.press_key(KEY_CTRL);driver.release_key(KEY_CTRL);await _step()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="dash","Dash interrupts settling immediately")
	await _edge("dash_interrupt")
	await _advance(0.5)
	await _stop_at_source("map")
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

func _configure() -> bool:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--direction="): direction_name=argument.trim_prefix("--direction=")
		if argument.begins_with("--candidate="): candidate_path=argument.trim_prefix("--candidate=")
		if argument.begins_with("--evidence-root="): output_directory=argument.trim_prefix("--evidence-root=").trim_suffix("/")+"/"
	if direction_name not in Motion.DIRECTIONS:
		push_error("Supply an explicit authored --direction from the eight-view catalog");return false
	heading=[Vector2.DOWN,Vector2(1,1).normalized(),Vector2.RIGHT,Vector2(1,-1).normalized(),Vector2.UP,Vector2(-1,-1).normalized(),Vector2.LEFT,Vector2(-1,1).normalized()][Motion.DIRECTIONS.find(direction_name)]
	if not candidate_path.begins_with("res://assets/art/") or ".." in candidate_path or not FileAccess.file_exists(candidate_path):
		push_error("Supply an explicit candidate inside assets/art using --candidate=res://...");return false
	if output_directory.is_empty(): output_directory="res://test-results/run_stop_review_%d_%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_directory.begins_with("res://") or ".." in output_directory:
		push_error("Evidence output must be an explicit project directory");return false
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(candidate_path))
	if not raw is Dictionary or not raw.get("clip") is Dictionary:
		push_error("Invalid candidate metadata");return false
	if raw.has("direction") and raw.get("direction")!=direction_name:
		push_error("Candidate must declare the same explicit authored direction");return false
	var origins: Variant=raw.clip.get("transition_from",{}).get("frames",[])
	if not origins is Array or origins.size()!=1 or not origins[0] is float or origins[0]!=floor(origins[0]) or origins[0]<0 or origins[0]>7:
		push_error("Review requires exactly one explicit original run frame0..7");return false
	source_frame=int(origins[0]);settle_duration=float(raw.get("duration_seconds",0))
	if not is_finite(settle_duration) or settle_duration<=0 or settle_duration>1:
		push_error("Invalid finite candidate duration");return false
	var captured: bool="--capture" in OS.get_cmdline_user_args()
	var report:=output_directory+("result.json" if captured else "headless_result.json")
	if FileAccess.file_exists(report) or (captured and DirAccess.dir_exists_absolute(output_directory+"frames") and not DirAccess.get_files_at(output_directory+"frames").is_empty()):
		push_error("Refusing to overwrite historical review output; choose a fresh evidence directory");return false
	return true

func _run() -> void:
	if not _configure(): quit(1);return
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
	var report: Dictionary={"checks":checks,"failures":failures,"observations":observations,"capture":capture,"frames":frames,"frame_count":frame_index,"sources_before":before,"sources_after":after,"edges":edges,"input_events":total_events,"updates":total_updates,"personal_save_accessed":false,"candidate_path":candidate_path,"source_frame":source_frame,"direction":direction_name,"scope":"Explicit direction/source candidate only in test memory. Real title/prologue and keyboard movement, one declared calibration spawn per rate, fixed world position during stop, pause/move/dash/API map lifecycle. A different run frame is observed before the declared release. 30/60/144 updates and30Hz capture; no inferred artwork acceptance, other phases, other views, map navigation or production publication."}
	DirAccess.make_dir_recursive_absolute(output_directory)
	var output:=FileAccess.open(output_directory+("result.json" if capture else "headless_result.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d authored transition checks; capture=%s"%[checks,str(capture)])
	quit(0 if failures.is_empty() else 1)
