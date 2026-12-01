extends "res://tests/test_copper_large_visual_matrix.gd"
## DIAGNOSTIC ONLY: three pairs x center/first natural collision, fresh slots.
## One real HP2->1 hit each. No art acceptance, actor fitting, arena or edits.
const MATRIX_SHA := "d34328364c198579e55357672301c4698bb69c22f1f541f9325546c60d838b78"
const PROBE_PAIRS: Array=[PAIRS[1],PAIRS[8],PAIRS[5]] # S_right, SE, E_bottom
const CONDITIONS: Array[String]=["center","first_collision"]
var probe_rows: Array[Dictionary]=[]
var probe_condition := ""
var probe_pair_id := ""

func _run() -> void:
	var token: String="%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var option: String=argument.get_slice("=",0)
		if options.has(option):push_error("Duplicate diagnostic option:"+option);quit(2);return
		options[option]=true
		if argument=="--capture":capture=true
		elif argument.begins_with("--evidence-root="):output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Diagnostic images require focused GPU viewport");quit(2);return
	if output_root.is_empty():output_root="res://test-results/copper_approach_diagnostic_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a NEW bounded project test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create diagnostic directory");quit(2);return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Actual Game autoload exists"):
		await _finish_probe();return
	old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other session owns progress override"):
		await _finish_probe();return
	owned_root="user://copper_approach_diagnostic_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Create exclusively owned diagnostic progress root"):
		await _finish_probe();return
	owns_override=true;source_before=_hashes()
	if not _check(FileAccess.get_sha256("res://tests/test_copper_large_visual_matrix.gd")==MATRIX_SHA and FileAccess.get_sha256("res://tests/test_copper_large_main_flow.gd")==BASE_SHA,"Inherit intact executed matrix and Main02 sources"):
		await _finish_probe();return
	for path: String in INPUT_PINS:
		if not _check(FileAccess.get_sha256(path)==INPUT_PINS[path],"Exact original source/variant:"+path):
			await _finish_probe();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if capture:root.focus_exited.connect(_on_focus_exited)
	capture_environment={"is_gate":false,"capture":capture,"display_server":DisplayServer.get_name(),"rendering_device_available":RenderingServer.get_rendering_device()!=null,"configured_renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method",""),"viewport":[960,540],"dt":1.0/60.0,"normal_family":PUBLISHED_FAMILY,"normal_profile":PUBLISHED_PROFILE,"normal_profile_sha256":PUBLISHED_SHA}
	var stop:=false
	for pair: Array in PROBE_PAIRS:
		for condition: String in CONDITIONS:
			current_case=probe_rows.size();probe_condition=condition;probe_pair_id=str(pair[0])
			current_pair=pair.duplicate(true);current_pair[0]=probe_pair_id+"_"+condition
			var directory: String=owned_root+"/case_%02d"%current_case
			if not _check(DirAccess.make_dir_recursive_absolute(directory)==OK,"Create fresh condition progress directory"):
				stop=true;break
			game.save_override=directory+"/state.json"
			if not await _probe_case():stop=true;break
			await _destroy_main()
		if stop:break
	await _finish_probe()

func _probe_case() -> bool:
	var initial_failures: int=failures.size()
	var row: Dictionary={"is_gate":false,"case":current_pair[0],"pair":probe_pair_id,"condition":probe_condition,"direction":current_pair[1],"save_override":game.save_override,"completed":false}
	probe_rows.append(row)
	if not await _create_main():return false
	if capture and not await _acquire_focus():return false
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):return false
	if not _check(main.started and not main.ui.modal and game.world_seed==81427 and game.day==1 and game.equipment==0,"Fresh normal seed/day/starter for every diagnostic condition"):return false
	var selected: Dictionary=game.select_dungeon_generation(2,CAPABILITIES,SIZES,false)
	if not _check(bool(selected.get("valid",false)),"Explicit V2 before first floor"):return false
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	if not _check(canonical.valid,"Canonical V2 generates"):return false
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.configuration_error.is_empty() and main.world.data==canonical.data,"Unmodified canonical V2 consumed by normal Main"):return false
	_check(main.hero==Grid.center(canonical.data.spawn) and main.enemies.size()==canonical.data.enemies.size(),"True generated spawn and every live canonical enemy retained")
	_check(main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Every generated resource retained")
	if not _check_review_coverage():return false
	var chosen: Dictionary=_matrix_anchor()
	if not _check(not chosen.is_empty(),"Actual generated copper has complete accessible perimeter"):return false
	ore_id=str(chosen.id);ore_origin=chosen.tile_origin;target_template=chosen.duplicate(true)
	if selected_anchor.is_empty():selected_anchor=ore_id
	if not _check(ore_id==selected_anchor,"All six conditions use same generated ordinal and four-cell entity"):return false
	namespace_id=str(game.current_dungeon_namespace());neighbors_before=_neighbors()
	row.merge({"ore_id":ore_id,"origin":ore_origin,"namespace":namespace_id,"world_seed":game.world_seed,"effective_seed":canonical.data.input_seed,"day":game.day,"floor":main.world.floor_index,"generator_version":2,"capabilities":CAPABILITIES,"requested_sizes":[[1,1],[2,2]],"layout_digest":Dispatch.layout_digest(2,main.world.data),"mineral_pose":main.tile_resource_pose(chosen)},true)
	if not _check(int(chosen.hp)==2 and game.get_resource_hp(ore_id,2)==2 and _footprint_count(ore_id)==4,"Generated HP2 and four-cell ownership intact"):return false
	var approach: Dictionary=_pair_approach(chosen,current_pair)
	if not _check(bool(approach.get("valid",false)),"Actual exterior path is accessible"):return false
	row["planned_approach"]=approach
	# Both conditions first reproduce the matrix's exact center approach.
	if not await _walk_pair(approach):return false
	row["center_setup_feet"]=_xy(main.hero)
	if probe_condition=="first_collision":
		var collision: Dictionary=await _walk_until_first_collision(approach)
		row["natural_collision_approach"]=collision
		if not bool(collision.get("completed",false)):return false
	var frozen_preview: Dictionary=main.work_intent("pickaxe")
	if not _check(frozen_preview.get("cell")==approach.cell and Intent.heading(main.facing)==Vector2(approach.step).normalized(),"After natural movement the same cell/direction remains selected"):return false
	_check(_neighbors()==neighbors_before and game.get_resource_hp(ore_id,2)==2,"Approach never damages or removes any resource")
	row["actual_feet"]=_xy(main.hero);row["intent_before_space"]=frozen_preview.duplicate(true)
	current_cycle=-1;current_action_tick=-1
	var first_frame: int=visual_frames.size()
	if not await _visual_frame("approach_idle"):return false
	current_cycle=0;current_action_tick=0;current_keys.clear();current_token_events=0
	if not await _strike(approach.cell,2,1,0,0):return false
	_check(current_keys==[0,1,2,3,4] and current_token_events==1,"Single normal hit completes all five keys with one consumed token")
	_check(_neighbors()==neighbors_before and not game.removed.get(ore_id,false) and _footprint_count(ore_id)==4,"Partial hit preserves target and all unrelated resources")
	for cell: Vector2i in _cells():_check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"HP1 target still reserves collision/navigation:"+str(cell))
	_check(main.world.data==canonical.data,"Diagnostic movement/hit never rewrites canonical layout")
	var contact_index: int=-1
	for index: int in range(first_frame,visual_frames.size()):
		if int(visual_frames[index].hp)==1:contact_index=index;break
	if not _check(contact_index>first_frame and contact_index+1<visual_frames.size(),"Record actual before/event/after frames around first HP transition"):return false
	_check(int(visual_frames[contact_index].get("actual_key",-1))==2,"First HP transition is the published K2 contact")
	row["first_contact_triplet"]=[contact_index-1,contact_index,contact_index+1]
	row["first_frame"]=first_frame;row["last_frame"]=visual_frames.size()-1
	row["strike"]=strike_rows.back();row["completed"]=failures.size()==initial_failures
	return bool(row.completed)

func _walk_until_first_collision(approach: Dictionary) -> Dictionary:
	var heading: Vector2=Vector2(approach.step).normalized()
	var result: Dictionary={"completed":false,"start_feet":_xy(main.hero),"trace":[],"method":"Normal held direction until first physical movement deviation; no retreat, correction, actor assignment or target fit."}
	var half: Vector2=main.world.BODY_HALF
	var occupied:=Rect2(Vector2(ore_origin)*Grid.SIZE,Vector2(Grid.footprint(target_template).size)*Grid.SIZE)
	driver.steer(heading)
	var touched:=false
	for tick: int in range(180):
		var before: Vector2=main.hero
		var expected: Vector2=heading*float(main.WALK_SPEED)*float(driver.dt)
		driver.step()
		var movement: Vector2=main.hero-before
		var deviated: bool=movement.distance_to(expected)>0.001
		var step_row: Dictionary={"tick":tick,"before":_xy(before),"after":_xy(main.hero),"expected_delta":_xy(expected),"actual_delta":_xy(movement),"deviated":deviated}
		result.trace.append(step_row)
		if not _check(_in_floor() and not main.ui.modal,"Live world did not interrupt collision approach"):break
		if deviated:
			var proposed: Vector2=before+expected
			var body:=Rect2(proposed-half,half*2)
			var terrain_clear: bool=main.world._ground_walkable(proposed) and main.world._ground_walkable(before+Vector2(expected.x,0)) and main.world._ground_walkable(before+Vector2(0,expected.y))
			var overlapping: Array[String]=[]
			for resource: Dictionary in main.world.resources:
				if bool(game.removed.get(resource.id,false)):continue
				var footprint: Rect2i=Grid.footprint(resource)
				if footprint.has_area() and Rect2(Vector2(footprint.position)*Grid.SIZE,Vector2(footprint.size)*Grid.SIZE).intersects(body,true):overlapping.append(str(resource.id))
			step_row["proposed_body"]=body;step_row["target_reservation"]=occupied;step_row["terrain_clear"]=terrain_clear;step_row["overlapping_ids"]=overlapping
			touched=_check(terrain_clear and occupied.intersects(body,true) and overlapping==[ore_id],"First movement deviation is caused by intended target reservation, not terrain/another entity")
			break
	driver.release_all();driver.step()
	_check(touched,"Natural approach actually reaches its first target collision")
	result["end_feet"]=_xy(main.hero);result["completed"]=touched and _in_floor() and not main.ui.modal
	return result

func _visual_frame(stage: String) -> bool:
	if not await super._visual_frame(stage):return false
	var row: Dictionary=visual_frames.back()
	row["is_gate"]=false;row["probe_pair"]=probe_pair_id;row["probe_condition"]=probe_condition
	var ground: Vector2i=Grid.cell_at(main.hero)
	row["actor_ground_cell"]=ground
	row["actor_ground_tile"]=main.world.data.tiles[ground.y][ground.x]
	if main.active_mining_family!=null:
		var motion: Dictionary=main.motion_snapshot()
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(motion.vector),"pickaxe",float(motion.phase),47,int(motion.equipment_tier),false)
		if not _check(bool(pose.get("valid",false)),"Diagnostic reads actual immutable active-family pose"):return false
		row["working_edge"]=_xy(pose.prepared.working_edge)
		row["contact_expected"]=_xy(pose.prepared.contact_expected)
		row["working_edge_to_expected_error"]=pose.prepared.contact_error
	return true

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	result["res://tests/probe_copper_large_approach_distance.gd"]=FileAccess.get_sha256("res://tests/probe_copper_large_approach_distance.gd")
	return result

func _finish_probe() -> void:
	await _destroy_main()
	if owns_override:
		game.save_override=old_override
		_check(str(game.save_override)==old_override,"Restore exclusively owned diagnostic progress override")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"Original source/family/runtime and diagnostic bytes remain unchanged")
	_check(probe_rows.size()==6,"All six declared conditions attempted")
	for row: Dictionary in probe_rows:_check(bool(row.get("completed",false)),"Technical observation completed:"+str(row.case))
	for pair: Array in PROBE_PAIRS:
		var pair_rows: Array[Dictionary]=[]
		for row: Dictionary in probe_rows:
			if str(row.pair)==str(pair[0]):pair_rows.append(row)
		if pair_rows.size()==2 and pair_rows[0].has("center_setup_feet") and pair_rows[1].has("center_setup_feet"):
			var left: Array=pair_rows[0].center_setup_feet;var right: Array=pair_rows[1].center_setup_feet
			_check(Vector2(left[0],left[1]).distance_to(Vector2(right[0],right[1]))<0.001,"Both conditions start from same naturally reached center setup:"+str(pair[0]))
	_check(not capture or not sticky_focus_lost,"GPU diagnostic focus never exited")
	var report: Dictionary={"schema":"lv_copper_approach_distance_diagnostic01","is_gate":false,"diagnostic_completed":failures.is_empty(),"art_accepted":false,"checks":checks,"failures":failures,"capture":capture,"conditions":probe_rows,"frames":visual_frames,"strikes":strike_rows,"access_maps":access_maps,"environment":capture_environment,"art_review_installs":review_installs,"driver_sessions":driver_sessions,"teardowns":teardown_rows,"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,"sticky_focus_lost":sticky_focus_lost,"scope":"DIAGNOSTIC ONLY. S_right/SE/E_bottom x center/first target collision through real normal Input. One natural HP2->1 starter hit per fresh condition. Same generated V2 layout/ordinal, native sources and published family. No art/runtime/family/generator edits, actor/resource/HP/energy assignment, enemy clear/freeze, retreat/calibration or contact retarget. Headless records no GPU image. Optional full-viewport capture retains immutable originals and sticky focus guards. Before/K2-event/after indices are observations, never an optical acceptance gate. Six endpoints do not prove a continuous valid presentation interval.","normal_generation_default_changed":false,"normal_art_publication":false}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write diagnostic report")
	print("COPPER APPROACH DIAGNOSTIC | is_gate=false | checks="+str(checks)+" | conditions="+str(probe_rows.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
