extends "res://tests/test_mining_east_pilot_flow.gd"
## Main renderer consumer, reusing the flow's declared arena and natural input
## approach. Every saved frame is the actual whole viewport, never a collage.
const ReviewSource=preload("res://tests/mining_east_review_source.gd")
const MineralGeometry=preload("res://scripts/resource_geometry.gd")
const KitCatalog=preload("res://scripts/production_kit_catalog.gd")
var frame_records: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var frame_number:=0
var renderer_cases:=0
var ore_branch_coverage: Dictionary={"split":0,"nosplit":0}
var ore_target_relation_coverage: Dictionary={"target_y_greater":0,"target_y_not_greater":0}

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/mining_east_review_source.gd","res://tests/capture_mining_east_pilot.gd","res://tests/playtest_mining_east_pilot.gd","res://tools/review-mining-east.ps1"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in ["res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd",KitCatalog.PATH]: result[path]=FileAccess.get_sha256(path)
	var stone: Dictionary=KitCatalog.mineral_result("stone")
	if stone.success:
		result[str(stone.path)]=FileAccess.get_sha256(str(stone.path))
		result[str(stone.definition.path)]=FileAccess.get_sha256(str(stone.definition.path))
	return result

func _run() -> void:
	output_root="res://test-results/mining_east_pilot_capture"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--pilot-profile="): profile_path=argument.trim_prefix("--pilot-profile=")
	if DisplayServer.get_name()=="headless": push_error("Actual viewport capture requires a renderer");quit(1);return
	var read: Dictionary=ReviewSource.read(profile_path)
	if not read.valid: push_error("Visual review refused: "+str(read.reason_code));quit(1);return
	profile=read.profile
	var before: Dictionary=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_east_capture_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Capture starts through isolated real title input")
	_check(await driver.activate_button("Abrir a porta"),"Capture finishes prologue through normal keyboard input")
	main.music.set_volume(0)
	var configured: Dictionary=main.configure_mining_east_pilot(profile)
	_check(configured.valid,"Validate real source profile with Main: "+str(configured.reason_code))
	if configured.valid:
		DisplayServer.window_move_to_foreground();await driver.settle(8)
		for rate: int in [30,60,144]:
			var initial_offset: float=0.25 if rate==30 else 0.47 if rate==60 else 0.75
			await _capture_case(rate,initial_offset,false)
			await _capture_case(rate,initial_offset,true)
			await _capture_case(rate,-4.0,true)
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var after: Dictionary=_hashes()
	_check(before==after,"Capture preserves source code, profile, rasters and user configuration bytes")
	_check(renderer_cases==9 and contacts.size()==18,"Nine real-renderer cases contain two full cycles and one contact token each")
	_check(int(ore_branch_coverage.split)>0 and int(ore_branch_coverage.nosplit)>0,"Actual Main semantic_mining_layers covers split and nosplit during ore gestures")
	_check(int(ore_target_relation_coverage.target_y_greater)>0 and int(ore_target_relation_coverage.target_y_not_greater)>0,"Ore arenas actually straddle the target sort plane, independently of pose depth")
	var report: Dictionary={"checks":checks,"failures":failures,"profile_path":profile_path,"pilot_id":profile.get("pilot_id",""),"cases":observations,"frames":frame_records,"contacts":contacts,"sources_before":before,"sources_after":after,"hashes_stable":before==after,
		"nominal":{"duration_seconds":0.475,"contact_seconds":0.14,"key_starts_seconds":Pilot.KEY_STARTS,"key_durations_seconds":Pilot.KEY_DURATIONS,"body_height":47,"reference_height":56},"ore_branch_coverage":ore_branch_coverage,"ore_target_relation_coverage":ore_target_relation_coverage,
		"scope":"Actual Main whole-viewport PNG sequence. Nine cases: empty/natural east first-footprint approach at30/60/144Hz with initial pixel offsets.25/.47/.75, plus one ore case per rate with literal initial offset[-4,-4]pixels, two gestures each with idle before/between/after. Offsets are pixels added to spawn center, never fractions of a32px tile. Split/nosplit and target sort relations are measured from actual Main semantic_mining_layers and resource metadata; names do not imply coverage. Simulation sampling rates and per-frame wall timestamps are separate; PNG writing can slow real time. Nominal contact140ms may first appear in the following sampled update. Numeric grip errors do not certify anatomical palm coverage, weight or fluency. Read the sequence continuously at each case's simulation rate; human art QA remains required. No computed hit origin, no actor/facing writes after declared initial spawn, no source-dependent world offset, no catalog publication or export."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release renderer scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write actual renderer timeline")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d real renderer checks; %d cases; %d frames; %d contact events; %d failures; visual acceptance still requires review"%["PASS" if failures.is_empty() else "FAIL",checks,renderer_cases,frame_records.size(),contacts.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _capture_case(rate: int, initial_offset_pixels: float, ore: bool) -> void:
	var label: String="%s_%dhz%s"%["ore" if ore else "empty",rate,"_offset_minus4" if initial_offset_pixels==-4.0 else ""]
	var failures_before: int=failures.size()
	var coverage_before: Dictionary=ore_branch_coverage.duplicate()
	var resource: Dictionary=await _arena(rate,initial_offset_pixels,ore,"capture_"+label)
	var feet: Vector2=main.hero
	var facing: Vector2=main.facing
	var selected_cell:=Grid.cell_at(feet)+Vector2i.RIGHT
	_check(Intent.heading(facing)==Vector2.RIGHT and (selected_cell==ORE_CELL if ore else selected_cell!=ORE_CELL),"Captured approach uses the actual signed-neighbour cell: "+label)
	var case_start: float=driver.simulated_seconds
	var folder: String=output_root+"/"+label
	DirAccess.make_dir_recursive_absolute(folder)
	var sequence_index:=0
	sequence_index=await _idle_frames(resource,label,folder,sequence_index,rate,"idle_before",case_start)
	for cycle: int in range(2):
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_east_pilot!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.14,"Renderer action captures475/140 before first displayed frame: "+label)
		if main.active_mining_east_pilot==null: break
		var capture_start: float=driver.simulated_seconds
		var event_count:=0
		var seen: Array[int]=[]
		var initial_frame: Dictionary=await _frame(resource,label,folder,sequence_index,rate,"action",cycle,case_start,capture_start,0);sequence_index+=1
		if int(initial_frame.get("key_index",-1))>=0: seen.append(int(initial_frame.key_index))
		for index: int in range(100):
			var pending_before: bool=not main.pending_tool_action.is_empty()
			driver.step()
			var action_elapsed: float=driver.simulated_seconds-capture_start
			if pending_before and main.pending_tool_action.is_empty():
				event_count+=1
				contacts.append({"case":label,"cycle":cycle,"nominal_contact_seconds":0.14,"observed_update_seconds":action_elapsed,"rate":rate,"selected_cell":[selected_cell.x,selected_cell.y],"hp_after":resource.hp,"energy_after":game.energy,"frame_sequence_index":sequence_index})
			_check(main.hero==feet and main.facing==facing,"Actual renderer gesture preserves walked feet and heading: "+label)
			# The idle loop captures this exact endpoint once. Avoid duplicating a
			# timestamp and stretching a stitched constant-rate PNG sequence.
			if main.tool_action_timer<=0: break
			var record: Dictionary=await _frame(resource,label,folder,sequence_index,rate,"action",cycle,case_start,capture_start,index+1)
			sequence_index+=1
			if int(record.get("key_index",-1))>=0 and int(record.key_index) not in seen: seen.append(int(record.key_index))
		_check(event_count==1 and main.active_mining_east_pilot==null,"Each displayed gesture consumes one cell token and returns from capture: "+label)
		_check(resource.hp==(3-cycle-1 if ore else 3) and game.energy==(100.0-4.0*float(cycle+1) if ore else 100.0),"Two natural gestures never duplicate damage/cost: "+label)
		_check(seen==[0,1,2,3,4],"Sampled sequence includes all five keys in order: "+label)
		sequence_index=await _idle_frames(resource,label,folder,sequence_index,rate,"idle_between" if cycle==0 else "idle_after",case_start)
	_check(main.motion_snapshot().state=="idle" and main.hero==feet,"Full sequence ends in idle at unchanged actual feet: "+label)
	observations.append({"case":label,"rate":rate,"initial_offset_pixels":[initial_offset_pixels,initial_offset_pixels],"actual_feet":_xy(feet),"actual_heading":_xy(facing),"selected_cell":[selected_cell.x,selected_cell.y],"frame_directory":folder,"frame_count":sequence_index,"cycles":2,"duration_simulation_seconds":driver.simulated_seconds-case_start,"observed_ore_partition_frames":{"split":int(ore_branch_coverage.split)-int(coverage_before.split),"nosplit":int(ore_branch_coverage.nosplit)-int(coverage_before.nosplit)},"passed":failures_before==failures.size()})
	renderer_cases+=1

func _idle_frames(resource: Dictionary, label: String, folder: String, sequence_index: int, rate: int, stage: String, case_start: float) -> int:
	# Keep the inter-cycle idle shorter than the ordinary0.7s energy-rest window,
	# so the second contact has an unambiguous cost independent of regeneration.
	var idle_seconds: float=0.1 if stage=="idle_between" else 0.2
	for index: int in range(ceili(idle_seconds*float(rate))):
		await _frame(resource,label,folder,sequence_index,rate,stage,-1,case_start,-1.0)
		sequence_index+=1;driver.step()
	return sequence_index

func _frame(resource: Dictionary, label: String, folder: String, sequence_index: int, rate: int, stage: String, cycle: int, case_start: float, action_start: float, action_step_index: int=-1) -> Dictionary:
	# Refresh HUD/occlusion at zero delta; the raw action clock stays unchanged.
	main._process(0.0);main.queue_redraw();main.world.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Renderer retains focus: "+label)
	var snapshot: Dictionary=main.motion_snapshot()
	var record: Dictionary={"case":label,"sequence_index":sequence_index,"global_frame_index":frame_number,"rate":rate,"stage":stage,"cycle":cycle,"simulation_seconds":driver.simulated_seconds-case_start,"action_update_seconds":driver.simulated_seconds-action_start if action_start>=0 else -1.0,"wall_tick_usec":Time.get_ticks_usec(),"state":str(snapshot.state),"raw_phase":float(snapshot.phase),"key_index":-1,"actual_feet":_xy(main.hero),"camera_position":_xy(main.camera.position),"viewport_size":[root.size.x,root.size.y],"hp":resource.hp,"energy":game.energy,"pending_cell_event":not main.pending_tool_action.is_empty()}
	var canvas_transform: Transform2D=main.get_global_transform_with_canvas()
	record.canvas_transform=[canvas_transform.x.x,canvas_transform.x.y,canvas_transform.y.x,canvas_transform.y.y,canvas_transform.origin.x,canvas_transform.origin.y]
	record.screen_feet=_xy(canvas_transform*Vector2(main.hero))
	var ore_in_world: bool=main.world.resources.has(resource)
	var target_sort_y: float=MineralGeometry.sort_position(resource).y
	var partition: Dictionary=main.semantic_mining_layers(snapshot)
	var split: bool=bool(partition.get("split",false))
	record.ore_in_world=ore_in_world
	record.target_sort_y=target_sort_y if ore_in_world else null
	record.target_y_greater_than_hero=target_sort_y>float(main.hero.y) if ore_in_world else null
	record.semantic_mining_layers_available=not partition.is_empty()
	record.world_partition_split=split
	record.partition_behind_command_count=partition.get("behind",[]).size()
	record.partition_foreground_command_count=partition.get("foreground",[]).size()
	if main.active_mining_east_pilot!=null:
		if ore_in_world:
			ore_branch_coverage["split" if split else "nosplit"]+=1
			ore_target_relation_coverage["target_y_greater" if target_sort_y>float(main.hero.y) else "target_y_not_greater"]+=1
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",float(snapshot.phase),47,int(snapshot.equipment_tier),true)
		_check(pose.get("valid",false),"Actual Main resolves complete captured pose before PNG: "+label)
		if pose.get("valid",false):
			record.key_index=int(pose.sample.frame)
			record.primary_grip_error=float(pose.prepared.primary_error)
			record.secondary_grip_error=float(pose.prepared.secondary_error)
			record.secondary_hand_active=bool(pose.sample.sockets.secondary_active)
			record.working_edge=_xy(pose.prepared.working_edge)
			record.tool_origin_native=_xy(pose.sample.tool.origin)
			record.tool_rotation=float(pose.sample.tool.rotation)
			record.body_sources=[]
			for layer: Dictionary in pose.sample.layers: record.body_sources.append(str(layer.path))
			record.equipment_source=str(pose.equipment.path)
			record.body_destinations=[]
			for command: Dictionary in pose.prepared.commands:
				if command.kind!="body": continue
				var destination: Rect2=command.destination
				record.body_destinations.append({"path":command.path,"depth":command.depth,"world_rectangle":[destination.position.x,destination.position.y,destination.size.x,destination.size.y]})
			# Independent oracle: integer update index/rate, not the production
			# selector or duration-timer's own floating-point subtraction.
			var nominal_sample: float=float(action_step_index)/float(rate)
			var expected_key: int=0 if nominal_sample<0.100 else 1 if nominal_sample<0.140 else 2 if nominal_sample<0.180 else 3 if nominal_sample<0.400 else 4
			record.action_step_index=action_step_index
			record.nominal_sample_seconds=nominal_sample
			record.expected_key_from_independent_time=expected_key
			_check(action_step_index>=0 and int(record.key_index)==expected_key,"Rendered key matches independent integer-step nominal clock: "+label)
			_check(main.pending_tool_action.is_empty()==(nominal_sample>=0.140),"Cell event matches independent140ms crossing: "+label)
	var path: String=folder+"/frame_%05d.png"%sequence_index
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.save_png(path)==OK,"Write actual whole-viewport frame: "+label)
	record.path=path
	frame_records.append(record);frame_number+=1
	return record
