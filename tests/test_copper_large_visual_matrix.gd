extends "res://tests/test_copper_large_main_flow.gd"
## Twelve actual generated copper2x2 cell/view pairs; starter, normal family8x4,60Hz.
## Headless records functional chronology only. --capture requires a focused GPU
## window and retains every whole960x540 viewport tick. No arena/HP/art edits.
const PAIRS: Array=[
	["south_left","down",Vector2i(0,0),Vector2i(0,1)],
	["south_right","down",Vector2i(1,0),Vector2i(0,1)],
	["north_left","up",Vector2i(0,1),Vector2i(0,-1)],
	["north_right","up",Vector2i(1,1),Vector2i(0,-1)],
	["east_top","right",Vector2i(0,0),Vector2i(1,0)],
	["east_bottom","right",Vector2i(0,1),Vector2i(1,0)],
	["west_top","left",Vector2i(1,0),Vector2i(-1,0)],
	["west_bottom","left",Vector2i(1,1),Vector2i(-1,0)],
	["southeast_corner","down_right",Vector2i(0,0),Vector2i(1,1)],
	["southwest_corner","down_left",Vector2i(1,0),Vector2i(-1,1)],
	["northeast_corner","up_right",Vector2i(0,1),Vector2i(1,-1)],
	["northwest_corner","up_left",Vector2i(1,1),Vector2i(-1,-1)]
]
const BASE_SHA := "84f2d4af35081f18e6d8ab05abb42a02d81faf3802c24648c7d471901f03c1dc"
var capture := false
var focus_armed := false
var sticky_focus_lost := false
var visual_frames: Array[Dictionary]=[]
var matrix_cases: Array[Dictionary]=[]
var access_maps: Array[Dictionary]=[]
var current_pair: Array=[]
var current_case := -1
var current_cycle := -1
var current_action_tick := -1
var current_token_events := 0
var current_keys: Array[int]=[]
var target_template: Dictionary={}
var selected_anchor := ""
var capture_environment: Dictionary={}

func _run() -> void:
	var token: String="%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var option: String=argument.get_slice("=",0)
		if options.has(option):push_error("Duplicate matrix option:"+option);quit(2);return
		options[option]=true
		if argument=="--capture":capture=true
		elif argument.begins_with("--evidence-root="):output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported; starter60 only");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires a real GPU viewport and focused window");quit(2);return
	if output_root.is_empty():output_root="res://test-results/copper_large_matrix_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a NEW bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create evidence directory");quit(2);return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Actual Game autoload exists"):
		await _finish_matrix();return
	old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other session owns save override"):
		await _finish_matrix();return
	owned_root="user://copper_large_matrix_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Create exclusively owned matrix progress root"):
		await _finish_matrix();return
	owns_override=true
	source_before=_hashes()
	if not _check(FileAccess.get_sha256("res://tests/test_copper_large_main_flow.gd")==BASE_SHA,"Use intact executed383-check Main02 parent"):
		await _finish_matrix();return
	for path: String in INPUT_PINS:
		if not _check(FileAccess.get_sha256(path)==INPUT_PINS[path],"Exact original source/variant:"+path):
			await _finish_matrix();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	capture_environment={"capture":capture,"display_server":DisplayServer.get_name(),"rendering_device_available":RenderingServer.get_rendering_device()!=null,"configured_renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method",""),"viewport":[960,540],"dt":1.0/60.0,"normal_family":PUBLISHED_FAMILY,"normal_profile":PUBLISHED_PROFILE,"normal_profile_sha256":PUBLISHED_SHA}
	for pair_index: int in range(PAIRS.size()):
		current_case=pair_index;current_pair=PAIRS[pair_index]
		var case_root: String=owned_root+"/case_%02d"%pair_index
		if not _check(DirAccess.make_dir_recursive_absolute(case_root)==OK,"Create fresh case progress directory"):
			break
		game.save_override=case_root+"/state.json"
		if not await _matrix_case():break
		await _destroy_main()
	await _finish_matrix()

func _matrix_case() -> bool:
	var before_failures: int=failures.size()
	var row: Dictionary={"case_index":current_case,"case":current_pair[0],"direction":current_pair[1],"relative_cell":_xy(Vector2(current_pair[2])),"step":_xy(Vector2(current_pair[3])),"save_override":game.save_override,"passed":false,"status":"started"}
	matrix_cases.append(row)
	if not await _create_main():return false
	if capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	if not _check(main.started and not main.ui.modal and game.world_seed==81427 and game.day==1 and game.equipment==0,"Fresh case starts actual normal seed/day/starter"):return false
	var selected: Dictionary=game.select_dungeon_generation(2,CAPABILITIES,SIZES,false)
	if not _check(bool(selected.get("valid",false)),"Explicit V2 selected before first floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	if not _check(canonical.valid,"Canonical V2 reference generates"):return false
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.configuration_error.is_empty() and main.world.data==canonical.data,"Actual World consumes unmodified generated V2 floor"):return false
	_check(main.hero==Grid.center(canonical.data.spawn) and main.enemies.size()==canonical.data.enemies.size(),"True spawn and all generated enemies remain intact")
	_check(main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Complete generated resource roster remains intact")
	if not _check_review_coverage():return false
	normal_publication=main.mining_family_production_snapshot().duplicate(true)
	namespace_id=str(game.current_dungeon_namespace())
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"An unchanged generated copper2x2 has all12 exterior approaches"):row.status="not_covered_no_complete_perimeter";return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true)
	if selected_anchor.is_empty():selected_anchor=ore_id
	if not _check(ore_id==selected_anchor,"Every fresh case addresses same generated ordinal across all four cells"):return false
	neighbors_before=_neighbors()
	row.merge({"ore_id":ore_id,"tile_origin":_xy(Vector2(ore_origin)),"namespace":namespace_id,"layout_digest":Dispatch.layout_digest(2,main.world.data),"world_seed":game.world_seed,"effective_seed":"82424","day":game.day,"floor":1,"generator_version":2,"capabilities":CAPABILITIES,"requested_sizes":[[1,1],[2,2]],"mineral_pose":main.tile_resource_pose(chosen)},true)
	_check(game.get_resource_hp(ore_id,2)==2 and int(chosen.hp)==2 and _footprint_count(ore_id)==4,"Fresh case retains generated HP2 and one shared four-cell ID")
	for cell: Vector2i in _cells():_check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"Initial full footprint collision:"+str(cell))
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(bool(approach.get("valid",false)),"Requested pair has actual navigable exterior approach"):row.status="not_covered_blocked_pair";return false
	row["approach"]=approach
	if not await _walk_pair(approach):row.status="not_covered_approach_failed";return false
	current_cycle=-1;current_action_tick=-1
	if not await _visual_frame("approach_idle"):return false
	var selected_cell: Vector2i=approach.cell
	for cycle: int in range(3):
		current_cycle=cycle;current_action_tick=0;current_token_events=0;current_keys.clear()
		var ok: bool=await _strike(selected_cell,2-cycle if cycle<2 else 0,1-cycle if cycle<2 else 0,1 if cycle==1 else 0,8 if cycle==1 else 0)
		if not ok:row.status="interrupted_or_failed_gesture";return false
		_check(_neighbors()==neighbors_before,"Every cycle preserves unrelated resources")
		_check(current_keys==[0,1,2,3,4] and current_token_events==1,"Complete cycle shows all5keys and consumes one pending token")
	_check(bool(game.removed.get(ore_id,false)) and _footprint_count(ore_id)==0,"Natural second cycle removes shared ID and all four owned cells")
	for cell: Vector2i in _cells():_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Natural depletion releases collision and navigation:"+str(cell))
	_check(main.world.data==canonical.data,"No action rewrites canonical layout")
	row["cycles"]=strike_rows.slice(strike_rows.size()-3);row["passed"]=failures.size()==before_failures;row["status"]="complete" if row.passed else "failed"
	return bool(row.passed)

func _matrix_anchor() -> Dictionary:
	var candidates: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		if str(resource.kind)!="copper" or Grid.footprint(resource).size!=Vector2i(2,2):continue
		var mapped: Array[Dictionary]=[]
		var complete:=true
		var distance:=0
		for pair: Array in PAIRS:
			var approach: Dictionary=_pair_approach(resource,pair)
			mapped.append({"case":pair[0],"direction":pair[1],"approach":approach})
			if not approach.valid:complete=false
			else:distance+=int(approach.path_world.size())
		access_maps.append({"scene":review_installs.size(),"resource_id":resource.id,"origin":resource.tile_origin,"pairs":mapped,"all12accessible":complete})
		if complete:candidates.append({"resource":resource,"distance":distance})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a.distance)<int(b.distance))
	return candidates[0].resource if not candidates.is_empty() else {}

func _pair_approach(resource: Dictionary,pair: Array) -> Dictionary:
	var cell: Vector2i=resource.tile_origin+Vector2i(pair[2])
	var outside: Vector2i=cell-Vector2i(pair[3])
	var result: Dictionary={"valid":false,"cell":cell,"outside":outside,"step":pair[3],"reason":"blocked_or_outside_navigation","path_world":PackedVector2Array()}
	var actor: Vector2i=Grid.cell_at(main.hero)
	if Grid.footprint(resource).has_point(outside) or not main.world.walkable(Grid.center(outside)):return result
	if not main.world.navigation.is_in_boundsv(actor) or not main.world.navigation.is_in_boundsv(outside):return result
	var path: PackedVector2Array=main.world.navigation.get_point_path(actor,outside)
	if path.is_empty():result.reason="no_navigation_path";return result
	result.valid=true;result.reason="";result.path_world=path
	return result

func _walk_pair(approach: Dictionary) -> bool:
	if not _check(await driver.walk_to(Grid.center(approach.outside),2.0),"Real input walks requested exterior path without actor placement"):return false
	if not _check(_in_floor() and not main.ui.modal,"Live enemies/portals did not interrupt approach"):return false
	var heading: Vector2=Vector2(approach.step).normalized()
	driver.steer(heading);driver.step();driver.release_all();driver.step()
	var intent: Dictionary=main.work_intent("pickaxe")
	return _check(intent.get("cell")==approach.cell and Intent.heading(main.facing)==heading,"Normal facing input captures requested cell/direction, including diagonals")

func _on_focus_exited() -> void:
	if focus_armed:sticky_focus_lost=true

func _acquire_focus() -> bool:
	DisplayServer.window_move_to_foreground()
	for attempt: int in range(120):
		if DisplayServer.window_is_focused():break
		await process_frame
	focus_armed=true
	return _check(DisplayServer.window_is_focused() and not sticky_focus_lost,"Real GPU window acquires focus without previous loss")

func _xy(point: Vector2) -> Array:return [point.x,point.y]

func _bytes_sha(bytes: PackedByteArray) -> String:
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(bytes)
	return hash.finish().hex_encode()

func _visual_frame(stage: String) -> bool:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):
		sticky_focus_lost=true;_check(false,"Focus lost before viewport frame");return false
	main._process(0.0)
	if capture:main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	if not _check(_in_floor() and not main.ui.modal,"Normal Main remains uninterrupted at frame:"+stage):return false
	var motion: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var row: Dictionary={"case":current_pair[0],"case_index":current_case,"direction":current_pair[1],"sequence_index":visual_frames.size(),"stage":stage,"cycle":current_cycle,"action_tick":current_action_tick,"nominal_action_seconds":float(current_action_tick)/60.0 if current_action_tick>=0 else -1.0,"simulation_seconds":driver.simulated_seconds,"driver_frame":driver.frame_count,"wall_tick_usec":Time.get_ticks_usec(),"motion":motion,"tool_action_timer":main.tool_action_timer,"actual_feet":_xy(main.hero),"facing":_xy(main.facing),"camera_position":_xy(main.camera.position),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"screen_feet":_xy(transform*Vector2(main.hero)),"hp":game.get_resource_hp(ore_id,2),"removed":bool(game.removed.get(ore_id,false)),"inventory_copper":game.count("copper"),"mining_xp":game.skills.mining,"energy":game.energy,"player_hp":game.hp,"live_enemy_count":main.enemies.size(),"pending":not main.pending_tool_action.is_empty(),"intent":main.active_work_intent.duplicate(true),"contact_marks":main.contact_marks.duplicate(true),"original_mineral_geometry_reference":main.tile_resource_pose(target_template),"mineral_live":not bool(game.removed.get(ore_id,false)),"capture":capture,"window_focused_before":DisplayServer.window_is_focused() if capture else null}
	var partition: Dictionary=main.semantic_mining_layers(motion)
	row["world_partition_split"]=bool(partition.get("split",false));row["partition_behind_count"]=partition.get("behind",[]).size();row["partition_foreground_count"]=partition.get("foreground",[]).size()
	row["actual_contact_binding"]=main.active_mining_contact.duplicate(true)
	if main.active_mining_family!=null:
		var elapsed: float=main.tool_timeline_elapsed()
		var key: int=main.active_mining_family.key_for_elapsed(elapsed)
		if key not in current_keys:current_keys.append(key)
		row["actual_elapsed"]=elapsed;row["actual_key"]=key
		var southern: bool=str(current_pair[1]) in ["down_right","down","down_left"]
		var starts: Array=[0.0,0.150,0.190,0.230,0.400] if southern else [0.0,0.100,0.140,0.180,0.400]
		var nominal: float=float(current_action_tick)/60.0
		var expected_key:=0
		for key_index: int in range(1,5):
			if nominal>=float(starts[key_index])-0.000000001:expected_key=key_index
		row["literal_expected_key"]=expected_key
		_check(key==expected_key,"Independent nominal60Hz clock agrees with actual family key")
		_check(main.pending_tool_action.is_empty()==(nominal>=(0.190 if southern else 0.140)-0.000000001),"Pending token follows literal directional140/190ms contact at60Hz")
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(motion.vector),"pickaxe",float(motion.phase),47,int(motion.equipment_tier),false)
		if not _check(bool(pose.get("valid",false)),"Actual published family resolves complete Main pose on every active tick"):return false
		row["pose_sample_frame"]=pose.sample.frame;row["equipment_path"]=pose.equipment.path
		row["tool_visible"]=pose.sample.tool.visible;row["tool_depth"]=pose.sample.tool.depth
		row["secondary_hand_active"]=pose.sample.sockets.secondary_active
		row["primary_error"]=pose.prepared.primary_error;row["secondary_error"]=pose.prepared.secondary_error
		row["commands"]=pose.prepared.commands.duplicate(true)
		_check(int(pose.sample.frame)==key,"Resolved body key agrees with actual active family clock")
	else:row["actual_key"]=-1
	if capture:
		if not _check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus valid immediately before readback"):return false
		var image: Image=root.get_texture().get_image()
		if not _check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Original full960x540 GPU viewport readback"):return false
		row["readback_pixel_sha256"]=_bytes_sha(image.get_data());row["readback_format"]=int(image.get_format());row["readback_size"]=image.get_size()
		var path: String=output_root+"/frame_%05d_case%02d_cycle%d_%s.png"%[visual_frames.size(),current_case,current_cycle,stage]
		if not _check(image.save_png(path)==OK,"Save unmodified original viewport PNG"):return false
		var decoded:=Image.new()
		var decoded_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
		if decoded_ok:decoded.convert(image.get_format())
		var exact: bool=decoded_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data()
		row["path"]=path;row["PNG_sha256"]=FileAccess.get_sha256(path);row["PNG_roundtrip_equal"]=exact
		if not _check(exact,"Saved PNG roundtrips exact immutable pre-encoder viewport pixels"):return false
		row["window_focused_after"]=DisplayServer.window_is_focused()
		if not DisplayServer.window_is_focused():sticky_focus_lost=true
		if not _check(not sticky_focus_lost,"No focus exit during GPU readback"):return false
	row["sticky_focus_lost"]=sticky_focus_lost
	visual_frames.append(row)
	return true

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/test_copper_large_visual_matrix.gd","res://docs/evidence/e1_copper2x2_20261029/runtime_art_QA01/protocol01.md","res://docs/evidence/e1_copper2x2_20261029/runtime_QA01/main_functional_gate02.json","res://test-results/e1_copper2x2_20261029/main02/native/report01.json"]:result[path]=FileAccess.get_sha256(path)
	var profile: Variant=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	if profile is Dictionary and profile.get("source_hashes") is Dictionary:
		for path: String in profile.source_hashes:result[path]=FileAccess.get_sha256(path)
	return result

func _finish_matrix() -> void:
	await _destroy_main()
	if owns_override:
		game.save_override=old_override
		_check(str(game.save_override)==old_override,"Restore only exclusively owned matrix save override")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All normal/candidate/base/test source bytes unchanged")
	_check(matrix_cases.size()==12,"All12 requested pairs were attempted")
	for row: Dictionary in matrix_cases:_check(bool(row.get("passed",false)),"Requested pair fully covered:"+str(row.case))
	_check(not capture or not sticky_focus_lost,"Capture focus never exited")
	var report: Dictionary={"schema":"lv_copper_large_matrix01","capture":capture,"GPU_art_accepted":false,"checks":checks,"passed":failures.is_empty(),"failures":failures,"environment":capture_environment,"cases":matrix_cases,"access_maps":access_maps,"frames":visual_frames,"strikes":strike_rows,"review_installs":review_installs,"live_resource_poses":pose_rows,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"sticky_focus_lost":sticky_focus_lost,"scope":"12 real generated copper2x2 cell/view pairs; normal approved mining family8x4, starter tier0,60Hz. Every pair starts a fresh scene/progress slot with true spawn, live enemies, actual HP2 and native small+large review art. Full cycles2→1,1→0,empty; no arena, actor/resource/HP placement, damage injection, enemy clearing/freezing, god mode, retiming or fitted sprites. Public mine transition is controlled entry, not portal discovery. Main02 separately proves partial/removed Save5 continuity with this exact art. Headless chronology is not GPU proof. GPU readback/metadata remains subject to independent visual review; no optical contact or occlusion approval is inferred from math or counters.","normal_generation_default_changed":false,"normal_art_publication":false}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write matrix report")
	print("COPPER LARGE MATRIX | checks="+str(checks)+" | pairs="+str(matrix_cases.size())+" | strikes="+str(strike_rows.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _strike(cell: Vector2i,hp_before: int,hp_after: int,expected_copper: int,expected_xp: int) -> bool:
	var initial_failures:=failures.size()
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==0,"Real hotbar selects unchanged starter pickaxe")
	var copper_before: int=game.count("copper")
	var xp_before: int=int(game.skills.get("mining",0))
	var recorded_before: int=game.get_resource_hp(ore_id,2)
	_check(recorded_before==hp_before,"Shared HP before real Space is expected")
	await driver.tap_key(KEY_SPACE)
	var captured: Dictionary=main.active_work_intent.duplicate(true)
	_check(captured.get("cell")==cell and float(main.tool_action_timer)>0,"Space starts one real free gesture on the captured cell")
	if not _check(main.active_mining_family!=null,"Space captures published mining family as the actual active renderer/timeline"):
		return false
	var family: Dictionary=main.active_mining_family.snapshot()
	var direction: String=main.actor_direction(captured.heading)
	var contact: float=0.190 if direction in ["down_right","down","down_left"] else 0.140
	_check(family.get("family_id","")==PUBLISHED_FAMILY and family.get("direction","")==direction and family.get("intent",{})==captured and int(captured.get("tier",-1))==0,"Active family binds exact published identity, actual heading, starter tier and committed intent")
	_check(absf(main.active_mining_family.duration_seconds()-0.475)<0.000000001 and absf(main.tool_timeline_duration()-0.475)<0.000000001 and absf(main.active_mining_family.contact_seconds()-contact)<0.000000001 and absf(main.tool_timeline_contact()-contact)<0.000000001,"Active family and Main timeline use published475ms duration and directional140/190ms contact")
	var published: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))
	var family_sources_valid: bool=family.get("source_hashes") is Dictionary and not family.source_hashes.is_empty()
	if family_sources_valid:
		for path: String in family.source_hashes:
			if published.source_hashes.get(path,"")!=family.source_hashes[path]:family_sources_valid=false
	_check(family_sources_valid,"Active body/tool source hashes are exact members of approved published profile")
	if not await _visual_frame("gesture_start"):return false
	var charge_count:=0
	var charged:=0.0
	var transitions:=0
	var previous_hp:=recorded_before
	var rows: Array[Dictionary]=[]
	for tick: int in range(60):
		var energy_expected:=_expected_energy_after_tick(float(driver.dt))
		var pending: bool=not main.pending_tool_action.is_empty()
		driver.step()
		current_action_tick=tick+1
		if pending and main.pending_tool_action.is_empty():current_token_events+=1
		if not _check(_in_floor() and not main.ui.modal,"Ambient combat remains active without death/region interruption during gesture"):
			break
		var cost: float=energy_expected-float(game.energy)
		if absf(cost)>0.0001:
			charge_count+=1;charged+=cost
			_check(absf(cost-4.0)<0.0001,"Every actual energy debit equals exactly4 after normal regeneration")
		var current_hp: int=game.get_resource_hp(ore_id,2)
		if current_hp!=previous_hp:transitions+=1
		rows.append({"tick":tick,"hp":current_hp,"pending_before":pending,"pending_after":not main.pending_tool_action.is_empty(),"energy_expected_without_debit":energy_expected,"energy_actual":game.energy,"debit":cost,"player_hp":game.hp,"enemies":main.enemies.size()})
		previous_hp=current_hp
		if not await _visual_frame("idle_return" if float(main.tool_action_timer)<=0 else "gesture_tick"):return false
		if float(main.tool_action_timer)<=0:break
	_check(main.pending_tool_action.is_empty() and float(main.tool_action_timer)<=0,"Gesture returns to idle and cannot retain pending effect")
	_check(game.get_resource_hp(ore_id,2)==hp_after,"Exactly expected shared HP remains after gesture")
	_check(charge_count==(1 if hp_before>0 else 0) and absf(charged-(4.0 if hp_before>0 else 0.0))<0.0001,"Gesture debits4 once; empty repeat debits0")
	_check(transitions==(1 if hp_before>0 else 0),"One HP transition per actual hit and none on empty cell")
	_check(game.count("copper")-copper_before==expected_copper and int(game.skills.get("mining",0))-xp_before==expected_xp,"Copper/mining XP delivered exactly once at depletion, never partial/empty")
	strike_rows.append({"cell":[cell.x,cell.y],"id":ore_id,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"copper_delta":game.count("copper")-copper_before,"mining_xp_delta":int(game.skills.get("mining",0))-xp_before,"debit_count":charge_count,"charged":charged,"captured_intent":captured,"active_family_capture":family,"ticks":rows})
	return failures.size()==initial_failures

