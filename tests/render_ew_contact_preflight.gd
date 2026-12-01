extends "res://tests/test_large_stone_2x2_flow.gd"
## 30 STATIC GPU COMPARISONS / 12 ARENAS. Not an animation/cycle candidate.
## Original five distinct body frames, source PNGs and profile stay untouched.
## Only test Main.semantic_action_pose changes the displayed source pose.
const STATIC_MAIN:="res://tests/fixtures/ew_contact_static_main.gd"
const ORIGINAL_FAMILY:="res://assets/art/action_v6/mining_tile_contact01/profile_pending02.json"
const ORIGINAL_FAMILY_SHA:="a07158b4d2f99616b7927813706bf73de323761fd7fb76954c3c311a55594241"
const PROPOSAL:="res://docs/evidence/e1_tile_alignment_20261022/design_stone2x2_contact_diagnosis01/gesture_proposal02.json"
const MINERAL_PROFILES: Array[String]=[
	"res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json",
	"res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json",
	"res://assets/art/tile_resources_v1/small_family02/iron/take01/variant_pending01.json",
	"res://assets/art/tile_resources_v1/small_family02/crystal/take02/variant_pending02.json",
	"res://assets/art/tile_resources_v1/large_family01/stone_2x2/take02/variant_pending02.json",
]
var proposal: Dictionary={}
var mineral_definitions: Array[Dictionary]=[]
var static_sources_before: Dictionary={}
var bootstrap_failed:=false
var prior_save_override:=""

func _need(ok: bool,message: String) -> bool:
	_check(ok,message);return ok

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/render_ew_contact_preflight.gd",STATIC_MAIN,PROPOSAL,"res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/dungeon_persistence.gd"]: result[path]=FileAccess.get_sha256(path)
	for index: int in range(mineral_definitions.size()):
		result[MINERAL_PROFILES[index]]=FileAccess.get_sha256(MINERAL_PROFILES[index])
		var path: String=mineral_definitions[index].path
		result[path]=FileAccess.get_sha256(path)
	for pose: Dictionary in proposal.get("poses",[]):
		for witness: Dictionary in pose.get("palm_witnesses",[]):
			var path: String="res://"+str(witness.observed_source).trim_prefix("res://")
			result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	profile_path=ORIGINAL_FAMILY;capture=true
	output_root="res://test-results/ew_contact_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture": continue # Always GPU/static; never a synthetic mode.
		elif argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		elif argument.begins_with("--family-profile=") and argument.trim_prefix("--family-profile=")==ORIGINAL_FAMILY: continue
		else: push_error("Only --evidence-root and the literal original --family-profile are supported");quit(1);return
	if DisplayServer.get_name()=="headless": push_error("Static E/W comparison requires actual GPU960x540 readbacks");quit(1);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a NEW project test-results directory");quit(1);return
	if not _load_static_sources(): await _finish_static();return
	static_sources_before=_hashes()
	if not _need(DirAccess.make_dir_recursive_absolute(output_root)==OK,"Create the new static output before any PNG write"): await _finish_static();return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node_or_null("Game")
	if not _need(game!=null,"Game autoload exists before loading the Main subclass"): bootstrap_failed=true;await _finish_static();return
	# Do NOT preload a Main subclass from the entry script: Game is not ready
	# during its compilation. The separate fixture is loaded only at this point.
	var fixture_script: Script=load(STATIC_MAIN)
	if not _need(fixture_script!=null and fixture_script.can_instantiate(),"Dynamically load the visual-only Main fixture"): bootstrap_failed=true;await _finish_static();return
	var candidate: Variant=fixture_script.new()
	if not _need(candidate is Node2D,"Main fixture instantiates as Node2D"): bootstrap_failed=true;await _finish_static();return
	main=candidate;main.name="Lunavale"
	directory="user://ew_contact_static_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	prior_save_override=str(game.save_override)
	if not _need(not DirAccess.dir_exists_absolute(directory) and DirAccess.make_dir_recursive_absolute(directory)==OK,"Create a newly owned isolated review slot"): bootstrap_failed=true;await _finish_static();return
	game.save_override=directory+"/state.json"
	root.add_child(main);main.set_process(false)
	if not _need(main.ui!=null and main.world!=null and main.music!=null,"Main initializes UI/world/audio before Driver"): bootstrap_failed=true;await _finish_static();return
	driver=Driver.new(main)
	if not _need(await driver.activate_button("Nova história"),"Start isolated story through real title input") or not _need(await driver.activate_button("Abrir a porta"),"Finish prologue through real input"): bootstrap_failed=true;await _finish_static();return
	main.music.set_volume(0)
	var family_ready: Dictionary=main.configure_mining_family_review(profile)
	var minerals_ready: Dictionary=main.configure_tile_resource_review(mineral_definitions)
	if not _need(family_ready.get("valid",false),"Unchanged complete original family configures:"+str(family_ready.get("reason_code",""))) or not _need(minerals_ready.get("valid",false),"Five literal real mineral variants configure:"+str(minerals_ready.get("reason_code",""))): await _finish_static();return
	_check(main.mining_family_review_snapshot()==profile,"No duplicate K3 or modified clip/profile is installed")
	DisplayServer.window_move_to_foreground();await driver.settle(8)
	for index: int in range(4):
		for direction: String in ["right","left"]: await _static_case(index,direction,"single")
	for direction: String in ["right","left"]:
		for row: String in ["top","bottom"]: await _static_case(4,direction,row)
	await _finish_static()

func _load_static_sources() -> bool:
	if not _need(FileAccess.get_sha256(profile_path)==ORIGINAL_FAMILY_SHA,"Original a071 family profile remains byte-exact"): return false
	var read: Dictionary=Source.read(profile_path)
	if not _need(read.get("valid",false),"Unmodified source hygiene requires five distinct real RGBA body regions per direction:"+str(read.get("reason_code",""))): return false
	profile=read.profile;body_regions=read.body_regions
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROPOSAL))
	if not _need(parsed is Dictionary,"Read the explicit authored proposal02"): return false
	proposal=parsed
	if not _need(proposal.get("schema")=="authored_reusable_contact_preflight_proposal_v2" and proposal.get("body_profile",{}).get("path")==ORIGINAL_FAMILY and proposal.body_profile.get("sha256")==ORIGINAL_FAMILY_SHA and proposal.get("minimum_cases")==12 and proposal.get("static_real_GPU_matrix",[]).size()==12,"Proposal is the explicit12-case preflight for the frozen family"): return false
	for pose: Dictionary in proposal.get("poses",[]):
		for witness: Dictionary in pose.get("palm_witnesses",[]):
			var path: String="res://"+str(witness.observed_source).trim_prefix("res://")
			if not _need(FileAccess.file_exists(path) and FileAccess.get_sha256(path)==str(pose.get("raw_source_sha256","")),"Observed original K3 palm source is frozen:"+path): return false
	for index: int in range(MINERAL_PROFILES.size()):
		var path: String=MINERAL_PROFILES[index]
		var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _need(raw is Dictionary,"Read existing real mineral variant:"+path): return false
		var expected_kind: String=["stone","copper","iron","crystal","stone"][index]
		var expected_size: Array=[2,2] if index==4 else [1,1]
		var actual_size: Variant=raw.get("tile_size")
		var size_matches: bool=actual_size is Array and actual_size.size()==2
		if size_matches:
			for component: int in range(2):
				if typeof(actual_size[component]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(actual_size[component])) or float(actual_size[component])!=float(expected_size[component]): size_matches=false
		if not _need(raw.get("fixture") is bool and not raw.fixture and raw.get("kind")==expected_kind and size_matches and raw.get("path") is String,"Explicit real kind/size is declared without fallback:"+path): return false
		var source: String=raw.path
		if not _need(source.begins_with("res://assets/art/") and ".." not in source and "/.test-fixtures/" not in source and "synthetic" not in source.to_lower() and FileAccess.file_exists(source) and FileAccess.get_sha256(source)==str(raw.get("source_sha256","")),"Real original PNG/hash is available:"+source): return false
		mineral_definitions.append(raw)
	return mineral_definitions.size()==5

func _static_case(index: int,direction: String,row_name: String) -> void:
	var definition: Dictionary=mineral_definitions[index]
	var size:=Vector2i(2,2) if index==4 else Vector2i.ONE
	var step:=Vector2i.RIGHT if direction=="right" else Vector2i.LEFT
	var cell:=BIG_ORIGIN+Vector2i(0 if direction=="right" else size.x-1,1 if row_name=="bottom" else 0)
	var label: String="%s_%dx%d_%s_%s"%[definition.kind,size.x,size.y,direction,row_name]
	var failure_start: int=failures.size()
	driver.release_all();main.ui.close();main.ui.set_process(true);game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.ew_static_mode="old_k2"
	var spawn: Vector2=Grid.center(cell-step*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false);_clear_entities();game.energy=100;game.action_rest=30
	var resource: Dictionary={"id":"study:ew_static:"+label,"kind":definition.kind,"tile_origin":BIG_ORIGIN,"tile_size":size,"pos":Vector2(BIG_ORIGIN)*32.0+Vector2(size)*16.0,"hp":20}
	main.world.resources.assign([resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	_check(main.hero==spawn,"Declared initial spawn is not relocated:"+label)
	await driver.tap_key(KEY_4)
	if not await _approach2(cell,step,false): return
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var family_before: Dictionary=main.mining_family_review_snapshot()
	await driver.tap_key(KEY_SPACE)
	if not _need(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.14,"Real Space captures unchanged475/140 E/W action:"+label): return
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(intent.get("cell")==cell and intent.get("origin")==feet and main.pending_tool_action.get("strength")==1,"Frozen real input owns the declared cell/origin/strength:"+label)
	for tick: int in range(1,10):
		driver.step()
		_check(main.hero==feet and main.facing==facing and main.active_work_intent==intent,"Nine real60Hz updates preserve actual input intent:"+label)
		_check(resource.hp==(19 if tick>=9 else 20) and game.energy==(96.0 if tick>=9 else 100.0) and main.pending_tool_action.is_empty()==(tick>=9),"Literal140ms event occurs once at the sampled150ms instant:"+label)
	var motion: Dictionary=main.motion_snapshot()
	var direct: Dictionary=main.semantic_action_pose("hero",feet,Vector2(step),"pickaxe",float(motion.phase),47,0,true)
	if not _need(direct.get("valid",false) and int(direct.sample.frame)==2 and main.contact_marks.size()==1,"Freeze actualK2 with one real contact marker:"+label): return
	# No Driver.step or Main._process call occurs between these controls. Freeze
	# only the UI's walltime toast processor too; no gameplay value is rewritten.
	main.ui.set_process(false)
	var frozen: Dictionary=_static_state(resource)
	var control_modes: Array[String]=["old_k2","literal_k3"]
	if direction=="right": control_modes.append("east90")
	var frame_start: int=frames.size()
	for mode: String in control_modes: await _static_capture(label,direction,mode,resource,cell,frozen)
	_check(main.mining_family_review_snapshot()==family_before and family_before==profile,"All controls retain the five distinct original family frames:"+label)
	_check(_static_state(resource)==frozen,"No state/camera/HP/energy/intent/effect advances between controls:"+label)
	cases.append({"id":label,"direction":direction,"kind":definition.kind,"tile_size":[size.x,size.y],"cell":[cell.x,cell.y],"declared_spawn":_xy(spawn),"actual_feet":_xy(feet),"logical_seconds":0.15,"logical_key":2,"controls":control_modes,"frame_indices":[frame_start,frames.size()-1],"frozen_state":_serial(frozen),"mineral_profile":MINERAL_PROFILES[index],"mineral_pose":_serial(main.tile_resource_pose(resource)),"passed":failure_start==failures.size()})

func _static_state(resource: Dictionary) -> Dictionary:
	return {"hero":main.hero,"facing":main.facing,"camera_position":main.camera.position,"canvas_transform":main.get_global_transform_with_canvas(),"resource":resource.duplicate(true),"resources":main.world.resources.duplicate(true),"energy":game.energy,"minutes":game.minutes,"action_rest":game.action_rest,"tool_timer":main.tool_action_timer,"attack_timer":main.attack_timer,"elapsed":main.elapsed,"motion":main.motion_snapshot().duplicate(true),"intent":main.active_work_intent.duplicate(true),"pending":main.pending_tool_action.duplicate(true),"contact":main.active_mining_contact.duplicate(true),"contact_marks":main.contact_marks.duplicate(true),"particles":main.particles.duplicate(true),"selection":main.mining_target_cell_snapshot(),"simulation_seconds":driver.simulated_seconds,"updates":driver.frame_count,"input_events":driver.event_count,"toast_timer":main.ui.toast_timer}

func _static_capture(label: String,direction: String,mode: String,resource: Dictionary,cell: Vector2i,frozen: Dictionary) -> void:
	main.ew_static_mode=mode
	_check(_static_state(resource)==frozen,"Visual override has no state mutation before rendering:"+label+":"+mode)
	var motion: Dictionary=main.motion_snapshot()
	var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT if direction=="right" else Vector2.LEFT,"pickaxe",float(motion.phase),47,0,true)
	if not _need(pose.get("valid",false),"Static pose prepares without fitted grip/fallback:"+label+":"+mode+":"+str(main.ew_static_error)): return
	var expected_frame: int=2 if mode=="old_k2" else 3
	_check(int(pose.sample.frame)==expected_frame,"LogicalK2 display identifies the literal source frame separately:"+mode)
	_check(pose.prepared.primary_error<=2.0 and (not pose.sample.sockets.secondary_active or pose.prepared.secondary_error<=2.0),"Visible active rigid grips satisfy unchanged2px tolerance")
	var original: Dictionary=profile.directions[direction].clip.frames[expected_frame]
	for layer_index: int in range(original.layers.size()):
		var actual: Dictionary=pose.sample.layers[layer_index];var authored: Dictionary=original.layers[layer_index]
		_check(actual.path==authored.path and actual.rect==Rect2(float(authored.rect[0]),float(authored.rect[1]),float(authored.rect[2]),float(authored.rect[3])) and actual.depth==int(authored.depth),"Displayed body is literal original source region; no duplicate frame/profile edit")
	if mode=="east90": _check(pose.sample.sockets.primary_hand==Vector2(36,40) and pose.sample.sockets.secondary_hand==Vector2(44,40) and pose.sample.tool.origin==Vector2(36,40) and pose.sample.tool.rotation==PI/2.0,"Only authored proposalE90 grip metadata replaces the literalK3 control")
	else: _check(pose.sample.sockets.primary_hand==_v(original.sockets.primary_hand) and pose.sample.sockets.secondary_hand==_v(original.sockets.secondary_hand) and pose.sample.tool.origin==_v(original.tool.origin) and pose.sample.tool.rotation==float(original.tool.rotation),"Control rig metadata remains literal originalK2/K3")
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var partition: Dictionary=main.semantic_mining_layers(motion)
	main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Actual static GPU viewport retains focus")
	_check(_static_state(resource)==frozen,"Rendering advances no captured gameplay/effect/camera value:"+label+":"+mode)
	var image: Image=root.get_texture().get_image()
	if not _need(image!=null and not image.is_empty() and image.get_size()==Vector2i(960,540),"Read original full960x540 static GPU viewport"): return
	var before_hash: String=_pixel_sha(image.get_data())
	var path: String=output_root+"/"+label+"_"+mode+".png"
	if not _need(image.save_png(path)==OK,"Save original static readback PNG"): return
	var decoded:=Image.new()
	var decoded_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	_check(decoded_ok and decoded.get_size()==Vector2i(960,540),"Decode whole original static PNG")
	var decoded_hash:=""
	if decoded_ok: decoded.convert(image.get_format());decoded_hash=_pixel_sha(decoded.get_data())
	_check(decoded_hash==before_hash,"Whole original PNG pixels equal the immutable preencoder image")
	var source_regions: Array=[]
	for layer: Dictionary in pose.sample.layers:
		var r: Rect2=layer.rect
		source_regions.append({"path":layer.path,"source_sha256":FileAccess.get_sha256(layer.path),"rect":_rect_values(r),"depth":layer.depth,"body_region_hygiene":body_regions[direction][expected_frame]})
	frames.append({"sequence_index":frames.size(),"case":label,"mode":mode,"logical_key":2,"logical_nominal_seconds":0.15,"logical_raw_phase":motion.phase,"displayed_source_frame":expected_frame,"displayed_source_phase":float(motion.phase) if mode=="old_k2" else 0.6,"source_regions":source_regions,"source_rig":_serial(pose.sample),"equipment":_serial(pose.equipment),"prepared":_serial(pose.prepared),"commands":_serial(pose.prepared.commands),"command_bounds_screen":_command_bounds(pose.prepared.commands,transform),"working_edge_world":_xy(pose.prepared.working_edge),"contact_expected_world":_xy(pose.prepared.contact_expected),"mineral_pose":_serial(main.tile_resource_pose(resource)),"selection":_serial(main.mining_target_cell_snapshot()),"frozen_intent":_serial(main.active_work_intent),"active_contact":_serial(main.active_mining_contact),"contact_marks":_serial(main.contact_marks),"actual_feet":_xy(main.hero),"screen_feet":_xy(transform*Vector2(main.hero)),"camera_position":_xy(main.camera.position),"canvas_transform":_serial(transform),"cell":[cell.x,cell.y],"world_partition_split":partition.get("split",false),"partition_behind_count":partition.get("behind",[]).size(),"partition_foreground_count":partition.get("foreground",[]).size(),"target_sort_y":main.mineral_sort_position(resource).y,"hp":resource.hp,"energy":game.energy,"state_unchanged":_static_state(resource)==frozen,"png_size":[960,540],"path":path,"png_sha256":FileAccess.get_sha256(path),"readback_format":image.get_format(),"readback_pixel_sha256":before_hash,"png_decoded_pixel_sha256":decoded_hash,"window_focused":DisplayServer.window_is_focused()})

func _pixel_sha(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()

func _serial(value: Variant) -> Variant:
	if value is Vector2 or value is Vector2i: return [value.x,value.y]
	if value is Rect2 or value is Rect2i: return [value.position.x,value.position.y,value.size.x,value.size.y]
	if value is Transform2D: return [value.x.x,value.x.y,value.y.x,value.y.y,value.origin.x,value.origin.y]
	if value is Dictionary:
		var result: Dictionary={}
		for key: Variant in value: result[str(key)]=_serial(value[key])
		return result
	if value is Array or value is PackedVector2Array:
		var result: Array=[]
		for entry: Variant in value: result.append(_serial(entry))
		return result
	return value

func _finish_static() -> void:
	if driver!=null:
		for message: String in driver.failures: _check(false,"Input:"+message)
	_check(cases.size()==12 and frames.size()==30,"Exactly12 real arenas and30 static comparisons; no trajectory/cycle capture")
	var modes: Dictionary={}
	for frame: Dictionary in frames: modes[frame.mode]=int(modes.get(frame.mode,0))+1
	_check(modes.get("old_k2",0)==12 and modes.get("literal_k3",0)==12 and modes.get("east90",0)==6,"Controls cover12oldK2,12literalK3 and6E90 images")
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
	if not directory.is_empty() and directory.begins_with("user://ew_contact_static_%d_"%OS.get_process_id()) and DirAccess.dir_exists_absolute(directory):
		for filename: String in DirAccess.get_files_at(directory):
			if filename in ["state.json","state.json.bak","state.json.tmp","preferences.cfg"]: _check(DirAccess.remove_absolute(directory+"/"+filename)==OK,"Remove owned review file:"+filename)
			else: cleanup.unexpected_files.append(filename)
		if cleanup.unexpected_files.is_empty() and DirAccess.get_directories_at(directory).is_empty(): cleanup.removed=DirAccess.remove_absolute(directory)==OK
		_check(cleanup.removed,"Remove newly owned review slot without recursive or unrelated deletion")
	var report: Dictionary={"schema_version":1,"scope":"Thirty STATIC GPU960x540 whole viewport comparisons in twelve natural-approach Main arenas: four real1x1 minerals E/W plus real stone2x2 E/W top/bottom. At150ms logicalK2 the Driver and UI walltime toast processor are frozen. OldK2, literal originalK3 and sixE90 visual-only overrides share identical actor/camera/HP/energy/intent/contact effect. Original a071 complete five-distinct-body family is configured unchanged. W candidate is only oldK3 literal. No K3 duplication/profile publication, new source art, trajectory/cadence/contact/cycle approval or newK3 is claimed.","bootstrap_failed":bootstrap_failed,"family_id":profile.get("family_id",""),"profile_path":profile_path,"original_family_sha256":ORIGINAL_FAMILY_SHA,"proposal_path":PROPOSAL,"mineral_profile_paths":MINERAL_PROFILES,"body_regions":body_regions,"cases":cases,"frames":frames,"mode_counts":modes,"checks":checks,"failures":failures,"sources_before":static_sources_before,"sources_after":after,"hashes_stable":not static_sources_before.is_empty() and static_sources_before==after,"input_events":input_count,"updates":updates,"production_pointer_unchanged":production_status,"teardown":teardown,"cleanup":cleanup,"animation_cycle_approved":false,"normal_publication":false}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write static comparison report")
	print("%s: %d static preflight checks; %d cases; %d PNGs; %d failures; NO CYCLE/PUBLICATION"%["PASS_STATIC_PREFLIGHT" if failures.is_empty() else "FAIL",checks,cases.size(),frames.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
