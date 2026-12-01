extends "res://tests/render_ew_contact_preflight.gd"
## 22 STATIC GPU960x540 comparisons / 11 real surfaces, starter60 only.
## No candidate cycle, new art, profile mutation, retiming or publication.
## Reuses immutable Driver/state/serialization helpers; never calls EW matrices.
const NW_MAIN:="res://tests/fixtures/nw_contact_static_main.gd"
const NW_FAMILY:="res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json"
const NW_FAMILY_SHA:="ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867"
const NW_PLAN:="res://docs/evidence/e1_tile_alignment_20261022/design_stone2x1_NW01.md"
const NW_PLAN_SHA:="e3dc7d5e8fa82724987cef8c2e40e61a1a5a8125b7d8be8b832a402e3f3ba8a6"
const NW_RAW:="res://assets/art/action_v6/mining_family01/body/up_left/raw01/03.png"
const NW_RAW_SHA:="d464afd03b191be98c92b21c56775ed0bbdf8768fbb6780037ffa8ffd65be1b9"
const NW_REGISTERED: Array=[
	["res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json","stone",Vector2i(1,1),"f5c6e8e5a6af4f674d6d3eed4b3bb25afff701cb5e4fa667873919321111afad"],
	["res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json","copper",Vector2i(1,1),"a8821ebc1c515afc7fce7e67af221641fc1860c08c2053367e3bebb13c472e89"],
	["res://assets/art/tile_resources_v1/small_family02/iron/take01/variant_pending01.json","iron",Vector2i(1,1),"286892353754b9b64dba33183ab1d055bdf2d7ef93146383f0beabf8ee2b2312"],
	["res://assets/art/tile_resources_v1/small_family02/crystal/take02/variant_pending02.json","crystal",Vector2i(1,1),"3682f44e2aeebfcd262f7bd6b6209c5286cd41e80705e3af3f3cae98505dcff6"],
	["res://assets/art/tile_resources_v1/large_family01/stone_2x2/take02/variant_pending02.json","stone",Vector2i(2,2),"f6cbe1f5eaae982245a35c7c8e989fefbe566974b12ccf1fb8449780d1d6a987"],
	["res://assets/art/tile_resources_v1/large_family01/stone_2x1/take01/variant_pending01.json","stone",Vector2i(2,1),"cbd2708d03b32ffb250fef38da0e46c5531d01348765808b81913eecfc03aa28"],
	["res://assets/art/tile_resources_v1/large_family01/stone_1x2/take02/variant_pending02.json","stone",Vector2i(1,2),"926f6b40fca957e50cbedc2b2892d5bee106f54020e70e07c87ddb82f47e983b"],
]
var nw_surfaces: Array[Dictionary]=[]

func _hashes() -> Dictionary:
	# Do not call EW._hashes: its five-profile array is a different matrix.
	var result: Dictionary={}
	for path: String in ["res://tests/render_nw_contact_preflight.gd",NW_MAIN,NW_PLAN,NW_RAW,NW_FAMILY,
		"res://tests/render_ew_contact_preflight.gd","res://tests/fixtures/ew_contact_static_main.gd","res://tests/test_large_stone_2x2_flow.gd","res://tests/test_mining_family_flow.gd",
		"res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/mining_family_review_source.gd","res://tests/mining_family_fixture.gd",
		"res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/dungeon_persistence.gd",
		"res://scripts/review/mining_family.gd","res://scripts/review/mining_east_pilot.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd",
		"res://scripts/action_definitions.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd",
		"res://scripts/production_kit_catalog.gd",Catalog.PATH,"res://scripts/mining_family_catalog.gd",Publication.PATH,"res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in profile.get("source_hashes",{}): result[path]=FileAccess.get_sha256(path)
	for surface: Dictionary in nw_surfaces:
		if surface.mode=="registered":
			result[str(surface.profile_path)]=FileAccess.get_sha256(str(surface.profile_path))
			result[str(surface.definition.path)]=FileAccess.get_sha256(str(surface.definition.path))
		else:
			for key: String in ["geometry_path","source"]:
				var path: String=surface.selection[key];result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	profile_path=NW_FAMILY;capture=true
	output_root="res://test-results/nw_contact_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	var seen: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var option: String=argument.get_slice("=",0)
		if seen.has(option): push_error("Duplicate static NW option:"+option);quit(1);return
		seen[option]=true
		if argument=="--capture": continue
		elif argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		elif argument.begins_with("--family-profile=") and argument.trim_prefix("--family-profile=")==NW_FAMILY: continue
		else: push_error("NW static review accepts only --capture, --evidence-root and the literal ee1 --family-profile; starter60 only");quit(1);return
	if DisplayServer.get_name()=="headless": push_error("Static NW review requires actual GPU960x540 readbacks");quit(1);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW project test-results directory");quit(1);return
	if not _load_static_sources(): await _finish_static();return
	static_sources_before=_hashes()
	if not _need(DirAccess.make_dir_recursive_absolute(output_root)==OK,"Create unique NW static output before writing PNGs"): await _finish_static();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node_or_null("Game")
	if not _need(game!=null,"Game autoload exists before dynamic Main subclass loading"): bootstrap_failed=true;await _finish_static();return
	prior_save_override=str(game.save_override)
	var fixture_script: Script=load(NW_MAIN)
	if not _need(fixture_script!=null and fixture_script.can_instantiate(),"Dynamically load visual-only NW Main fixture after autoload"): bootstrap_failed=true;await _finish_static();return
	var candidate: Variant=fixture_script.new()
	if not _need(candidate is Node2D,"NW Main fixture instantiates as Node2D"): bootstrap_failed=true;await _finish_static();return
	main=candidate;main.name="Lunavale"
	directory="user://nw_contact_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not _need(not DirAccess.dir_exists_absolute(directory) and DirAccess.make_dir_recursive_absolute(directory)==OK,"Create newly owned isolated NW review slot"): bootstrap_failed=true;await _finish_static();return
	game.save_override=directory+"/state.json"
	root.add_child(main);main.set_process(false)
	if not _need(main.ui!=null and main.world!=null and main.music!=null,"Main initializes UI/world/audio before Driver"): bootstrap_failed=true;await _finish_static();return
	driver=Driver.new(main)
	if not _need(await driver.activate_button("Nova história"),"Start isolated story through title InputEvents") or not _need(await driver.activate_button("Abrir a porta"),"Finish prologue through real input"): bootstrap_failed=true;await _finish_static();return
	main.music.set_volume(0)
	var ready: Dictionary=main.configure_mining_family_review(profile)
	if not _need(ready.get("valid",false),"Literal complete ee1 family configures:"+str(ready.get("reason_code",""))): await _finish_static();return
	_check(main.mining_family_review_snapshot()==profile,"Installed snapshot retains all five distinct original frames")
	DisplayServer.window_move_to_foreground();await driver.settle(8)
	for surface: Dictionary in nw_surfaces: await _nw_case(surface)
	await _finish_static()

func _load_static_sources() -> bool:
	if not _need(FileAccess.get_sha256(NW_FAMILY)==NW_FAMILY_SHA and FileAccess.get_sha256(NW_PLAN)==NW_PLAN_SHA and FileAccess.get_sha256(NW_RAW)==NW_RAW_SHA,"Literal approved family, NW author plan and oldK3 source remain byte-exact"): return false
	var read: Dictionary=Source.read(NW_FAMILY)
	if not _need(read.get("valid",false),"Unchanged hygiene requires five distinct real RGBA body regions per view:"+str(read.get("reason_code",""))): return false
	profile=read.profile;body_regions=read.body_regions
	if not _need(profile.get("family_id")=="BL01105_mining_family01" and profile.get("source_hashes",{}).size()==48,"Use complete48-source original family, never a duplicatedK3 profile"): return false
	for entry: Array in NW_REGISTERED:
		var path: String=entry[0];var kind: String=entry[1];var expected_size: Vector2i=entry[2]
		if not _need(FileAccess.get_sha256(path)==str(entry[3]),"Literal real variant metadata is frozen:"+path): return false
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _need(raw is Dictionary,"Decode real registered variant:"+path): return false
		var size: Variant=raw.get("tile_size")
		var matches: bool=size is Array and size.size()==2
		if matches:
			for axis: int in range(2):
				if typeof(size[axis]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(size[axis])) or float(size[axis])!=float(expected_size[axis]): matches=false
		if not _need(raw.get("fixture") is bool and raw.fixture==false and raw.get("kind")==kind and matches and raw.get("path") is String,"Real nonfixture kind/footprint declared without fallback:"+path): return false
		var source: String=raw.path
		if not _need(source.begins_with("res://assets/art/") and ".." not in source and "\\" not in source and "/.test-fixtures/" not in source and "synthetic" not in source.to_lower() and FileAccess.file_exists(source) and FileAccess.get_sha256(source)==str(raw.get("source_sha256","")),"Real native PNG/hash exists:"+source): return false
		nw_surfaces.append({"id":"registered_%s_%dx%d"%[kind,expected_size.x,expected_size.y],"mode":"registered","kind":kind,"size":expected_size,"profile_path":path,"definition":raw})
	for kind: String in ["stone","copper","iron","crystal"]:
		mineral_kind=kind;mineral_kind_explicit=false
		if not _need(_normal_catalog_selection(),"Complete normal native/approved kit selection succeeds before Main:"+kind): return false
		nw_surfaces.append({"id":"normal_"+kind+"_1x1","mode":"normal_catalog","kind":kind,"size":Vector2i.ONE,"profile_path":str(mineral_selection.geometry_path),"definition":normal_mineral_definition.duplicate(true),"selection":mineral_selection.duplicate(true),"alpha_bounds":normal_alpha_bounds})
	return _need(nw_surfaces.size()==11,"Exactly seven registered real variants and four native approved normal minerals")

func _nw_presentation(surface: Dictionary,resource: Dictionary) -> Dictionary:
	var pose: Dictionary=main.tile_resource_pose(resource)
	if surface.mode=="normal_catalog":
		_check(not pose.get("enabled",false) and main.tile_resource_review_snapshot().is_empty(),"Normal arena has no registered mineral override:"+str(surface.id))
		return _normal_mineral_presentation(resource)
	if not _need(pose.get("enabled",false) and pose.get("valid",false),"Registered arena resolves its exact kind/size without fallback:"+str(surface.id)): return {}
	var result: Dictionary=_serial(pose)
	result.schema="registered_tile_resource.v1";result.mode="registered";result.presentation_mode="registered"
	result.profile_path=surface.profile_path;result.profile_sha256=FileAccess.get_sha256(str(surface.profile_path))
	return result

func _nw_case(surface: Dictionary) -> void:
	var size: Vector2i=surface.size;var step:=Vector2i(-1,-1)
	var cell: Vector2i=BIG_ORIGIN+size-Vector2i.ONE
	var label: String=str(surface.id)+"_up_left_starter_60"
	var failure_start: int=failures.size()
	driver.release_all();main.ui.close();main.ui.set_process(true);game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.nw_static_mode="current_k2"
	var spawn: Vector2=Grid.center(cell-step*2)+Vector2(0.47,0.47)
	# Region change cancels the previous frozen gesture BEFORE switching review.
	main.set_region("forest",spawn,false);_clear_entities();game.energy=100;game.action_rest=30
	var configured: Dictionary
	if surface.mode=="registered": configured=main.configure_tile_resource_review([surface.definition])
	else:
		configured=main.clear_tile_resource_review()
		mineral_kind=surface.kind;mineral_selection=surface.selection.duplicate(true)
		normal_mineral_definition=surface.definition.duplicate(true);normal_alpha_bounds=surface.alpha_bounds
	if not _need(configured.get("valid",false),"Explicit mineral mode switches before input:"+label+":"+str(configured.get("reason_code",""))): return
	var center: Vector2=Vector2(BIG_ORIGIN)*32.0+Vector2(size)*16.0
	var resource: Dictionary={"id":"study:nw_static:"+label,"kind":surface.kind,"tile_origin":BIG_ORIGIN,"tile_size":size,"pos":center,"hp":20}
	main.world.resources.assign([resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	_check(main.hero==spawn and Grid.footprint(resource)==Rect2i(BIG_ORIGIN,size),"Declared spawn and whole reservation use this real footprint:"+label)
	await driver.tap_key(KEY_4)
	if not await _approach2(cell,step,false): return
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var presentation_before: Dictionary=_nw_presentation(surface,resource)
	if not _need(presentation_before.get("valid",false),"Main real mineral presentation available before the gesture:"+label): return
	var family_before: Dictionary=main.mining_family_review_snapshot()
	await driver.tap_key(KEY_SPACE)
	if not _need(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.14,"Real Space captures unchanged475/140 NW action:"+label): return
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	var captured: Dictionary=main.active_mining_family.snapshot()
	_check(intent.get("cell")==cell and intent.get("origin")==feet and main.pending_tool_action.get("strength")==1 and int(intent.get("tier",-1))==0,"Real input freezes NW whole cell, feet and starter strength:"+label)
	for tick: int in range(1,10):
		driver.step()
		_check(main.hero==feet and main.facing==facing and main.active_work_intent==intent,"Nine60Hz steps preserve physical feet/facing/frozen input:"+label)
		_check(resource.hp==(19 if tick>=9 else 20) and game.energy==(96.0 if tick>=9 else 100.0) and main.pending_tool_action.is_empty()==(tick>=9),"140ms event sampled at150ms affectsHP/cost once:"+label)
	var motion: Dictionary=main.motion_snapshot()
	var direct: Dictionary=main.semantic_action_pose("hero",feet,Vector2(step),"pickaxe",float(motion.phase),47,0,true)
	if not _need(direct.get("valid",false) and int(direct.sample.frame)==2 and main.contact_marks.size()==1,"Freeze real logicalK2 with one actual contact marker:"+label): return
	_check(absf(main.tool_timeline_elapsed()-0.15)<0.000000001 and motion.direction=="up_left" and int(motion.equipment_tier)==0,"Raw150ms/NW/starter is the comparison instant, not a shifted contact clock")
	main.ui.set_process(false)
	var frozen: Dictionary=_static_state(resource)
	var frame_start: int=frames.size()
	for mode: String in ["current_k2","literal_old_k3"]: await _nw_capture(label,mode,surface,resource,cell,frozen)
	_check(main.mining_family_review_snapshot()==family_before and family_before==profile and main.active_mining_family.snapshot()==captured,"Both controls preserve exact five-distinct-family and active clip/timing/source capture:"+label)
	_check(_static_state(resource)==frozen,"Actor/camera/target/time/HP/energy/intent/effect stay identical between controls:"+label)
	cases.append({"id":label,"direction":"up_left","tier":"starter","tier_index":0,"rate":60,"kind":surface.kind,"tile_size":[size.x,size.y],"presentation_mode":surface.mode,"cell":[cell.x,cell.y],"declared_spawn":_xy(spawn),"actual_feet":_xy(feet),"resource_center":_xy(center),"logical_seconds":0.15,"logical_key":2,"contact_seconds":0.14,"duration_seconds":0.475,"controls":["current_k2","literal_old_k3"],"frame_indices":[frame_start,frames.size()-1],"frozen_state":_serial(frozen),"mineral_profile":surface.profile_path,"mineral_presentation":_nw_presentation(surface,resource),"mineral_pose":_serial(main.tile_resource_pose(resource)),"captured_family":_serial(captured),"passed":failure_start==failures.size()})

func _nw_capture(label: String,mode: String,surface: Dictionary,resource: Dictionary,cell: Vector2i,frozen: Dictionary) -> void:
	main.nw_static_mode=mode
	_check(_static_state(resource)==frozen,"Visual selector mutates no gameplay state before render:"+label+":"+mode)
	var motion: Dictionary=main.motion_snapshot()
	var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2(-1,-1),"pickaxe",float(motion.phase),47,0,true)
	if not _need(pose.get("valid",false),"Literal NW static pose prepares without fitting/fallback:"+label+":"+mode+":"+str(main.nw_static_error)): return
	var source_frame: int=2 if mode=="current_k2" else 3
	_check(int(pose.sample.frame)==source_frame,"Displayed sourceframe is separate from logicalK2:"+mode)
	_check(not pose.sample.tool.visible or (pose.prepared.primary_error<=2.0 and (not pose.sample.sockets.secondary_active or pose.prepared.secondary_error<=2.0)),"Only visible active rigid grips require the unchanged2px tolerance")
	var original: Dictionary=profile.directions.up_left.clip.frames[source_frame]
	_check(pose.sample.layers.size()==original.layers.size(),"Literal NW source layer count remains unchanged")
	for index: int in range(original.layers.size()):
		var actual: Dictionary=pose.sample.layers[index];var authored: Dictionary=original.layers[index]
		_check(actual.path==authored.path and actual.rect==Rect2(float(authored.rect[0]),float(authored.rect[1]),float(authored.rect[2]),float(authored.rect[3])) and actual.depth==int(authored.depth),"Original exact body region/depth is displayed without profile edits")
	_check(pose.sample.sockets.primary_hand==_v(original.sockets.primary_hand) and pose.sample.sockets.secondary_hand==_v(original.sockets.secondary_hand) and pose.sample.sockets.secondary_active==original.sockets.secondary_active and pose.sample.tool.origin==_v(original.tool.origin) and pose.sample.tool.rotation==float(original.tool.rotation) and pose.sample.tool.view_id==original.tool.view_id and pose.sample.tool.depth==int(original.tool.depth) and pose.sample.tool.visible==original.tool.visible,"All displayed rig metadata remains literal originalK2/K3")
	_check(pose.equipment==Semantic.decode_equipment(profile.equipment.starter[str(original.tool.view_id)]),"Original starter tool pixels, grips, segments and geometry remain literal")
	if source_frame==3: _check(pose.sample.sockets.primary_hand==Vector2(22,30) and not pose.sample.sockets.secondary_active and pose.sample.tool.origin==Vector2(22,30) and absf(float(pose.sample.tool.rotation)-deg_to_rad(-50))<0.000000000001,"OldK3 uses its actual palm22,30 and authored inactive secondary/negative50degree rig")
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var partition: Dictionary=main.semantic_mining_layers(motion)
	var command_bounds: Array=_command_bounds(pose.prepared.commands,transform)
	var finite_bounds: bool=command_bounds.size()==4
	for value: Variant in command_bounds:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)): finite_bounds=false
	if finite_bounds: finite_bounds=float(command_bounds[2])>0 and float(command_bounds[3])>0
	if not _need(finite_bounds,"Actual renderer command bounds are finite and have positive extent"): return
	var presentation: Dictionary=_nw_presentation(surface,resource)
	if not _need(presentation.get("valid",false),"Actual mineral draw/reservation bindings remain available:"+label): return
	main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Actual static GPU viewport retains focus")
	_check(_static_state(resource)==frozen,"Rendering advances no captured gameplay/effect/camera value:"+label+":"+mode)
	_check(main.semantic_render_errors.is_empty(),"Actual Main renderer reports no missing or invalid selected semantic pose")
	var image: Image=root.get_texture().get_image()
	if not _need(image!=null and not image.is_empty() and image.get_size()==Vector2i(960,540),"Read original whole960x540 static GPU viewport"): return
	if not _need(image.get_format()==Image.FORMAT_RGBA8,"Original GPU readback is actual RGBA8(5), never reinterpreted RGB"): return
	var before_hash: String=_pixel_sha(image.get_data())
	var path: String=output_root+"/"+label+"_"+mode+".png"
	if not _need(image.save_png(path)==OK,"Save original static NW readback PNG"): return
	var decoded:=Image.new()
	var decoded_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	_check(decoded_ok and decoded.get_size()==Vector2i(960,540),"Decode whole original static NW PNG")
	var decoded_hash:=""
	if decoded_ok: decoded.convert(image.get_format());decoded_hash=_pixel_sha(decoded.get_data())
	_check(decoded_hash==before_hash,"Whole savedPNG pixels equal immutable preencoder readback")
	var source_regions: Array=[]
	for layer: Dictionary in pose.sample.layers:
		source_regions.append({"path":layer.path,"source_sha256":FileAccess.get_sha256(str(layer.path)),"rect":_rect_values(layer.rect),"depth":layer.depth,"body_region_hygiene":body_regions.up_left[source_frame]})
	frames.append({"sequence_index":frames.size(),"case":label,"mode":mode,"direction":"up_left","tier":"starter","tier_index":0,"rate":60,"logical_key":2,"logical_nominal_seconds":0.15,"logical_raw_phase":motion.phase,"logical_tool_elapsed":main.tool_timeline_elapsed(),"logical_contact_seconds":main.tool_timeline_contact(),"logical_motion":_serial(motion),"displayed_source_frame":source_frame,"displayed_source_phase":float(motion.phase) if mode=="current_k2" else 0.6,"source_regions":source_regions,"source_rig":_serial(pose.sample),"equipment":_serial(pose.equipment),"prepared":_serial(pose.prepared),"commands":_serial(pose.prepared.commands),"command_bounds_screen":_command_bounds(pose.prepared.commands,transform),"working_edge_world":_xy(pose.prepared.working_edge),"contact_expected_world":_xy(pose.prepared.contact_expected),"mineral_presentation":presentation,"actual_draw_rect":presentation.draw_rect,"reservation_world":presentation.reservation_world,"mineral_pose":_serial(main.tile_resource_pose(resource)),"mineral_profile_path":surface.profile_path,"presentation_mode":surface.mode,"selection":_serial(main.mining_target_cell_snapshot()),"frozen_intent":_serial(main.active_work_intent),"active_contact":_serial(main.active_mining_contact),"contact_marks":_serial(main.contact_marks),"actual_feet":_xy(main.hero),"screen_feet":_xy(transform*Vector2(main.hero)),"camera_position":_xy(main.camera.position),"canvas_transform":_serial(transform),"cell":[cell.x,cell.y],"world_partition_split":partition.get("split",false),"partition_behind_count":partition.get("behind",[]).size(),"partition_foreground_count":partition.get("foreground",[]).size(),"target_sort_y":main.mineral_sort_position(resource).y,"hp":resource.hp,"energy":game.energy,"state_unchanged":_static_state(resource)==frozen,"png_size":[960,540],"path":path,"png_sha256":FileAccess.get_sha256(path),"readback_format":image.get_format(),"readback_pixel_sha256":before_hash,"png_decoded_pixel_sha256":decoded_hash,"window_focused":DisplayServer.window_is_focused()})

func _finish_static() -> void:
	if driver!=null:
		for message: String in driver.failures: _check(false,"Input:"+message)
	_check(cases.size()==11 and frames.size()==22,"Exactly11 real NW surfaces and22 static comparisons; no trajectory/cycle capture")
	var modes: Dictionary={}
	for frame: Dictionary in frames: modes[frame.mode]=int(modes.get(frame.mode,0))+1
	_check(modes.get("current_k2",0)==11 and modes.get("literal_old_k3",0)==11,"Eleven currentK2 and eleven literaloldK3 controls")
	var after: Dictionary=_hashes()
	_check(not static_sources_before.is_empty() and static_sources_before==after,"Original family/minerals/tools/runtime/project and test sources remain frozen")
	var production_status: Dictionary={}
	if is_instance_valid(main): production_status=main.mining_family_production_snapshot()
	var input_count: int=driver.event_count if driver!=null else 0
	var updates: int=driver.frame_count if driver!=null else 0
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary={"released":true,"not_instantiated":true}
	if is_instance_valid(main):
		if main.is_inside_tree(): teardown=await Shutdown.shutdown(self,main)
		else: main.free()
	main=null
	_check(teardown.get("released",false),"Release only the isolated static Main/audio session")
	if is_instance_valid(game): game.save_override=prior_save_override
	var cleanup: Dictionary={"owned_slot":directory,"removed":false,"unexpected_files":[]}
	if not directory.is_empty() and directory.begins_with("user://nw_contact_static_%d_"%OS.get_process_id()) and DirAccess.dir_exists_absolute(directory):
		for filename: String in DirAccess.get_files_at(directory):
			if filename in ["state.json","state.json.bak","state.json.tmp","preferences.cfg"]: _check(DirAccess.remove_absolute(directory+"/"+filename)==OK,"Remove own review file:"+filename)
			else: cleanup.unexpected_files.append(filename)
		if cleanup.unexpected_files.is_empty() and DirAccess.get_directories_at(directory).is_empty(): cleanup.removed=DirAccess.remove_absolute(directory)==OK
		_check(cleanup.removed,"Remove own newly created slot without recursive/unrelated deletion")
	var report: Dictionary={"schema_version":1,"scope":"22 STATIC GPU960x540 original viewport comparisons in11 natural-approach NW arenas: four real registered small minerals, four native approved normalkit_v1 minerals and real stone2x2/2x1/1x2take02. Starter60 only. At raw150ms/logicalK2 the Driver and UI walltime processor stop; currentK2 and literaloldK3 visual controls share identical actor/camera/HP/energy/intent/target/contact effect. Contact remains140ms and duration475ms. The approvedee1 complete five-distinct-body family is configured unchanged. No clip start_phase/event/clock is changed; displayed sourceframe/phase is recorded separately. This is not a trajectory/cycle candidate, newK3, art approval or publication.","bootstrap_failed":bootstrap_failed,"family_id":profile.get("family_id",""),"profile_path":NW_FAMILY,"original_family_sha256":NW_FAMILY_SHA,"proposal_path":NW_PLAN,"proposal_sha256":NW_PLAN_SHA,"body_regions":body_regions,"surfaces":_serial(nw_surfaces),"cases":cases,"frames":frames,"mode_counts":modes,"checks":checks,"failures":failures,"sources_before":static_sources_before,"sources_after":after,"hashes_stable":not static_sources_before.is_empty() and static_sources_before==after,"input_events":input_count,"updates":updates,"production_pointer_unchanged":production_status,"teardown":teardown,"cleanup":cleanup,"animation_cycle_approved":false,"normal_publication":false}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write static NW comparison report")
	print("%s: %d static preflight checks; %d cases; %d PNGs; %d failures; NO CYCLE/PUBLICATION"%["PASS_STATIC_NW_PREFLIGHT" if failures.is_empty() else "FAIL",checks,cases.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
