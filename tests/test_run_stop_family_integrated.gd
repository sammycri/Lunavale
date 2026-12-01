extends SceneTree
## Whole64 ordinary-controller rehearsal/production test. Explicit dry arena;
## no per-case scene recreation, no authoring transition flag, no personal save.
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Transitions=preload("res://scripts/actor_transitions.gd")
const Candidate=preload("res://scripts/review/run_stop_family_candidate.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const ORIGIN=Vector2(800.25,700.25)
const HEADINGS=[Vector2.DOWN,Vector2(0.7071067811865476,0.7071067811865476),Vector2.RIGHT,Vector2(0.7071067811865476,-0.7071067811865476),Vector2.UP,Vector2(-0.7071067811865476,-0.7071067811865476),Vector2.LEFT,Vector2(-0.7071067811865476,0.7071067811865476)]
const REFERENCES=["res://docs/evidence/e1_diagonal_stop_remaining15_20261029/authoring_session64_integration01/handoff01.json","res://docs/evidence/e1_diagonal_stop_remaining15_20261029/normal_family_candidate01/handoff01.json","res://docs/evidence/e1_w_remaining6_20261029/authoring_session49_integration01/coordination_acceptance01.json","res://docs/evidence/e1_nw_remaining6_20261029/authoring_session42_integration01/coordination_acceptance01.json","res://docs/evidence/e1_ne_remaining4_20261029/authoring_session36_integration01/coordination_acceptance01.json"]
var mode:=""
var output_root:=""
var capture:=false
var focus_lost:=false
var checks:=0
var failures: Array[String]=[]
var manifest: Dictionary={}
var entries: Array[Dictionary]=[]
var baseline_sources: Dictionary={}
var cases: Array[Dictionary]=[]
var events: Array[Dictionary]=[]
var pictures: Array[Dictionary]=[]
var teardowns: Array[Dictionary]=[]
var game: Node
var main: Node
var driver: RefCounted
var rate:=0
var direction:=""
var heading:=Vector2.ZERO
var current: Dictionary={}
var frozen_feet:=Vector2.ZERO
var watch_frozen:=false
var label:=""
var owned_root:=""
var old_override:=""
var owns_progress:=false
var synthetic_events:=0
var driver_events:=0
var driver_updates:=0
var saved_emulation:=false
var emulation_owned:=false

func _initialize() -> void:_run.call_deferred()
func _check(ok: bool,message: String) -> bool:
	checks+=1
	if not ok:
		var detail: String=str([mode,rate,direction,label])+" "+message
		failures.append(detail);push_error(detail)
	return ok
func _json(path: String) -> Dictionary:
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return value if value is Dictionary else {}
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in manifest.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in REFERENCES:result[path]=FileAccess.get_sha256(path)
	for path: String in [Candidate.MANIFEST,"res://scripts/review/run_stop_family_candidate.gd","res://tests/test_run_stop_family_integrated.gd","res://tests/review_run_stop.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/touch_controls.gd","res://scripts/player_preferences.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result
func _key(key: int) -> void:driver.press_key(key);driver.release_key(key)
func _snapshot() -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	return {"motion":motion,"position":main.hero,"sample":Motion.sample("hero",str(motion.state),str(motion.direction),float(motion.phase)),"transition":main.motion_transition.duplicate(true),"transition_elapsed":main.motion_transition_elapsed,"preview_flag":main.motion_transition_preview,"modal":main.ui.modal,"screen":main.ui.screen_id,"tool_timer":main.tool_action_timer,"attack_timer":main.attack_timer,"net_timer":main.net_timer,"work_sequence":main.work_sequence,"pending_work":main.pending_tool_action.duplicate(true),"time":driver.simulated_seconds}
func _mark(event: String) -> void:
	var row: Dictionary=_snapshot();row.merge({"event":event,"rate":rate,"case":label,"direction":direction},true);events.append(row)
func _step() -> void:
	driver.step()
	if watch_frozen and str(main.motion_snapshot().state).begins_with("run_stop"):_check(main.hero==frozen_feet,"Every settling tick retains frozen world feet")
	_check(not main.motion_transition_preview,"Main authoring flag remains default false")
	if driver.frame_count%120==0:await process_frame
func _advance(seconds: float) -> void:
	for index: int in range(ceili(seconds/driver.dt)):await _step()
func _ground(canvas: CanvasItem) -> void:
	canvas.draw_rect(Rect2(0,0,4096,4096),Color("48513d"))
	for y: int in range(128,2048,64):
		for x: int in range(128,2048,64):
			if (x/64+y/64)%2==0:canvas.draw_rect(Rect2(x,y,64,64),Color("4b5540"))
	if is_instance_valid(main):
		for obstacle: Rect2 in main.world.obstacles:canvas.draw_rect(obstacle,Color("655e51"))
func _arena() -> void:
	driver.release_all();watch_frozen=false
	main.release_gameplay_inputs()
	# Public map reset is the sole calibration/reset of actor/gait. The supplied
	# arrival is ordinary valid farm terrain; no hero/phase/energy/HP assignment.
	main.set_region("farm",ORIGIN,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.world.bounds=Vector2(4096,4096)
	main.enemies.clear();main.npc_states.clear()
	main.world.set_visual_terrain(_ground,func(_point: Vector2):return false)
	main.update_camera(0,true)
	_check(main.hero==ORIGIN and main.world.walkable(ORIGIN),"Declared public reset reaches exact fractional dry-arena origin")
	_check(not main.motion_transition_preview,"Public reset preserves standard controller")
func _family_contract() -> bool:
	var before: int=failures.size()
	var actor: Dictionary=Motion.visual("hero")
	for state: String in ["run","dash"]:
		for view: String in manifest.actors.hero.states[state]:_check(actor.states[state][view]==manifest.actors.hero.states[state][view],"Production "+state+"/"+view+" / clothing remains literal")
	var identities: Dictionary={}
	for entry: Dictionary in entries:
		var choice: Dictionary=Transitions.choose(actor,"run",str(entry.direction),int(entry.source))
		_check(choice.available and choice.state==entry.key,"Default-false chooser selects exact "+str(entry.key))
		if not choice.available:continue
		_check(actor.states[entry.key][entry.direction]==manifest.actors.hero.states[entry.key][entry.direction],"Entire installed clip/timing equals reviewed normal candidate")
		identities[str(entry.direction)+":"+str(int(entry.source))]=true
	_check(identities.size()==64,"Installed standard controller exposes all64 unique identities")
	return failures.size()==before
func _start_stop(entry: Dictionary,kind: String,film: bool=false) -> bool:
	var before: int=failures.size()
	current=entry;label=kind+":"+str(entry.key);direction=str(entry.direction);heading=HEADINGS[Motion.DIRECTIONS.find(direction)]
	watch_frozen=false
	driver.press_key(KEY_SHIFT);driver.steer(heading)
	var source: Dictionary={};var seen_other:=false;var reached:=false
	for tick: int in range(288):
		await _step()
		var motion: Dictionary=main.motion_snapshot()
		source=Motion.sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
		if motion.state=="run" and source.get("frame",-1)!=int(entry.source):seen_other=true
		if motion.state=="run" and source.get("frame",-1)==int(entry.source) and seen_other:reached=true;break
	if not _check(reached,"Real run reaches exact outgoing source after observing another source"):driver.release_all();return false
	var outgoing: Dictionary=_snapshot()
	frozen_feet=main.hero
	if film:await _picture("outgoing")
	driver.release_all();await _step()
	var snapshot: Dictionary=_snapshot();var sample: Dictionary=snapshot.sample
	_check(snapshot.motion.state==entry.key and snapshot.motion.phase==0,"Release selects exact ordinary transition at phase0")
	_check(main.hero==frozen_feet,"Release does not slide actor")
	for key: String in ["path","rect","pivot","registration_offset"]:_check(sample.get(key)==source.get(key),"Literal outgoing/entry "+key)
	var choice: Dictionary=Transitions.choose(Motion.visual("hero"),"run",direction,int(entry.source))
	_check(choice.available and snapshot.transition.get("state")==choice.state and float(snapshot.transition.get("duration_seconds",0))==float(choice.duration_seconds),"Main uses standard chooser and exact finite duration")
	watch_frozen=true
	_mark("entry")
	if film:await _picture("entry")
	if kind=="finite":cases.append({"rate":rate,"direction":direction,"source":int(entry.source),"key":entry.key,"outgoing":outgoing,"entry":snapshot,"completed":false})
	return failures.size()==before
func _finite(entry: Dictionary) -> bool:
	print("STOP64 | mode="+mode+" | rate="+str(rate)+" | "+str(cases.size()+1)+"/192 | "+str(entry.key))
	var film: bool=capture and rate==60 and int(entry.source) in [0,3,7]
	if not await _start_stop(entry,"finite",film):return false
	var row: Dictionary=cases.back();var duration: float=float(main.motion_transition.duration_seconds)
	var ticks:=0
	while not main.motion_transition.is_empty() and ticks<ceili(duration/driver.dt)+3:
		await _step();ticks+=1
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="idle","Finite transition returns to normal idle")
	_check(main.hero==frozen_feet,"Entire finite transition holds world position")
	_check(ticks>=ceili(duration/driver.dt)-1 and ticks<=ceili(duration/driver.dt)+1,"Duration differs only by one tick quantization")
	row["elapsed_ticks"]=ticks;row["duration_seconds"]=duration;row["idle"]=_snapshot();row["completed"]=main.motion_transition.is_empty() and main.hero==frozen_feet
	_mark("idle")
	if film:await _picture("idle")
	return failures.is_empty()
func _interruptions(entry: Dictionary) -> bool:
	var film: bool=capture and rate==60
	print("STOP64 | interruptions | "+str(rate)+" | "+str(entry.direction))
	if not await _start_stop(entry,"pause",film):return false
	_key(KEY_ESCAPE);var paused: Dictionary=_snapshot();await _advance(0.2)
	_check(main.ui.modal and main.hero==paused.position and main.motion_snapshot()==paused.motion and main.motion_transition_elapsed==paused.transition_elapsed,"Pause freezes exact pose, clock and feet")
	_mark("pause_frozen")
	if film:await _picture("pause_frozen")
	_check(await driver.activate_button("Continuar"),"Resume via normal menu input")
	await _advance(float(paused.transition.duration_seconds)+0.1)
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="idle","Pause resume completes without stuck settling")
	if not await _start_stop(entry,"movement",film):return false
	watch_frozen=false;driver.steer(heading.rotated(-PI/2));await _step();driver.release_all()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="walk","Movement interrupts ordinary stop on next update")
	_mark("movement_interrupt")
	if film:await _picture("movement_interrupt")
	await _advance(0.12)
	if not await _start_stop(entry,"dash",film):return false
	watch_frozen=false;_key(KEY_CTRL);await _step()
	_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="dash","Dash interrupts stop without authoring flag")
	_mark("dash_interrupt")
	if film:await _picture("dash_interrupt")
	await _advance(0.65)
	if not await _start_stop(entry,"tool",film):return false
	var sequence: int=main.work_sequence
	_key(KEY_4);_key(KEY_SPACE)
	_check(main.tool_action_timer>0 and main.motion_snapshot().equipment_kind=="pickaxe" and main.motion_snapshot().state!=entry.key,"Actual keyboard pickaxe action immediately wins snapshot priority")
	watch_frozen=false;await _step()
	_check(main.motion_transition.is_empty() and main.work_sequence==sequence+1,"Busy action clears stop and starts exactly one work intent")
	_mark("tool_interrupt")
	if film:await _picture("tool_interrupt")
	await _advance(0.85)
	_check(main.tool_action_timer==0 and main.motion_transition.is_empty() and main.motion_snapshot().state=="idle" and main.work_sequence==sequence+1,"Action ends without resurrecting old stop or duplicate intent")
	return failures.is_empty()
func _representatives() -> bool:
	var entry: Dictionary=_entry("right",0)
	_arena()
	main.world.interactions.append({"id":"pet_bed","kind":"marker","pos":Vector2(864.25,700.25),"label":"Fixture · canto de Lume"})
	if not await _start_stop(entry,"interaction"):return false
	_key(KEY_E);_check(main.ui.modal,"Declared fixed interaction fixture opens through E during stop")
	var frozen: Dictionary=_snapshot();await _advance(0.12)
	_check(main.hero==frozen.position and main.motion_transition_elapsed==frozen.transition_elapsed,"Interaction modal freezes stop rather than advancing behind dialogue")
	_check(await driver.activate_button("Ficar por perto"),"Interaction closes through normal UI input")
	await _advance(0.5);_check(main.motion_transition.is_empty(),"Interaction cannot leave permanent stop")
	_arena()
	# Fixed actual obstacle; unlike the free-field tests this causes collision.
	var obstacle:=Rect2(940,620,32,160);main.world.obstacles.append(obstacle)
	label="collision";direction="right";watch_frozen=false;driver.press_key(KEY_SHIFT);driver.steer(Vector2.RIGHT)
	var hit:=false;var prior: Dictionary={};var motion: Dictionary={}
	for tick: int in range(240):
		prior=_snapshot();await _step();motion=main.motion_snapshot()
		if prior.motion.state=="run" and main.hero==prior.position:hit=true;break
	_check(hit and not main.world.walkable(Vector2(940,700.25)) and main.world.walkable(main.hero),"Held run really reaches declared collidable obstacle")
	if hit:
		var choice: Dictionary=Transitions.choose(Motion.visual("hero"),"run","right",int(prior.sample.frame))
		_check(choice.available and motion.state==choice.state and main.hero.x<=931.001,"Collision stop uses actually displayed outgoing frame without penetrating wall")
		_mark("collision_entry")
		if capture and rate==60:await _picture("collision_entry")
	driver.release_all();await _advance(0.5)
	driver.steer(Vector2.LEFT);await _step();driver.release_all()
	_check(main.walking and main.motion_transition.is_empty(),"Player can reverse away from collision immediately")
	for slot: int in [KEY_1,KEY_5,KEY_7]:
		_arena()
		if not await _start_stop(entry,"extra_tool_"+str(slot)):return false
		_key(slot);_key(KEY_SPACE);watch_frozen=false
		_check((main.tool_action_timer>0 or main.sword_active or main.net_timer>0) and main.motion_snapshot().state!=entry.key,"Hoe/sword/net action immediately overrides settling")
		await _step();_check(main.motion_transition.is_empty(),"Hoe/sword/net busy path clears settling")
		_mark("extra_tool_interrupt")
		if capture and rate==60:await _picture("extra_tool_interrupt")
		await _advance(0.95)
		_check(main.motion_transition.is_empty() and main.motion_snapshot().state=="idle","Hoe/sword/net recovery cannot resurrect stop")
	_arena()
	if not await _input_adapters():return false
	_arena()
	if not await _start_stop(entry,"map"):return false
	watch_frozen=false;main.set_region("farm",ORIGIN,false)
	_check(main.motion_transition.is_empty(),"Public map transfer clears stop lifecycle")
	_mark("map_transfer")
	if capture and rate==60:await _picture("map_transfer")
	_arena()
	if not await _start_stop(entry,"title"):return false
	_key(KEY_ESCAPE);_check(await driver.activate_button("Menu principal"),"Return to title through pause UI input")
	_check(not main.started and main.ui.modal and main.motion_transition.is_empty(),"Title clears settling rather than serializing its timer")
	_mark("title")
	if capture and rate==60:await _picture("title")
	return failures.is_empty()
func _entry(view: String,source: int) -> Dictionary:
	for entry: Dictionary in entries:
		if entry.direction==view and int(entry.source)==source:return entry
	return {}
func _touch(index: int,point: Vector2,pressed: bool) -> void:
	var event:=InputEventScreenTouch.new();event.index=index;event.position=point;event.pressed=pressed
	Input.parse_input_event(event);Input.flush_buffered_events();synthetic_events+=1
func _joy_axis(axis: int,value: float) -> void:
	var event:=InputEventJoypadMotion.new();event.device=0;event.axis=axis;event.axis_value=value
	Input.parse_input_event(event);Input.flush_buffered_events();synthetic_events+=1
func _joy_button(button: int,pressed: bool) -> void:
	var event:=InputEventJoypadButton.new();event.device=0;event.button_index=button;event.pressed=pressed
	Input.parse_input_event(event);Input.flush_buffered_events();synthetic_events+=1
func _input_adapters() -> bool:
	# Existing virtual controls, configured in this isolated preference file.
	main.touch_controls.configure({"mode":"on"});await process_frame
	_check(main.touch_controls.enabled(),"Representative touch controls enabled")
	var entry: Dictionary=_entry("right",3)
	if not await _start_stop(entry,"touch_interrupt"):return false
	watch_frozen=false
	var stick: Vector2=main.touch_controls.get_global_transform_with_canvas()*(main.touch_controls.control_rect("joystick").get_center()+Vector2(45,0))
	_touch(71,stick,true);await _step()
	_check(main.walking and main.motion_transition.is_empty(),"Actual virtual-stick movement interrupts immediately")
	_touch(71,stick,false);await _step()
	_check(main.motion_transition.is_empty() and main.touch_controls.snapshot().owners.is_empty() and not Input.is_action_pressed("move_right"),"Native ScreenTouch interrupts stop and releases movement ownership")
	_mark("touch_release")
	if capture and rate==60:await _picture("touch_release")
	if not await _start_stop(entry,"touch_tool"):return false
	_key(KEY_4)
	var use: Vector2=main.touch_controls.get_global_transform_with_canvas()*main.touch_controls.control_rect("use_tool").get_center()
	_touch(72,use,true);_touch(72,use,false);await _step()
	_check(main.tool_action_timer>0 and main.motion_snapshot().equipment_kind=="pickaxe" and main.motion_transition.is_empty(),"Existing virtual Use action wins over settling")
	await _advance(0.85)
	_check(main.motion_transition.is_empty() and main.touch_controls.snapshot().owners.is_empty(),"Touch tool leaves no stop or held finger")
	main.touch_controls.configure({"mode":"off"});_arena()
	label="joypad_release";direction="right";watch_frozen=false
	_joy_button(JOY_BUTTON_LEFT_STICK,true);_joy_axis(JOY_AXIS_LEFT_X,1.0)
	var outgoing: Dictionary={};var saw_other:=false;var reached:=false
	for tick: int in range(288):
		await _step();outgoing=_snapshot()
		if outgoing.motion.state=="run" and outgoing.sample.frame!=3:saw_other=true
		if outgoing.motion.state=="run" and outgoing.sample.frame==3 and saw_other:reached=true;break
	_check(reached,"Synthetic joypad run reaches observed source3")
	_joy_axis(JOY_AXIS_LEFT_X,0);_joy_button(JOY_BUTTON_LEFT_STICK,false);await _step()
	_check(main.motion_snapshot().state==entry.key and main.hero==outgoing.position,"Joypad release selects ordinary source3 without sliding")
	_joy_button(JOY_BUTTON_B,true);_joy_button(JOY_BUTTON_B,false);await _step()
	_check(main.motion_snapshot().state=="dash" and main.motion_transition.is_empty(),"Joypad dash interrupts ordinary stop")
	_mark("joypad_dash")
	if capture and rate==60:await _picture("joypad_dash")
	await _advance(0.7)
	return failures.is_empty()
func _bytes_sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes);return hash.finish().hex_encode()
func _picture(event: String) -> void:
	if not capture:return
	main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var before_focus: bool=DisplayServer.window_is_focused()
	var image: Image=root.get_texture().get_image()
	var after_focus: bool=DisplayServer.window_is_focused()
	_check(before_focus and after_focus and not focus_lost and not main._app_interrupted,"Sticky GPU focus before/after readback")
	_check(image.get_size()==Vector2i(960,540),"Original logical viewport960x540")
	var path: String=output_root+"/frames/%04d.png"%pictures.size()
	_check(image.save_png(path)==OK,"Save original seam PNG")
	var readback:=Image.new();_check(readback.load(path)==OK,"Reopen seam PNG");readback.convert(image.get_format())
	_check(readback.get_size()==image.get_size() and readback.get_data()==image.get_data(),"Exact full original pixels/format/dimensions roundtrip")
	var row: Dictionary=_snapshot();row.merge({"event":event,"rate":rate,"case":label,"direction":direction,"path":path,"pixel_sha256":_bytes_sha(image.get_data()),"file_sha256":FileAccess.get_sha256(path),"format":image.get_format(),"dimensions":image.get_size(),"focus_before":before_focus,"focus_after":after_focus,"sticky_focus_lost":focus_lost,"canvas_transform":root.get_canvas_transform(),"ticks_usec":Time.get_ticks_usec()},true);pictures.append(row)
func _configure() -> bool:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--mode=") and mode.is_empty():mode=argument.trim_prefix("--mode=")
		elif argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --mode=candidate|production, --capture and one --evidence-root");return false
	if mode not in ["candidate","production"]:push_error("An explicit controller mode is required");return false
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");return false
	if output_root.is_empty():output_root="res://test-results/run_stop_family_"+mode+"_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Use a NEW bounded test-results directory");return false
	if DirAccess.make_dir_recursive_absolute(output_root+"/frames")!=OK:return false
	return true
func _scene(rate_value: int) -> bool:
	rate=rate_value;direction="";label="startup";watch_frozen=false
	var directory: String=owned_root+"/rate_"+str(rate)
	if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"New exclusively owned rate progress directory"):return false
	game.save_override=directory+"/state.json"
	var preferences:=ConfigFile.new();preferences.set_value("preferences","touch_controls","off");preferences.set_value("preferences","music",0.0);preferences.set_value("preferences","sfx",0.0)
	if not _check(preferences.save(directory+"/preferences.cfg")==OK,"Isolated preferences instead of personal configuration"):return false
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/rate)
	if capture:
		DisplayServer.window_move_to_foreground();root.grab_focus();await driver.settle(8)
		if not _check(DisplayServer.window_is_focused(),"Focused GPU viewport before evidence"):return false
	_check(await driver.activate_button("Nova história"),"Actual title New story input")
	_check(await driver.activate_button("Abrir a porta"),"Actual prologue input")
	if mode=="candidate":
		var installed: Dictionary=Candidate.install()
		if not _check(installed.valid and installed.standard_allow_pending==false,"Explicit opt-in only after Main ready/reloads, standard chooser"):return false
	if not _family_contract():return false
	for view: String in Motion.DIRECTIONS:
		direction=view;_arena()
		for source: int in range(8):
			if not await _finite(_entry(view,source)):return false
		if not await _interruptions(_entry(view,3)):return false
	if not await _representatives():return false
	return true
func _destroy_scene() -> void:
	if driver!=null:
		driver.release_all();driver_events+=driver.event_count;driver_updates+=driver.frame_count
		for failure: String in driver.failures:_check(false,"Input driver:"+failure)
		driver.main=null;driver.tree=null;driver=null
	_joy_axis(JOY_AXIS_LEFT_X,0);_joy_axis(JOY_AXIS_LEFT_Y,0)
	for button: int in [JOY_BUTTON_LEFT_STICK,JOY_BUTTON_B]:_joy_button(button,false)
	if is_instance_valid(main):
		main.release_gameplay_inputs()
		var result: Dictionary=await Shutdown.shutdown(self,main)
		teardowns.append(result);_check(result.released,"Scene/audio released")
	main=null
	if mode=="candidate":Candidate.restore()
	game.save_override=old_override
func _run() -> void:
	if not _configure():quit(2);return
	if FileAccess.get_sha256(Candidate.MANIFEST)!=Candidate.MANIFEST_SHA:push_error("Frozen64 candidate identity changed");quit(2);return
	manifest=_json(Candidate.MANIFEST)
	for entry: Dictionary in manifest.run_stop_family_candidate.source_entries:entries.append(entry.duplicate(true))
	game=root.get_node("Game");old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other progress override owner"):_finish();return
	owned_root="user://run_stop_family_"+mode+"_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Create unique isolated progress root"):_finish();return
	owns_progress=true
	saved_emulation=Input.emulate_mouse_from_touch;Input.emulate_mouse_from_touch=false;emulation_owned=true
	baseline_sources=_hashes()
	for path: String in manifest.source_hashes:
		# Production legitimately replaces exactly this file at promotion. Its
		#64 actual clips are mandatory below; it is never overlaid in this mode.
		if mode=="production" and path==Motion.PRODUCTION_PATH:continue
		_check(FileAccess.get_sha256(path)==manifest.source_hashes[path],"Frozen reviewed asset/catalog input:"+path)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(func():focus_lost=true)
	if failures.is_empty():
		for value: int in [30,60,144]:
			var okay: bool=await _scene(value)
			await _destroy_scene()
			if not okay:break
	_check(cases.size()==192,"All64 identities ran at30/60/144")
	var unique: Dictionary={}
	for row: Dictionary in cases:unique[str([row.rate,row.direction,row.source])]=true
	_check(unique.size()==192,"No integrated coverage inferred from another source or rate")
	if emulation_owned:Input.emulate_mouse_from_touch=saved_emulation;emulation_owned=false
	_check(_hashes()==baseline_sources,"Every runtime/candidate/normal source remains unchanged during run")
	_finish()
func _finish() -> void:
	var report: Dictionary={"schema":"lv_run_stop_whole64_standard_controller01","mode":mode,"capture":capture,"checks":checks,"failures":failures,"completed":failures.is_empty(),"personal_save_accessed":false,"progress_override_restored":str(game.save_override)==old_override if game!=null else false,"owned_progress_root":owned_root,"candidate_install_used":mode=="candidate","normal_catalog_required_without_injection":mode=="production","authoring_flag_used":false,"default_allow_pending":false,"rates":[30,60,144],"logical_cases":cases,"events":events,"images":pictures,"teardowns":teardowns,"input_events":driver_events+synthetic_events,"updates":driver_updates,"sources_before":baseline_sources,"sources_after":_hashes(),"reviewed_source_entries64":entries,"235_manifest_pins":manifest.get("source_hashes",{}),"display_server":DisplayServer.get_name(),"sticky_focus_lost":focus_lost,"scope":"Whole64 standard Main/controller selection on declared dry cleared farm arena, public reset per direction;3scenes only. Exact source/registration/duration/frozen feet at all3rates; representative interruption paths perview/rate and extra adapters/collision. OptionalGPU seams only, not new optical approval of64 artworks, human discoverability, native mobile/gamepad hardware, campaign or automatic publication. Tool gate proves priority/no resurrection, not every tool damage/reward system."}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write integrated report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("STOP64 COMPLETE | mode="+mode+" | cases="+str(cases.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
