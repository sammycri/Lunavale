extends "res://tests/render_nw_contact_preflight.gd"
## Six DIAGNOSTIC static GPU originals. Same N/K2 body/guide/input/time per case.
## Guides are authored occluded coordinates, NOT observed palms or approved rig.
const N_MAIN:="res://tests/fixtures/north_mining_static_main.gd"
const N_PROFILE:="res://assets/art/action_v6/mining_nw_contact01/integration01/profile_pending01.json"
const N_PROFILE_SHA:="6f953cdabc391405d3570c3866f8e145038761a5b7bff860a54aadb6a2bb47a6"
const N_STONE:="res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json"
const N_STONE_SHA:="f5c6e8e5a6af4f674d6d3eed4b3bb25afff701cb5e4fa667873919321111afad"
const N_MIDDLE:="res://assets/art/action_v5/equipment/pickaxe_short_tail01/north_middle.png"
const N_MIDDLE_SHA:="98fefe2a7e97d070f173036a01a1523ea4f0374dabaebb742abdd46819f6dd02"
const N_MODES:=["baseline_off","short_on","middle_on"]

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/render_north_mining_preflight.gd",N_MAIN,N_PROFILE,N_STONE,N_MIDDLE]: result[path]=FileAccess.get_sha256(path)
	return result

func _load_static_sources() -> bool:
	if not _need(FileAccess.get_sha256(N_PROFILE)==N_PROFILE_SHA and FileAccess.get_sha256(N_STONE)==N_STONE_SHA and FileAccess.get_sha256(N_MIDDLE)==N_MIDDLE_SHA,"Pinned pending6f953/stone/middle native sources"): return false
	var source: Dictionary=Source.read(N_PROFILE)
	if not _need(source.get("valid",false),"Unchanged real five-distinct-body profile:"+str(source.get("reason_code",""))): return false
	profile=source.profile;body_regions=source.body_regions
	if not _need(profile.source_hashes.size()==50,"Literal complete50source profile"): return false
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(N_STONE))
	if not _need(raw is Dictionary and raw.get("fixture") is bool and raw.fixture==false and raw.get("kind")=="stone","Real registered stone definition"): return false
	var tiles: Variant=raw.get("tile_size")
	if not _need(tiles is Array and tiles.size()==2 and typeof(tiles[0]) in [TYPE_INT,TYPE_FLOAT] and typeof(tiles[1]) in [TYPE_INT,TYPE_FLOAT] and float(tiles[0])==1.0 and float(tiles[1])==1.0,"Registered stone is exactly1x1"): return false
	if not _need(FileAccess.file_exists(str(raw.path)) and FileAccess.get_sha256(str(raw.path))==str(raw.source_sha256),"Real registered PNG bytehash"): return false
	nw_surfaces.append({"id":"registered_stone_1x1","mode":"registered","kind":"stone","size":Vector2i.ONE,"profile_path":N_STONE,"definition":raw})
	mineral_kind="stone";mineral_kind_explicit=false
	if not _need(_normal_catalog_selection(),"Current approved native normal stone kit before Main"): return false
	nw_surfaces.append({"id":"normal_stone_1x1","mode":"normal_catalog","kind":"stone","size":Vector2i.ONE,"profile_path":str(mineral_selection.geometry_path),"definition":normal_mineral_definition.duplicate(true),"selection":mineral_selection.duplicate(true),"alpha_bounds":normal_alpha_bounds})
	var guide: Dictionary=profile.directions.up.clip.frames[2].palm_provenance
	return _need(guide.hidden_primary==true and guide.primary.observed==false and guide.primary.rgba==null and profile.directions.up.clip.frames[2].tool.visible==false,"N K2 guide is explicitly occluded/unobserved; do not certify a palm")

func _run() -> void:
	profile_path=N_PROFILE;capture=true
	output_root="res://test-results/north_mining_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var seen: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var option: String=argument.get_slice("=",0)
		if seen.has(option): push_error("Duplicate north diagnostic option:"+option);quit(1);return
		seen[option]=true
		if argument=="--capture": continue
		elif argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		elif argument.begins_with("--family-profile=") and argument.trim_prefix("--family-profile=")==N_PROFILE: continue
		else: push_error("North diagnostic accepts only literal6f953 and a new evidence root; starter60 only");quit(1);return
	if DisplayServer.get_name()=="headless": push_error("North static diagnosis requires real GPU960x540 originals");quit(1);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW bounded test-results directory");quit(1);return
	if not _load_static_sources(): await _finish_static();return
	static_sources_before=_hashes()
	if not _need(DirAccess.make_dir_recursive_absolute(output_root)==OK,"Create unique diagnostic output"): await _finish_static();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node_or_null("Game")
	if not _need(game!=null,"Game exists before loading Main subclass"): bootstrap_failed=true;await _finish_static();return
	prior_save_override=str(game.save_override)
	var script: Script=load(N_MAIN)
	if not _need(script!=null and script.can_instantiate(),"Dynamically load diagnostic Main after autoload"): bootstrap_failed=true;await _finish_static();return
	var candidate: Variant=script.new()
	if not _need(candidate is Node2D,"Diagnostic Main instantiates"): bootstrap_failed=true;await _finish_static();return
	main=candidate;main.name="Lunavale"
	directory="user://north_mining_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not _need(not DirAccess.dir_exists_absolute(directory) and DirAccess.make_dir_recursive_absolute(directory)==OK,"Create owned isolated diagnostic slot"): bootstrap_failed=true;await _finish_static();return
	game.save_override=directory+"/state.json";root.add_child(main);main.set_process(false)
	if not _need(main.ui!=null and main.world!=null and main.music!=null,"Main world/UI/audio initialize before Driver"): bootstrap_failed=true;await _finish_static();return
	driver=Driver.new(main)
	if not _need(await driver.activate_button("Nova história"),"Real title input") or not _need(await driver.activate_button("Abrir a porta"),"Real prologue input"): bootstrap_failed=true;await _finish_static();return
	main.music.set_volume(0)
	var ready: Dictionary=main.configure_mining_family_review(profile)
	var extra: Dictionary=main.configure_north_middle_visual(profile.equipment.starter.up_left_north_middle)
	if not _need(ready.get("valid",false) and extra.get("valid",false),"Configure unmodified family and declared pinned extra texture:"+str(extra.get("reason_code",""))): await _finish_static();return
	_check(main.mining_family_review_snapshot()==profile,"No source clip/profile/view table is changed")
	DisplayServer.window_move_to_foreground();await driver.settle(8)
	for surface: Dictionary in nw_surfaces: await _north_case(surface)
	await _finish_static()

func _north_case(surface: Dictionary) -> void:
	var cell:=ORE_CELL;var step:=Vector2i.UP
	var label: String=str(surface.id)+"_up_starter_60_K2"
	var failed_before: int=failures.size()
	driver.release_all();main.ui.close();main.ui.set_process(true);game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.north_static_mode="baseline_off"
	var spawn: Vector2=Grid.center(cell-step*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false);_clear_entities();game.energy=100;game.action_rest=30
	var configured: Dictionary
	if surface.mode=="registered": configured=main.configure_tile_resource_review([surface.definition])
	else:
		configured=main.clear_tile_resource_review();mineral_kind="stone"
		mineral_selection=surface.selection.duplicate(true);normal_mineral_definition=surface.definition.duplicate(true);normal_alpha_bounds=surface.alpha_bounds
	if not _need(configured.get("valid",false),"Explicit stone mode before action:"+label): return
	var resource: Dictionary={"id":"study:north_static:"+label,"kind":"stone","tile_origin":cell,"tile_size":Vector2i.ONE,"pos":Grid.center(cell),"hp":20}
	main.world.resources.assign([resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	_check(main.hero==spawn,"Declared initial spawn, no fitted actor origin")
	await driver.tap_key(KEY_4)
	if not await _approach2(cell,step,false): return
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	if not _need(_nw_presentation(surface,resource).get("valid",false),"Actual stone raster/reservation available"): return
	await driver.tap_key(KEY_SPACE)
	if not _need(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.14,"Real north475/140 action captured"): return
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	var captured: Dictionary=main.active_mining_family.snapshot()
	_check(intent.get("cell")==cell and intent.get("origin")==feet and int(intent.get("tier",-1))==0 and main.pending_tool_action.get("strength")==1,"Real cell/origin/tier/strength frozen")
	for tick: int in range(1,10):
		driver.step()
		_check(main.hero==feet and main.facing==facing and main.active_work_intent==intent,"Real input never moves or retargets actor during gesture")
		_check(resource.hp==(19 if tick>=9 else 20) and game.energy==(96.0 if tick>=9 else 100.0) and main.pending_tool_action.is_empty()==(tick>=9),"One140ms event first sampled150ms, unchangedHP/cost")
	var motion: Dictionary=main.motion_snapshot()
	var baseline: Dictionary=main.north_baseline_pose()
	if not _need(baseline.get("valid",false) and int(baseline.sample.frame)==2 and baseline.sample.tool.visible==false and main.contact_marks.size()==1 and motion.direction=="up" and absf(main.tool_timeline_elapsed()-0.15)<0.000000001,"Freeze genuine northK2 at150ms with off baseline and one marker"): return
	main.ui.set_process(false)
	var frozen: Dictionary=_static_state(resource)
	var start: int=frames.size()
	for mode: String in N_MODES: await _north_capture(label,mode,surface,resource,cell,frozen)
	_check(main.active_mining_family.snapshot()==captured and main.mining_family_review_snapshot()==profile,"Captures/clip/family remain literal across all three visual controls")
	_check(_static_state(resource)==frozen,"Clock/actor/camera/target/HP/energy/effect unchanged across controls")
	cases.append({"id":label,"direction":"up","tier":"starter","rate":60,"cell":[cell.x,cell.y],"actual_feet":_xy(feet),"declared_spawn":_xy(spawn),"logical_key":2,"logical_seconds":0.15,"contact_seconds":0.14,"controls":N_MODES,"frame_indices":[start,frames.size()-1],"mineral_presentation":_nw_presentation(surface,resource),"captured_family":_serial(captured),"frozen_state":_serial(frozen),"primary_guide_observed":false,"passed":failed_before==failures.size()})

func _north_capture(label: String,mode: String,surface: Dictionary,resource: Dictionary,cell: Vector2i,frozen: Dictionary) -> void:
	main.north_static_mode=mode
	var baseline: Dictionary=main.north_baseline_pose()
	var motion: Dictionary=main.motion_snapshot()
	var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.UP,"pickaxe",float(motion.phase),47,0,true)
	if not _need(baseline.get("valid",false) and pose.get("valid",false),"Explicit diagnostic preparation succeeds; nofallback:"+mode+":"+str(main.north_static_error)): return
	var expected_sample: Dictionary=baseline.sample.duplicate(true)
	var expected_equipment: Dictionary=baseline.equipment.duplicate(true)
	if mode!="baseline_off": expected_sample.tool.visible=true
	if mode=="middle_on":
		expected_sample.tool.view_id="up_left_north_middle"
		expected_equipment=Semantic.decode_equipment(profile.equipment.starter.up_left_north_middle)
		expected_equipment.dataset_id=baseline.sample.dataset_id
	_check(pose.sample==expected_sample and pose.equipment==expected_equipment,"Exact presentation-only delta; originalbody/guide/clock/rig stay literal:"+mode)
	_check(pose.sample.sockets.primary_hand==Vector2(33,35) and pose.sample.tool.origin==Vector2(33,35) and pose.sample.tool.rotation==0.0 and pose.sample.tool.depth==-10 and not pose.sample.sockets.secondary_active,"Current unobserved guide, angle, depth and inactive secondary preserved")
	var equipment_commands:=0
	for command: Dictionary in pose.prepared.commands:
		if command.kind=="equipment": equipment_commands+=1
	_check(equipment_commands==(0 if mode=="baseline_off" else 2),"Visible flag changes only expected original equipment segments")
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var bounds: Array=_command_bounds(pose.prepared.commands,transform)
	var finite: bool=bounds.size()==4
	for value: Variant in bounds:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)): finite=false
	if finite: finite=float(bounds[2])>0 and float(bounds[3])>0
	if not _need(finite,"Finite positive actual command bounds"): return
	var partition: Dictionary=main.semantic_mining_layers(motion)
	var presentation: Dictionary=_nw_presentation(surface,resource)
	if not _need(presentation.get("valid",false),"Real stone presentation remains resolved"): return
	var requests_before: int=main.north_middle_texture_requests
	main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Actual GPU window focused")
	_check(main.semantic_render_errors.is_empty() and main.north_static_error.is_empty(),"No resource/grip/draw failure or silentfallback:"+mode)
	_check(mode!="middle_on" or main.north_middle_texture_requests>requests_before,"Actual Main draw consumed pinned extra middle texture")
	_check(_static_state(resource)==frozen,"Rendering changes no gameplay/time/target/camera state")
	var image: Image=root.get_texture().get_image()
	if not _need(image!=null and not image.is_empty() and image.get_size()==Vector2i(960,540) and image.get_format()==Image.FORMAT_RGBA8,"Original full960x540 RGBA8 GPU readback"): return
	var before_hash: String=_pixel_sha(image.get_data())
	var path: String=output_root+"/"+label+"_"+mode+".png"
	if not _need(image.save_png(path)==OK,"Save original diagnosticPNG"): return
	var decoded:=Image.new();var decoded_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	var decoded_hash:=""
	if decoded_ok: decoded.convert(image.get_format());decoded_hash=_pixel_sha(decoded.get_data())
	_check(decoded_ok and decoded.get_size()==Vector2i(960,540) and decoded_hash==before_hash,"SavedPNG exactly matches preencoder wholeviewport pixels")
	frames.append({"sequence_index":frames.size(),"case":label,"mode":mode,"direction":"up","logical_key":2,"displayed_source_frame":2,"logical_nominal_seconds":0.15,"logical_raw_phase":motion.phase,"logical_contact_seconds":0.14,"baseline_sample":_serial(baseline.sample),"baseline_equipment":_serial(baseline.equipment),"sample":_serial(pose.sample),"equipment":_serial(pose.equipment),"prepared":_serial(pose.prepared),"commands":_serial(pose.prepared.commands),"command_bounds_screen":bounds,"equipment_command_count":equipment_commands,"primary_error":pose.prepared.primary_error,"secondary_error":pose.prepared.secondary_error,"working_edge_world":_xy(pose.prepared.working_edge),"contact_expected_world":_xy(pose.prepared.contact_expected),"primary_guide_status":"authored_occluded_not_observed","source_guide_provenance":profile.directions.up.clip.frames[2].palm_provenance,"new_palm_or_rig_certified":false,"middle_dataset_rebound_for_diagnostic_only":mode=="middle_on","middle_original_equipment":_serial(main.north_middle_original),"middle_extra_source":N_MIDDLE,"middle_extra_source_sha256":N_MIDDLE_SHA,"middle_texture_requests_delta":int(main.north_middle_texture_requests)-requests_before,"active_capture_extra_texture_added":false,"source_regions":body_regions.up[2],"mineral_presentation":presentation,"mineral_pose":_serial(main.tile_resource_pose(resource)),"actual_draw_rect":presentation.draw_rect,"reservation_world":presentation.reservation_world,"selection":_serial(main.mining_target_cell_snapshot()),"frozen_intent":_serial(main.active_work_intent),"active_contact":_serial(main.active_mining_contact),"contact_marks":_serial(main.contact_marks),"actual_feet":_xy(main.hero),"screen_feet":_xy(transform*Vector2(main.hero)),"camera_position":_xy(main.camera.position),"canvas_transform":_serial(transform),"cell":[cell.x,cell.y],"world_partition_split":partition.get("split",false),"target_sort_y":main.mineral_sort_position(resource).y,"hp":resource.hp,"energy":game.energy,"state_unchanged":_static_state(resource)==frozen,"png_size":[960,540],"path":path,"png_sha256":FileAccess.get_sha256(path),"readback_format":image.get_format(),"readback_pixel_sha256":before_hash,"png_decoded_pixel_sha256":decoded_hash})

func _finish_static() -> void:
	if driver!=null:
		for message: String in driver.failures: _check(false,"Input:"+message)
	_check(cases.size()==2 and frames.size()==6,"Exactly2real stones and6static diagnostic originals")
	var modes: Dictionary={}
	for frame: Dictionary in frames: modes[frame.mode]=int(modes.get(frame.mode,0))+1
	_check(modes.get("baseline_off",0)==2 and modes.get("short_on",0)==2 and modes.get("middle_on",0)==2,"Eachcontrol appears once perstone")
	var after: Dictionary=_hashes()
	_check(not static_sources_before.is_empty() and static_sources_before==after,"All50profiletextures, extraPNG, family, runtime, tests, pointer/project remain frozen")
	var production: Dictionary={}
	if is_instance_valid(main): production=main.mining_family_production_snapshot()
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main):
		if main.is_inside_tree(): teardown=await Shutdown.shutdown(self,main)
		else: main.free()
	main=null
	_check(teardown.get("released",false),"Release isolated diagnostic session")
	if is_instance_valid(game): game.save_override=prior_save_override
	var cleanup: Dictionary={"owned_slot":directory,"removed":false,"unexpected_files":[]}
	if not directory.is_empty() and directory.begins_with("user://north_mining_static_%d_"%OS.get_process_id()) and DirAccess.dir_exists_absolute(directory):
		for filename: String in DirAccess.get_files_at(directory):
			if filename in ["state.json","state.json.bak","state.json.tmp","preferences.cfg"]: _check(DirAccess.remove_absolute(directory+"/"+filename)==OK,"Remove own diagnostic file:"+filename)
			else: cleanup.unexpected_files.append(filename)
		if cleanup.unexpected_files.is_empty() and DirAccess.get_directories_at(directory).is_empty(): cleanup.removed=DirAccess.remove_absolute(directory)==OK
		_check(cleanup.removed,"Remove only owned empty slot withoutrecursive deletion")
	var report: Dictionary={"schema_version":1,"scope":"Six DIAGNOSTIC STATIC GPU originals, two real1x1 stones (registered/normal), starter60. Real N/K2 at150ms with unchanged475/140clock, actor, guide33,35,body andstone. baseline_off vs short_on vs middle_on; middle borrows originalPNG/geometry and explicitly rebinds only visualequipment dataset toN. Extra texture supplied onlybyfixture resolver; capturedfamily/profile unchanged. N K2/K3 guides are occluded/unobserved, NOTpalms. Turning visibility/projection on doesnot approve composition, rig, contact, bodyacting, cycle, toolupgrade, publication or solve reported N3/NE3 strap/body defects.","bootstrap_failed":bootstrap_failed,"profile_path":N_PROFILE,"profile_sha256":N_PROFILE_SHA,"family_id":profile.get("family_id",""),"cases":cases,"frames":frames,"mode_counts":modes,"checks":checks,"failures":failures,"sources_before":static_sources_before,"sources_after":after,"hashes_stable":not static_sources_before.is_empty() and static_sources_before==after,"production_pointer_unchanged":production,"teardown":teardown,"cleanup":cleanup,"diagnostic_only":true,"new_palms_certified":false,"composition_or_cycle_approved":false,"normal_publication":false}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write diagnostic report")
	print("%s: %d checks; %d cases; %d PNGs; %d failures; DIAGNOSIS ONLY"%["PASS_NORTH_STATIC_DIAGNOSTIC" if failures.is_empty() else "FAIL",checks,cases.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
