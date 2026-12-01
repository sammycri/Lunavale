extends "res://tests/test_mining_family_v3_flow.gd"
## M5 review successor: exact same Main/Renderer, three guarded user-input cases.
## No normal runtime, parent flow or body/equipment descriptor modifications.

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	result["res://tests/test_mining_family_v3_guards.gd"]=FileAccess.get_sha256("res://tests/test_mining_family_v3_guards.gd")
	result["res://scripts/game_state.gd"]=FileAccess.get_sha256("res://scripts/game_state.gd")
	return result

func _run() -> void:
	conditions=["ore"];directions=["right","down","up"];tiers=["starter"];rates=[60]
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true;continue
		var key:=arg.get_slice("=",0)
		if not "=" in arg or key not in ["--family-profile","--family-profile-sha","--evidence-root","--mineral-kind","--tile-resource-profile"] or options.has(key):push_error("Unknown/duplicate v3 flow option.");quit(2);return
		options[key]=arg.substr(key.length()+1)
	if not options.has_all(["--family-profile","--family-profile-sha","--evidence-root"]) or (options.has("--mineral-kind") and options.has("--tile-resource-profile")):push_error("Pinned family, fresh output and one mineral selector required.");quit(2);return
	profile_path=options["--family-profile"];profile_digest=options["--family-profile-sha"];output_root=options["--evidence-root"]
	if not profile_path.begins_with("res://") or ".." in profile_path or "\\" in profile_path or FileAccess.get_sha256(profile_path)!=profile_digest or not output_root.begins_with("res://test-results/") or output_root.length()<=19 or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Changed profile or unsafe/existing evidence output.");quit(2);return
	if not _valid_subset() or (capture and DisplayServer.get_name()=="headless"):push_error("Valid matrix subset/graphical capture required.");quit(2);return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not raw is Dictionary or raw.get("complete_four_tiers")!=true:push_error("Actual32pair profile required.");quit(2);return
	profile=raw
	if options.has("--tile-resource-profile"):
		tile_resource_profile_path=options["--tile-resource-profile"]
		var definition: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
		if not definition is Dictionary or definition.get("kind") not in Catalog.MINERAL_IDS or not _one_cell(definition.get("tile_size")) or (capture and definition.get("fixture",true)!=false):push_error("Actual registered1x1 mineral required.");quit(2);return
		tile_resource_definition=definition;mineral_kind=definition.kind
		mineral_selection={"mode":"registered_review","kind":mineral_kind,"profile_path":tile_resource_profile_path,"profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"variant_id":definition.get("variant_id",""),"source":definition.path,"source_sha256":definition.source_sha256}
	else:
		mineral_kind_explicit=options.has("--mineral-kind");mineral_kind=str(options.get("--mineral-kind","stone"))
		if mineral_kind not in Catalog.MINERAL_IDS or not _normal_catalog_selection():quit(2);return
	game=root.get_node("Game");original_save_override=str(game.save_override)
	if not original_save_override.is_empty():push_error("Another session owns progress override.");quit(2);return
	var before:=_hashes();DirAccess.make_dir_recursive_absolute(output_root)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	directory="user://mining_v3_guards_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:push_error("Fresh progress directory required.");quit(2);return
	game.save_override=directory+"/state.json"
	main=load("res://tests/fixtures/mining_family_v3_review_main.gd").new();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"V3 isolated real title input")
	_check(await driver.activate_button("Abrir a porta"),"V3 prologue keyboard input")
	main.music.set_volume(0)
	var configured: Dictionary=main.configure_mining_family_review(profile)
	_check(configured.get("valid",false),"Full v3 family configures through production-shaped imported resolver:"+str(configured.get("reason_code","")))
	if not tile_resource_definition.is_empty():_check(main.configure_tile_resource_review([tile_resource_definition]).get("valid",false),"Actual registered mineral configures")
	if capture:
		DisplayServer.window_move_to_foreground()
		var start:=Time.get_ticks_msec()
		while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-start<3000:await process_frame
		_check(DisplayServer.window_is_focused(),"Initial actual Main focus acquisition")
		focus_armed=true
		root.focus_exited.connect(func() -> void:
			if focus_armed:sticky_focus_lost=true)
	if configured.get("valid",false) and failures.is_empty():
		for direction: String in directions:
			if sticky_focus_lost:break
			await _guard_case_gpu(direction)
	while not png_tasks.is_empty():_finish_png()
	for message: String in driver.failures:_check(false,"Input driver:"+message)
	_check(not sticky_focus_lost,"Sticky focus never exited during GPU capture")
	_check(FileAccess.get_sha256(profile_path)==profile_digest,"Full profile remains pinned")
	var after:=_hashes();_check(before==after,"V3 matrix code/profile/material/mineral/normal pointer stable")
	var report:={"schema":"mining_v3_guards01","profile":profile_path,"profile_sha256":profile_digest,"authority":profile.authority,"family_gate":profile.family_gate,"subset":{"directions":directions,"tiers":tiers,"rates":rates,"conditions":conditions},"capture":capture,"mineral_selection":mineral_selection,"cases":cases,"frames":frames,"contacts":contacts,"not_applicable":not_applicable,"branch_counts":branch_counts,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"sticky_focus_exited":capture,"sticky_focus_lost":sticky_focus_lost,"publication":false,"scope":"Three E/S/N guard cases only: immutable active capture versus opposite input/repeated use/slot/tier, pause/resume, region cancellation before and after contact, empty completion and control recovery. Original full viewport readbacks; no perimeter or full-family visual acceptance."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"V3 Main/audio teardown releases")
	game.save_override=original_save_override
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	report.teardown=teardown;report.progress_override_restored=game.save_override==original_save_override;report.checks=checks
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("V3 M5 GUARDS | checks="+str(checks)+" | cases="+str(cases.size())+" | frames="+str(frames.size())+" | failures="+str(failures.size()));quit(0 if failures.is_empty() else 1)

func _guard_key(direction: String,elapsed: float) -> int:
	# Independent pinned body-clock data, not token phase/key/clock helpers.
	var definition: Dictionary=profile.directions[direction]
	var expected: int=0
	for key: int in range(definition.clip.frames.size()):
		if elapsed+1e-12>=float(definition.clip.frames[key].start_phase)*float(definition.duration_seconds):expected=key
	return expected

func _guard_frame(direction: String,stage: String,resource: Dictionary,expected_elapsed: float=-1.0) -> Dictionary:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true
	main._process(0.0)
	if capture:main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var motion: Dictionary=main.motion_snapshot()
	var row: Dictionary={"case":direction,"stage":stage,"sequence_index":frames.size(),"simulation_seconds":driver.simulated_seconds,"region":main.world.region,"feet":_xy(main.hero),"facing":_xy(main.facing),"selected_slot":main.tool,"next_game_tier":game.equipment,"motion_state":motion.state,"rendered_tier":motion.equipment_tier,"remaining":main.tool_action_timer,"attack_remaining":main.attack_timer,"modal":main.ui.modal,"resource_hp":resource.hp,"energy":game.energy,"player_hp":game.hp,"pending":not main.pending_tool_action.is_empty(),"active":main.active_mining_family!=null}
	if main.active_mining_family!=null:
		var saved: Dictionary=main.active_mining_family.snapshot()
		row["captured_direction"]=saved.direction;row["captured_tier"]=saved.intent.tier
		row["captured_sequence"]=saved.intent.sequence;row["captured_origin"]=_xy(saved.intent.origin)
		row["captured_cell"]=[saved.intent.cell.x,saved.intent.cell.y]
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Work.DIRECTIONS[Family.DIRECTIONS.find(str(saved.direction))],"pickaxe",float(motion.phase),47,int(motion.equipment_tier),true)
		_check(pose.get("valid",false),"Guard actual Main pose remains resolvable:"+direction+":"+stage)
		if pose.get("valid",false):
			var key: int=int(pose.sample.frame)
			var frame: Dictionary=profile.directions[saved.direction].clip.frames[key]
			var tier: String=Family.TIERS[int(saved.intent.tier)]
			var expected_equipment: Dictionary=profile.equipment[tier][str(frame.tool.view_id)]
			row["body_key"]=key;row["equipment_path"]=pose.equipment.path;row["equipment_id"]=pose.equipment.id
			var bounds: Array=_command_bounds(pose.prepared.commands,main.get_global_transform_with_canvas())
			row["body_tool_bounds_screen"]=bounds
			_check(bounds.size()==4 and Rect2(Vector2.ZERO,Vector2(960,540)).encloses(Rect2(Vector2(bounds[0],bounds[1]),Vector2(bounds[2],bounds[3]))),"Actual body/tool commands stay inside full viewport:"+stage)
			_check(int(motion.equipment_tier)==int(saved.intent.tier) and pose.equipment.path==expected_equipment.path and pose.equipment.id==expected_equipment.id,"Guard renders captured tier, not newly selected tier:"+stage)
			if expected_elapsed>=0:_check(key==_guard_key(str(saved.direction),expected_elapsed),"Independent pinned phase at guard snapshot:"+stage)
	if capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus at guard readback")
		var image: Image=root.get_texture().get_image()
		_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Original complete960x540 guard viewport readback")
		var hasher:=HashingContext.new();hasher.start(HashingContext.HASH_SHA256);hasher.update(image.get_data())
		row["readback_pixel_sha256"]=hasher.finish().hex_encode();row["readback_format"]=int(image.get_format())
		var target: String=output_root+"/guard_%03d_%s_%s.png"%[frames.size(),direction,stage]
		_check(image.save_png(target)==OK,"Persist unmodified guard viewport PNG")
		var decoded:=Image.new()
		var decode_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(target))==OK
		if decode_ok:decoded.convert(image.get_format())
		_check(decode_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data(),"Saved PNG roundtrip equals unmodified viewport pixels")
		row["PNG_roundtrip_equal"]=decode_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data()
		row["path"]=target;row["PNG_sha256"]=FileAccess.get_sha256(target)
		if not DisplayServer.window_is_focused():sticky_focus_lost=true
	row["sticky_focus_lost"]=sticky_focus_lost;frames.append(row)
	return row

func _guard_case_gpu(direction: String) -> void:
	var failures_before: int=failures.size()
	var setup: Dictionary=await _arena(direction,"starter",60,"ore","M5_"+direction)
	var resource: Dictionary=setup.resource
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	await _guard_frame(direction,"before",resource)
	await driver.tap_key(KEY_SPACE);await driver.advance(0.05)
	if main.active_mining_family==null:_check(false,"Guard requires captured real gesture:"+direction);return
	var saved: Dictionary=main.active_mining_family.snapshot()
	await _guard_frame(direction,"captured",resource,0.05)
	driver.steer(-Vector2(setup.heading));await driver.tap_key(KEY_SPACE);await driver.tap_key(KEY_1);game.equipment=3
	driver.step()
	_check(main.active_mining_family.snapshot()==saved and main.hero==feet and main.facing==facing,"Opposite input/repeated Space/slot/tier cannot mutate captured origin/heading/tier:"+direction)
	_check(game.equipment==3 and main.tool==0,"Next selection changes independently from active captured tier")
	await _guard_frame(direction,"mutated_next_selection",resource,0.05+1.0/60.0)
	driver.release_all()
	var remaining: float=main.tool_action_timer;var health: float=game.hp
	await driver.tap_key(KEY_ESCAPE)
	await _guard_frame(direction,"paused_before_wait",resource,0.05+1.0/60.0)
	await driver.advance(0.5)
	_check(main.ui.modal and main.tool_action_timer==remaining and game.hp==health and resource.hp==20 and game.energy==100,"Esc pause freezes clock, health, HP and energy:"+direction)
	_check(main.active_mining_family.snapshot()==saved,"Pause leaves captured body/equipment/intent unchanged")
	await _guard_frame(direction,"paused_after_wait",resource,0.05+1.0/60.0)
	await driver.tap_key(KEY_ESCAPE);await driver.advance(0.5)
	_check(resource.hp==19 and game.energy==96 and main.active_mining_family==null and main.pending_tool_action.is_empty(),"Resume consumes exactly one captured starter contact and releases lock:"+direction)
	await _guard_frame(direction,"resumed_complete",resource)
	await driver.advance(0.2)
	_check(resource.hp==19 and game.energy==96,"No late duplicate contact after resume")
	await driver.tap_key(KEY_4);await driver.tap_key(KEY_SPACE)
	_check(main.active_mining_family!=null and main.active_work_intent.tier==3 and main.pending_tool_action.strength==4,"Next gesture captures actual next tier/strength independently")
	await _guard_frame(direction,"next_lunar_capture",resource,0.0)
	# Independent Game.tick-before-effect ledger, including legitimate rest recovery.
	_check(game.house_level==0 and game.food_buff<=0 and game.hunger>15,"Known fresh campaign cap100/no buff and normal hunger for regeneration oracle")
	var expected_energy: float=game.energy;var expected_rest: float=game.action_rest;var expected_hunger: float=game.hunger
	var contact_time: float=profile.directions[direction].contact_seconds
	var expected_contacted:=false;var observed_events:=0
	var energy_ledger: Array=[{"stage":"before","expected_energy":expected_energy,"actual_energy":game.energy,"rest":expected_rest,"hunger":expected_hunger}]
	for tick: int in range(1,31):
		var dt: float=1.0/60.0
		expected_hunger=maxf(0.0,expected_hunger-dt*0.035)
		expected_rest=maxf(0.0,expected_rest-dt)
		_check(expected_hunger>=15,"Normal hunger remains inside6/sec regeneration branch")
		if expected_rest<=0.0:expected_energy=minf(100.0,expected_energy+dt*6.0)
		var nominal: float=float(tick)/60.0
		var contact_now: bool=not expected_contacted and nominal+1e-12>=contact_time
		if contact_now:expected_energy-=4.0;expected_rest=0.7;expected_contacted=true
		var pending_before: bool=not main.pending_tool_action.is_empty()
		driver.step()
		if pending_before and main.pending_tool_action.is_empty():observed_events+=1
		_check(absf(float(game.energy)-expected_energy)<1e-9 and int(resource.hp)==(15 if expected_contacted else 19),"Next gesture independent per-step HP/energy/contact ledger")
		if contact_now:
			energy_ledger.append({"stage":"effect","tick":tick,"expected_contact_seconds":contact_time,"expected_energy":expected_energy,"actual_energy":game.energy,"actual_hp":resource.hp})
			await _guard_frame(direction,"next_lunar_contact",resource,nominal)
	_check(resource.hp==15 and absf(float(game.energy)-expected_energy)<1e-9 and observed_events==1 and main.active_mining_family==null,"Next real lunar contact once, with legitimate regeneration included")
	energy_ledger.append({"stage":"end","expected_energy":expected_energy,"actual_energy":game.energy,"actual_hp":resource.hp,"observed_events":observed_events})
	contacts.append({"case":direction,"scope":"Next lunar gesture real contact and independent Game.tick ledger","ledger":energy_ledger})
	await _guard_frame(direction,"next_lunar_complete",resource)
	for after_contact: bool in [false,true]:
		setup=await _arena(direction,"starter",60,"ore","cancel_"+direction+str(after_contact));resource=setup.resource
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.25 if after_contact else 0.05)
		var expected_hp: int=19 if after_contact else 20
		var cancellation_energy: int=96 if after_contact else 100
		_check(resource.hp==expected_hp and game.energy==cancellation_energy,"Independent contact-side cancellation precondition")
		await _guard_frame(direction,"after_contact_before_region" if after_contact else "before_contact_before_region",resource)
		main.set_region("town",Vector2(800,800),false)
		await driver.advance(0.5)
		_check(main.active_mining_family==null and main.pending_tool_action.is_empty() and main.tool_action_timer==0 and main.attack_timer==0 and resource.hp==expected_hp and game.energy==cancellation_energy,"Normal region transition cancels without late replay:"+str(after_contact))
		await _guard_frame(direction,"after_contact_region_cancelled" if after_contact else "before_contact_region_cancelled",resource)
	setup=await _arena(direction,"starter",60,"empty","empty_"+direction);resource=setup.resource
	await driver.tap_key(KEY_SPACE);await driver.advance(0.5)
	_check(resource.hp==20 and game.energy==100 and main.active_mining_family==null and main.pending_tool_action.is_empty() and main.motion_snapshot().state=="idle","Empty swing finishes with no effect/cost/lock and actual idle")
	await _guard_frame(direction,"empty_complete",resource)
	feet=main.hero;driver.steer(-Vector2(setup.heading));await driver.advance(0.1);driver.release_all()
	_check(main.hero.distance_to(feet)>1.0,"Normal movement returns after completed/cancelled gestures")
	await _guard_frame(direction,"controls_returned",resource)
	await driver.advance(0.2)
	_check(main.motion_snapshot().state=="idle","Final released controls settle to idle")
	await _guard_frame(direction,"final_idle",resource)
	cases.append({"direction":direction,"passed":failures.size()==failures_before,"scope":"M5 guards only;3 directions, real input, starter captured while next tier changes to lunar. Not32-pair replay."})
