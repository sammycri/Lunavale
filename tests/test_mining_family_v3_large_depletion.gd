extends "res://tests/test_mining_family_v3_large.gd"
## Depletion-only sibling: preserve real mine placement/ledger/input; add original
## viewport evidence for hit/break/empty and collision-free walking stages.

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	result["res://tests/test_mining_family_v3_large_depletion.gd"]=FileAccess.get_sha256("res://tests/test_mining_family_v3_large_depletion.gd")
	return result

func _run() -> void:
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if options.has(key):push_error("Duplicate v3 large control option:"+key);quit(2);return
		if argument=="--capture":capture=true;options[key]=true;continue
		if not "=" in argument or key not in ["--family-profile","--family-profile-sha","--tile-resource-profile","--evidence-root"]:
			push_error("Unsupported v3 large control option; starter60 fixed:"+argument);quit(2);return
		options[key]=argument.substr(key.length()+1)
	if not options.has_all(["--family-profile","--family-profile-sha","--tile-resource-profile","--evidence-root"]):
		push_error("Explicit profile+SHA+tileprofile+fresh output required.");quit(2);return
	profile_path=str(options["--family-profile"]);profile_digest=str(options["--family-profile-sha"])
	tile_resource_profile_path=str(options["--tile-resource-profile"]);output_root=str(options["--evidence-root"])
	if not output_root.begins_with("res://test-results/") or output_root.length()<=19 or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root) or (capture and DisplayServer.get_name()=="headless"):
		push_error("Fresh project test-results directory and graphical capture required.");quit(2);return
	if not _load_real_profiles():quit(2);return
	directions=Family.DIRECTIONS.duplicate();tiers=["starter"];rates=[60];conditions=["ore"]
	game=root.get_node_or_null("Game")
	if game==null:push_error("Game autoload unavailable.");quit(2);return
	original_save_override=str(game.save_override)
	if not original_save_override.is_empty():push_error("Another session owns the progress override.");quit(2);return
	var before: Dictionary=_hashes()
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create fresh depletion evidence directory.");quit(2);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	directory="user://mining_v3_depletion_%s_%d_%d"%[_review_label(),OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:
		push_error("Fresh isolated progress directory unavailable.");quit(2);return
	game.save_override=directory+"/state.json"
	main=load("res://tests/fixtures/mining_family_v3_review_main.gd").new();root.add_child(main);main.set_process(false)
	if main.ui==null or main.world==null or main.music==null:
		_check(false,"Actual v3 Main initializes UI/world/audio before Driver");await _finish_large(before);return
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"V3 large isolated title input")
	_check(await driver.activate_button("Abrir a porta"),"V3 large actual prologue input")
	main.music.set_volume(0)
	production_pointer_before=main.mining_family_production_snapshot().duplicate(true)
	_check(main.mining_family_review_snapshot().is_empty() and main.active_mining_family==null,"Normal startup has no explicit family review")
	configured_family=main.configure_mining_family_review(profile)
	var tile_ready: Dictionary=main.configure_tile_resource_review([tile_resource_definition])
	_check(configured_family.get("valid",false) and configured_family.get("pair_count")==32 and configured_family.get("complete_four_tiers")==true,"Actual current32 family configures through V3 Main/imported resolver:"+str(configured_family.get("reason_code","")))
	_check(tile_ready.get("valid",false),"Literal real stone"+_review_label()+" configures:"+str(tile_ready.get("reason_code","")))
	if capture and failures.is_empty():
		DisplayServer.window_move_to_foreground()
		var started:=Time.get_ticks_msec()
		while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-started<3000:await process_frame
		_check(DisplayServer.window_is_focused(),"Initial actual Main focus acquisition")
		focus_armed=true
		focus_monitor_started=true
		root.focus_exited.connect(func() -> void:
			if focus_armed:sticky_focus_lost=true)
	if configured_family.get("valid",false) and tile_ready.get("valid",false) and failures.is_empty():
		if capture:await driver.settle(8)
		await _mine_depletion_case()
	await _finish_large(before)

func _mine_depletion_case() -> void:
	# Mine navigation only. Study IDs are deliberately NOT ordinal ore: IDs:
	# generatorV1 emits only1x1/copper/iron/crystal, so this is not persistenceV2.
	var failed_before: int=failures.size()
	driver.release_all();main.ui.close();game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.set_region("mine",Vector2.ZERO,false,1,false);_clear_entities()
	var actual_spawn: Vector2=main.hero
	var chosen:=Vector2i(-1,-1);var neighbor_origin:=Vector2i(-1,-1)
	for y: int in range(3,int(main.world.data.height)-_review_size().y-2):
		for x: int in range(3,int(main.world.data.width)-_review_size().x-2):
			var candidate:=Vector2i(x,y)
			if _open_room(candidate,2) and not Rect2i(candidate-Vector2i.ONE,_review_size()+Vector2i(2,2)).has_point(Grid.cell_at(actual_spawn)): chosen=candidate;break
		if chosen.x>=0: break
	_check(chosen.x>=0,"Real generated mine1 has a declared"+str(_review_size()+Vector2i(4,4))+" open fixture area, without changing terrain/actor")
	if chosen.x<0: mine_depletion={"passed":false,"reason":"no_open_mine_fixture_area"};return
	for y: int in range(2,int(main.world.data.height)-_review_size().y-1):
		for x: int in range(2,int(main.world.data.width)-_review_size().x-1):
			var candidate:=Vector2i(x,y)
			if _open_room(candidate,1) and not Rect2i(chosen-Vector2i(2,2),_review_size()+Vector2i(4,4)).intersects(Rect2i(candidate,_review_size())) and not Rect2i(candidate-Vector2i.ONE,_review_size()+Vector2i(2,2)).has_point(Grid.cell_at(actual_spawn)): neighbor_origin=candidate;break
		if neighbor_origin.x>=0: break
	_check(neighbor_origin.x>=0,"Mine fixture has a separate valid same-kind neighbor placement")
	if neighbor_origin.x<0: mine_depletion={"passed":false,"reason":"no_separate_neighbor_room"};return
	var resource: Dictionary={"id":"study:mine_stone"+_review_label(),"kind":"stone","tile_origin":chosen,"tile_size":_review_size(),"pos":_center2(chosen),"hp":2}
	var neighbor: Dictionary={"id":"study:mine_neighbor"+_review_label(),"kind":"stone","tile_origin":neighbor_origin,"tile_size":_review_size(),"pos":_center2(neighbor_origin),"hp":7}
	main.world.resources.assign([neighbor,resource]);main.world.refresh_resource_navigation();driver.nav_key="";game.energy=100;game.action_rest=30
	var data_digest: String=JSON.stringify(main.world.data,"",true,true).sha256_text()
	for cell: Vector2i in _cells(chosen): _check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"Mine AStar and actual collision reserve every footprint cell before damage")
	await driver.tap_key(KEY_4)
	var rows: Array[Dictionary]=[]
	for index: int in range(2):
		var cell: Vector2i=chosen if index==0 else chosen+_review_size()-Vector2i.ONE
		var step:=Vector2i.DOWN if index==0 else Vector2i.UP
		if not await _approach2(cell,step,true): break
		var feet: Vector2=main.hero;var heading: Vector2=main.facing
		var expected: Dictionary=_mark_oracle(chosen,cell)
		var direction: String=main.actor_direction(heading)
		await _depletion_frame("before_hit_"+str(index),chosen,resource,neighbor)
		await driver.tap_key(KEY_SPACE)
		var frozen: Dictionary=main.active_work_intent.duplicate(true)
		await _depletion_frame("captured_hit_"+str(index),chosen,resource,neighbor)
		_check(frozen.get("cell")==cell and frozen.get("origin")==feet,"Mine input freezes a different real occupied cell of the same HP pool")
		var tokens:=0;var energy_cost:=0.0
		var contact_tick: int=12 if step.y>0 else 9
		for tick: int in range(1,30):
			var pending: bool=not main.pending_tool_action.is_empty()
			var before: float=game.energy
			var rest: float=maxf(0,float(game.action_rest)-driver.dt)
			var hunger: float=maxf(0,float(game.hunger)-driver.dt*0.035)
			var precontact: float=minf(100.0,before+driver.dt*(6.0 if hunger>=15 else 2.5)) if rest<=0 else before
			driver.step()
			var cost: float=4.0 if tick==contact_tick else 0.0
			energy_cost+=precontact-float(game.energy)
			_check(absf(float(game.energy)-(precontact-cost))<0.00001 and int(resource.hp)==2-index-(1 if tick>=contact_tick else 0),"Mine independent per-contact HP/cost ledger includes natural regeneration")
			_check(main.hero==feet and main.facing==heading,"Mine tool gesture never moves or redirects the actor")
			if pending and main.pending_tool_action.is_empty():
				tokens+=1
				_check(Vector2(main.active_mining_contact.impact_point).distance_to(expected.point)<0.0002,"Mine presentation uses this frozen occupied cell's real face region")
			if tick<29: _check(main.active_work_intent==frozen,"Mine frozen intent remains unchanged until endpoint")
			if tick==contact_tick:await _depletion_frame("break_contact" if index==1 else "first_contact",chosen,resource,neighbor)
		_check(tokens==1 and absf(energy_cost-4.0)<0.00001 and main.tool_action_timer==0 and main.attack_timer==0,"Mine input costs once and ends at literal475ms quantum")
		for occupied: Vector2i in _cells(chosen):
			if index==0:
				var owner: Dictionary=Grid.resource_at(main.world.resources,occupied,game.removed)
				_check(owner.status=="found" and owner.resource==resource and owner.resource.hp==1 and main.world.navigation.is_point_solid(occupied),"First-cell hit leaves one sharedHP across the complete reservation")
			else: _check(not main.world.navigation.is_point_solid(occupied) and main.world.walkable(Grid.center(occupied)),"Second-cell depletion releases the entire AStar/collision reservation together")
		_check(neighbor.hp==7 and not game.removed.has(neighbor.id),"Mine same-kind neighbor remains untouched")
		await _depletion_frame("break_complete" if index==1 else "first_hit_complete",chosen,resource,neighbor)
		rows.append({"cell":[cell.x,cell.y],"direction":direction,"actual_feet":_xy(feet),"frozen_intent":_intent_values(frozen),"hp_after":resource.hp,"token_events":tokens,"energy_cost":energy_cost,"expected_impact":_xy(expected.point)})
	_check(rows.size()==2 and resource.hp==0 and game.removed.get(resource.id,false) and game.count("stone")==2 and int(game.skills.mining)==8,"Mine depletion rewards one entity exactly once")
	var empty_guard: Dictionary=await _mine_empty_guard(chosen+_review_size()-Vector2i.ONE,chosen,resource,neighbor)
	for occupied: Vector2i in _cells(chosen):
		await _depletion_frame("before_walk_%d_%d"%[occupied.x,occupied.y],chosen,resource,neighbor)
		_check(await driver.walk_to(Grid.center(occupied),2.5),"Real input walks through each released mine cell")
		await _depletion_frame("walked_freed_%d_%d"%[occupied.x,occupied.y],chosen,resource,neighbor)
	_check(data_digest==JSON.stringify(main.world.data,"",true,true).sha256_text(),"Mine fixture never edits the actual generated terrain/layout")
	mine_depletion={"passed":failed_before==failures.size(),"arena_region":"mine","floor":1,"tile_size":[_review_size().x,_review_size().y],"actual_initial_spawn":_xy(actual_spawn),"origin":[chosen.x,chosen.y],"neighbor_origin":[neighbor_origin.x,neighbor_origin.y],"layout_digest_before_after":data_digest,"rows":rows,"empty_after_break":empty_guard,"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"scope":"Explicit"+_review_label()+" study placement on existing mine1 floor; validates Main/input/AStar/World only. Study IDs are not generated ore ordinals and no save/reload/migration/generatorV2 distribution is certified. This successor captures original viewport stages for both hits, break, empty guard and freed-cell walking; no artistic perimeter cases are run."}

func _mine_empty_guard(cell: Vector2i,origin: Vector2i,resource: Dictionary,neighbor: Dictionary) -> Dictionary:
	var feet: Vector2=main.hero;var heading: Vector2=main.facing
	var before_items: int=game.count("stone");var before_xp: int=game.skills.mining
	var sequence: int=main.work_sequence
	var energy_before: float=game.energy
	await _depletion_frame("before_empty_guard",origin,resource,neighbor)
	await driver.tap_key(KEY_SPACE)
	await _depletion_frame("captured_empty_guard",origin,resource,neighbor)
	_check(main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.work_sequence==sequence+1,"Subsequent empty mine input freezes the newly empty cell without movement")
	var tokens:=0;var regeneration:=0.0
	for tick: int in range(1,30):
		var pending: bool=not main.pending_tool_action.is_empty()
		var before: float=game.energy
		var rest: float=maxf(0,float(game.action_rest)-driver.dt)
		var hunger: float=maxf(0,float(game.hunger)-driver.dt*0.035)
		var expected: float=minf(100.0,before+driver.dt*(6.0 if hunger>=15 else 2.5)) if rest<=0 else before
		regeneration+=expected-before
		driver.step()
		if pending and main.pending_tool_action.is_empty(): tokens+=1
		_check(absf(float(game.energy)-expected)<0.00001 and absf(float(game.action_rest)-rest)<0.000000001,"Empty post-break gesture costs0 and permits independent natural regeneration")
		_check(main.pending_tool_action.is_empty()==(tick>=9) and main.active_mining_contact.is_empty(),"Literal north140ms consumes one empty token without redirecting toward the neighbor")
		_check(main.hero==feet and main.facing==heading and resource.hp==0 and neighbor.hp==7 and game.count("stone")==before_items and game.skills.mining==before_xp,"Empty gesture cannot repeat damage/reward or alter actor/neighbor")
		_check(main.contact_marks.is_empty(),"Empty cell produces no mineral contact marker")
		if tick==9:await _depletion_frame("empty_contact",origin,resource,neighbor)
		for occupied: Vector2i in _cells(origin):
			var owner: Dictionary=Grid.resource_at(main.world.resources,occupied,game.removed)
			_check(owner.get("valid",false) and owner.get("status")=="empty" and not main.world.navigation.is_point_solid(occupied),"No occupied HP pool reappears in any released footprint cell")
	_check(tokens==1 and main.tool_action_timer==0 and main.attack_timer==0 and main.work_sequence==sequence+1,"Empty post-break guard completes one action and one token")
	await _depletion_frame("empty_complete",origin,resource,neighbor)
	return {"cell":[cell.x,cell.y],"token_events":tokens,"energy_before":energy_before,"energy_after":game.energy,"expected_regeneration":regeneration,"expected_cost":0,"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"items_after":game.count("stone"),"xp_after":game.skills.mining,"captured_as_artistic_cycle":false}


func _depletion_frame(stage: String,origin: Vector2i,resource: Dictionary,neighbor: Dictionary) -> void:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true
	main._process(0.0)
	if capture:main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var motion: Dictionary=main.motion_snapshot()
	var reserved: Array=[]
	for cell: Vector2i in _cells(origin):
		var owner: Dictionary=Grid.resource_at(main.world.resources,cell,game.removed)
		reserved.append({"cell":[cell.x,cell.y],"navigation_solid":main.world.navigation.is_point_solid(cell),"walkable":main.world.walkable(Grid.center(cell)),"owner_status":owner.get("status",""),"owner_id":owner.get("resource",{}).get("id","")})
	var row: Dictionary={"stage":stage,"sequence_index":frames.size(),"simulation_seconds":driver.simulated_seconds,"region":main.world.region,"floor":main.world.floor_index,"feet":_xy(main.hero),"facing":_xy(main.facing),"resource_hp":resource.hp,"neighbor_hp":neighbor.hp,"removed":game.removed.get(resource.id,false),"items":game.count("stone"),"mining_xp":game.skills.mining,"energy":game.energy,"health":game.hp,"pending":not main.pending_tool_action.is_empty(),"active":main.active_mining_family!=null,"motion_state":motion.state,"rendered_tier":motion.equipment_tier,"reservation_cells":reserved}
	if main.active_mining_family!=null:
		var saved: Dictionary=main.active_mining_family.snapshot()
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Work.DIRECTIONS[Family.DIRECTIONS.find(str(saved.direction))],"pickaxe",float(motion.phase),47,int(motion.equipment_tier),true)
		_check(pose.get("valid",false),"Actual depletion-stage Main pose resolves:"+stage)
		row["captured_direction"]=saved.direction;row["captured_tier"]=saved.intent.tier
		if pose.get("valid",false):
			row["body_key"]=pose.sample.frame;row["equipment_path"]=pose.equipment.path
			var frame: Dictionary=profile.directions[saved.direction].clip.frames[int(pose.sample.frame)]
			var expected_equipment: Dictionary=profile.equipment.starter[str(frame.tool.view_id)]
			_check(saved.intent.tier==0 and motion.equipment_tier==0 and pose.equipment.path==expected_equipment.path and pose.equipment.id==expected_equipment.id,"Depletion renders exact pinned starter equipment")
			var bounds: Array=_command_bounds(pose.prepared.commands,main.get_global_transform_with_canvas())
			row["body_tool_bounds_screen"]=bounds
			_check(bounds.size()==4 and Rect2(Vector2.ZERO,Vector2(960,540)).encloses(Rect2(Vector2(bounds[0],bounds[1]),Vector2(bounds[2],bounds[3]))),"Body/tool remains inside complete depletion viewport")
	if capture:
		_check(not sticky_focus_lost and DisplayServer.window_is_focused(),"Sticky focus at depletion readback")
		var image: Image=root.get_texture().get_image()
		_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Original complete960x540 depletion viewport readback")
		var hasher:=HashingContext.new();hasher.start(HashingContext.HASH_SHA256);hasher.update(image.get_data())
		row["readback_pixel_sha256"]=hasher.finish().hex_encode();row["readback_format"]=int(image.get_format())
		var target: String=output_root+"/depletion_%03d_%s.png"%[frames.size(),stage]
		_check(image.save_png(target)==OK,"Save unmodified full viewport depletion PNG")
		var decoded:=Image.new()
		var decode_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(target))==OK
		if decode_ok:decoded.convert(image.get_format())
		_check(decode_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data(),"Depletion saved PNG equals unmodified readback pixels")
		row["PNG_roundtrip_equal"]=decode_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data()
		row["path"]=target;row["PNG_sha256"]=FileAccess.get_sha256(target)
		if not DisplayServer.window_is_focused():sticky_focus_lost=true
	row["sticky_focus_lost"]=sticky_focus_lost;frames.append(row)

func _finish_large(before: Dictionary) -> void:
	while not png_tasks.is_empty():_finish_png()
	if driver!=null:
		for message: String in driver.failures:_check(false,"Input:"+message)
	_check(cases.is_empty() and contacts.is_empty() and pure_queries.is_empty(),"Depletion-only run does not claim perimeter or pure-query replay")
	_check(mine_depletion.get("passed",false),"Mine depletion, subsequent empty guard and released-cell movement complete")
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Legacy Actions fallback remains420/210")
	_check(not sticky_focus_lost,"Sticky focus never exited during this control")
	_check(FileAccess.get_sha256(profile_path)==profile_digest,"Actual32 family profile remains pinned")
	var production_pointer_after: Dictionary=main.mining_family_production_snapshot() if main!=null else {}
	_check(production_pointer_before==production_pointer_after,"Normal family production pointer state is unchanged")
	var after: Dictionary=_hashes();_check(before==after,"Real source/profile/runtime/normal configuration bytes remain frozen")
	var event_count: int=driver.event_count if driver!=null else 0
	var update_count: int=driver.frame_count if driver!=null else 0
	if driver!=null:driver.release_all();driver.main=null;driver.tree=null;driver=null
	focus_armed=false
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.get("released",false),"Release actual v3 large Main/audio")
	game.save_override=original_save_override
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	_check(DirAccess.remove_absolute(directory)==OK,"Remove only isolated v3 large progress slot")
	_check(str(game.save_override)==original_save_override,"Original progress override restored")
	var report: Dictionary={"schema":"mining_v3_large_depletion01","schema_version":1,"capture":capture,"tile_size":[_review_size().x,_review_size().y],"expected_pair_count":0,"expected_query_count":0,"family_id":profile.family_id,"family_profile":profile_path,"profile_path":profile_path,"profile_sha256":profile_digest,"authority":profile.authority,"family_gate":profile.family_gate,"configured_pair_count":configured_family.get("pair_count",0),"configured_family":configured_family,"raw_source_validation":family_source_validation,"body_regions":body_regions,"exercised_matrix":{"tiers":["starter"],"rates":[60],"condition":"real_stone"+_review_label(),"depletion_hits":2,"empty_post_break_gestures":1},"mineral_kind":"stone","tile_resource_profile":tile_resource_profile_path,"tile_resource_profile_path":tile_resource_profile_path,"tile_resource_profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"tile_resource_definition":tile_resource_definition,"cases":cases,"frames":frames,"contacts":contacts,"branch_counts":branch_counts,"pure_queries":pure_queries,"mine_depletion":mine_depletion,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"input_events":event_count,"updates":update_count,"teardown":teardown,"progress_override_restored":str(game.save_override)==original_save_override,"sticky_focus_monitor_armed":focus_monitor_started,"sticky_focus_lost":sticky_focus_lost,"production_pointer_before":production_pointer_before,"production_pointer_after":production_pointer_after,"publication":false,"large_upgrade_tiers_exercised":false,"other_rates_exercised":false,"scope":"DEPLETION ONLY on actual generated mine1 with literal declared study resource placements: sharedHP2 from opposite cells, one entity reward, subsequent empty guard, AStar/collision release and real input walking through each freed cell. Original full viewport PNG/hash evidence belongs to these stages. No perimeter replay/pure-query matrix/generator/save migration/large upgrades/other rates/artistic approval/publication."}
	var created: Error=DirAccess.make_dir_recursive_absolute(output_root)
	if created!=OK:push_error("Cannot create fresh v3 large report directory.");quit(1);return
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write v3 large timeline.");quit(1);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("V3 LARGE "+_review_label()+" | checks="+str(checks)+" | cases="+str(cases.size())+" | frames="+str(frames.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
