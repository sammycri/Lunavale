extends "res://tests/playtest_north_human_main.gd"
## Root-executed focal calibration, never a human discovery test or family gate.
const InputDriver=preload("res://tests/real_input_driver.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Work=preload("res://scripts/work_intent.gd")
const Catalog=preload("res://scripts/production_kit_catalog.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const OUTPUT:="res://test-results/north_lunavale_Main01"
const VARIANT:="res://assets/art/tile_resources_v1/pilot_stone01/variant_pending01.json"
const FIXTURE:="res://assets/art/action_v6/mining_north_human_pilot02/fixture_pending01.json"
const FIXTURE_SHA:="8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2"
const GATE:="res://docs/evidence/e1_tile_alignment_20261022/qa_N_Lunavale_cycle01_review.json"
const GATE_SHA:="7ba0125364eb0f5466c3331373559a91c4a1e8ff73341ed297b338059593d684"
const ORE_CELL:=Vector2i(25,21)
var driver: RefCounted
var checks:=0
var cases: Array[Dictionary]=[]
var frames: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var registered: Dictionary={}
var normal_stone: Dictionary={}
var output_created:=false

func _start() -> void:
	session_scope="Automatic focal Main calibration: declared forest arena/spawn, real input north approach, N/starter only, normal and registered stone, empty/ore, two cycles60Hz. Not free human play, discovery, family/rig/contact art acceptance or publication."
	var expected: Array[String]=["--review-fixture="+FIXTURE,"--review-fixture-sha="+FIXTURE_SHA,"--review-qa="+GATE,"--review-qa-sha="+GATE_SHA]
	var supplied:=OS.get_cmdline_user_args()
	if supplied.size()!=4: _refuse("Focal capture requires the four pinned real fixture/gate arguments.");return
	for argument: String in expected:
		if supplied.count(argument)!=1: _refuse("Focal capture arguments must bind the actual reviewed N fixture and cycle gate.");return
	if DirAccess.dir_exists_absolute(OUTPUT): _refuse("Focal output already exists; preserve it and use a new sibling driver/output.");return
	await super._start()
	if closing or not is_instance_valid(main): return
	main.set_process(false)
	if DirAccess.make_dir_recursive_absolute(OUTPUT)!=OK: failures.append("Cannot create new focal output.");await _finish();return
	output_created=true
	for path: String in ["res://tests/capture_north_human_main.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://scripts/production_kit_catalog.gd",Catalog.PATH,VARIANT]: frozen[path]=FileAccess.get_sha256(path)
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(VARIANT))
	if not parsed is Dictionary: _check(false,"Registered stone JSON unavailable.");await _finish();return
	registered=parsed
	if not _check(registered.get("kind")=="stone" and registered.get("fixture") is bool and registered.fixture==false and registered.get("tile_size") is Array and registered.tile_size.size()==2 and float(registered.tile_size[0])==1.0 and float(registered.tile_size[1])==1.0,"Registered review is the real1x1 stone pilot."):
		await _finish();return
	var stone_path: String=str(registered.get("path",""))
	if not _check(_bounded_resource(stone_path) and FileAccess.get_sha256(stone_path)==registered.get("source_sha256"),"Registered stone source matches its literal receipt."): await _finish();return
	frozen[stone_path]=FileAccess.get_sha256(stone_path)
	var selected: Dictionary=Catalog.mineral_result("stone")
	if not _check(selected.get("success",false) and selected.get("catalog_review")=="approved","Normal stone comes from the approved complete kit."): await _finish();return
	normal_stone=selected
	for path: String in [str(selected.path),str(selected.definition.path)]: frozen[path]=FileAccess.get_sha256(path)
	driver=InputDriver.new(main,1.0/60.0)
	_check(await driver.activate_button("Nova história"),"Start isolated campaign with real title keyboard input.")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue with real keyboard input.")
	_check(main.started and not main.ui.modal,"Main reaches normal playable state.")
	main.music.set_volume(0)
	DisplayServer.window_move_to_foreground();await driver.settle(8)
	for mode: String in ["normal_catalog","registered_review"]:
		for condition: String in ["empty","ore"]:
			if closing: return
			await _case(mode,condition)
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(cases.size()==4 and frames.size()==352,"Four focal cases produce352 original frames (88 each), not an8x4 family.")
	await _finish()

func _arena(mode: String, condition: String, label: String) -> Dictionary:
	driver.release_all();main.cancel_tool_action();main.ui.close();game.new_game();game.equipment=0
	var configured: Dictionary=main.clear_tile_resource_review() if mode=="normal_catalog" else main.configure_tile_resource_review([registered])
	_check(configured.get("valid",false),"Select explicit mineral presentation: "+label)
	var spawn:=Grid.center(ORE_CELL+Vector2i.DOWN*2)+Vector2(0.47,0.47)
	main.set_region("forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();game.energy=100;game.action_rest=30
	_check(main.hero==spawn and main.started and not main.ui.modal,"Single declared initial spawn: "+label)
	var resource: Dictionary={"id":"test:north_lunavale:"+label,"kind":"stone","pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":20}
	if condition=="ore": main.world.resources.append(resource)
	main.world.refresh_resource_navigation()
	await driver.tap_key(KEY_4)
	driver.steer(Vector2.UP)
	var touched:=false
	var approach_steps:=0
	for tick: int in range(180 if condition=="ore" else 1):
		var previous: Vector2=main.hero
		driver.step();approach_steps+=1
		var expected:=Vector2.UP*float(main.WALK_SPEED)/60.0
		if (Vector2(main.hero)-previous).distance_to(expected)>0.001: touched=true;break
	driver.release_all();driver.step()
	if condition=="ore": _check(touched,"Stop on first natural physical collision difference: "+label)
	_check(Work.heading(main.facing)==Vector2.UP,"Real approach faces north: "+label)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	await driver.advance(0.6)
	_check(main.hero==feet and main.facing==facing,"Camera settles without relocating actor or facing: "+label)
	var presentation: Dictionary=main.tile_resource_pose(resource)
	if mode=="registered_review": _check(presentation.get("enabled",false) and presentation.get("valid",false),"Registered stone resolves real geometry: "+label)
	else:
		var native: Dictionary=Geometry.profile("stone")
		_check(not presentation.get("enabled",false) and native.get("art_approved",false) and not native.get("provisional",true) and native.get("source_sha256")==normal_stone.definition.source_sha256,"Normal stone retains approved native geometry: "+label)
		presentation={"enabled":false,"mode":"normal_catalog","definition":normal_stone.definition.duplicate(true)}
	return {"resource":resource,"spawn":[spawn.x,spawn.y],"approach_steps":approach_steps,"natural_collision":touched,"presentation":_serial(presentation)}

func _case(mode: String, condition: String) -> void:
	var label:=mode+"_up_starter_60_"+condition
	var failures_before:=failures.size()
	var setup: Dictionary=await _arena(mode,condition,label)
	var resource: Dictionary=setup.resource
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var cell: Vector2i=Grid.cell_at(feet)+Vector2i.UP
	var ore:=condition=="ore"
	_check((cell==ORE_CELL)==ore,"Signed north neighbour matches actual arena occupancy: "+label)
	var folder:=OUTPUT+"/"+label
	if DirAccess.make_dir_recursive_absolute(folder)!=OK: _check(false,"Create case output: "+label);return
	var state: Dictionary={"id":label,"mode":mode,"condition":condition,"resource":resource,"feet":feet,"facing":facing,"cell":cell,"ore":ore,"folder":folder,"cycle":-1,"tick":-1,"sequence":0,"tokens":0,"hits":0,"hp_before":20,"energy_before":100.0}
	await _idle(state,"idle_before",12)
	for cycle: int in range(2):
		if closing: return
		state.cycle=cycle;state.hp_before=int(resource.hp);state.energy_before=float(game.energy)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_mining_family!=null and main.tool_action_timer==0.475 and main.tool_timeline_contact()==0.140,"Actual Space captures N475/140 clock: "+label)
		_check(main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.active_work_intent.get("heading")==Vector2.UP and int(main.active_work_intent.get("tier",-1))==0 and int(main.pending_tool_action.get("strength",-1))==1,"Normal captured origin/cell/heading/starter strength: "+label)
		if main.active_mining_family==null: break
		var captured: Dictionary=main.active_work_intent.duplicate(true)
		var seen: Array[int]=[]
		var events:=0
		for tick: int in range(30):
			if closing: return
			state.tick=tick
			if tick>0:
				var pending: bool=not main.pending_tool_action.is_empty()
				driver.step()
				if pending and main.pending_tool_action.is_empty():
					events+=1;state.tokens+=1
					var hit:=int(resource.hp)<int(state.hp_before)
					if hit: state.hits+=1
					contacts.append({"case":label,"cycle":cycle,"declared_contact_seconds":0.140,"first_update_seconds":float(tick)/60.0,"tick":tick,"hp_before":state.hp_before,"hp_after":resource.hp,"energy_before":state.energy_before,"energy_after":game.energy,"hit":hit})
			_check(main.hero==feet and main.facing==facing and resource.pos==Grid.center(ORE_CELL),"No relocation, fitting or retargeting during action: "+label)
			if main.tool_action_timer<=0:
				_check(tick==29 and main.active_mining_family==null and main.attack_timer==0,"475ms releases on first60Hz endpoint tick29: "+label);break
			_check(main.active_work_intent==captured,"Captured intent remains immutable: "+label)
			var row: Dictionary=await _frame(state,"action")
			if closing: return
			if int(row.get("key",-1))>=0 and int(row.key) not in seen: seen.append(int(row.key))
		_check(events==1,"One140ms logical token per gesture: "+label)
		_check(seen==[0,1,2,3,4],"All five candidate keys appear in order: "+label)
		_check(int(resource.hp)==(20-cycle-1 if ore else 20),"HP ore20→19→18, empty unchanged: "+label)
		_check(float(game.energy)==(100.0-4.0*float(cycle+1) if ore else 100.0),"Normal energy ore4/cycle, empty zero: "+label)
		_check(game.count("stone")==0 and not game.removed.has(resource.id),"HP20 sample stays intact and awards nothing: "+label)
		await _idle(state,"idle_between" if cycle==0 else "idle_after",6 if cycle==0 else 12)
	_check(main.motion_snapshot().state=="idle","Two cycles return to normal actual idle: "+label)
	cases.append({"id":label,"direction":"up","tier":"starter","rate":60,"mode":mode,"condition":condition,"cycles":2,"spawn":setup.spawn,"offset":[0.47,0.47],"approach_steps":setup.approach_steps,"natural_collision":setup.natural_collision,"feet":[feet.x,feet.y],"facing":[facing.x,facing.y],"cell":[cell.x,cell.y],"presentation":setup.presentation,"tokens":state.tokens,"hits":state.hits,"hp_after":resource.hp,"energy_after":game.energy,"frames":state.sequence,"passed":failures.size()==failures_before})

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
	_check(DisplayServer.window_is_focused(),"Viewport retains focus for original capture.")
	var motion: Dictionary=main.motion_snapshot()
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var row: Dictionary={"case":state.id,"sequence":state.sequence,"stage":stage,"cycle":state.cycle,"tick":state.tick,"rate":60,"nominal_action_seconds":float(state.tick)/60.0 if int(state.tick)>=0 else -1.0,"key":-1,"state":motion.state,"phase":motion.phase,"feet":[main.hero.x,main.hero.y],"camera":[main.camera.position.x,main.camera.position.y],"screen_feet":_serial(transform*Vector2(main.hero)),"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"hp":state.resource.hp,"energy":game.energy,"pending":not main.pending_tool_action.is_empty()}
	if stage=="action":
		var seconds:=float(state.tick)/60.0
		var expected_key:=0 if seconds<0.100 else 1 if seconds<0.140 else 2 if seconds<0.180 else 3 if seconds<0.400 else 4
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.UP,"pickaxe",float(motion.phase),47,0,true)
		_check(pose.get("valid",false) and pose.get("source_mode")=="isolated_north_starter_review","Actual Main resolves the isolated candidate, not normal family pixels.")
		if pose.get("valid",false):
			row.key=int(pose.sample.frame);row.source_mode=pose.source_mode;row.dataset_id=pose.sample.dataset_id
			row.body_layers=_serial(pose.sample.layers);row.equipment_path=pose.equipment.path;row.equipment_rect=_serial(pose.equipment.rect)
			row.commands=_serial(pose.prepared.commands);row.primary_error=pose.prepared.primary_error;row.secondary_error=pose.prepared.secondary_error
			row.secondary_active=pose.sample.sockets.secondary_active;row.tool_depth=pose.sample.tool.depth
			_check(row.key==expected_key,"Candidate key follows independent five-key N clock.")
			for layer: Dictionary in pose.sample.layers: _check(str(layer.path).begins_with("res://assets/art/action_v6/mining_north_human_pilot02/body_generation01/raw01/"),"Main body source is a literal new N frame.")
			_check(str(pose.equipment.path)=="res://assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png","Main equipment source is the separate Lunavale atlas.")
		var contacted:=seconds>=0.140
		_check(main.pending_tool_action.is_empty()==contacted,"140ms event is neither early nor duplicated (60Hz sampled).")
		_check(int(state.resource.hp)==int(state.hp_before)-(1 if state.ore and contacted else 0) and float(game.energy)==float(state.energy_before)-(4.0 if state.ore and contacted else 0.0),"Each sampled frame has correct HP and energy.")
		row.expected_key=expected_key;row.expected_contacted=contacted
		row.world_partition=_serial(main.semantic_mining_layers(motion))
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Capture native original full viewport960x540.")
	var path:=str(state.folder)+"/frame_%05d.png"%int(state.sequence)
	row.path=path;row.readback_format=int(image.get_format());row.readback_pixel_sha256=_pixels(image)
	if not _check(not FileAccess.file_exists(path) and image.save_png(path)==OK,"Write new original PNG without overwrite."): return row
	row.png_sha256=FileAccess.get_sha256(path)
	var decoded:=Image.new()
	var decoded_ok:=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK
	if decoded_ok: decoded.convert(image.get_format())
	row.png_decoded_pixel_sha256=_pixels(decoded) if decoded_ok else ""
	_check(decoded_ok and decoded.get_size()==image.get_size() and row.png_decoded_pixel_sha256==row.readback_pixel_sha256,"PNG decoded pixels equal original viewport readback.")
	frames.append(row);state.sequence+=1
	return row

func _finish() -> void:
	if closing: return
	if driver!=null:
		driver.release_all();driver.main=null;driver.tree=null;driver=null
	if output_created:
		var after: Dictionary={}
		for path: String in frozen: after[path]=FileAccess.get_sha256(path)
		_check(frozen==after,"Frozen calibration sources remain literal.")
		var report: Dictionary={"schema":"north_Lunavale_Main_focal01","scope":session_scope,"fixture":fixture_path,"fixture_sha256":fixture_sha,"gate":gate_path,"gate_sha256":gate_sha,"isolated_slot":directory,"cases":cases,"frames":frames,"contacts":contacts,"checks":checks,"failures":failures,"sources_before":frozen,"sources_after":after,"hashes_stable":frozen==after,"note":"140ms is the logical event; first60Hz observation is150ms. No frame at exactly140ms is claimed. Full viewport native originals, no crop/scale/actor-target fitting. Only N/starter; no other-view/tier approval.","approved_focal_Main":false,"approved_complete_family":false,"publication":false}
		var path:=OUTPUT+"/timeline.json"
		if FileAccess.file_exists(path): _check(false,"Focal report already exists; preserve it.")
		else:
			var file:=FileAccess.open(path,FileAccess.WRITE)
			if file: file.store_string(JSON.stringify(report,"\t"));file.close()
			else: _check(false,"Write focal report.")
	print("NORTH MAIN FOCAL | cases="+str(cases.size())+" | frames="+str(frames.size())+" | checks="+str(checks)+" | failures="+str(failures.size()))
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
