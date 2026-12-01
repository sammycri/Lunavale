extends "res://tests/test_watering_family32_current03.gd"
## INACTIVE TEMPLATE: requires installed normal Main/Water32 plus post-activation freeze.
## Same288/48/99 oracles; actual normal scene/script/reader; no script injection.
const NormalFamily=preload("res://scripts/rigid_action_family.gd")
const NormalCatalog=preload("res://scripts/watering_publication.gd")
const NormalFlowBinding=preload("res://scripts/watering_flow_binding.gd")
const NORMAL_PROFILE="res://assets/art/rigid_actions_v1/watering/profile_approved01.json"
const NORMAL_FREEZE="res://docs/evidence/e1_watering_publication_20261030/normal_validation01/water_normal/source_freeze01.json"
const NORMAL_GATE="res://docs/evidence/e1_watering_family32_Main_20261030/independent_Main_review01/review01.json"
const NORMAL_GATE_SHA="ce0bc6445d67c2f3d816eeac7364ece58b210b180edb914e10a5b126fe9873f5"

func _initialize() -> void:
	profile_path=NORMAL_PROFILE;directions=NormalFamily.DIRS.duplicate();tiers=[0,1,2,3]
	_run.call_deferred()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in family_pins:result[path]=FileAccess.get_sha256(path)
	result[NORMAL_FREEZE]=FileAccess.get_sha256(NORMAL_FREEZE)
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
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(NORMAL_FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:await _setup_abort("Finite Main32 source freeze required");return
	family_pins=frozen.pins.duplicate(true)
	for path: String in family_pins:
		if FileAccess.get_sha256(path)!=family_pins[path]:await _setup_abort("Frozen input mismatch "+path);return
	if FileAccess.get_sha256(NORMAL_GATE)!=NORMAL_GATE_SHA:await _setup_abort("Accepted complete source gate required");return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(NORMAL_PROFILE))
	if not parsed is Dictionary:await _setup_abort("Normal approved profile dictionary required");return
	var issue: String=NormalCatalog._watering_contract(parsed)
	if not issue.is_empty():await _setup_abort("Normal reader approved contract required "+issue);return
	NormalCatalog.clear_cache()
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
	if scene==null:await _setup_abort("Normal Main scene unavailable");return
	main=scene.instantiate()
	if main.get_script().resource_path!="res://scripts/main.gd":await _setup_abort("Scene must use normal Main directly");return
	root.add_child(main);main.set_process(false);driver=Driver.new(main,1.0/60.0)
	if main._watering_motion==null or not main.watering_action_errors.is_empty() or not bool(main.watering_action_status.get("selected",false)) or not bool(main.watering_action_status.get("success",false)):await _setup_abort("Normal complete family reader initialization failed");return
	_check(not main.semantic_motion_preview,"Normal Water32 starts with previewfalse and requires no opt-in")
	_check(main.watering_action_status.sources.publication_path==NormalCatalog.PUBLICATION_PATH and main.watering_action_status.sources.profile_path==NORMAL_PROFILE and main.watering_action_status.sources.profile_sha256==FileAccess.get_sha256(NORMAL_PROFILE),"Actual normal reader/pointer/profile selected atomically")
	if capture and not await _capture_focus_start():await _setup_abort("Stable focused private title required before any game input");return
	if not await driver.activate_button("Nova história"):await _setup_abort("Initial private title input failed");return
	if not await driver.activate_button("Abrir a porta"):await _setup_abort("Initial private prologue input failed");return
	main.music.set_volume(0)
	_check(main.started and not main.semantic_motion_preview and not main.mineral_profile_fixture,"Actual normal Main Water32 works with previewfalse and normal World startup")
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
	_check(main.semantic_render_errors.is_empty() and main.watering_action_errors.is_empty(),"No invalid source/partial draw or legacy fallback")
	var cache: Dictionary=main._watering_motion.snapshot()
	_check(cache.configure_count==1 and cache.sample_decodes==100 and cache.gear_decodes==64 and cache.strong_texture_count==93 and cache.texture_requests==93,"One Main source cache100/64/93, no per-frame decode/reload")
	var after: Dictionary=_hashes();_check(before==after,"Entire finite source/normal cohort unchanged")
	var production_after: Dictionary=_reload_verified_normal("after_private_family")
	_check(_same_saved_value(production_before,production_after),"Normal SemanticMotion cache remains exact disk data; no candidate merge")
	var report: Dictionary={"schema":"lv_normal_MainWater32_matrix01","profile":NORMAL_PROFILE,"profile_sha256":FileAccess.get_sha256(NORMAL_PROFILE),"source_gate_sha256":NORMAL_GATE_SHA,"capture":capture,"cases":cases,"guards":guards,"frames":frames,"contacts":contacts,"energy_steps":energy_steps,"source_poses":source_poses,"decoded_endpoints":decoded_endpoints,"head_observations":head_observations,"soil_observations":soil_observations,"landing_observations":landing_observations,"readability_observations":readability_observations,"cache":cache,"normal_selection_status":main.watering_action_status.duplicate(true),"normal_Main_path":main.get_script().resource_path,"semantic_motion_preview":main.semantic_motion_preview,"script_injection":false,"matrix":{"case_count":required_case_count,"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions},"checks":checks,"failures":failures,"capture_focus_lost":capture_focus_lost,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"private_progress_root":directory,"personal_save_accessed":false,"normal_cache_initializations":normal_cache_initializations,"new_story_transitions":new_story_transitions,"dependent_guard_chain_blocked":dependent_guard_chain_blocked,"normal_source_changed":false,"normal_publication":true,"E1_complete":false,"scope":"Normal complete8x4watering presentation via installed pointer and normal Main; no script injection/preview opt-in. Native420/210/input/soil/energy/save authority inherited unchanged. Source02body/gear/Q25/93PNGs literal; only frozen flow endpoint clamp1..31 plus one1pxarrival during210..290. World tile and draw/screen coordinates recorded separately. GPU32valid60 +8empty starter +8incompatible lunar, sparse actual-key/contact/recovery frames; skipped N10mskeys are not invented. Controlled cleared arenas and fixed stepping are not human discoverability/realtimeFPS/world-art acceptance."}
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

func _frame(state: Dictionary,stage: String) -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":state.case,"sequence_index":state.sequence,"cycle":state.cycle,"stage":stage,"rate":state.rate,"action_step_index":state.action_ticks,"nominal_action_seconds":state.action_seconds,"simulation_seconds":driver.simulated_seconds-float(state.case_start),"state":motion.state,"direction":motion.direction,"phase":motion.phase,"tier":motion.equipment_tier,"family":motion.equipment_kind,"key":-1,"timer":main.tool_action_timer,"pending":not main.pending_tool_action.is_empty(),"actual_feet":_xy(main.hero),"target_cell":_cell(state.target),"energy":game.energy,"watered":game.plot_status(state.target).watered,"native_contact_marks":main.contact_marks.duplicate(true),"modal":main.ui.modal,"focused":DisplayServer.window_is_focused(),"tool_visible":null,"secondary_active":null,"secondary_hand_active":null,"primary_grip_checked":false,"secondary_grip_checked":false,"grip_tolerance":2.0,"expected_energy":state.energy_oracle.energy,"expected_action_rest":state.energy_oracle.rest,"energy_ledger_step":state.energy_oracle.steps}
	row.pose_valid=null;row.primary_error=null;row.secondary_error=null;row.contact_error=null
	row.watering_presentation=main.watering_action_snapshot()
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
		var draws_before: int=main._watering_draws
		var flow_draws_before: int=main._watering_flow_draws
		var impact_before: int=main._watering_impact_draws
		main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		row.actual_draws_before=draws_before;row.actual_draws_after=main._watering_draws
		row.actual_flow_draws_before=flow_draws_before;row.actual_flow_draws_after=main._watering_flow_draws
		if row.watering_presentation.enabled:
			_check(main._watering_draws>draws_before,"Actual viewport invokes normal body renderer plus review presentation")
			if row.watering_presentation.flow:_check(main._watering_flow_draws>flow_draws_before,"Stream draw submitted on declared phase; visibility requires actual target pixels/optical review")
			else:_check(main._watering_flow_draws==flow_draws_before,"Actual graphics emits no stream in preparation or recovery")
		else:_check(main._watering_flow_draws==flow_draws_before,"Actual idle graphics has no residual water")
		row.actual_impact_draws_before=impact_before;row.actual_impact_draws_after=main._watering_impact_draws
		_check(main._watering_impact_draws-impact_before==main._watering_flow_draws-flow_draws_before,"At most one1pxarrival per actual flow draw, none outside half-open flow")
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

func _source_endpoints() -> void:
	for direction: String in directions:
		var clip: Dictionary=profile.actors.hero.families.watering.directions[direction]
		for tier: int in tiers:
			var first: Dictionary=main._watering_motion.prepare(direction,0,Vector2(624.375,656.4375),47,tier)
			var last: Dictionary=main._watering_motion.prepare(direction,1,Vector2(624.375,656.4375),47,tier)
			var beyond: Dictionary=main._watering_motion.prepare(direction,1.1,Vector2(624.375,656.4375),47,tier)
			_check(first.valid and last.valid and last.frame==clip.frames.size()-1 and last==beyond and not last.tool_visible,"Source one-shot endpoints literal, without duplicate static graphics campaign")
			decoded_endpoints.append({"direction":direction,"tier":tier,"first":first.frame,"last":last.frame,"source_only_prior400card_gate_consumed":true})
	_check(not main._watering_motion.prepare("down",0,Vector2.ZERO,47,4).get("valid",false),"Out-of-range tier cannot fall back")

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
	var shown: Dictionary=main.watering_action_snapshot()
	var canonical: Vector2i=Grid.cell_at(state.intent.work_point)
	_check(not shown.zero_delta,"Real edge approach exercises nonzero visual endpoint correction")
	await _finish(state)
	_check(state.tokens==1 and state.effects==1 and float(state.energy_oracle.total_cost)==3,"Edge presentation never changes native tile/effect/cost")
	guards.append({"id":"actual_edge_approach_bound_flow_raster","direction":state.direction,"tier":tier,"declared_offset":_xy(arena_origin_offset),"walked_origin":_xy(state.origin),"target":_cell(state.target),"canonical_world_cell":_cell(canonical),"flow_landing_world":_xy(shown.flow_landing_world),"native_cell_before_art_binding":_cell(state.intent.cell),"passed":before==failures.size()})
	arena_origin_offset=prior_offset

func _guard_pause_flow(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("up",tier,60,"valid","guard_pause_flow_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(14):await _action_step(state)
	var flowing: Dictionary=main.watering_action_snapshot()
	_check(flowing.flow and state.effects==1,"Pause-in-flow starts after one real water contact")
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	for tick: int in range(20):_energy_step(state,"paused_flow")
	var frozen: Dictionary=main.watering_action_snapshot()
	_check(main.ui.modal and main.tool_action_timer==timer and frozen.flow and flowing.segments==frozen.segments,"Pause freezes droplet pattern, body phase, captured spout and landing")
	_check(await driver.activate_button("Continuar"),"Actual pause menu resumes flowing recovery")
	await _finish(state)
	_check(state.effects==1 and state.tokens==1 and is_equal_approx(float(state.energy_oracle.total_cost),3.0),"Resuming flow never duplicates soil event or charge")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"pause_during_flow_freezes_pattern","before":flowing,"after":frozen,"passed":before==failures.size()})

func _guard_cancel_map(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("up",tier,60,"valid","guard_map_cancel_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	for tick: int in range(5):await _action_step(state)
	var untouched: Dictionary=game.plots.duplicate(true)
	main.set_region("forest",Grid.center(Vector2i(18,15)),false)
	_check(main.tool_action_timer==0 and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),"Normal region API cancels pending watering state")
	_check(not main.watering_action_snapshot().enabled and not main.watering_action_snapshot().flow,"Map cancellation clears all water presentation immediately")
	state.energy_oracle.pending=false # Independent expectation from explicit cancellation, not from a runtime damage helper.
	driver.dt=1.0/60.0
	for tick: int in range(30):_energy_step(state,"map_cancelled")
	_check(game.plots==untouched and float(state.energy_oracle.total_cost)==0 and is_equal_approx(float(game.energy),float(state.energy_oracle.energy)),"Map cancellation before210ms never charges or commits delayed water; normal regen is independently credited")
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"normal_map_API_cancels_before_contact","scope":"API cancellation guard, not physical portal discoverability", "passed":before==failures.size()})

func _guard_boundaries(tier: int) -> void:
	var before=failures.size();var state: Dictionary=await _arena("up",tier,60,"valid","guard_literal_boundaries_"+Motion.TIERS[tier])
	state.capture=false;await _begin(state)
	driver.dt=0.209999;await _action_step(state)
	_check(not main.pending_tool_action.is_empty() and not game.plot_status(state.target).watered,"Literal209999us is before contact")
	driver.dt=0.000001;await _action_step(state)
	_check(main.pending_tool_action.is_empty() and game.plot_status(state.target).watered,"Literal210000us commits contact once")
	driver.dt=0.079999;await _action_step(state)
	_check(main.watering_action_snapshot().flow,"Literal289999us still emits water from rigid spout")
	driver.dt=0.000001;await _action_step(state)
	_check(not main.watering_action_snapshot().flow,"Literal290000us stops presentation without replaying soil effect")
	driver.dt=0.129999;await _action_step(state)
	_check(main.tool_action_timer>0,"Literal419999us remains active")
	driver.dt=0.000001;await _action_step(state)
	_check(main.tool_action_timer==0 and main.motion_snapshot().equipment_kind=="","Literal420000us releases to ordinary idle selection")
	_check(int(state.tokens)==1 and int(state.effects)==1 and game.energy==91,"Literal boundaries do not duplicate pending token/effect/cost")
	driver.dt=1.0/60.0
	guards.append({"tier":tier,"material":Motion.TIERS[tier],"id":"literal210ms420ms_and_no_wrap","passed":before==failures.size()})

