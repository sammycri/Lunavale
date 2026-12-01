extends "res://tests/test_watering_north_current03.gd"
## One private complete Water32 Main matrix. Existing native transactions and
## independent E/N energy/save/input oracles inherited, never replaced by art.
const FamilySource=preload("res://scripts/review/watering_family8x4_source02.gd")
const FamilyBinding=preload("res://scripts/review/watering_flow_binding01.gd")
const FAMILY_PROFILE="res://assets/art/action_v6/watering_family8x4_source01/profile_pending01.json"
const FAMILY_FREEZE="res://docs/evidence/e1_watering_family32_Main_20261030/source_freeze03.json"
const SOURCE_GATE="res://docs/evidence/e1_watering_diagonal_materials_20261030/independent_source32_review03/review03.json"
const SOURCE_GATE_SHA="dfe8ba23f00b0a8b3ab81e5942fc2f89046ce29fe1890833bba475b1bfac8458"
const NAMED={"right":Vector2.RIGHT,"down_right":Vector2(Work.DIAGONAL,Work.DIAGONAL),"down":Vector2.DOWN,"down_left":Vector2(-Work.DIAGONAL,Work.DIAGONAL),"left":Vector2.LEFT,"up_left":Vector2(-Work.DIAGONAL,-Work.DIAGONAL),"up":Vector2.UP,"up_right":Vector2(Work.DIAGONAL,-Work.DIAGONAL)}
var guard_direction: String="up"
var head_masks_by_direction: Dictionary={}
var landing_observations: Array[Dictionary]=[]
var readability_observations: Array[Dictionary]=[]
var family_pins: Dictionary={}
var required_case_count: int=0

var capture_focus_armed: bool=false
var capture_focus_abort_written: bool=false
var capture_focus_case: String="initial_private_title"
var capture_focus_ledger: Array[Dictionary]=[]

func _capture_focus_event(event: String) -> void:
	var row: Dictionary={"event":event,"tick_usec":Time.get_ticks_usec(),"focused":DisplayServer.window_is_focused(),"armed":capture_focus_armed,"case":capture_focus_case,"Main_exists":is_instance_valid(main)}
	if is_instance_valid(main):row["started"]=main.started;row["app_interrupted"]=main._app_interrupted;row["tool_elapsed"]=main.tool_timeline_elapsed()
	capture_focus_ledger.append(row)
	if event!="out" or not capture_focus_armed or capture_focus_abort_written:return
	capture_focus_lost=true;capture_focus_abort_written=true
	var receipt: Dictionary={"schema":"lv_water_Main32_focus_fail_stop03","reason":"Real focus exited after capture epoch was armed; no reacquire/reset or optical acceptance","capture_focus_ledger":capture_focus_ledger,"last_completed_frame":frames[-1] if not frames.is_empty() else {},"source_hashes_current":_hashes(),"normal_publication":false,"E1_complete":false}
	var file: FileAccess=FileAccess.open(output_root+"/focus_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(receipt,"\t",true,true));file.close()
	push_error("Capture focus lost: fail-stop; inspect focus_abort01.json")
	quit(2)

func _capture_focus_start() -> bool:
	# Establish focus only while the actual private title is still not started.
	# Once armed before the first game input, any loss ends this run immediately.
	if main.started:return false
	root.focus_entered.connect(func():_capture_focus_event("in"))
	root.focus_exited.connect(func():_capture_focus_event("out"))
	_capture_focus_event("establishing_title")
	var stable: int=0
	for tick: int in range(120):
		if tick%30==0:DisplayServer.window_move_to_foreground();root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			capture_focus_armed=true;_capture_focus_event("armed_before_first_game_input");return true
	_capture_focus_event("title_focus_not_granted")
	return false

func _initialize() -> void:
	profile_path=FAMILY_PROFILE;directions=FamilySource.DIRS.duplicate();tiers=[0,1,2,3]
	_run.call_deferred()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in family_pins:result[path]=FileAccess.get_sha256(path)
	result[FAMILY_FREEZE]=FileAccess.get_sha256(FAMILY_FREEZE)
	return result
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only capture and one fresh evidence root; full fixed matrix required");quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_Main32_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FAMILY_FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:await _setup_abort("Finite Main32 source freeze required");return
	family_pins=frozen.pins.duplicate(true)
	for path: String in family_pins:
		if FileAccess.get_sha256(path)!=family_pins[path]:await _setup_abort("Frozen input mismatch "+path);return
	if FileAccess.get_sha256(SOURCE_GATE)!=SOURCE_GATE_SHA:await _setup_abort("Accepted complete source gate required");return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FAMILY_PROFILE))
	var issues: Array[String]=FamilySource.schema_issues(parsed)
	if not issues.is_empty():await _setup_abort("Complete source schema required "+str(issues));return
	profile=parsed
	production_before=_reload_verified_normal("before_private_family")
	if production_before.is_empty():quit(2);return
	var before: Dictionary=_hashes()
	_check(Actions.duration("watering")==DURATION and Actions.contact_time("watering")==CONTACT,"Native420/210 unchanged")
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	if not str(game.save_override).is_empty():await _setup_abort("Competing Save5 override owner");return
	directory="user://watering_family32_Main01_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	# Main-derived resource is deliberately late loaded after the Game autoload.
	var scene: PackedScene=load("res://scenes/main.tscn")
	var presenter: Script=load("res://scripts/review/main_watering_family32_01.gd")
	if scene==null or presenter==null:await _setup_abort("Private Main scene/presenter unavailable");return
	main=scene.instantiate();main.set_script(presenter);main.semantic_motion_preview=true
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main.watering_source==null or not main.watering_review_last_error.is_empty():await _setup_abort("Private complete source configure failed");return
	if capture and not await _capture_focus_start():await _setup_abort("Stable focused private title required before any game input");return
	if not await driver.activate_button("Nova história"):await _setup_abort("Initial private title input failed");return
	if not await driver.activate_button("Abrir a porta"):await _setup_abort("Initial private prologue input failed");return
	main.music.set_volume(0)
	_check(main.started and main.semantic_motion_preview and not main.mineral_profile_fixture,"Actual Main uses private presentation with normal World startup")
	_check(main.mining_family_review_snapshot().is_empty(),"No mining review or range/World override")
	await _source_endpoints()
	if capture:
		rates=[60];capture_rates=[60];required_case_count=48
		for direction: String in directions:
			for tier: int in tiers:await _case(direction,tier,60,"valid")
			await _case(direction,0,60,"empty")
			await _case(direction,3,60,"incompatible")
	else:
		rates=[30,60,144];required_case_count=288
		for direction: String in directions:
			for tier: int in tiers:
				for hz: int in rates:
					for condition: String in conditions:await _case(direction,tier,hz,condition)
	# All eight views receive the same ten inherited lifecycle groups; four
	# actual mechanical tiers are represented twice without32redundant cohorts.
	var cohorts: Array[Dictionary]=[{"direction":"up","tier":0},{"direction":"right","tier":1},{"direction":"down","tier":2},{"direction":"left","tier":3},{"direction":"up_right","tier":0},{"direction":"down_right","tier":1},{"direction":"down_left","tier":2},{"direction":"up_left","tier":3}]
	for index: int in range(cohorts.size()):
		guard_direction=cohorts[index].direction
		var tier: int=int(cohorts[index].tier)
		var guard_start: int=guards.size()
		await _guard_fractional_origins(tier)
		await _guard_frozen(tier);await _guard_pointer(tier)
		await _guard_pause(tier);await _guard_pause_flow(tier)
		await _guard_cancel_map(tier);await _guard_no_energy(tier)
		await _guard_boundaries(tier);await _guard_save_reload(tier)
		await _guard_wet_reveal(tier);await _guard_edge_flow(tier)
		if index<3:await _guard_real_upgrade(tier)
		await _guard_cancel_title(tier)
		for guard_index: int in range(guard_start,guards.size()):guards[guard_index]["direction"]=guard_direction;guards[guard_index]["cohort_index"]=index
		if index<cohorts.size()-1:
			if not await _restart_private_story(index):dependent_guard_chain_blocked=true;break
	_check(new_story_transitions.size()==7,"Seven actual existing-private-save replacement confirmations")
	for row: Dictionary in new_story_transitions:_check(bool(row.get("passed",false)) and bool(row.get("private_replacement_confirmation_activated",false)),"Private replacement navigation completes without waiving dependent guards")
	for message: String in driver.failures:_check(false,"InputDriver: "+message)
	_check(cases.size()==required_case_count,"Complete fixed Main32case matrix")
	_check(guards.size()==99,"80native lifecycle groups +8wet reveal +8edge flow +3real upgrades")
	_check(main.semantic_render_errors.is_empty() and main.watering_review_last_error.is_empty(),"No invalid source/partial draw or legacy fallback")
	var cache: Dictionary=main.watering_source.snapshot()
	_check(cache.configure_count==1 and cache.sample_decodes==100 and cache.gear_decodes==64 and cache.strong_texture_count==93 and cache.texture_requests==93,"One Main source cache100/64/93, no per-frame decode/reload")
	var after: Dictionary=_hashes();_check(before==after,"Entire finite source/normal cohort unchanged")
	var production_after: Dictionary=_reload_verified_normal("after_private_family")
	_check(_same_saved_value(production_before,production_after),"Normal SemanticMotion cache remains exact disk data; no candidate merge")
	var report: Dictionary={"schema":"lv_private_MainWater32_matrix01","profile":FAMILY_PROFILE,"profile_sha256":FileAccess.get_sha256(FAMILY_PROFILE),"source_gate_sha256":SOURCE_GATE_SHA,"capture":capture,"cases":cases,"guards":guards,"frames":frames,"contacts":contacts,"energy_steps":energy_steps,"source_poses":source_poses,"decoded_endpoints":decoded_endpoints,"head_observations":head_observations,"soil_observations":soil_observations,"landing_observations":landing_observations,"readability_observations":readability_observations,"cache":cache,"matrix":{"case_count":required_case_count,"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions},"checks":checks,"failures":failures,"capture_focus_lost":capture_focus_lost,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"private_progress_root":directory,"personal_save_accessed":false,"normal_cache_initializations":normal_cache_initializations,"new_story_transitions":new_story_transitions,"dependent_guard_chain_blocked":dependent_guard_chain_blocked,"normal_source_changed":false,"normal_publication":false,"E1_complete":false,"scope":"One private complete8x4watering presentation. Native420/210/input/soil/energy/save authority inherited unchanged. Source02body/gear/Q25/93PNGs literal; only frozen flow endpoint clamp1..31 plus one1pxarrival during210..290. World tile and draw/screen coordinates recorded separately. GPU32valid60 +8empty starter +8incompatible lunar, sparse actual-key/contact/recovery frames; skipped N10mskeys are not invented. Controlled cleared arenas and fixed stepping are not human discoverability/realtimeFPS/world-art acceptance."}
	if capture:
		_check(DisplayServer.window_is_focused() and not capture_focus_lost,"Final capture focus valid before teardown")
		_capture_focus_event("all_readbacks_finished")
		capture_focus_armed=false
		report["capture_focus_ledger"]=capture_focus_ledger.duplicate(true)
		report["capture_focus_epoch"]="Armed before first private-game input; any later out aborts; disarmed only after all readbacks and final focus assertion"
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Own Main/audio/source released");report.teardown=teardown;report.checks=checks
	_save(output_root+("/capture_result.json" if capture else "/logic_result.json"),report)
	game.save_override=""
	print("WATER MAIN32 | cases="+str(cases.size())+" | guards="+str(guards.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)


func _restart_private_story(completed_cohort: int) -> bool:
	# Consent to replace progress is confined to the save file owned by THIS run.
	# Validate that boundary before even asking has_save(), which otherwise reads
	# the player's normal progress. Confirmation always uses real keyboard input.
	var private_path: String=directory+"/state.json"
	var owned: bool=directory.begins_with("user://watering_family32_Main01_") and not ".." in directory and not "\\" in directory and str(game.save_override)==private_path
	var row: Dictionary={"completed_cohort":completed_cohort,"next_cohort":completed_cohort+1,"owned_private_namespace":owned,"private_path":private_path,"before":_private_menu_snapshot(),"passed":false}
	new_story_transitions.append(row)
	_check(owned,"New-story confirmation confined to this run's exact private save override")
	if not owned:row["failure_stage"]="private_namespace";return false
	var expected_save: bool=game.has_save()
	row["has_private_save_before_new_story"]=expected_save
	var title_ready: bool=not main.started and main.ui.modal and str(main.ui.screen_id)=="title"
	_check(title_ready,"Actual title is ready after prior tier cancellation")
	if not title_ready:row["failure_stage"]="title_precondition";return false
	var opened: bool=await driver.activate_button("Nova história")
	_check(opened,"Restart actual title after previous tier cancellation")
	if not opened:row["failure_stage"]="new_story_input";row["after"]=_private_menu_snapshot();return false
	row["after_new_story"]=_private_menu_snapshot()
	if expected_save:
		var confirmation: Dictionary=_private_menu_snapshot()
		var expected_confirmation: bool=not main.started and main.ui.modal and str(main.ui.screen_id)=="generic" and "Um novo começo" in confirmation.visible_labels and "Iniciar nova jornada" in confirmation.enabled_buttons
		_check(expected_confirmation,"Existing private save shows actual Um novo começo confirmation before prologue")
		if not expected_confirmation:row["failure_stage"]="confirmation_precondition";return false
		var confirmed: bool=await driver.activate_button("Iniciar nova jornada")
		_check(confirmed,"Confirm replacement only through actual private-save Iniciar nova jornada input")
		if not confirmed:row["failure_stage"]="confirmation_input";row["after"]=_private_menu_snapshot();return false
		row["private_replacement_confirmation_activated"]=true
	else:
		_check(not "Iniciar nova jornada" in _private_menu_snapshot().enabled_buttons,"No replacement confirmation is activated without an existing private save")
		row["private_replacement_confirmation_activated"]=false
	var prologue: Dictionary=_private_menu_snapshot()
	var prologue_ready: bool=main.started and main.ui.modal and str(main.ui.screen_id)=="generic" and "Abrir a porta para o amanhã" in prologue.enabled_buttons
	_check(prologue_ready,"Actual prologue appears after private new-story flow")
	if not prologue_ready:row["failure_stage"]="prologue_precondition";row["after"]=prologue;return false
	var exited: bool=await driver.activate_button("Abrir a porta")
	_check(exited,"Restart actual prologue before next tier guards")
	if not exited:row["failure_stage"]="prologue_input";row["after"]=_private_menu_snapshot();return false
	var resumed: bool=main.started and not main.ui.modal and str(game.save_override)==private_path
	_check(resumed,"Next tier guard game is active, with exact private progress owner retained")
	row["after"]=_private_menu_snapshot();row["passed"]=resumed
	if not resumed:row["failure_stage"]="active_game_postcondition"
	return resumed



func _arena(direction: String,tier: int,rate: int,condition: String,label: String,prewatered: bool=false,energy: float=100.0) -> Dictionary:
	if label.begins_with("guard_"):direction=guard_direction;label+="__"+direction
	if capture:capture_focus_case=label
	driver.release_all();main.ui.close();game.new_game();game.equipment=tier;game.energy=100;game.action_rest=30;game.minutes=480
	driver.dt=1.0/60.0
	_check(game.equipment==tier and tier in [0,1,2,3],"Control fixture selects actual normal mechanical tier before real preparation: "+label)
	var valid: bool=condition=="valid"
	var farm: bool=condition!="incompatible"
	var target:=Vector2i(20,21) if farm else Vector2i(20,15)
	var heading: Vector2=NAMED[direction];var step: Vector2i=Vector2i(signi(int(roundf(heading.x))),signi(int(roundf(heading.y))))
	var offset: Vector2=arena_origin_offset
	var spawn: Vector2=Grid.center(target-step*2)+offset
	main.set_region("farm" if farm else "forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	var resource: Dictionary={}
	if condition=="incompatible":
		resource={"id":"test:watering_incompatible:"+label,"kind":"stone","pos":Grid.center(target),"tile_origin":target,"tile_size":Vector2i.ONE,"hp":20}
		main.world.resources.append(resource)
	main.world.refresh_resource_navigation()
	_check(main.hero==spawn,"Declared initial control-arena spawn: "+label)
	var edge_fixture: bool=label.begins_with("guard_edge_")
	_check(await driver.walk_to(Grid.center(target-step)+offset,2.0 if edge_fixture else 3.0),"Actual60Hz input walks from spawn to work origin: "+label)
	driver.steer(heading);driver.step();driver.release_all();await driver.advance(.1)
	var feet: Vector2=main.hero
	var declared_target: Vector2i=target
	if edge_fixture:
		_check(Grid.cell_at(feet)==declared_target-step and Grid.target_cell(feet,Work.heading(main.facing))==declared_target,"Edge input retains planned OwnCell and declared target before cultivation; no retarget: "+label)
	_check(main.actor_direction(main.facing)==direction and Grid.target_cell(feet,Work.heading(main.facing))==target and main.world.walkable(feet),"Real input chooses named neighboring tile: "+label)
	_check(not game.plot_status(target).tilled and not game.plot_status(target).planted and not game.plot_status(target).watered,"Initial plot is genuinely untouched")
	var preparations: Array[Dictionary]=[]
	if valid:
		preparations.append(await _prepare_real_action(KEY_1,"hoe",target,label))
		_check(game.plot_status(target).tilled and not game.plot_status(target).planted and game.energy==97,"Actual hoe input prepares soil and costs3")
		preparations.append(await _prepare_real_action(KEY_2,"seed",target,label))
		_check(game.plot_status(target).tilled and game.plot_status(target).planted and not game.plot_status(target).watered and game.count("seed")==11 and game.energy==94,"Actual seed input plants own turnip, consumes one seed and costs3")
	if energy!=100.0:
		game.energy=energy;game.action_rest=30 # Explicit no-energy adversary AFTER real cultivation; not a watering transaction.
	await driver.tap_key(KEY_3)
	driver.dt=1.0/float(rate)
	var state: Dictionary={"case":label,"direction":direction,"tier":tier,"rate":rate,"navigation_rate":60,"condition":condition,"target":target,"origin":feet,"facing":main.facing,"resource":resource,"spawn":spawn,"declared_setup_target":declared_target,"region":main.world.region,"sequence":0,"cycle":-1,"action_ticks":0,"action_seconds":0.0,"tokens":0,"effects":0,"capture":capture and rate in capture_rates,"folder":output_root+"/frames/"+label,"case_start":driver.simulated_seconds,"preparations":preparations,"fixture":{"initial_inventory":{"seed":12,"herb":5,"stew":3},"mechanical_tier":tier,"tier_set_before_real_preparation":true,"cleared_control_arena":true,"target_soil_created_by":"real hoe+seed input" if valid else "unprepared","post_preparation_energy_adversary":energy if energy!=100.0 else null}}
	state.energy_oracle={"energy":float(game.energy),"rest":float(game.action_rest),"hunger":float(game.hunger),"buff":float(game.food_buff),"house":int(game.house_level),"watered":false,"pending":false,"action_elapsed":0.0,"total_cost":0.0,"observed_total_cost":0.0,"total_regen":0.0,"steps":0}
	_check(not prewatered,"This harness never directly constructs prewatered plots; repeat checks use actual prior input")
	_check(not game.plot_status(target).watered,"Independent water ledger begins dry after real preparation")
	return state



func _begin(state: Dictionary) -> Dictionary:
	await driver.tap_key(KEY_3)
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer==DURATION and main.tool_timeline_contact()==CONTACT,"Space begins literal420/210ms free watering: "+str(state.case))
	_check(not intent.is_empty() and intent.get("family")=="watering" and intent.get("cell")==state.target and intent.get("tier")==state.tier,"Capture correct family/tile/material: "+str(state.case))
	_check(intent.get("origin")==state.origin and intent.get("heading")==NAMED[state.direction],"Input alone establishes captured feet/facing: "+str(state.case))
	state.intent=intent;state.action_ticks=0;state.action_seconds=0.0
	state.energy_before=float(game.energy);state.watered_before=bool(game.plot_status(state.target).watered)
	state.energy_oracle.pending=true;state.energy_oracle.action_elapsed=0.0
	state.cycle_cost_before=float(state.energy_oracle.total_cost);state.cycle_observed_cost_before=float(state.energy_oracle.observed_total_cost)
	state.cycle_regen_before=float(state.energy_oracle.total_regen)
	state.inventory_before=game.inventory.duplicate(true)
	await _frame(state,"action")
	return intent



func _finish(state: Dictionary,frozen: bool=false) -> void:
	var token_before=int(state.tokens)
	var token_expected: int=1 if not main.pending_tool_action.is_empty() else 0
	while main.tool_action_timer>0 and int(state.action_ticks)<200:
		if frozen and int(state.action_ticks)==3:
			await driver.tap_key(KEY_4);game.equipment=(int(state.tier)+1)%4
			driver.steer(-Vector2(NAMED[state.direction]));await driver.tap_key(KEY_SPACE)
		if frozen and float(state.action_seconds)>0.34: driver.release_all()
		await _action_step(state)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"420ms recovery releases captured action: "+str(state.case))
	_check(float(state.action_seconds)>=DURATION-0.000000001 and float(state.action_seconds)<DURATION+driver.dt+0.000000001,"420ms endpoint finishes within one sampling quantum: "+str(state.case))
	_check(int(state.tokens)==token_before+token_expected,"Consume pending token once, never replay a previously consumed contact during recovery: "+str(state.case))
	_check(game.inventory==state.inventory_before,"Watering creates no resource/inventory reward: "+str(state.case))
	if not state.resource.is_empty(): _check(int(state.resource.hp)==20,"Incompatible stone is not affected by watering: "+str(state.case))
	driver.release_all()



func _normal_idle_raster(feet: Vector2) -> Dictionary:
	var sample: Dictionary=main.art.motion_sample("hero","idle",str(main.motion_snapshot().direction),0.0)
	if sample.is_empty():return {}
	var factor: float=47.0/float(sample.scale_height)
	var source: Rect2=sample.rect
	return {"pipeline":"normal_idle_recipe_read_only","feet":_xy(feet),"source_path":sample.path,"canvas":_xy(source.size),"pivot":_xy(sample.pivot),"registration_offset":_xy(sample.get("registration_offset",Vector2.ZERO)),"body_origin":_xy((feet-Vector2(sample.pivot)*factor+Vector2(sample.get("registration_offset",Vector2.ZERO))*factor).round()),"body_size":_xy((source.size*factor).round()),"factor":factor}

# Independent image evidence: inspect actual framebuffer only. These literal
# colors are normal Main soil fills, not derived from candidate flow counts.
# Crops remain at the real captured world tile, with the real camera transform.


func _head_coverage(state: Dictionary) -> bool:
	var contact: int=int(profile.actors.hero.families.watering.directions[state.direction].contact_frame)
	var done: Dictionary=state.get("head_keys_checked",{})
	return bool(done.get(contact,false)) and bool(done.get(contact+1,false)) and bool(done.get(contact+2,false))


func _head_pixels(state: Dictionary,image: Image,transform: Transform2D,row: Dictionary) -> Dictionary:
	var key: int=int(row.key)
	var contact: int=int(profile.actors.hero.families.watering.directions[state.direction].contact_frame)
	var inspected: Array[int]=[contact-1,contact,contact+1,contact+2]
	var compared: Array[int]=[contact,contact+1,contact+2]
	head_mask.clear()
	if head_masks_by_direction.has(state.direction):head_mask.assign(head_masks_by_direction[state.direction])
	if not (key in inspected or (main.tool_action_timer<=0 and not state.has("native_head_baseline"))):return {"compared":false,"scope":"Guard targets frozen head at native K6/K7/K8/K9"}
	if not row.has("raster") or row.raster.get("body_origin",[]).size()!=2:return {"compared":false,"reason":"missing_actual_body_raster"}
	_check(transform.x==Vector2.RIGHT and transform.y==Vector2.DOWN,"Head guard uses real unscaled normal canvas")
	var size: Array=row.raster.body_size
	_check(Vector2(float(size[0]),float(size[1]))==Vector2(54,54),"Actual MainN47 head guard has canonical54body raster")
	var body_origin: Array=row.raster.body_origin
	var actual_origin: Vector2=transform*Vector2(float(body_origin[0]),float(body_origin[1]))
	var rect: Rect2i=Rect2i(Vector2i(actual_origin.floor()),Vector2i(54,54))
	_check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(rect),"Actual head crop bounded in original framebuffer")
	if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(rect):return {"compared":false,"reason":"outside_viewport"}
	if head_mask.is_empty():
		var source: Image=Image.new()
		_check(source.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/art/motion_v3/hero/idle/"+str(state.direction)+"/00.png"))==OK,"Frozen current own idleUp source available for head INTERIOR selection")
		for y: int in range(54):
			for x: int in range(54):
				var sx: int=int(floorf((float(x)+.5)*64.0/54.0))
				var sy: int=int(floorf((float(y)+.5)*64.0/54.0))
				if sy<2 or sy>25 or sx<2 or sx>61:continue
				var safe: bool=true
				for dy: int in range(-2,3):
					for dx: int in range(-2,3):
						if source.get_pixel(sx+dx,sy+dy).a<1.0:safe=false
				if safe:head_mask.append(Vector2i(x,y))
		head_masks_by_direction[state.direction]=head_mask.duplicate()
		_check(head_mask.size()>=50,"Nonempty twice-eroded opaque head interior, not a hair contour sampling claim")
	var crop: Image=image.get_region(rect)
	var evidence: Dictionary={"case":state.case,"sequence":state.sequence,"key":key,"original_png":row.path,"actual_body_rect":[rect.position.x,rect.position.y,54,54],"real_canvas_transform":row.canvas_transform,"mask_pixels":head_mask.size(),"mask_rule":"64source opaque5x5 neighborhood within head y2..25, canonical54 correspondence; used only to select secure interior. Native baseline/current RGBA is authority.","compared":false,"changed_rgba":0,"changed_pixels":[]}
	var before_contact: bool=not bool(row.watered) and (key==contact-1 or not state.has("native_head_baseline"))
	if before_contact:
		state.native_head_baseline=crop.duplicate();state.native_head_baseline_png=str(row.path)
		evidence["baseline_saved"]=true
	if key in compared:
		_check(state.has("native_head_baseline"),"Native pre-contact head baseline exists before inspecting contact splash")
		if not state.has("native_head_baseline"):return evidence
		var baseline: Image=state.native_head_baseline
		var changes: Array[Dictionary]=[]
		for point: Vector2i in head_mask:
			var expected: Color=baseline.get_pixel(point.x,point.y)
			var actual: Color=crop.get_pixel(point.x,point.y)
			if expected!=actual:changes.append({"local":[point.x,point.y],"screen":[rect.position.x+point.x,rect.position.y+point.y],"before_rgba":expected.to_html(true),"actual_rgba":actual.to_html(true)})
		evidence["compared"]=true;evidence["changed_rgba"]=changes.size();evidence["changed_pixels"]=changes;evidence["baseline_original_png"]=state.native_head_baseline_png
		_check(changes.is_empty(),"Ground splash/stream never changes ANY frozen opaque head interior RGBA at native K7/K8/K9")
		if not state.has("head_keys_checked"):state.head_keys_checked={}
		state.head_keys_checked[key]=changes.is_empty()
		if not state.has("head_crops_saved"):state.head_crops_saved={}
		if not state.head_crops_saved.has(key):
			var path: String=state.folder+"/head_K%d_%05d.png"%[key,int(state.sequence)]
			_check(crop.save_png(path)==OK,"Save untouched actual head/body crop at guarded key")
			evidence["crop_png"]=path;evidence["crop_sha256"]=FileAccess.get_sha256(path);state.head_crops_saved[key]=true
	if before_contact and key==contact-1:
		var path: String=state.folder+"/head_baseline_K6_%05d.png"%int(state.sequence)
		_check(crop.save_png(path)==OK,"Save original native pre-contact frozen-head crop")
		evidence["baseline_crop_png"]=path;evidence["baseline_crop_sha256"]=FileAccess.get_sha256(path)
	head_observations.append(evidence)
	return evidence



func _frame(state: Dictionary,stage: String) -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"sequence_index":state.sequence,"cycle":state.cycle,"stage":stage,"rate":state.rate,"action_step_index":state.action_ticks,"nominal_action_seconds":state.action_seconds,"simulation_seconds":driver.simulated_seconds-float(state.case_start),"state":motion.state,"direction":motion.direction,"phase":motion.phase,"tier":motion.equipment_tier,"family":motion.equipment_kind,"key":-1,"timer":main.tool_action_timer,"pending":not main.pending_tool_action.is_empty(),"actual_feet":_xy(main.hero),"target_cell":_cell(state.target),"energy":game.energy,"watered":game.plot_status(state.target).watered,"native_contact_marks":main.contact_marks.duplicate(true),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"tool_visible":null,"secondary_active":null,"secondary_hand_active":null,"primary_grip_checked":false,"secondary_grip_checked":false,"grip_tolerance":2.0,"expected_energy":state.energy_oracle.energy,"expected_action_rest":state.energy_oracle.rest,"energy_ledger_step":state.energy_oracle.steps}
	row.pose_valid=null;row.primary_error=null;row.secondary_error=null;row.contact_error=null
	row.watering_presentation=main.watering_review_snapshot()
	row.reference_normal_idle=_normal_idle_raster(main.hero)
	if main.tool_action_timer<=0:
		_check(not row.watering_presentation.enabled and not row.watering_presentation.flow,"No watering tool or stream survives settled idle")
	if main.tool_action_timer<=0:
		var normal: Dictionary=main.art.motion_sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
		if not normal.is_empty():
			var factor: float=47.0/float(normal.scale_height)
			var source: Rect2=normal.rect
			row.raster={"pipeline":"normal_locomotion_recipe_readback_metadata","feet":_xy(main.hero),"source_path":normal.path,"source_rect":[source.position.x,source.position.y,source.size.x,source.size.y],"canvas":_xy(source.size),"pivot":_xy(normal.pivot),"registration_offset":_xy(normal.get("registration_offset",Vector2.ZERO)),"body_origin":_xy((main.hero-Vector2(normal.pivot)*factor+Vector2(normal.get("registration_offset",Vector2.ZERO))*factor).round()),"body_size":_xy((source.size*factor).round()),"factor":factor,"scope":"Read-only metadata matching unchanged normal draw recipe; image remains authority for optical seam"}
	row.reference_ground_origin=_xy(state.origin)
	row.captured_ground_origin=null if main.active_work_intent.is_empty() else _xy(main.active_work_intent.origin)
	if main.tool_action_timer>0:
		var authored: Dictionary=main.semantic_action_pose("hero",main.hero,motion.vector,"watering",float(motion.phase),47,int(motion.equipment_tier),true)
		_check(not authored.is_empty(),"Actual Main semantic selection exists: "+str(state.case))
		if not authored.is_empty():
			var tool_visible: bool=bool(authored.sample.tool.visible)
			var secondary_active: bool=bool(authored.sample.sockets.secondary_active)
			row.tool_visible=tool_visible;row.secondary_active=secondary_active;row.secondary_hand_active=secondary_active
			row.primary_grip_checked=tool_visible;row.secondary_grip_checked=tool_visible and secondary_active
			var pose=Renderer.prepare(authored.sample,authored.equipment,main.hero,47)
			row.pose_valid=bool(pose.valid)
			_check(pose.valid,"Actual decode/rigid preparation: %s:%s"%[state.case,str(pose.get("reason_code",""))])
			if pose.valid:
				_check(Renderer.GRIP_TOLERANCE==2.0 and is_equal_approx(float(pose.scale),47.0/56.0) and (not tool_visible or (float(pose.primary_error)<=2.0 and (not secondary_active or float(pose.secondary_error)<=2.0))),"Real rounded grips/density remain valid for visible tool and active hands: "+str(state.case))
				_check(not Renderer.resolve_commands(pose.commands,Callable(main.art,"motion_texture")).is_empty(),"Resolve actual texture regions through production resolver: "+str(state.case))
				row.key=authored.sample.frame;row.primary_error=pose.primary_error;row.secondary_error=pose.secondary_error;row.contact_error=pose.contact_error
				for command: Dictionary in pose.commands:
					if command.kind=="body" and int(command.depth)==0:
						var destination: Rect2=command.destination
						row.raster={"pipeline":"actual_semantic_prepare_commands","feet":_xy(main.hero),"source_path":command.path,"canvas":_xy(authored.sample.canvas),"pivot":_xy(authored.sample.pivot),"registration_offset":_xy(authored.sample.registration_offset),"body_origin":_xy(destination.position),"body_size":_xy(destination.size),"factor":pose.scale}
						break
		if row.key==0 or row.key==profile.actors.hero.families.watering.directions[state.direction].frames.size()-1:
			_check(not row.reference_normal_idle.is_empty(),"Canonical normal idle recipe available at bookend")
			_check(row.raster.canvas==row.reference_normal_idle.canvas and row.raster.pivot==row.reference_normal_idle.pivot and row.raster.registration_offset==row.reference_normal_idle.registration_offset,"Fixed64canvas/pivot32,60/reg0,2 match normal idle without per-frame offsets")
			_check(row.raster.body_origin==row.reference_normal_idle.body_origin and row.raster.body_size==row.reference_normal_idle.body_size,"Actual prepared bookend rectangle matches normal idle grid at this origin")
		_check(motion.equipment_kind=="watering" and motion.direction==state.direction and motion.equipment_tier==state.tier,"Captured action keeps family/direction/tier: "+str(state.case))
		_check(main.active_work_intent==state.intent,"Full captured work intent remains immutable: "+str(state.case))
		var shown: Dictionary=row.watering_presentation
		_check(shown.enabled and shown.valid and shown.captured_tier==state.tier and shown.sample.dataset_id==profile.actors.hero.families.watering.directions[state.direction].dataset_id,"Same captured N body/actual mechanical tier projection persists under current slot/tier changes")
		var expected_equipment: Dictionary=profile.equipment.watering[Motion.TIERS[int(state.tier)]][str(shown.sample.tool.view_id)]
		_check(str(shown.equipment.path)==str(expected_equipment.path) and str(shown.equipment.id)==str(expected_equipment.id),"Real captured mechanical tier resolves its own declared material PNG/id, independent of current Game.equipment")
		row.resolved_equipment_path=shown.equipment.path;row.resolved_equipment_id=shown.equipment.id
		_check(shown.flow==(float(state.action_seconds)>=.210-0.000000000001 and float(state.action_seconds)<.290-0.000000000001),"Flow is bounded to210..290ms, independent of soil validity")
		_check(Vector2(shown.prepared.contact_expected).distance_to(Vector2(state.intent.work_point))<.001,"Accepted source Q25 remains literal, separate from bound flow endpoint")
		_check(Grid.cell_at(shown.flow_landing_world)==state.intent.cell and shown.canonical_world_cell==Grid.cell_at(state.intent.work_point),"World landing/canonical cell use immutable WORLD intent, never screen-coordinate tile classification")
		row.canonical_world_point=_xy(shown.canonical_world_point);row.canonical_world_cell=_cell(shown.canonical_world_cell)
		row.flow_landing_world=_xy(shown.flow_landing_world);row.flow_landing_cell=_cell(shown.flow_landing_cell)
		row.source_contact_expected_draw_frame=_xy(shown.source_contact_expected_draw_frame);row.flow_landing_draw_frame=_xy(shown.flow_landing_draw_frame)
		row.flow_landing_screen=_xy(shown.flow_landing_screen);row.flow_visual_delta=_xy(shown.flow_visual_delta);row.impact_active=shown.impact_active
		_check(shown.last_error.is_empty(),"No review presentation error")
	var capture_this_frame: bool=false
	if bool(state.capture):
		if not state.has("captured_frame_tokens"):state.captured_frame_tokens={}
		var mark: String=str(state.cycle)+":"+stage+":"+str(row.key)
		var sparse: bool=stage in["idle_before","idle_after","endpoint_idle","reveal_before","reveal_after"] or (stage=="idle" and not state.has("dry_soil_image"))
		if stage=="action":sparse=int(state.cycle)<=0 or int(row.key) in[int(profile.actors.hero.families.watering.directions[state.direction].contact_frame),profile.actors.hero.families.watering.directions[state.direction].frames.size()-1]
		if state.get("seam_capture_only",false):sparse=stage in["idle_before","idle_after","endpoint_idle","reveal_before","reveal_after"] or int(row.key) in[0,int(profile.actors.hero.families.watering.directions[state.direction].contact_frame),int(profile.actors.hero.families.watering.directions[state.direction].contact_frame)+1,int(profile.actors.hero.families.watering.directions[state.direction].contact_frame)+2,profile.actors.hero.families.watering.directions[state.direction].frames.size()-1]
		capture_this_frame=sparse and not state.captured_frame_tokens.has(mark)
		if capture_this_frame:state.captured_frame_tokens[mark]=true
	if capture_this_frame:
		var draws_before: int=main.watering_review_draws
		var flow_draws_before: int=main.watering_review_flow_draws
		var impact_before: int=main.watering_review_impact_draws
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		row.actual_draws_before=draws_before;row.actual_draws_after=main.watering_review_draws
		row.actual_flow_draws_before=flow_draws_before;row.actual_flow_draws_after=main.watering_review_flow_draws
		if row.watering_presentation.enabled:
			_check(main.watering_review_draws>draws_before,"Actual viewport invokes normal body renderer plus review presentation")
			if row.watering_presentation.flow:_check(main.watering_review_flow_draws>flow_draws_before,"Stream draw submitted on declared phase; visibility requires actual target pixels/optical review")
			else:_check(main.watering_review_flow_draws==flow_draws_before,"Actual graphics emits no stream in preparation or recovery")
		else:_check(main.watering_review_flow_draws==flow_draws_before,"Actual idle graphics has no residual water")
		row.actual_impact_draws_before=impact_before;row.actual_impact_draws_after=main.watering_review_impact_draws
		_check(main.watering_review_impact_draws-impact_before==main.watering_review_flow_draws-flow_draws_before,"At most one1pxarrival per actual flow draw, none outside half-open flow")
		_check(DisplayServer.window_is_focused() and not main._app_interrupted and not capture_focus_lost,"Capture window focus is valid, no hidden pause recovery")
		var image=root.get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(state.folder)
		var path: String=state.folder+"/%05d.png"%int(state.sequence)
		_check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,"Save full original logical viewport: "+path)
		row.path=path;row.png_sha256=FileAccess.get_sha256(path);row.wall_tick_usec=Time.get_ticks_usec()
		var transform: Transform2D=main.get_global_transform_with_canvas()
		row.canvas_transform=[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y]
		row.soil_pixel_evidence=_soil_pixels(state,image,transform,row)
		row.head_pixel_evidence=_head_pixels(state,image,transform,row)
		row.landing_pixel_evidence=_landing_pixels(state,image,transform,row)
	frames.append(row);state.sequence+=1
	return row



func _case(direction: String,tier: int,rate: int,condition: String) -> void:
	var label="%s_%s_%d_%s"%[direction,Motion.TIERS[tier],rate,condition]
	var failures_before=failures.size()
	var state: Dictionary=await _arena(direction,tier,rate,condition,label)
	await _idle(state,0.1)
	for cycle: int in range(2):
		state.cycle=cycle
		await _begin(state)
		await _finish(state)
		var expected_cost=3.0 if condition=="valid" and cycle==0 else 0.0
		_check(float(state.energy_oracle.total_cost)-float(state.cycle_cost_before)==expected_cost and absf(float(state.energy_oracle.observed_total_cost)-float(state.cycle_observed_cost_before)-expected_cost)<=0.00001 and absf(float(game.energy)-float(state.energy_oracle.energy))<=0.00001,"Successful soil costs3 once; repeat/empty/incompatible cost0 with regeneration ledger: "+label)
		_check(bool(game.plot_status(state.target).watered)==(condition=="valid"),"Only compatible declared cell is prepared: "+label)
		await _idle(state,0.1 if cycle==0 else 0.2)
	_check(int(state.tokens)==2 and int(state.effects)==(1 if condition=="valid" else 0),"Two swings have two tokens and exact compatible effects: "+label)
	if bool(state.capture) and condition=="valid":
		_check(_head_coverage(state),"Native K7/K8/K9 head RGBA compared with pre-contact capture in this actual case")
		_check(bool(state.get("wetsoil_pixels_confirmed",false)),"Actual settled target shows at least8 dry-to-wet paired native pixels; flow_count never approves visual feedback")
	cases.append({"visible_wetsoil_pixels_confirmed":state.get("wetsoil_pixels_confirmed",false),"dry_baseline_original_png":state.get("dry_soil_png",""),"id":label,"direction":direction,"tier":tier,"rate":rate,"condition":condition,"preparations":state.preparations,"fixture":state.fixture,"navigation_rate":60,"arena_region":state.region,"declared_spawn":_xy(state.spawn),"actual_feet":_xy(state.origin),"captured_cell":_cell(state.target),"cycles":2,"contact_tokens":state.tokens,"soil_effects":state.effects,"energy_after":game.energy,"expected_energy_after":state.energy_oracle.energy,"expected_total_cost":state.energy_oracle.total_cost,"observed_total_cost":state.energy_oracle.observed_total_cost,"credited_regeneration":state.energy_oracle.total_regen,"energy_ledger_steps":state.energy_oracle.steps,"capture":state.capture,"frames":state.sequence,"passed":failures.size()==failures_before})



func _guard_fractional_origins(tier: int) -> void:
	var before: int=failures.size()
	var original_offset: Vector2=arena_origin_offset
	var results: Array[Dictionary]=[]
	for offset: Vector2 in [Vector2.ZERO,Vector2(.125,.25),Vector2(.375,.4375),Vector2(.5,.5),Vector2(.875,.75),Vector2(-.125,-.25)]:
		arena_origin_offset=offset
		var label: String="guard_fraction_%s_%d"%[Motion.TIERS[tier],results.size()]
		var state: Dictionary=await _arena("up",tier,60,"valid",label)
		state.capture=capture and results.size() in[1,3,4];state.seam_capture_only=true
		await _idle(state,.1)
		var first_frame: int=frames.size()
		var idle_before: Dictionary=await _frame(state,"idle_before")
		await _begin(state);await _finish(state)
		var idle_after: Dictionary=await _frame(state,"idle_after")
		if bool(state.capture):_check(_head_coverage(state),"Each real walked fraction captures and guards K7/K8/K9 head interior")
		_check(state.effects==1 and state.tokens==1 and state.origin==main.hero,"Fractional fixture never changes actor origin during normalized body cycle")
		_check(idle_before.raster.body_origin==idle_after.raster.body_origin and idle_before.raster.body_size==idle_after.raster.body_size,"Same normal idle body rectangle before/after action at declared fraction")
		results.append({"id":label,"declared_initial_offset":_xy(offset),"actual_feet":_xy(state.origin),"first_observation":first_frame,"last_observation":frames.size()-1,"idle_before":idle_before,"idle_after":idle_after,"head_key_coverage":state.get("head_keys_checked",{}),"one_water_effect":state.effects,"scope":"Declared initial arena offset, then60Hzrealwalk. Sparse original before/K0/K6/K7/K8/K9/K15/after capture, no source/art/actor offset or resampling by phase."})
	arena_origin_offset=original_offset
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"six_fractional_origins_normal_idle_bookends","origins":results,"passed":before==failures.size()})



func _guard_pointer(tier: int) -> void:
	var before: int=failures.size()
	var state: Dictionary=await _arena("up",tier,60,"valid","guard_pointer_frozen_"+Motion.TIERS[tier])
	state.capture=false
	await _begin(state)
	for tick: int in range(5):await _action_step(state)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	var origin: Vector2=main.hero
	var new_aim: Vector2=origin+Vector2(96,24)
	var screen_aim: Vector2=main.get_global_transform_with_canvas()*new_aim
	await driver.mouse_click(screen_aim)
	_check(main.active_work_intent==intent and main.hero==origin and main.motion_snapshot().direction==state.direction,"Real pointer move/click cannot retarget captured N cell/heading/body")
	_check(Vector2(main.pointer_work_point).distance_to(new_aim)<.01,"Actual pointer event updated hover while captured intent stayed immutable")
	await _finish(state)
	_check(state.tokens==1 and state.effects==1 and is_equal_approx(float(state.energy_oracle.total_cost),3.0),"Pointer spam preserves single native N soil effect/cost")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"real_pointer_motion_click_keeps_captured_N","captured_intent":intent,"hover_aim":_xy(new_aim),"passed":before==failures.size()})



func _source_endpoints() -> void:
	for direction: String in directions:
		var clip: Dictionary=profile.actors.hero.families.watering.directions[direction]
		for tier: int in tiers:
			var first: Dictionary=main.watering_source.prepare(direction,0,Vector2(624.375,656.4375),47,tier)
			var last: Dictionary=main.watering_source.prepare(direction,1,Vector2(624.375,656.4375),47,tier)
			var beyond: Dictionary=main.watering_source.prepare(direction,1.1,Vector2(624.375,656.4375),47,tier)
			_check(first.valid and last.valid and last.frame==clip.frames.size()-1 and last==beyond and not last.tool_visible,"Source one-shot endpoints literal, without duplicate static graphics campaign")
			decoded_endpoints.append({"direction":direction,"tier":tier,"first":first.frame,"last":last.frame,"source_only_prior400card_gate_consumed":true})
	_check(not main.watering_source.prepare("down",0,Vector2.ZERO,47,4).get("valid",false),"Out-of-range tier cannot fall back")


func _landing_pixels(state: Dictionary,image: Image,transform: Transform2D,row: Dictionary) -> Dictionary:
	var shown: Dictionary=row.watering_presentation
	if not shown.get("enabled",false) or not shown.get("flow",false):return {"active":false}
	var local_origin: Vector2=shown.impact_draw_origin
	var screen: Vector2=transform*local_origin
	var pixel_rect: Rect2i=Rect2i(Vector2i(screen.floor()),Vector2i.ONE)
	var corner: Vector2=(transform*(Vector2(state.target)*32)).floor()
	var tile: Rect2i=Rect2i(Vector2i(corner),Vector2i(32,32))
	var inside: bool=tile.encloses(pixel_rect)
	_check(inside,"Actual impact raster is INSIDE captured tile in canvas/screen frame")
	var bounded: bool=Rect2i(Vector2i.ZERO,image.get_size()).encloses(pixel_rect)
	_check(bounded,"Impact pixel inside original viewport")
	var observed: Color=image.get_pixelv(pixel_rect.position) if bounded else Color.TRANSPARENT
	var expected: Color=Color("89c6cf")
	var visible: bool=observed==expected
	if state.get("require_impact_visibility",false) and str(shown.flow_order)=="front_after_actor_tool":_check(visible,"Frontal EDGE capture shows actual1x1arrival pixel, not only a logical endpoint")
	var evidence: Dictionary={"case":state.case,"cycle":state.cycle,"key":row.key,"original_png":row.path,"captured_world_cell":_cell(state.target),"canonical_world_cell":_cell(shown.canonical_world_cell),"flow_landing_world":_xy(shown.flow_landing_world),"impact_local":_xy(local_origin),"impact_screen_rect":[pixel_rect.position.x,pixel_rect.position.y,1,1],"target_screen_rect":[tile.position.x,tile.position.y,32,32],"raster_inside":inside,"visible_cyan_pixel":visible,"observed_RGBA":observed.to_html(true),"expected_RGBA":expected.to_html(true),"flow_order":shown.flow_order,"near_actor_crop_or_far_occlusion_may_hide_pixel":not visible,"no_success_authority":true}
	landing_observations.append(evidence);return evidence

func _guard_wet_reveal(tier: int) -> void:
	var before: int=failures.size()
	var state: Dictionary=await _arena(guard_direction,tier,60,"valid","guard_reveal_"+guard_direction)
	state.capture=capture;state.seam_capture_only=true
	await _idle(state,.1);await _frame(state,"idle_before");await _begin(state);await _finish(state)
	var cell_before: Vector2i=state.target
	var key: String=str(cell_before.x)+","+str(cell_before.y)
	var plot: Dictionary=game.plots[key].duplicate(true)
	var origin: Vector2=main.hero
	var heading: Vector2=NAMED[state.direction]
	var lateral: Vector2=Vector2(-heading.y,heading.x)
	# Input-driven step, never assign hero or move the saved plot/landing.
	driver.steer(lateral)
	for tick: int in range(24):_energy_step(state,"real_lateral_reveal_input")
	driver.release_all();await _idle(state,.5)
	_check(main.hero.distance_to(origin)>20 and game.plots[key]==plot and game.plot_status(cell_before).watered,"Wet reveal preserves exact saved cell/plot after actual movement")
	var shown: Dictionary=await _frame(state,"reveal_after")
	if capture:
		_check(shown.get("soil_pixel_evidence",{}).get("wet_pixels",0)>=8,"Actual wet soil visible after real step, including farNstream occlusion")
	readability_observations.append({"direction":state.direction,"tier":tier,"cell":_cell(cell_before),"before_actor":_xy(origin),"after_actor":_xy(main.hero),"same_plot":game.plots[key]==plot,"frame":shown})
	guards.append({"id":"real_step_reveals_same_saved_wet_cell","direction":state.direction,"tier":tier,"passed":before==failures.size()})

func _guard_edge_flow(tier: int) -> void:
	var before: int=failures.size()
	var prior_offset: Vector2=arena_origin_offset
	var heading: Vector2=NAMED[guard_direction]
	# Two native pixels inside the intended own tile; EDGE walk tolerance2
	# plus the existing face step stays within it and leaves Q25 short.
	arena_origin_offset=Vector2(-14.0 if heading.x>0 else 14.0 if heading.x<0 else 0,-14.0 if heading.y>0 else 14.0 if heading.y<0 else 0)
	var state: Dictionary=await _arena(guard_direction,tier,60,"valid","guard_edge_"+guard_direction)
	state.capture=capture;state.seam_capture_only=true;state.require_impact_visibility=true
	await _idle(state,.1);await _frame(state,"idle_before");await _begin(state)
	var shown: Dictionary=main.watering_review_snapshot()
	var canonical: Vector2i=Grid.cell_at(state.intent.work_point)
	_check(not shown.zero_delta,"Real edge approach exercises nonzero visual endpoint correction")
	await _finish(state)
	_check(state.tokens==1 and state.effects==1 and float(state.energy_oracle.total_cost)==3,"Edge presentation never changes native tile/effect/cost")
	guards.append({"id":"actual_edge_approach_bound_flow_raster","direction":state.direction,"tier":tier,"declared_offset":_xy(arena_origin_offset),"walked_origin":_xy(state.origin),"target":_cell(state.target),"canonical_world_cell":_cell(canonical),"flow_landing_world":_xy(shown.flow_landing_world),"native_cell_before_art_binding":_cell(state.intent.cell),"passed":before==failures.size()})
	arena_origin_offset=prior_offset

func _guard_real_upgrade(tier: int) -> void:
	var before: int=failures.size()
	var state: Dictionary=await _arena(guard_direction,tier,60,"valid","guard_upgrade_"+str(tier))
	state.capture=capture;state.seam_capture_only=true
	# Declared resources fund the native upgrade API; the transition itself is
	# never a direct tier assignment. Inventory baseline includes fixture funds.
	for item: String in["copper","wood","iron","crystal","gear"]:game.inventory[item]=20
	game.money=1000
	await _frame(state,"idle_before");await _begin(state)
	for tick: int in range(5):await _action_step(state)
	var captured: Dictionary=main.active_work_intent.duplicate(true)
	var prior_inventory: Dictionary=game.inventory.duplicate(true)
	var prior_money: int=game.money
	_check(game.upgrade(),"Actual native paid upgrade succeeds while visual gesture retains captured tier")
	_check(game.equipment==tier+1 and game.money==prior_money-(100+tier*100),"Native upgrade cost/tier transition observed")
	var after_upgrade_inventory: Dictionary=game.inventory.duplicate(true)
	state.inventory_before=after_upgrade_inventory.duplicate(true) # Water itself must not change the post-upgrade inventory.
	await _finish(state)
	_check(main.active_work_intent.is_empty() and state.intent==captured and game.inventory==after_upgrade_inventory,"Upgrade does not rewrite captured action or add watering loot")
	state.tier=tier+1;state.cycle=1
	await _begin(state);await _finish(state)
	_check(state.tokens==2 and state.effects==1 and state.intent.tier==tier+1 and float(state.energy_oracle.total_cost)==3,"Next real gesture selects upgraded material without charging already wet soil")
	guards.append({"id":"actual_paid_upgrade_keeps_captured_material","direction":state.direction,"tier":tier,"next_tier":game.equipment,"inventory_before_upgrade":prior_inventory,"inventory_after_upgrade":after_upgrade_inventory,"captured_intent":captured,"passed":before==failures.size()})
