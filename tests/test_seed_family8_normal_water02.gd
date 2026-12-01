extends SceneTree
## Full8 normal-entry activation gate; requires Root activation and its final source freeze.
## Main's native input/action/contact/seed transaction; normal catalog selection, no injected family.
const PILOT_PATH="res://scripts/main.gd"
const VIEWS=["down","down_right","right","up_right","up","up_left","left","down_left"]
var direction_id: String="down"
const HEAD_LAST_ROW={"up_right":26,"up_left":26} # Accepted source-mask geometry, not a pixel-tolerance exception.
const Actions=preload("res://scripts/action_definitions.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const HEADINGS={"down":Vector2.DOWN,"down_right":Vector2(.7071067811865476,.7071067811865476),"right":Vector2.RIGHT,"up_right":Vector2(.7071067811865476,-.7071067811865476),"up":Vector2.UP,"up_left":Vector2(-.7071067811865476,-.7071067811865476),"left":Vector2.LEFT,"down_left":Vector2(-.7071067811865476,.7071067811865476)}
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const FREEZE="res://docs/evidence/e1_watering_publication_20261030/normal_validation01/seed_normal/source_freeze02.json"
const SEEDS={"seed":"turnip","seed_carrot":"carrot"}
const MS=[0,20,50,80,120,160,190,220,250,280,300]
var output_root:=""
var capture:=false
var main: Node
var game: Node
var driver: RefCounted
var private_dir:=""
var old_override:=""
var checks:=0
var failures: Array[String]=[]
var rows: Array[Dictionary]=[]
var cases: Array[Dictionary]=[]
var guards: Array[Dictionary]=[]
var focus_lost:=false

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func hashes() -> Dictionary:
	var result: Dictionary={}
	var freeze: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	for path: String in freeze.sources:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result

func abort_setup(reason: String) -> void:
	check(false,reason)
	var teardown: Dictionary={"scope":"No scene was instantiated"}
	if is_instance_valid(main):
		teardown=await Shutdown.shutdown(self,main);main=null
	if is_instance_valid(game) and not private_dir.is_empty():game.save_override=old_override
	if not private_dir.is_empty():
		for filename: String in DirAccess.get_files_at(private_dir):DirAccess.remove_absolute(private_dir+"/"+filename)
		DirAccess.remove_absolute(private_dir)
	var report: Dictionary={"scope":"SETUP ABORT before real input/cases; not a gameplay failure or successful native gate","setup_aborted":true,"reason":reason,"checks":checks,"failures":failures,"cases":[],"rows":[],"personal_save_accessed":false,"private_override_restored":not is_instance_valid(game) or str(game.save_override)==old_override,"teardown":teardown}
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	quit(1)

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture/one --evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/seed_family8_current_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):quit(2);return
	DirAccess.make_dir_recursive_absolute(output_root)
	if not FileAccess.file_exists(FREEZE):
		await abort_setup("Required source freeze missing before scene or input");return
	var raw_freeze: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not raw_freeze is Dictionary or not raw_freeze.get("sources") is Dictionary or raw_freeze.sources.is_empty():
		await abort_setup("Required source freeze invalid before scene or input");return
	var freeze: Dictionary=raw_freeze
	check(freeze.get("status")=="prepared_after_normal_seed_activation","Accepted source/Main8/loader gates precede this separately frozen normal activation gate")
	var before:=hashes()
	for path: String in freeze.sources:check(before[path]==freeze.sources[path],"Exact normal activation source "+path)
	check(Actions.duration("seed")==0.320 and Actions.contact_time("seed")==0.160,"Native seed clock320/160")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.focus_exited.connect(func():focus_lost=true)
	game=root.get_node_or_null("Game")
	if game==null:
		await abort_setup("Game autoload missing before deferred Main load");return
	old_override=str(game.save_override)
	if not old_override.is_empty():
		await abort_setup("Competing private progress owner");return
	# Main-derived scripts resolve Game only after autoload registration.
	var pilot_script: Script=load(PILOT_PATH)
	if pilot_script==null or not pilot_script.can_instantiate():
		await abort_setup("Deferred Main-derived Script unavailable or cannot instantiate");return
	private_dir="user://seed_family8_current_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(private_dir);game.save_override=private_dir+"/state.json"
	var instance: Variant=pilot_script.new()
	if not instance is Node2D:
		if instance is Object:instance.free()
		await abort_setup("Deferred Main-derived instance is not a Node2D");return
	main=instance;root.add_child(main);main.set_process(false)
	if main.world==null or main.ui==null or main.art==null or main.music==null or main._body_seed_motion==null or not main.body_action_errors.is_empty() or not bool(main.body_action_status.get("selected",false)) or not bool(main.body_action_status.get("success",false)):
		await abort_setup("Main/source initialization failed; skip driver and all cases");return
	driver=Driver.new(main,1.0/60.0)
	check(await driver.activate_button("Nova história"),"Real title new story input")
	check(await driver.activate_button("Abrir a porta"),"Real prologue exit input")
	main.music.set_volume(0)
	check(main.body_action_errors.is_empty() and main._body_seed_motion!=null and bool(main.body_action_status.get("selected",false)) and bool(main.body_action_status.get("success",false)),"Normal catalog automatically selected complete approved body-only publication")
	check(main._body_seed_motion.clips.size()==8 and main._body_seed_motion.textures.size()==45,"Full8 body family owns45 strong textures and eight configured directions")
	check(main.contact_mark_plane({"kind":"soil","body_action_family":"seed"})=="ground" and main.contact_mark_plane({"kind":"soil"})=="foreground" and main.contact_mark_plane({"kind":"water"})=="ground" and main.contact_mark_plane({"kind":"mineral"})=="foreground" and main.contact_mark_plane({"kind":"unknown"})=="foreground","Tagged native seed soil and selected normal Water move to ground; hoe/mineral/unknown preserve foreground")
	if capture:root.grab_focus();DisplayServer.window_move_to_foreground();await driver.settle(8)
	for view: String in VIEWS:
		direction_id=view
		for seed: String in SEEDS:
			for rate: int in [30,60,144]:
				for condition: String in ["valid","empty","incompatible","no_seed"]:
					var state: Dictionary=await arena(seed,rate,condition,"%s_%d_%s"%[seed,rate,condition])
					await begin(state);await finish(state)
					cases.append(summary(state))
		var first_view_guard: int=guards.size()
		await guard_capture_species()
		await guard_pause()
		await guard_boundaries()
		await guard_no_energy_repeat()
		await guard_last_seed_presence()
		await guard_cancel_map()
		await guard_save()
		await guard_world_readability()
		await guard_hoe_mark_provenance()
		for guard_index: int in range(first_view_guard,guards.size()):guards[guard_index]["direction"]=view
	await guard_title()
	guards[-1]["direction"]=direction_id
	check(guards.size()==73,"Nine guards per direction plus one final title cancellation")
	for message: String in driver.failures:check(false,"InputDriver "+message)
	check(main.body_action_errors.is_empty(),"No selected body-only rendering error")
	check(cases.size()==192,"8views x2species x3rates x4contexts =192 real gestures")
	if capture:check(main._body_seed_draws>0 and not focus_lost,"Actual normal Main drew while viewport stayed focused")
	check(main._body_seed_motion.clips.size()==8 and main._body_seed_motion.textures.size()==45,"Entire integration kept all45 strong textures and eight directions")
	var after:=hashes();check(before==after,"Source and every normal baseline unchanged")
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	check(teardown.released,"Scene/audio released")
	var report: Dictionary={"scope":"Complete8 normal-entry seed native controller. Approved source/Main8/production-loader gates precede Root activation; automatically selected catalog, actual InputEvent gestures. This execution validates the normal entry; no export/platform/E1 claim.","checks":checks,"failures":failures,"capture":capture,"cases":cases,"guards":guards,"rows":rows,"sources_before":before,"sources_after":after,"focus_lost":focus_lost,"personal_save_accessed":false,"teardown":teardown}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(private_dir):DirAccess.remove_absolute(private_dir+"/"+filename)
	DirAccess.remove_absolute(private_dir)
	print("SEED FULL8 CURRENT | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func arena(seed: String,rate: int,condition: String,label: String,energy: float=100.0) -> Dictionary:
	driver.release_all();main.ui.close();game.new_game();game.energy=energy;game.action_rest=30.0;game.minutes=480
	game.inventory.seed=8;game.inventory.seed_carrot=8;game.selected_seed=seed
	if condition=="no_seed":game.inventory[seed]=0
	driver.dt=1.0/rate
	var target:=Vector2i(20,21) if condition!="incompatible" else Vector2i(20,15)
	var offset:=Vector2(0.375,0.4375)
	var heading: Vector2=HEADINGS[direction_id]
	var cell_step:=Vector2i(roundi(heading.x),roundi(heading.y))
	var spawn: Vector2=Grid.center(target-cell_step*2)+offset
	main.set_region("forest" if condition=="incompatible" else "farm",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	if condition=="incompatible":main.world.resources.append({"id":"seed-incompatible:"+label,"kind":"stone","pos":Grid.center(target),"tile_origin":target,"tile_size":Vector2i.ONE,"hp":20})
	if condition!="empty":game.plots["%d,%d"%[target.x,target.y]]={"tilled":true,"planted":false,"watered":false,"age":0,"crop_id":"","regrowing":false}
	main.world.refresh_resource_navigation()
	check(main.hero==spawn,"Only declared fixture initial spawn "+label)
	check(await driver.walk_to(Grid.center(target-cell_step)+offset),"Real own-view approach "+label)
	driver.steer(heading);driver.step();driver.release_all();await driver.advance(0.25)
	check(main.actor_direction(main.facing)==direction_id and Work.heading(main.facing)==HEADINGS[direction_id],"Actual input facing matches the requested named view")
	check(Grid.target_cell(main.hero,Work.heading(main.facing))==target,"Input facing selects intended cell "+label)
	await driver.tap_key(KEY_2)
	return {"case":direction_id+"_"+label,"direction":direction_id,"seed":seed,"crop":SEEDS[seed],"rate":rate,"condition":condition,"target":target,"origin":main.hero,"seconds":0.0,"tokens":0,"sequence":0,"effect":false,"initial_energy":float(game.energy),"expected_energy":float(game.energy),"expected_rest":float(game.action_rest),"inventory":game.inventory.duplicate(true),"money":game.money,"skills":game.skills.duplicate(true),"captured":{},"capture":capture and rate==60,"started":false}

func begin(state: Dictionary) -> void:
	state.stage="idle_before"
	await record(state)
	state.stage="native_gesture"
	state.grains_available=game.count(str(state.seed))>0
	state.planted_before=bool(game.plot_status(state.target).planted)
	await driver.tap_key(KEY_SPACE)
	check(main.tool_action_timer==0.320 and main.tool_timeline_contact()==0.160,"Real Space free seed320/160 "+str(state.case))
	check(main.pending_tool_action.get("seed_id")==state.seed,"Capture selected seed at start")
	check(main.active_work_intent.get("family")=="seed" and main.active_work_intent.get("cell")==state.target and main.active_work_intent.get("origin")==state.origin,"Capture family/cell/feet through real input")
	state.captured=main.active_work_intent.duplicate(true);state.started=true
	var presence: Dictionary=main.body_seed_capture()
	check(presence.get("seed_id")==state.seed and bool(presence.get("available"))==bool(state.grains_available) and presence.get("sequence")==state.captured.sequence,"Capture presentation presence from actual species/sequence at begin")
	await record(state)

func step(state: Dictionary) -> void:
	var was_pending: bool=not main.pending_tool_action.is_empty()
	var active: bool=main.started and not main.ui.modal
	var expected_contact:=false
	if active:
		state.seconds+=driver.dt
		state.expected_rest=maxf(0,float(state.expected_rest)-driver.dt)
		check(float(state.expected_rest)>0,"Declared rest fixture excludes regeneration ambiguity")
		expected_contact=was_pending and float(state.seconds)>=0.160-1e-12
		if expected_contact and state.condition=="valid" and not state.effect and float(state.expected_energy)>=3.0:
			state.effect=true;state.expected_energy-=3.0;state.expected_rest=0.700
	driver.step()
	if was_pending and main.pending_tool_action.is_empty():
		state.tokens+=1
		check(expected_contact,"Token consumed only first crossing160ms")
	check(absf(game.energy-float(state.expected_energy))<1e-5 and absf(game.action_rest-float(state.expected_rest))<1e-9,"Independent per-step energy/rest,3onlyvalid")
	check(bool(game.plot_status(state.target).planted)==bool(state.effect),"Plant only valid captured target")
	var expected: Dictionary=state.inventory.duplicate(true)
	if state.effect:expected[state.seed]=int(expected[state.seed])-1
	check(same(expected,game.inventory),"Only captured species decremented once, no reward")
	check(game.money==state.money and same(game.skills,state.skills),"No spurious money/XP reward")
	if state.effect:check(game.plot_status(state.target).crop_id==state.crop,"Captured species determines actual crop")
	if main.tool_action_timer>0:
		check(main.hero==state.origin and main.active_work_intent==state.captured,"No alignment snap, captured work immutable")
	await record(state)

func record(state: Dictionary) -> void:
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"direction":state.direction,"stage":state.get("stage","native_gesture"),"seconds":state.seconds,"phase":motion.phase,"family":motion.equipment_kind,"selected_seed":game.selected_seed,"selected_slot":main.tool,"captured_seed":state.seed,"pending":not main.pending_tool_action.is_empty(),"energy":game.energy,"effect":state.effect,"tokens":state.tokens,"key":-1,"body_only":false,"grain":{},"grains_available":state.get("grains_available",false),"held_grain_visible":false,"feet":[main.hero.x,main.hero.y]}
	if main.tool_action_timer>0:
		var pose: Dictionary=main.body_seed_pose(float(motion.phase),main.hero)
		check(pose.get("valid",false) and pose.get("equipment_mode")=="none","Actual normal Main selects body-only pose")
		var expected_key:=0
		for i: int in range(1,11):
			if float(state.seconds)/.320+1e-12>=MS[i]/320.0:expected_key=i
		check(absf(float(motion.phase)-float(state.seconds)/.320)<1e-12 and int(pose.get("frame",-1))==expected_key,"Independent clock/key mapping during native action")
		row.key=pose.get("frame",-1);row.body_only=true;row.grain=pose.get("grain",{})
		var available: bool=bool(state.grains_available)
		var expect_held: bool=available and expected_key in[3,4]
		# Preserve the existing presentation predicate exactly. The independent
		# elapsed-to-Main-phase oracle above remains unchanged; no flow retiming.
		var phase_ms: float=float(motion.phase)*320.0
		var expect_flight: bool=available and phase_ms>=160.0 and phase_ms<250.0
		check(bool(pose.get("grains_available"))==available and bool(pose.get("held_grain_visible"))==expect_held and bool(pose.grain.visible)==expect_flight,"Frozen stock presence gates ONLY held grain and flight")
		check(pose.commands.size()==main._body_seed_motion.clips[direction_id].clip.frames[expected_key].layers.size()+(1 if expect_held else 0)+(1 if expect_flight else 0),"Declared own view body planes plus only actually available grain")
		if not available:
			for command: Dictionary in pose.commands:check(not("held_grain" in str(command.path)) and not("grain01" in str(command.path)),"Stock0 has no grain texture command in any active frame")
		var presence: Dictionary=main.body_seed_capture()
		check(presence.get("seed_id")==state.seed and presence.get("sequence")==state.captured.sequence and bool(presence.get("available"))==available,"Species/slot/contact cannot alter captured grain presence")
		row.held_grain_visible=bool(pose.get("held_grain_visible"));row.presence_capture=presence
		var expect_crop_hold: bool=available and not bool(state.planted_before) and bool(state.effect) and expect_flight
		check(main.body_seed_crop_deferred(state.target)==expect_crop_hold,"Only the newly planted captured sprout waits for its own grain landing")
		row.crop_deferred=main.body_seed_crop_deferred(state.target);row.native_planted=game.plot_status(state.target).planted
	if state.capture:
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,"Continuous focus during original viewport capture")
		var folder: String=output_root+"/frames/"+str(state.case);DirAccess.make_dir_recursive_absolute(folder)
		var path:=folder+"/%04d.png"%int(state.sequence)
		var image: Image=root.get_texture().get_image();check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Save original viewport")
		row.path=path;row.png_sha256=FileAccess.get_sha256(path)
		var camera_transform: Transform2D=root.get_canvas_transform()
		row.camera_transform=[camera_transform.x.x,camera_transform.x.y,camera_transform.y.x,camera_transform.y.y,camera_transform.origin.x,camera_transform.origin.y]
		var target_screen: Vector2=camera_transform*Grid.center(state.target)
		row.target_cell=[state.target.x,state.target.y];row.target_center_screen=[target_screen.x,target_screen.y]
		row.target_status=game.plot_status(state.target).duplicate(true)
		row.crop_deferred=main.body_seed_crop_deferred(state.target)
		row.contact_marks=[]
		for mark: Dictionary in main.contact_marks:
			row.contact_marks.append({"kind":mark.kind,"position":[mark.position.x,mark.position.y],"life":mark.life,"plane":main.contact_mark_plane(mark),"body_action_family":str(mark.get("body_action_family",""))})
		if main.ui.modal:row.hair_probe={"scope":"excluded: modal obscures actor"}
		elif str(state.get("stage",""))=="world_readability_side":row.hair_probe={"scope":"excluded: real side step now faces a different direction"}
		else:row.hair_probe=probe_hair(state,image,camera_transform)
	state.sequence+=1;rows.append(row)

func finish(state: Dictionary) -> void:
	while main.tool_action_timer>0 and state.seconds<0.6:await step(state)
	check(main.tool_action_timer==0 and main.pending_tool_action.is_empty() and main.active_work_intent.is_empty(),"Recovery releases to ordinary idle")
	check(state.tokens==1 and state.seconds>=.320-1e-12 and state.seconds<.320+driver.dt+1e-12,"Single token and320ms endpoint")
	check(bool(state.effect)==(state.condition=="valid" and state.initial_energy>=3),"Expected final validity/cost/effect")
	if state.condition=="incompatible":check(main.world.resources[0].hp==20,"Seed does not damage stone")

func summary(state: Dictionary) -> Dictionary:
	return {"case":state.case,"direction":state.direction,"seed":state.seed,"condition":state.condition,"rate":state.rate,"tokens":state.tokens,"planted":state.effect,"energy":game.energy,"frames":state.sequence}

func guard_capture_species() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_frozen_species")
	s.capture=false;await begin(s);await step(s)
	await driver.tap_key(KEY_C)
	check(await driver.activate_button("Selecionar Semente de cenoura"),"Actual seed menu changes next selected species")
	check(game.selected_seed=="seed_carrot" and main.pending_tool_action.seed_id=="seed","Captured species survives selection menu")
	await driver.tap_key(KEY_3)
	check(main.tool==2,"Actual slot change during seed action")
	await finish(s)
	check(game.plot_status(s.target).crop_id=="turnip" and game.count("seed_carrot")==8,"Current species/slot cannot retarget captured planting")
	guards.append({"id":"species_slot_frozen","passed":before==failures.size()})

func guard_pause() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_pause");s.capture=false
	await begin(s);await step(s);await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	for i: int in range(20):await step(s)
	check(main.ui.modal and main.tool_action_timer==timer and s.tokens==0,"Actual pause freezes seed clock/contact/cost")
	await driver.tap_key(KEY_ESCAPE);await finish(s)
	guards.append({"id":"pause_freezes","passed":before==failures.size()})

func guard_boundaries() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_boundaries");s.capture=false
	await begin(s);driver.dt=.159999;await step(s);check(s.tokens==0 and not s.effect,"159999us before contact")
	driver.dt=.000001;await step(s);check(s.tokens==1 and s.effect,"160000us single contact")
	driver.dt=.159999;await step(s);check(main.tool_action_timer>0,"319999us active")
	driver.dt=.000001;await step(s);check(main.tool_action_timer==0 and s.tokens==1,"320000us idle without duplicate")
	guards.append({"id":"literal_boundaries","passed":before==failures.size()})

func guard_no_energy_repeat() -> void:
	var before:=failures.size();var low: Dictionary=await arena("seed",60,"valid","guard_no_energy",0.0);low.capture=false
	await begin(low);await finish(low)
	check(not low.effect and game.energy==0 and game.count("seed")==8,"No-energy free gesture has no plant or cost")
	var repeated: Dictionary=await arena("seed",60,"valid","guard_repeat");repeated.capture=false
	await begin(repeated);await finish(repeated)
	var plots: Dictionary=game.plots.duplicate(true)
	repeated.seconds=0.0;repeated.tokens=0
	await begin(repeated);await finish(repeated)
	check(same(plots,game.plots) and game.energy==97 and game.count("seed")==7,"Repeated seed gesture cannot plant twice or duplicate cost")
	guards.append({"id":"no_energy_and_already_planted","passed":before==failures.size()})

func guard_last_seed_presence() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_last_seed_presence");s.capture=capture
	# Declared inventory fixture, before the actual input gesture.
	game.inventory.seed=1;s.inventory=game.inventory.duplicate(true)
	var existing_cell: Vector2i=s.target+Vector2i(1,0)
	game.plots["%d,%d"%[existing_cell.x,existing_cell.y]]={"tilled":true,"planted":true,"watered":false,"age":0,"crop_id":"turnip","regrowing":false}
	await begin(s);await step(s)
	var snapshot: Dictionary=main.body_seed_capture()
	# Explicit adversarial API call during the real gesture: native begin rejects
	# while locked, and this read-only presentation snapshot must stay unchanged.
	var rejected_pending: Dictionary=main.pending_tool_action.duplicate(true)
	check(not main.begin_tool_action("hero_seed",rejected_pending) and main.body_seed_capture()==snapshot,"Rejected native begin preserves captured presence")
	while float(s.seconds)<.160-1e-12:await step(s)
	check(game.count("seed")==0 and main.body_seed_grains_available(),"Last seed consumed natively, frozen presence remains true")
	check(not main.begin_tool_action("hero_seed",rejected_pending) and main.body_seed_capture()==snapshot,"Rejected begin after last-seed depletion preserves true captured presence")
	var last_pose: Dictionary=main.body_seed_pose(float(main.motion_snapshot().phase),main.hero)
	check(last_pose.grain.visible,"Last real seed still flies after its160ms consumption")
	check(main.body_seed_crop_deferred(s.target) and not main.body_seed_crop_deferred(existing_cell),"New own sprout waits; neighboring preexisting sprout stays visible")
	await driver.tap_key(KEY_ESCAPE)
	var paused_timer: float=main.tool_action_timer
	for pause_step: int in range(5):await step(s)
	check(main.tool_action_timer==paused_timer and main.body_seed_crop_deferred(s.target),"Postcontact pause freezes native phase and new-sprout presentation")
	await driver.tap_key(KEY_ESCAPE)
	await finish(s)
	check(game.energy==97 and game.count("seed")==0 and game.plot_status(s.target).planted,"Last seed commits one native effect/cost only")
	s.seconds=0.0;s.tokens=0
	await begin(s)
	check(not main.body_seed_grains_available(),"Next actual gesture captures stock0, no leaked previous presence")
	await finish(s)
	check(game.energy==97 and game.count("seed")==0 and game.plot_status(s.target).planted,"Stock0 followup remains free body gesture without extra effect/cost")
	check(not main.body_seed_crop_deferred(s.target) and not main.body_seed_crop_deferred(existing_cell),"Settled/preexisting native crops are never hidden persistently")
	guards.append({"id":"last_seed_frozen_presence_then_stock0","passed":before==failures.size()})

func guard_cancel_map() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_map_cancel");s.capture=false
	await begin(s);await step(s)
	# External map transition calls the normal public boundary. It is declared
	# separately from user-driven gesture/approach, not disguised as input.
	main.set_region("town",Vector2(600,500),false)
	check(main.body_seed_capture().is_empty(),"Map cancellation clears presentation presence")
	check(not main.body_seed_crop_deferred(s.target),"Map cancellation delegates native crop presentation")
	check(main.tool_action_timer==0 and main.pending_tool_action.is_empty(),"Normal map boundary cancels pending seed")
	await driver.advance(.4)
	check(not game.plot_status(s.target).planted and game.count("seed")==8 and game.energy==100,"Cancelled map action cannot commit later")
	guards.append({"id":"declared_external_map_boundary","passed":before==failures.size()})

func guard_save() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed_carrot",60,"valid","guard_save");s.capture=false
	await begin(s);await finish(s)
	var inventory: Dictionary=game.inventory.duplicate(true);var plots: Dictionary=game.plots.duplicate(true);var energy: float=game.energy
	check(game.save_override.begins_with(private_dir+"/"),"Save confined to own run")
	check(game.save_game(),"Native save after actual seed effect")
	game.new_game();check(game.load_game(),"Native load own progress")
	check(same(inventory,game.inventory) and same(plots,game.plots) and game.energy==energy,"Exact JSON numeric inventory/plots/energy roundtrip")
	check(main.pending_tool_action.is_empty() and main.tool_action_timer==0,"No settled action replay after load")
	guards.append({"id":"private_native_save_load","passed":before==failures.size()})

func guard_title() -> void:
	var before:=failures.size();var s: Dictionary=await arena("seed",60,"valid","guard_title_cancel");s.capture=false
	await begin(s);await step(s);await driver.tap_key(KEY_ESCAPE)
	check(await driver.activate_button("Menu principal"),"Actual pause-to-title cancellation")
	await driver.advance(.4)
	check(not main.started and main.pending_tool_action.is_empty() and main.tool_action_timer==0,"Title clears pending action")
	check(main.body_seed_capture().is_empty(),"Title cancellation clears presentation presence")
	check(not main.body_seed_crop_deferred(s.target),"Title cancellation cannot persist a hidden crop")
	check(not game.plot_status(s.target).planted and game.count("seed")==8 and game.energy==100,"Title cancellation gives no delayed plant/reward/cost")
	guards.append({"id":"actual_title_cancellation","passed":before==failures.size()})

func guard_hoe_mark_provenance() -> void:
	var before: int=failures.size()
	var s: Dictionary=await arena("seed",60,"valid","guard_hoe_untagged_mark")
	s.capture=false
	game.plots.erase("%d,%d"%[s.target.x,s.target.y])
	var seed_stock: int=game.count("seed")
	await driver.tap_key(KEY_1);await driver.tap_key(KEY_SPACE)
	check(main.active_work_intent.get("family")=="hoe","Real hoe input uses the ordinary approved hoe family")
	var ticks: int=0
	while not main.pending_tool_action.is_empty() and ticks<40:
		driver.step();ticks+=1
	check(ticks<40 and bool(game.plot_status(s.target).tilled),"Native hoe event really tills the empty target")
	check(game.count("seed")==seed_stock and main.body_seed_capture().is_empty(),"Other tool never uses frozen seed presence or stock")
	var ordinary: int=0
	for mark: Dictionary in main.contact_marks:
		if str(mark.get("kind",""))=="soil":
			ordinary+=1
			check(not mark.has("body_action_family") and main.contact_mark_plane(mark)=="foreground","Actual hoe feedback stays untagged and in its original plane")
	check(ordinary==1,"Exactly one native hoe feedback mark present at its actual event")
	await driver.advance(.4)
	check(main.tool_action_timer==0,"Other tool completes through normal recovery")
	guards.append({"id":"ordinary_hoe_feedback_preserved","passed":before==failures.size(),"ordinary_soil_marks":ordinary})

func probe_hair(state: Dictionary,image: Image,camera_transform: Transform2D) -> Dictionary:
	# Actual viewport pixels, masked by the unchanged opaque source head only.
	# No offscreen reconstruction is substituted for the native screenshot.
	var pose: Dictionary=main.body_seed_pose(0.0,main.hero)
	var source_path: String=""
	for layer: Dictionary in main._body_seed_motion.clips[direction_id].clip.frames[0].layers:
		if str(layer.get("id",""))=="body_base":source_path=str(layer.path)
	var source_texture: Texture2D=main._body_seed_motion.texture(source_path)
	var source_image: Image=source_texture.get_image()
	var size: Vector2i=Vector2i(pose.body_size)
	var screen_origin: Vector2=camera_transform*Vector2(pose.body_origin)
	check(screen_origin==screen_origin.round(),"Native pixel camera keeps body probe on literal pixels")
	var pixels: Array[Color]=[]
	var inside: bool=true
	for y: int in range(size.y):
		var sy: int=mini(63,int(floor((y+.5)*64.0/size.y)))
		if sy>int(HEAD_LAST_ROW.get(direction_id,27)):continue
		for x: int in range(size.x):
			var sx: int=mini(63,int(floor((x+.5)*64.0/size.x)))
			if source_image.get_pixel(sx,sy).a<1.0:continue
			var at: Vector2i=Vector2i(screen_origin)+Vector2i(x,y)
			if not Rect2i(Vector2i.ZERO,image.get_size()).has_point(at):inside=false
			else:pixels.append(image.get_pixelv(at))
	check(inside,"Complete opaque head mask remains inside original viewport")
	if str(state.get("stage",""))=="idle_before":state.hair_reference=pixels.duplicate()
	var reference: Array=state.get("hair_reference",[])
	var different: int=0
	check(pixels.size()>100 and reference.size()==pixels.size(),"Nonempty literal own-view head baseline and stable mask")
	if reference.size()==pixels.size():
		for i: int in range(pixels.size()):
			if pixels[i]!=reference[i]:different+=1
	check(different==0,"Opaque own-view head RGBA identical to actual normal idle before gesture")
	return {"scope":"native viewport opaque source head; NE/NW rows0..26 per accepted source gate, other views0..27; zero RGBA tolerance","max_source_y":int(HEAD_LAST_ROW.get(direction_id,27)),"pixels":pixels.size(),"different_RGBA":different,"screen_origin":[screen_origin.x,screen_origin.y]}

func guard_world_readability() -> void:
	var before: int=failures.size()
	var s: Dictionary=await arena("seed_carrot",60,"valid","guard_N_same_tile_world_readability")
	s.capture=capture
	var neighbor: Vector2i=s.target+Vector2i(-1,0)
	game.plots["%d,%d"%[neighbor.x,neighbor.y]]={"tilled":true,"planted":true,"watered":false,"age":0,"crop_id":"turnip","regrowing":false}
	await begin(s);await finish(s)
	check(main.tool_action_timer==0 and main.pending_tool_action.is_empty(),"World readability movement starts only after native recovery")
	var target_before: Dictionary=game.plot_status(s.target).duplicate(true)
	var plots_before: Dictionary=game.plots.duplicate(true)
	var crop_key: String="%d,%d"%[s.target.x,s.target.y]
	var crop_before: Dictionary=game.plots[crop_key].duplicate(true)
	var actual_origin: Vector2=main.hero
	var input_events_before: int=int(driver.event_count)
	var frame_count_before: int=int(driver.frame_count)
	s.stage="world_readability_before";await record(s)
	# One tile lateral destination. The driver supplies real D/WASD events;
	# neither actor, crop, target, camera nor occluder is manually repositioned.
	check(await driver.walk_to(actual_origin+Vector2(-HEADINGS[direction_id].y,HEADINGS[direction_id].x)*Grid.SIZE),"Real perpendicular input step exposes the existing sprout")
	driver.release_all();await driver.advance(.25)
	check(int(driver.event_count)>input_events_before and int(driver.frame_count)>frame_count_before and (main.hero-actual_origin).dot(Vector2(-HEADINGS[direction_id].y,HEADINGS[direction_id].x))>Grid.SIZE*.75,"Lateral displacement comes from real stepped input")
	check(game.plots.has(crop_key) and same(crop_before,game.plots[crop_key]) and same(plots_before,game.plots),"Identical saved plot key/crop dictionary after real side step")
	check(same(target_before,game.plot_status(s.target)) and bool(game.plot_status(s.target).planted) and str(game.plot_status(s.target).crop_id)=="carrot","Same own-view target tile remains planted with captured species")
	check(not main.body_seed_crop_deferred(s.target) and not main.body_seed_crop_deferred(neighbor),"Settled new crop and preexisting neighbor delegate normal world drawing")
	s.stage="world_readability_side";await record(s)
	guards.append({"id":direction_id+"_same_tile_real_side_step_readability","passed":before==failures.size(),"scope":"Actual side-step after recovery; same saved tile/crop. Optical visibility assessed from original PNGs, not a draw counter.","target_cell":[s.target.x,s.target.y],"neighbor_cell":[neighbor.x,neighbor.y],"origin":[actual_origin.x,actual_origin.y],"after":[main.hero.x,main.hero.y],"plot_before":crop_before,"plot_after":game.plots[crop_key].duplicate(true),"input_events":int(driver.event_count)-input_events_before})

func same(a: Variant,b: Variant) -> bool:
	if (a is float or a is int) and(b is float or b is int):return is_finite(float(a)) and is_finite(float(b)) and float(a)==float(b)
	if typeof(a)!=typeof(b):return false
	if a is Dictionary:
		if a.size()!=b.size():return false
		for key: Variant in a:
			if not b.has(key) or not same(a[key],b[key]):return false
		return true
	if a is Array:
		if a.size()!=b.size():return false
		for i: int in range(a.size()):
			if not same(a[i],b[i]):return false
		return true
	return a==b
