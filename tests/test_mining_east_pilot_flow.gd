extends SceneTree
## Opt-in Main consumer. Synthetic default proves dispatch/clock only, never art.
## The optional real JSON profile is consumed without publishing a catalog.
const Pilot=preload("res://scripts/review/mining_east_pilot.gd")
const Fixture=preload("res://tests/mining_east_pilot_fixture.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const ORE_CELL:=Vector2i(25,21)
const MOVEMENT_FLOAT_GUARD:=0.001
var main: Node
var game: Node
var driver: RefCounted
var directory: String
var output_root:="res://test-results/mining_east_pilot_flow"
var profile_path:=""
var profile: Dictionary={}
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _xy(point: Vector2) -> Array: return [point.x,point.y]
func _hashes() -> Dictionary:
	var hashes: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/review/mining_east_pilot.gd","res://scripts/action_definitions.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/mining_east_pilot_fixture.gd","res://tests/normal_mining_test_contract.gd","res://tests/test_mining_east_pilot_flow.gd","res://project.godot"]:
		hashes[path]=FileAccess.get_sha256(path)
	for path: String in profile.get("source_hashes",{}): hashes[path]=FileAccess.get_sha256(path)
	if not profile_path.is_empty(): hashes[profile_path]=FileAccess.get_sha256(profile_path)
	return hashes

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--pilot-profile="): profile_path=argument.trim_prefix("--pilot-profile=")
	# Captures require their own visual gate and cannot certify repeated idle art.
	if "--capture" in OS.get_cmdline_user_args():
		push_error("This clock/input harness does not capture or approve animation. Use the separately reviewed renderer consumer.");quit(1);return
	profile=Fixture.build()
	if not profile_path.is_empty():
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
		if not parsed is Dictionary: push_error("Pilot JSON is unavailable or invalid");quit(1);return
		profile=parsed
	var before:=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_east_pilot_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Open isolated story using real title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue using real keyboard input")
	main.music.set_volume(0)
	_check(main.mining_east_pilot_review_snapshot().is_empty() and main.active_mining_east_pilot==null,"Normal Main starts without an east pilot")
	var configured: Dictionary=main.configure_mining_east_pilot(profile)
	_check(configured.valid,"Explicitly validate complete opt-in profile: "+str(configured.reason_code))
	if configured.valid:
		for rate: int in [30,60,144]:
			for fraction: float in [0.25,0.75]:
				await _case(rate,fraction,true,false)
				await _case(rate,fraction,false,false)
		await _case(60,0.47,true,true)
		await _pause_cancel_and_snapshot()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Published Actions clock remains420/210ms after every pilot")
	var after:=_hashes()
	_check(before==after,"Runtime, helper, profile, PNGs and protected user configuration stay byte-identical")
	var report: Dictionary={"checks":checks,"failures":failures,"cases":observations,"sources_before":before,"sources_after":after,"hashes_stable":before==after,
		"profile_path":profile_path,"pilot_id":profile.get("pilot_id",""),"input_events":driver.event_count,"simulation_steps":driver.frame_count,
		"scope":"Main real input/475ms raw clock/140ms single API3 cell event. Default fixture repeats idle five times and certifies neither anatomy, palm coverage, weight nor fluency. Optional real JSON changes sources only; this harness does not accept art. Declared initial arenas, no later actor/facing writes and no computed hit origins. Finite30/60/144Hz fractions are adversarial samples, not universal raster proof. No campaign, physical-device, continuous capture or export approval."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene/audio after pilot input matrix")
	report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write pilot Main flow report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d east-pilot Main checks; %d cases; %d failures; artistic approval excluded"%["PASS" if failures.is_empty() else "FAIL",checks,observations.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _arena(rate: int, fraction: float, ore: bool, label: String) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();driver.dt=1.0/float(rate)
	var spawn:=Grid.center(ORE_CELL-Vector2i.RIGHT*2)+Vector2(fraction,fraction)
	main.set_region("stone",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	game.energy=100;game.action_rest=30
	_check(main.hero==spawn and main.started and not main.ui.modal,"Declared initial spawn stays unchanged: "+label)
	_check(main.mining_stroke_review_profile.is_empty() and main.active_mining_visual==null,"Legacy swept mining review is absent: "+label)
	var configured: Dictionary=main.configure_mining_east_pilot(profile)
	_check(configured.valid,"Configure next east gesture before input: "+label)
	var resource: Dictionary={"id":"test:east_pilot:"+label,"kind":"stone","pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":3}
	if ore: main.world.resources.append(resource);main.world.refresh_resource_navigation()
	await driver.tap_key(KEY_4)
	if ore:
		# Stop ONLY at the first physical motion difference, never from a preview.
		var expected: Vector2=Vector2.RIGHT*float(main.WALK_SPEED)*float(driver.dt)
		var touched:=false
		driver.press_key(KEY_D)
		for index: int in range(180):
			var previous: Vector2=main.hero
			driver.step()
			var actual: Vector2=main.hero-previous
			if actual.distance_to(expected)>MOVEMENT_FLOAT_GUARD: touched=true;break
		driver.release_key(KEY_D)
		_check(touched,"Reach mineral footprint with actual east movement input: "+label)
	else:
		driver.press_key(KEY_D);driver.step();driver.release_key(KEY_D)
	driver.step()
	return resource

func _case(rate: int, fraction: float, ore: bool, large_delta: bool) -> void:
	var label:="%s_%d_f%s%s"%["ore" if ore else "empty",rate,str(fraction),"_delta05" if large_delta else ""]
	var count_before:=failures.size()
	var resource: Dictionary=await _arena(rate,fraction,ore,label)
	var feet: Vector2=main.hero
	var facing: Vector2=main.facing
	var target:=Grid.cell_at(feet)+Vector2i.RIGHT
	_check(Intent.heading(facing)==Vector2.RIGHT and (target==ORE_CELL if ore else target!=ORE_CELL),"Actual walked facing selects the expected signed-neighbour cell: "+label)
	await driver.tap_key(KEY_SPACE)
	var capture=main.active_mining_east_pilot
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(capture!=null and main.tool_action_timer==0.475 and main.attack_timer==0.475 and main.tool_timeline_contact()==0.14,"Normal Space captures pilot475/140 clock and full recovery lock: "+label)
	_check(intent.get("origin")==feet and intent.get("cell")==target and not main.pending_tool_action.has("stroke"),"Capture actual feet/exact cell using API3 without a sweep: "+label)
	_check(resource.hp==3 and game.energy==100,"Starting action has no early hit or energy cost: "+label)
	var frames: Array[int]=[]
	var contact_crossings:=0
	var simulated:=0.0
	if capture!=null:
		if large_delta: driver.dt=0.5
		for index: int in range(100):
			var previous: float=main.tool_timeline_elapsed()
			driver.step();simulated+=driver.dt
			var elapsed: float=minf(simulated,0.475)
			if previous<0.14 and elapsed>=0.14: contact_crossings+=1
			var contacted: bool=elapsed>=0.14
			_check(resource.hp==(2 if ore and contacted else 3) and game.energy==(96.0 if ore and contacted else 100.0),"Only crossing140ms changes the exact cell once: "+label+" t="+str(elapsed))
			_check(main.hero==feet and main.facing==facing,"Action never snaps or automatically turns actor: "+label)
			if main.tool_action_timer<=0: break
			var snapshot: Dictionary=main.motion_snapshot()
			var raw_elapsed: float=main.tool_timeline_elapsed()
			_check(absf(float(snapshot.phase)-raw_elapsed/0.475)<0.000001,"Main emits raw475 phase, without midpoint retiming: "+label)
			var pose: Dictionary=main.semantic_action_pose("hero",feet,Vector2.RIGHT,"pickaxe",float(snapshot.phase),47,0,true)
			_check(pose.get("valid",false) and pose.get("source_mode","")=="east_reference_pilot","Main resolves captured body and separate short equipment: "+label)
			if pose.get("valid",false):
				var frame: int=pose.sample.frame
				_check(frame==Pilot.key_for_elapsed(raw_elapsed),"Displayed key follows100/40/40/220/75ms holds: "+label)
				if frame not in frames: frames.append(frame)
			_check(main.pending_tool_action.is_empty()==contacted,"Pending cell event is consumed before callback, exactly once: "+label)
		_check(contact_crossings==1 and simulated>=0.475 and simulated<0.475+driver.dt+0.000001,"475ms endpoint completes within its update quantum: "+label)
		_check(main.active_mining_east_pilot==null and main.pending_tool_action.is_empty() and main.tool_action.is_empty() and main.attack_timer==0,"Recovery clears capture, event and lock together: "+label)
		_check(main.motion_snapshot().state=="idle","Completed pilot returns to idle: "+label)
		driver.dt=1.0/float(rate)
		await driver.advance(0.2)
		_check(resource.hp==(2 if ore else 3) and game.energy==(96.0 if ore else 100.0) and game.count("stone")==0,"Recovery cannot duplicate damage, cost or nonbreaking reward: "+label)
	observations.append({"case":label,"rate":rate,"initial_fraction":fraction,"ore":ore,"large_delta":large_delta,"actual_feet":_xy(feet),"actual_heading":_xy(facing),"selected_cell":[target.x,target.y],"displayed_frames":frames,"nominal_duration":0.475,"nominal_contact":0.14,"simulated_completion":simulated,"contact_crossings":contact_crossings,"hp_after":resource.hp,"energy_after":game.energy,"passed":count_before==failures.size()})

func _pause_cancel_and_snapshot() -> void:
	var resource: Dictionary=await _arena(60,0.49999,true,"pause_snapshot")
	await driver.tap_key(KEY_SPACE);await driver.advance(0.05)
	_check(main.active_mining_east_pilot!=null,"Begin snapshot/pause guard action")
	if main.active_mining_east_pilot==null: return
	var captured: Dictionary=main.active_mining_east_pilot.snapshot()
	var remaining: float=main.tool_action_timer
	await driver.tap_key(KEY_ESCAPE);await driver.advance(0.5)
	_check(main.ui.modal and main.tool_action_timer==remaining and resource.hp==3 and game.energy==100,"Pause freezes captured clock and effects")
	await driver.tap_key(KEY_ESCAPE)
	_check(not main.ui.modal,"Resume through actual Escape input")
	var busy: Dictionary=main.configure_mining_east_pilot(profile)
	_check(not busy.valid and busy.reason_code=="action_busy","An active gesture rejects reconfiguration")
	main.clear_mining_east_pilot_review()
	game.equipment=3 # Explicit adversarial tier mutation; not progression evidence.
	await driver.tap_key(KEY_1)
	_check(main.active_mining_east_pilot.snapshot()==captured and main.motion_snapshot().equipment_tier==0,"Next-profile clearing and slot/tier changes cannot replace active source capture")
	await driver.advance(0.5)
	_check(resource.hp==2 and game.energy==96 and main.active_mining_east_pilot==null,"Captured strength and event survive next-profile/tier changes")
	game.equipment=0
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	var normal_clock:=NormalClock.expected(main,Vector2.RIGHT)
	_check(NormalClock.capture_matches(main,normal_clock),"Cleared explicit pilot returns to the actual normal publication or420/210 fallback, using independent literal clock")
	main.cancel_tool_action()
	resource=await _arena(60,0.50001,true,"region_cancel")
	await driver.tap_key(KEY_SPACE);await driver.advance(0.05)
	main.set_region("town",Vector2(800,800),false) # Declared context cancellation, not travel proof.
	await driver.advance(0.5)
	_check(main.active_mining_east_pilot==null and main.pending_tool_action.is_empty() and resource.hp==3 and game.energy==100,"Region change cancels capture before any delayed effect")
