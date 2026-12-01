extends "res://tests/playtest_directional_human_main_v2.gd"
## Same focal cases; wait for stable focus before input and abort on any later focus loss.
const InputDriver=preload("res://tests/real_input_driver.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const VARIANT:="res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json"
const ORE_CELL:=Vector2i(25,21)
var output:=""
var output_created:=false
var driver: RefCounted
var checks:=0
var frames: Array[Dictionary]=[]
var cases: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var negative_routes: Array[Dictionary]=[]
var registered: Dictionary={}
var normal_stone: Dictionary={}
var capture_focus_lost:=false
var capture_focus_armed:=false

func _start() -> void:
	var options:=_read_options(["--evidence-root"])
	if options.is_empty(): return
	output=str(options["--evidence-root"])
	if not output.begins_with("res://test-results/") or output.trim_prefix("res://test-results/").is_empty() or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output) or FileAccess.file_exists(output): _refuse("Fresh bounded test-results output required; never overwrite.");return
	session_scope="Automatic focal Main calibration of one pinned starter direction. Declared forest spawn/arena, real input approach, normal/registered stone x empty/ore, two60Hz cycles. No human discovery, rig/contact art, family or publication approval."
	for path: String in ["res://tests/capture_directional_human_main_v3.gd","res://tests/real_input_driver.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/world.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,VARIANT]: frozen[path]=FileAccess.get_sha256(path)
	await _bootstrap(options)
	if closing or not is_instance_valid(main): return
	main.set_process(false)
	if DirAccess.make_dir_recursive_absolute(output)!=OK: failures.append("Cannot create output.");await _finish();return
	output_created=true
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(VARIANT))
	if not parsed is Dictionary: _check(false,"Registered stone JSON unavailable.");await _finish();return
	registered=parsed
	if not _check(registered.get("kind")=="stone" and registered.get("fixture")==false and registered.get("tile_size")==[1.0,1.0],"Literal registered stone1x1 pilot."): await _finish();return
	var stone_path: String=str(registered.get("path",""))
	if not _check(_bounded_resource(stone_path) and FileAccess.get_sha256(stone_path)==registered.get("source_sha256"),"Registered source matches receipt."): await _finish();return
	frozen[stone_path]=FileAccess.get_sha256(stone_path)
	normal_stone=Catalog.mineral_result("stone")
	if not _check(normal_stone.get("success",false) and normal_stone.get("catalog_review")=="approved","Normal stone belongs to approved complete kit."): await _finish();return
	for path: String in [str(normal_stone.path),str(normal_stone.definition.path)]: frozen[path]=FileAccess.get_sha256(path)
	driver=InputDriver.new(main,1.0/60.0)
	if not await _await_capture_focus():
		_check(false,"Capture window did not acquire stable focus before input.");await _finish();return
	root.focus_exited.connect(_capture_focus_exited)
	capture_focus_armed=true
	_check(await driver.activate_button("Nova história"),"Start isolated campaign through real keyboard.")
	_check(await driver.activate_button("Abrir a porta"),"Complete prologue through real keyboard.")
	_check(main.started and not main.ui.modal,"Main reaches playable state.")
	main.music.set_volume(0);DisplayServer.window_move_to_foreground();await driver.settle(8)
	await _negative_controls()
	if closing: return
	if not _capture_focus_valid(): await _finish();return
	for mode: String in ["normal_catalog","registered_review"]:
		for ore: bool in [false,true]:
			if closing: return
			await _case(mode,ore)
			if closing: return
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(cases.size()==4 and frames.size()==352,"Four cases,88 originals each,352 total; one direction/starter only.")
	await _finish()

func _arena(mode: String, ore: bool, label: String) -> Dictionary:
	driver.release_all();main.cancel_tool_action();main.ui.close();game.new_game();game.equipment=0
	var configured: Dictionary=main.clear_tile_resource_review() if mode=="normal_catalog" else main.configure_tile_resource_review([registered])
	_check(configured.get("valid",false),"Explicit resource presentation: "+label)
	var spawn:=Grid.center(ORE_CELL-cell_step*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();game.energy=100;game.action_rest=30
	_check(main.hero==spawn and main.started and not main.ui.modal,"Single declared spawn without later fitting: "+label)
	var resource: Dictionary={"id":"test:directional_lunavale:"+label,"kind":"stone","pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":20}
	if ore: main.world.resources.append(resource)
	main.world.refresh_resource_navigation();await driver.tap_key(KEY_4);driver.steer(heading_vector)
	var touched:=false
	var steps:=0
	var last_delta:=Vector2.ZERO
	var expected_delta:=heading_vector*float(main.WALK_SPEED)/60.0
	for tick: int in range(180 if ore else 1):
		var previous: Vector2=main.hero
		driver.step();steps+=1;last_delta=Vector2(main.hero)-previous
		if last_delta.distance_to(expected_delta)>0.001: touched=true;break
	driver.release_all();driver.step()
	_check(not ore or touched,"Approach stops at first physical collision difference: "+label)
	_check(Work.heading(main.facing)==heading_vector,"Actual input fixes canonical heading: "+label)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	await driver.advance(0.6)
	_check(main.hero==feet and main.facing==facing,"Camera settles without actor/facing relocation.")
	var presentation: Dictionary=main.tile_resource_pose(resource)
	if mode=="registered_review": _check(presentation.get("enabled",false) and presentation.get("valid",false),"Registered geometry resolves.")
	else:
		var native: Dictionary=Geometry.profile("stone")
		_check(not presentation.get("enabled",false) and native.get("art_approved",false) and not native.get("provisional",true) and native.get("source_sha256")==normal_stone.definition.source_sha256,"Normal approved geometry retained.")
		presentation={"enabled":false,"definition":normal_stone.definition.duplicate(true)}
	return {"resource":resource,"spawn":spawn,"approach_steps":steps,"natural_collision":touched,"expected_delta":expected_delta,"first_collision_delta":last_delta,"target_sort_y":main.mineral_sort_position(resource).y,"presentation":presentation}

func _negative_controls() -> void:
	_check(str(game.save_override)==owned_save and owned_save.begins_with(directory+"/") and directory.begins_with("user://playtests/mining_"+direction_name+"_"),"Exclusive direction-specific save override.")
	await _arena("normal_catalog",false,"negative_routes")
	if closing: return
	_check(not main._north_selected("hero","pickaxe",heading_vector,0),"Idle excludes candidate.")
	for pair: Array in [[Vector2.UP,0],[heading_vector,1]]:
		game.equipment=int(pair[1]);driver.steer(pair[0]);driver.step();driver.release_all();driver.step()
		await driver.tap_key(KEY_SPACE)
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,pair[0],"pickaxe",0.0,47,int(pair[1]),true)
		var selected: bool=main._north_selected("hero","pickaxe",pair[0],int(pair[1]))
		_check(main.active_mining_family!=null and main.active_work_intent.get("heading")==pair[0] and main.active_work_intent.get("tier")==pair[1] and pose.get("valid",false) and not selected and pose.get("source_mode","")!=_source_mode(),"Other direction/starter and candidate direction/copper resolve valid normal poses.")
		negative_routes.append({"heading":pair[0],"tier":pair[1],"captured":main.active_work_intent.duplicate(true),"candidate_selected":selected,"pose_valid":pose.get("valid",false),"pose_source_mode":pose.get("source_mode","normal"),"scope":"Captured-start exclusion, not completed-cycle/art approval."})
		main.cancel_tool_action()
	game.equipment=0

func _case(mode: String, ore: bool) -> void:
	var label:=mode+"_"+direction_name+"_starter_60_"+("ore" if ore else "empty")
	var before:=failures.size()
	var setup: Dictionary=await _arena(mode,ore,label)
	if closing: return
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var cell:=Grid.target_cell(feet,heading_vector)
	_check((cell==ORE_CELL)==ore,"Actual signed neighbour matches arena occupancy.")
	var folder:=output+"/"+label
	if DirAccess.make_dir_recursive_absolute(folder)!=OK: _check(false,"Cannot create case folder.");return
	var state: Dictionary={"id":label,"resource":setup.resource,"feet":feet,"facing":facing,"cell":cell,"ore":ore,"target_sort_y":setup.target_sort_y,"folder":folder,"cycle":-1,"tick":-1,"sequence":0,"tokens":0,"hits":0,"hp_before":20,"energy_before":100.0}
	await _idle(state,"idle_before",12)
	if closing: return
	for cycle: int in range(2):
		if closing: return
		state.cycle=cycle;state.hp_before=int(state.resource.hp);state.energy_before=float(game.energy)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==float(review_data.duration_seconds) and main.tool_timeline_contact()==float(review_data.contact_seconds),"Space captures unchanged normal clock matching fixture.")
		_check(main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.active_work_intent.get("heading")==heading_vector and main.active_work_intent.get("tier")==0 and main.pending_tool_action.get("strength")==1,"Normal captured starter intent.")
		if main.active_mining_family==null: break
		_check(not main._north_selected("rony","pickaxe",heading_vector,0) and not main._north_selected("hero","axe",heading_vector,0),"NPC/other tool excluded during candidate action.")
		var intent: Dictionary=main.active_work_intent.duplicate(true)
		var keys: Array[int]=[]
		var events:=0
		for tick: int in range(30):
			if closing: return
			state.tick=tick
			if tick>0:
				var pending: bool=not main.pending_tool_action.is_empty();driver.step()
				if pending and main.pending_tool_action.is_empty():
					_check(tick==ceili(float(review_data.contact_seconds)*60.0),"Contact occurs on first60Hz update after logical clock.")
					events+=1;state.tokens+=1
					var hit: bool=int(state.resource.hp)<int(state.hp_before)
					if hit: state.hits+=1
					contacts.append({"case":label,"cycle":cycle,"declared_contact_seconds":review_data.contact_seconds,"tick":tick,"first_update_seconds":float(tick)/60.0,"hp_before":state.hp_before,"hp_after":state.resource.hp,"energy_before":state.energy_before,"energy_after":game.energy,"hit":hit})
			_check(main.hero==feet and main.facing==facing and state.resource.pos==Grid.center(ORE_CELL),"No actor/target relocation or fitting during gesture.")
			if main.tool_action_timer<=0:
				_check(tick==29 and main.active_mining_family==null and main.attack_timer==0,"475ms ends on first60Hz endpoint tick29.");break
			_check(main.active_work_intent==intent,"Captured intent remains immutable.")
			var row: Dictionary=await _frame(state,"action")
			if closing: return
			if int(row.get("key",-1))>=0 and int(row.key) not in keys: keys.append(int(row.key))
		_check(events==1 and keys==[0,1,2,3,4],"One event and all five keys in order.")
		_check(int(state.resource.hp)==(19-cycle if ore else 20) and float(game.energy)==(96.0-4.0*cycle if ore else 100.0),"Normal HP/energy; empty unchanged.")
		_check(game.count("stone")==0 and not game.removed.has(state.resource.id),"Intact sample yields no reward/removal.")
		await _idle(state,"idle_between" if cycle==0 else "idle_after",6 if cycle==0 else 12)
		if closing: return
	_check(main.motion_snapshot().state=="idle" and main.motion_snapshot().direction==direction_name,"Two cycles return to own direction idle.")
	cases.append({"id":label,"direction":direction_name,"tier":"starter","rate":60,"cycles":2,"mode":mode,"condition":"ore" if ore else "empty","setup":setup,"feet":feet,"facing":facing,"heading":heading_vector,"cell":cell,"tokens":state.tokens,"hits":state.hits,"hp_after":state.resource.hp,"energy_after":game.energy,"frames":state.sequence,"passed":failures.size()==before})

func _idle(state: Dictionary, stage: String, count: int) -> void:
	state.tick=-1
	for tick: int in range(count):
		if closing: return
		await _frame(state,stage)
		if closing: return
		driver.step()

func _frame(state: Dictionary, stage: String) -> Dictionary:
	main._process(0.0);main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	if closing or not is_instance_valid(main): return {}
	if not _capture_focus_valid(): await _finish();return {}
	var motion: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var seconds:=float(state.tick)/60.0 if int(state.tick)>=0 else -1.0
	var row: Dictionary={"case":state.id,"sequence":state.sequence,"stage":stage,"cycle":state.cycle,"tick":state.tick,"rate":60,"nominal_action_seconds":seconds,"key":-1,"state":motion.state,"phase":motion.phase,"feet":main.hero,"camera":main.camera.position,"screen_feet":transform*Vector2(main.hero),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"target_sort_y":state.target_sort_y,"hp":state.resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty()}
	if stage=="action":
		var expected_key:=0
		for index: int in range(1,5):
			if seconds>=float(review_data.key_starts[index]): expected_key=index
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,heading_vector,"pickaxe",float(motion.phase),47,0,true)
		_check(pose.get("valid",false) and pose.get("source_mode")==_source_mode(),"Actual Main resolves configured candidate pixels.")
		if pose.get("valid",false):
			row.key=int(pose.sample.frame);row.source_mode=pose.source_mode;row.dataset_id=pose.sample.dataset_id
			row.body_layers=pose.sample.layers;row.equipment_path=pose.equipment.path;row.equipment_rect=pose.equipment.rect;row.commands=pose.prepared.commands
			row.primary_error=pose.prepared.primary_error;row.secondary_error=pose.prepared.secondary_error;row.secondary_active=pose.sample.sockets.secondary_active;row.tool_depth=pose.sample.tool.depth
			_check(row.key==expected_key and row.tool_depth==review_data.samples[expected_key].tool.depth and row.secondary_active==review_data.samples[expected_key].sockets.secondary_active,"Literal key/depth/secondary flags preserved.")
			for layer: Dictionary in pose.sample.layers: _check(review_data.source_hashes.has(str(layer.path)),"Body layer belongs to pinned source set.")
			_check(pose.equipment.path==review_data.equipment_by_key[expected_key].path and pose.equipment.rect==review_data.equipment_by_key[expected_key].rect,"Exact own candidate equipment source/rect.")
			var partition: Dictionary=main.semantic_mining_layers(motion)
			row.world_partition=partition
			var has_base:=false
			var front_tool:=false
			for command: Dictionary in pose.prepared.commands:
				if command.kind=="body" and int(command.depth)==0: has_base=true
				if command.kind=="equipment" and int(command.depth)>0: front_tool=true
			var should_split: bool=state.ore and float(state.target_sort_y)>float(main.hero.y) and has_base and front_tool
			_check(partition.get("split",false)==should_split,"Partition follows actual plane and authored command depths, not S key assumptions.")
			for pass_name: String in ["behind","foreground"]:
				for command: Dictionary in partition.get(pass_name,[]): _check(review_data.source_hashes.has(str(command.path)) and command.get("texture") is Texture2D,"Partition resolves candidate textures.")
		var contacted:=seconds>=float(review_data.contact_seconds)
		row.expected_key=expected_key;row.expected_contacted=contacted
		_check(main.pending_tool_action.is_empty()==contacted and int(state.resource.hp)==int(state.hp_before)-(1 if state.ore and contacted else 0) and float(game.energy)==float(state.energy_before)-(4.0 if state.ore and contacted else 0.0),"Each frame has correct one-time sampled contact, HP and energy.")
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Native full viewport960x540.")
	var path:=str(state.folder)+"/frame_%05d.png"%int(state.sequence)
	row.path=path;row.readback_format=int(image.get_format());row.readback_pixel_sha256=_pixels(image)
	if not _check(not FileAccess.file_exists(path) and image.save_png(path)==OK,"New original PNG without overwrite."): return row
	row.png_sha256=FileAccess.get_sha256(path)
	var decoded:=Image.new()
	var decoded_ok:=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	if decoded_ok: decoded.convert(image.get_format())
	row.png_decoded_pixel_sha256=_pixels(decoded) if decoded_ok else ""
	_check(decoded_ok and decoded.get_size()==image.get_size() and row.png_decoded_pixel_sha256==row.readback_pixel_sha256,"PNG decoded pixels equal preencoder readback.")
	frames.append(row);state.sequence+=1
	return row

func _finish() -> void:
	if closing: return
	capture_focus_armed=false
	if root.focus_exited.is_connected(_capture_focus_exited): root.focus_exited.disconnect(_capture_focus_exited)
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	if output_created:
		var after: Dictionary={}
		for path: String in frozen: after[path]=FileAccess.get_sha256(path)
		_check(frozen==after,"Frozen sources/clock/profile unchanged.")
		var report: Dictionary={"schema":"directional_Lunavale_Main_focal02","focus_policy":"Stable initial focus before any input; sticky focus_exited aborts on the next safe check, never resumes a lost-focus cohort.","focus_lost":capture_focus_lost,"scope":session_scope,"direction":direction_name,"heading":heading_vector,"tier":"starter","duration_seconds":review_data.duration_seconds,"contact_seconds":review_data.contact_seconds,"key_starts":review_data.key_starts,"fixture":fixture_path,"fixture_sha256":fixture_sha,"gate":gate_path,"gate_sha256":gate_sha,"isolated_slot":directory,"cases":cases,"frames":frames,"contacts":contacts,"negative_routes":negative_routes,"checks":checks,"failures":failures,"sources_before":frozen,"sources_after":after,"hashes_stable":frozen==after,"note":"Logical140/190ms is observed60Hz at150/200ms; no exact contact-time GPU frame claimed.475ms endpoint tick29/483.333ms. Native originals, no crop/scale/actor-target fitting. One starter direction only.","approved_focal_Main":false,"approved_complete_family":false,"publication":false}
		var path:=output+"/timeline.json"
		if FileAccess.file_exists(path): _check(false,"Preserve focal report.")
		else:
			var file:=FileAccess.open(path,FileAccess.WRITE)
			if file: file.store_string(JSON.stringify(_serial(report),"\t"));file.close()
			else: _check(false,"Write focal report.")
	print("DIRECTIONAL MAIN FOCAL | direction="+direction_name+" | cases="+str(cases.size())+" | frames="+str(frames.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	await super._finish()

func _source_mode() -> String: return "isolated_"+direction_name+"_starter_review"

func _check(ok: bool, message: String) -> bool:
	checks+=1
	if not ok: failures.append(message);push_error(message)
	return ok

static func _pixels(image: Image) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(image.get_data())
	return context.finish().hex_encode()

static func _serial(value: Variant) -> Variant:
	if value is Vector2 or value is Vector2i: return [value.x,value.y]
	if value is Rect2 or value is Rect2i: return [value.position.x,value.position.y,value.size.x,value.size.y]
	if value is Texture2D: return {"class":"Texture2D","size":_serial(value.get_size()),"native_image_pixel_sha256":_pixels(value.get_image())}
	if value is Dictionary:
		var output_value: Dictionary={}
		for key: Variant in value: output_value[key]=_serial(value[key])
		return output_value
	if value is Array:
		var output_value: Array=[]
		for item: Variant in value: output_value.append(_serial(item))
		return output_value
	return value

func _await_capture_focus() -> bool:
	# The game owns this window. No OS automation, other apps or injected desktop input.
	DisplayServer.window_move_to_foreground()
	var deadline:=Time.get_ticks_msec()+5000
	var stable_samples:=0
	while Time.get_ticks_msec()<deadline:
		await create_timer(0.05).timeout
		if closing or not is_instance_valid(main): return false
		stable_samples=stable_samples+1 if DisplayServer.window_is_focused() else 0
		if stable_samples>=5: return true
	return false

func _capture_focus_exited() -> void:
	if capture_focus_armed: capture_focus_lost=true

func _capture_focus_valid() -> bool:
	if capture_focus_lost or not DisplayServer.window_is_focused():
		capture_focus_lost=true
		return _check(false,"Focus lost: preserve partial cohort and abort; never resume it.")
	return true
