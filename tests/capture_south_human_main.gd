extends "res://tests/playtest_south_human_main.gd"
## Finite S/starter Main focal: four declared arenas, two cycles each.
## No production family, clock, collision, resource or bitmap is rewritten.
const InputDriver=preload("res://tests/real_input_driver.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const OUTPUT:="res://test-results/south_lunavale_Main01"
const VARIANT:="res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json"
const FIXTURE:="res://assets/art/action_v6/mining_south_projection01/fixture_pending01.json"
const FIXTURE_SHA:="f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734"
const GATE:="res://docs/evidence/e1_tile_alignment_20261022/qa_S_Lunavale_cycle02_review.json"
const GATE_SHA:="a2e85b84aa5ac664814ff728c923956f2866d382e9937b33eac3ee456b52a22e"
const ORE_CELL:=Vector2i(25,21)
const CONTACT:=0.190
const STARTS:=[0.0,0.150,0.190,0.230,0.400]
var driver: RefCounted
var checks:=0
var cases: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var negative_routes: Array[Dictionary]=[]
var registered: Dictionary={}
var normal_stone: Dictionary={}
var output_created:=false

func _start() -> void:
	session_scope="Automatic focal S/starter Main calibration: declared forest spawn/arena, physical DOWN input approach, normal/registered stone x empty/ore, two60Hz cycles. Not free human play, discovery, rig/contact art/family approval or publication."
	var expected: Array[String]=["--review-fixture="+FIXTURE,"--review-fixture-sha="+FIXTURE_SHA,"--review-qa="+GATE,"--review-qa-sha="+GATE_SHA]
	var supplied:=OS.get_cmdline_user_args()
	if supplied.size()!=4: _refuse("Focal capture requires four pinned S fixture/gate arguments.");return
	for argument: String in expected:
		if supplied.count(argument)!=1: _refuse("Focal capture arguments differ from reviewed S fixture/gate.");return
	if DirAccess.dir_exists_absolute(OUTPUT): _refuse("Preserve existing focal output; refuse overwrite.");return
	await super._start()
	if closing or not is_instance_valid(main): return
	main.set_process(false)
	if DirAccess.make_dir_recursive_absolute(OUTPUT)!=OK: failures.append("Cannot create focal output.");await _finish();return
	output_created=true
	for path: String in ["res://tests/capture_south_human_main.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,VARIANT]: frozen[path]=FileAccess.get_sha256(path)
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(VARIANT))
	if not parsed is Dictionary: _check(false,"Registered stone JSON unavailable.");await _finish();return
	registered=parsed
	if not _check(registered.get("kind")=="stone" and registered.get("fixture")==false and registered.get("tile_size")==[1.0,1.0],"Registered review is the literal1x1 stone pilot."): await _finish();return
	var stone_path: String=str(registered.get("path",""))
	if not _check(_bounded_resource(stone_path) and FileAccess.get_sha256(stone_path)==registered.get("source_sha256"),"Registered stone PNG matches receipt."): await _finish();return
	frozen[stone_path]=FileAccess.get_sha256(stone_path)
	normal_stone=Catalog.mineral_result("stone")
	if not _check(normal_stone.get("success",false) and normal_stone.get("catalog_review")=="approved","Normal stone belongs to approved complete kit."): await _finish();return
	for path: String in [str(normal_stone.path),str(normal_stone.definition.path)]: frozen[path]=FileAccess.get_sha256(path)
	driver=InputDriver.new(main,1.0/60.0)
	_check(await driver.activate_button("Nova história"),"Real keyboard starts isolated campaign.")
	_check(await driver.activate_button("Abrir a porta"),"Real keyboard completes prologue.")
	_check(main.started and not main.ui.modal,"Main reaches playable state.")
	main.music.set_volume(0);DisplayServer.window_move_to_foreground();await driver.settle(8)
	await _negative_controls()
	for mode: String in ["normal_catalog","registered_review"]:
		for condition: String in ["empty","ore"]:
			if closing: return
			await _case(mode,condition)
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(cases.size()==4 and frames.size()==352,"Four cases,88 native PNG/case,352 total; not an8x4 matrix.")
	await _finish()

func _arena(mode: String, ore: bool, label: String) -> Dictionary:
	driver.release_all();main.cancel_tool_action();main.ui.close();game.new_game();game.equipment=0
	var configured: Dictionary=main.clear_tile_resource_review() if mode=="normal_catalog" else main.configure_tile_resource_review([registered])
	_check(configured.get("valid",false),"Explicit mineral presentation: "+label)
	var spawn:=Grid.center(ORE_CELL-Vector2i.DOWN*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();game.energy=100;game.action_rest=30
	_check(main.hero==spawn and main.started and not main.ui.modal,"Single declared initial spawn: "+label)
	var resource: Dictionary={"id":"test:south_lunavale:"+label,"kind":"stone","pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":20}
	if ore: main.world.resources.append(resource)
	main.world.refresh_resource_navigation();await driver.tap_key(KEY_4)
	driver.steer(Vector2.DOWN)
	var touched:=false
	var steps:=0
	for tick: int in range(180 if ore else 1):
		var previous: Vector2=main.hero
		driver.step();steps+=1
		if (Vector2(main.hero)-previous).distance_to(Vector2.DOWN*float(main.WALK_SPEED)/60.0)>0.001: touched=true;break
	driver.release_all();driver.step()
	_check(not ore or touched,"Ore approach stops at first physical collision difference: "+label)
	_check(Work.heading(main.facing)==Vector2.DOWN,"Physical input faces S: "+label)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	await driver.advance(0.6)
	_check(main.hero==feet and main.facing==facing,"Settle camera without actor/facing relocation: "+label)
	var presentation: Dictionary=main.tile_resource_pose(resource)
	if mode=="registered_review": _check(presentation.get("enabled",false) and presentation.get("valid",false),"Registered geometry resolves: "+label)
	else:
		var native: Dictionary=Geometry.profile("stone")
		_check(not presentation.get("enabled",false) and native.get("art_approved",false) and not native.get("provisional",true) and native.get("source_sha256")==normal_stone.definition.source_sha256,"Normal stone retains approved geometry: "+label)
		presentation={"enabled":false,"definition":normal_stone.definition.duplicate(true)}
	return {"resource":resource,"spawn":spawn,"approach_steps":steps,"natural_collision":touched,"target_sort_y":main.mineral_sort_position(resource).y,"presentation":presentation}

func _negative_controls() -> void:
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var gate: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(GATE))
	_check(not south_gate_identity(fixture,{},FIXTURE_SHA),"Helper-level: missing independent gate fails S identity.")
	var wrong:=gate.duplicate(true);wrong.direction="up"
	_check(not south_gate_identity(fixture,wrong,FIXTURE_SHA),"Helper-level: N direction gate fails S identity.")
	wrong=fixture.duplicate(true);wrong.direction="up"
	_check(not south_gate_identity(wrong,gate,FIXTURE_SHA),"Helper-level: altered fixture direction fails S identity. Not an independent pre-Main launch test.")
	_check(str(game.save_override)==owned_save and owned_save.begins_with(directory+"/") and directory.begins_with("user://playtests/south_projection_"),"Exclusive S save override is installed.")
	await _arena("normal_catalog",false,"negative_routes")
	_check(not main._north_selected("hero","pickaxe",Vector2.DOWN,0),"Idle never selects the candidate.")
	for pair: Array in [[Vector2.UP,0],[Vector2.DOWN,1]]:
		game.equipment=int(pair[1]);driver.steer(pair[0]);driver.step();driver.release_all();driver.step()
		await driver.tap_key(KEY_SPACE)
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,pair[0],"pickaxe",0.0,47,int(pair[1]),true)
		var candidate: bool=main._north_selected("hero","pickaxe",pair[0],int(pair[1]))
		_check(main.active_mining_family!=null and main.active_work_intent.get("heading")==pair[0] and main.active_work_intent.get("tier")==pair[1] and pose.get("valid",false) and not candidate and pose.get("source_mode","")!="isolated_south_starter_review","Normally captured N/starter or S/copper resolves valid normal pose outside S candidate.")
		negative_routes.append({"direction":Work.heading(pair[0]),"tier":pair[1],"captured":main.active_work_intent.duplicate(true),"candidate_selected":candidate,"pose_valid":pose.get("valid",false),"pose_source_mode":pose.get("source_mode","normal"),"scope":"Captured-start exclusion only, no art or completed-cycle approval."})
		main.cancel_tool_action()
	game.equipment=0

func _case(mode: String, condition: String) -> void:
	var label:=mode+"_down_starter_60_"+condition
	var before:=failures.size()
	var ore:=condition=="ore"
	var setup: Dictionary=await _arena(mode,ore,label)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var cell:=Grid.cell_at(feet)+Vector2i.DOWN
	_check((cell==ORE_CELL)==ore,"Signed S neighbour matches arena occupancy: "+label)
	_check(not ore or float(setup.target_sort_y)>feet.y,"Captured mineral plane is actually in front: "+label)
	var folder:=OUTPUT+"/"+label
	if DirAccess.make_dir_recursive_absolute(folder)!=OK: _check(false,"Cannot create case folder.");return
	var state: Dictionary={"id":label,"resource":setup.resource,"feet":feet,"facing":facing,"cell":cell,"ore":ore,"folder":folder,"cycle":-1,"tick":-1,"sequence":0,"tokens":0,"hits":0,"hp_before":20,"energy_before":100.0}
	await _idle(state,"idle_before",12)
	for cycle: int in range(2):
		if closing: return
		state.cycle=cycle;state.hp_before=int(state.resource.hp);state.energy_before=float(game.energy)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==CONTACT,"Actual Space captures normal475/190 clock: "+label)
		_check(main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.active_work_intent.get("heading")==Vector2.DOWN and main.active_work_intent.get("tier")==0 and main.pending_tool_action.get("strength")==1,"Normal immutable S/starter intent: "+label)
		if main.active_mining_family==null: break
		_check(not main._north_selected("rony","pickaxe",Vector2.DOWN,0) and not main._north_selected("hero","axe",Vector2.DOWN,0),"NPC and other tools excluded even during captured S action.")
		var intent: Dictionary=main.active_work_intent.duplicate(true)
		var keys: Array[int]=[]
		var events:=0
		for tick: int in range(30):
			if closing: return
			state.tick=tick
			if tick>0:
				var pending: bool=not main.pending_tool_action.is_empty();driver.step()
				if pending and main.pending_tool_action.is_empty():
					_check(tick==12,"Logical190ms event first appears at60Hz tick12/200ms.")
					events+=1;state.tokens+=1
					var hit: bool=int(state.resource.hp)<int(state.hp_before)
					if hit: state.hits+=1
					contacts.append({"case":label,"cycle":cycle,"declared_contact_seconds":CONTACT,"tick":tick,"first_update_seconds":float(tick)/60.0,"hp_before":state.hp_before,"hp_after":state.resource.hp,"energy_before":state.energy_before,"energy_after":game.energy,"hit":hit})
			_check(main.hero==feet and main.facing==facing and state.resource.pos==Grid.center(ORE_CELL),"No actor/target relocation or facing fitting: "+label)
			if main.tool_action_timer<=0:
				_check(tick==29 and main.active_mining_family==null and main.attack_timer==0,"475ms ends at first60Hz endpoint tick29.");break
			_check(main.active_work_intent==intent,"Captured intent stays immutable.")
			var row: Dictionary=await _frame(state,"action")
			if int(row.get("key",-1))>=0 and int(row.key) not in keys: keys.append(int(row.key))
		_check(events==1 and keys==[0,1,2,3,4],"One190ms event and all five keys in order.")
		_check(int(state.resource.hp)==(19-cycle if ore else 20) and float(game.energy)==(96.0-4.0*cycle if ore else 100.0),"Normal HP20→19→18 and energy100→96→92; empty unchanged.")
		_check(game.count("stone")==0 and not game.removed.has(state.resource.id),"Intact HP20 sample gives no reward or removal.")
		await _idle(state,"idle_between" if cycle==0 else "idle_after",6 if cycle==0 else 12)
	_check(main.motion_snapshot().state=="idle" and main.motion_snapshot().direction=="down","Two cycles return to actual idleS.")
	cases.append({"id":label,"direction":"down","tier":"starter","rate":60,"cycles":2,"mode":mode,"condition":condition,"spawn":setup.spawn,"offset":[0.47,0.47],"approach_steps":setup.approach_steps,"natural_collision":setup.natural_collision,"feet":feet,"facing":facing,"cell":cell,"target_sort_y":setup.target_sort_y,"presentation":setup.presentation,"tokens":state.tokens,"hits":state.hits,"hp_after":state.resource.hp,"energy_after":game.energy,"frames":state.sequence,"passed":failures.size()==before})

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
	_check(DisplayServer.window_is_focused(),"Viewport focus retained for original capture.")
	var motion: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var seconds:=float(state.tick)/60.0 if int(state.tick)>=0 else -1.0
	var row: Dictionary={"case":state.id,"sequence":state.sequence,"stage":stage,"cycle":state.cycle,"tick":state.tick,"rate":60,"nominal_action_seconds":seconds,"key":-1,"state":motion.state,"phase":motion.phase,"feet":main.hero,"camera":main.camera.position,"screen_feet":transform*Vector2(main.hero),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"hp":state.resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty()}
	if stage=="action":
		var expected_key:=0
		for index: int in range(1,5):
			if seconds>=float(STARTS[index]): expected_key=index
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.DOWN,"pickaxe",float(motion.phase),47,0,true)
		_check(pose.get("valid",false) and pose.get("source_mode")=="isolated_south_starter_review","Main resolves actual S candidate pixels.")
		if pose.get("valid",false):
			row.key=int(pose.sample.frame);row.source_mode=pose.source_mode;row.dataset_id=pose.sample.dataset_id
			row.body_layers=pose.sample.layers;row.equipment_path=pose.equipment.path;row.equipment_rect=pose.equipment.rect
			row.commands=pose.prepared.commands;row.primary_error=pose.prepared.primary_error;row.secondary_error=pose.prepared.secondary_error
			row.secondary_active=pose.sample.sockets.secondary_active;row.tool_depth=pose.sample.tool.depth
			_check(row.key==expected_key and int(row.tool_depth)==([-10,-10,10,10,-10][expected_key]) and bool(row.secondary_active)==(expected_key<4),"Literal S key clock, tool depth and secondary flags.")
			var fixture_sources: Dictionary=main.north_review_snapshot().source_hashes
			for layer: Dictionary in pose.sample.layers: _check(fixture_sources.has(str(layer.path)),"Body layer belongs to pinned S source set.")
			_check(str(pose.equipment.path)=="res://assets/art/action_v6/mining_south_projection01/tool01/source01.png","Equipment uses own Lunavale S atlas.")
		var contacted:=seconds>=CONTACT
		_check(main.pending_tool_action.is_empty()==contacted and int(state.resource.hp)==int(state.hp_before)-(1 if state.ore and contacted else 0) and float(game.energy)==float(state.energy_before)-(4.0 if state.ore and contacted else 0.0),"190ms sampled event, HP and energy correct without duplication.")
		row.expected_key=expected_key;row.expected_contacted=contacted
		var partition: Dictionary=main.semantic_mining_layers(motion)
		row.world_partition=partition
		if state.ore:
			_check(partition.get("split",false)==(expected_key in [2,3]),"Only actual foreground K2/K3 split over captured mineral.")
			for pass_name: String in ["behind","foreground"]:
				for command: Dictionary in partition.get(pass_name,[]): _check(main.north_review_snapshot().source_hashes.has(str(command.path)) and command.get("texture") is Texture2D,"Partition commands resolve candidate textures, never old family.")
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Native full viewport960x540.")
	var path:=str(state.folder)+"/frame_%05d.png"%int(state.sequence)
	row.path=path;row.readback_format=int(image.get_format());row.readback_pixel_sha256=_pixels(image)
	if not _check(not FileAccess.file_exists(path) and image.save_png(path)==OK,"New original PNG, no overwrite."): return row
	row.png_sha256=FileAccess.get_sha256(path)
	var decoded:=Image.new()
	var decoded_ok:=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	if decoded_ok: decoded.convert(image.get_format())
	row.png_decoded_pixel_sha256=_pixels(decoded) if decoded_ok else ""
	_check(decoded_ok and decoded.get_size()==image.get_size() and row.png_decoded_pixel_sha256==row.readback_pixel_sha256,"Decoded PNG equals original preencoder readback pixels.")
	frames.append(row);state.sequence+=1
	return row

func _finish() -> void:
	if closing: return
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	if output_created:
		var after: Dictionary={}
		for path: String in frozen: after[path]=FileAccess.get_sha256(path)
		_check(frozen==after,"All frozen sources including gameplay clock/profile remain literal.")
		var report: Dictionary={"schema":"south_Lunavale_Main_focal01","scope":session_scope,"direction":"down","tier":"starter","fixture":fixture_path,"fixture_sha256":fixture_sha,"gate":gate_path,"gate_sha256":gate_sha,"isolated_slot":directory,"cases":cases,"frames":frames,"contacts":contacts,"negative_routes":negative_routes,"checks":checks,"failures":failures,"sources_before":frozen,"sources_after":after,"hashes_stable":frozen==after,"note":"Logical190ms event first observed60Hz at200ms/tick12, no exact190ms GPU frame claimed.475ms endpoint tick29/483.333ms. Native originals without crop/scale/actor-target fitting. S/starter only.","approved_focal_Main":false,"approved_complete_family":false,"publication":false}
		var path:=OUTPUT+"/timeline.json"
		if FileAccess.file_exists(path): _check(false,"Preserve existing focal report.")
		else:
			var file:=FileAccess.open(path,FileAccess.WRITE)
			if file: file.store_string(JSON.stringify(_serial(report),"\t"));file.close()
			else: _check(false,"Write focal report.")
	print("SOUTH MAIN FOCAL | cases="+str(cases.size())+" | frames="+str(frames.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
	await super._finish()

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
	if value is Dictionary:
		var output: Dictionary={}
		for key: Variant in value: output[key]=_serial(value[key])
		return output
	if value is Array:
		var output: Array=[]
		for item: Variant in value: output.append(_serial(item))
		return output
	return value
