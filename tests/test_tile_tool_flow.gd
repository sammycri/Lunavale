extends SceneTree
## Real Space events in declared initial arenas, not a human/exploration test.
## No source/asset snapshots. Optional PNGs show the normal 1x1 indicator only.
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var captures: Array[String]=[]
var capture:=false
var face_misses:=0
var output_root:="res://test-results/tile_tool_flow"

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if capture and DisplayServer.get_name()=="headless":
		push_error("Graphical tile indicator requires a renderer");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://tile_tool_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start from title with isolated save")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue through keyboard")
	main.music.set_volume(0)
	if capture:
		DisplayServer.window_move_to_foreground()
		await driver.settle(8)
	for rate: int in [30,60,144]:
		driver.dt=1.0/float(rate)
		for offset: Vector2 in [Vector2(-6,-8),Vector2(6,8)]:
			for index: int in range(8):
				await _small(rate,index,offset)
		await _large(rate)
		driver.dt=1.0/float(rate)
		await _refusals()
	_check(face_misses>0,"Whole-cell hits include legitimate targets refused by the historical narrow-face solver")
	await _navigation()
	_generation_regression()
	driver.dt=0.5
	await _one_large_delta()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	var report={"checks":checks,"failures":failures,"observations":observations,"input_events":driver.event_count,
		"historical_face_misses_with_successful_tile_hit":face_misses,"captures":captures,
		"scope":"Normal Main without stroke override; actual Space events in cleared initial arenas. 8 headings, two fractional positions, 30/60/144Hz, all four cells of one2x2 entity, walls/corner/empty/outside/duplicates, one contact and navigation release. 2x2 art/generation and device/human/campaign approval are not asserted.",
		"sources":{}}
	for path: String in ["scripts/world_grid.gd","scripts/work_intent.gd","scripts/main.gd","scripts/world.gd","scripts/action_definitions.gd","tests/normal_mining_test_contract.gd","tests/test_tile_tool_flow.gd","project.godot"]:
		report.sources[path]=FileAccess.get_sha256("res://"+path)
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene and audio")
	report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var output:=FileAccess.open(output_root+("/gpu.json" if capture else "/headless.json"),FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"));output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d tile-tool flow checks; %d input events; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,report.input_events,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(origin: Vector2, heading: Vector2) -> void:
	driver.release_all();main.ui.close();game.new_game()
	main.set_region("stone",origin,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:
		main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear()
	# Explicit initial calibration spawn, before any action/input being checked.
	main.hero=origin;main.facing=heading;main.tool=3
	main.cancel_tool_action();main.attack_timer=0
	game.energy=100;game.action_rest=10;driver.nav_key=""
	_check(main.mining_stroke_review_profile.is_empty(),"Exercise normal tile path without authoring override")
	await driver.advance(0)

func _ore(cell: Vector2i, size: Vector2i=Vector2i.ONE) -> Dictionary:
	return {"id":"test:tile_ore","kind":"copper","tile_origin":cell,"tile_size":size,
		"pos":Vector2(cell)*32+Vector2(size)*16,"hp":3}

func _small(rate: int, index: int, offset: Vector2) -> void:
	var origin:=Grid.center(Vector2i(25,21))+offset
	var direction: Vector2=Intent.DIRECTIONS[index]
	await _fixture(origin,direction)
	var selected:=Vector2i(25,21)+Vector2i(Grid.CELL_STEPS[index])
	var ore:=_ore(selected);main.world.resources.append(ore)
	_check(main.world.walkable(origin),"Actor starts outside whole occupied tile")
	_check(not main.world.walkable(Grid.center(selected)),"Mineral reserves its full ground tile")
	_check(main.mining_preview().get("resource_id","")==ore.id,"Normal preview selects the indicated adjacent tile")
	var historical:=Geometry.contact_candidate(ore,origin,direction)
	if not historical.allowed: face_misses+=1
	var picture:=capture and rate==60 and offset==Vector2(-6,-8) and index in [0,2,6]
	if picture: await _picture("direction%d_ready"%index)
	await driver.tap_key(KEY_SPACE)
	_check(ore.hp==3 and main.active_work_intent.cell==selected,"Start gesture without premature damage and capture cell")
	_check(NormalClock.capture_matches(main,NormalClock.expected(main,direction)),"Whole-cell capture follows independent directional normal clock")
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	await driver.advance(0.1)
	_check(ore.hp==3,"No mining hit during windup")
	await driver.advance(0.13)
	_check(ore.hp==2 and is_equal_approx(game.energy,96),"Exactly one whole-cell hit and one cost")
	_check(main.hero==origin and main.active_work_intent==intent,"No actor snapping or retargeting during gesture")
	if picture: await _picture("direction%d_contact"%index)
	await driver.advance(0.3)
	_check(ore.hp==2 and is_equal_approx(game.energy,96) and main.pending_tool_action.is_empty() and main.tool_action_timer<=0,"Complete normal recovery has no second hit/cost")
	observations.append({"rate":rate,"direction":index,"origin":str(origin),"cell":str(selected),"hp_after":ore.hp,"energy_after":game.energy,"historical_face_allowed":historical.allowed})

func _large(rate: int) -> void:
	var top_left:=Vector2i(25,21)
	for y: int in range(2):
		for x: int in range(2):
			var cell:=top_left+Vector2i(x,y)
			var step:=Vector2i.UP if y==0 else Vector2i.DOWN
			var heading:=Vector2.DOWN if y==0 else Vector2.UP
			await _fixture(Grid.center(cell+step),heading)
			var ore:=_ore(top_left,Vector2i(2,2));main.world.resources.append(ore)
			for row: int in range(2):
				for column: int in range(2):
					_check(not main.world.walkable(Grid.center(top_left+Vector2i(column,row))),"All four occupied large-resource cells block feet")
			_check(main.world.walkable(main.hero),"Large-resource approach remains outside its footprint")
			await driver.tap_key(KEY_SPACE);await driver.advance(0.5)
			_check(ore.hp==2 and is_equal_approx(game.energy,96),"Any of the four cells addresses the same single entity once")
			observations.append({"rate":rate,"large_target_cell":str(cell),"resource_id":ore.id,"hp_after":ore.hp,"logical_fixture_not_final_art":true})

func _refusals() -> void:
	for variant: String in ["empty","outside","wall","diagonal_corner","duplicate_id","moved_to_other_cell"]:
		var heading:=Vector2(0.7071067811865476,0.7071067811865476) if variant=="diagonal_corner" else Vector2.DOWN
		await _fixture(Grid.center(Vector2i(25,21)),heading)
		var selected: Vector2i=Intent.preview(main.hero,heading).cell
		var ore:=_ore(selected)
		if variant=="outside": ore=_ore(selected+Vector2i.DOWN)
		if variant!="empty": main.world.resources.append(ore)
		if variant=="wall": main.world.obstacles.append(Rect2(main.hero+Vector2(-15,12),Vector2(30,2)))
		if variant=="diagonal_corner": main.world.obstacles.append(Grid.rect(Vector2i(26,21)))
		if variant=="duplicate_id":
			var duplicate:=_ore(Vector2i(30,30));main.world.resources.append(duplicate)
		await driver.tap_key(KEY_SPACE)
		_check(main.tool_action_timer>0,"Refused/empty effect still permits a free gesture: "+variant)
		if variant=="moved_to_other_cell":
			ore.tile_origin+=Vector2i.RIGHT;ore.pos=Grid.center(ore.tile_origin)
		await driver.advance(0.5)
		_check(ore.hp==3 and game.energy==100 and main.pending_tool_action.is_empty(),"No effect/charge or residual action: "+variant)

func _navigation() -> void:
	main.set_region("mine",Vector2.ZERO,false,1);main.enemies.clear()
	var chosen:=Vector2i(-1,-1)
	for y: int in range(1,int(main.world.data.height)-2):
		for x: int in range(1,int(main.world.data.width)-2):
			if main.world.data.tiles[y][x]==1 and main.world.data.tiles[y][x+1]==1 and main.world.data.tiles[y+1][x]==1 and main.world.data.tiles[y+1][x+1]==1:
				chosen=Vector2i(x,y);break
		if chosen.x>=0: break
	_check(chosen.x>=0,"Generated floor has a declared 2x2 open calibration area")
	if chosen.x<0: return
	var ore:=_ore(chosen,Vector2i(2,2));main.world.resources.assign([ore])
	main.world.refresh_resource_navigation()
	for y: int in range(2):
		for x: int in range(2): _check(main.world.navigation.is_point_solid(chosen+Vector2i(x,y)),"Navigation reserves all large footprint cells")
	game.removed[ore.id]=true;main.world.refresh_resource_navigation()
	for y: int in range(2):
		for x: int in range(2): _check(not main.world.navigation.is_point_solid(chosen+Vector2i(x,y)),"Removal releases every footprint cell, preserving terrain")

func _one_large_delta() -> void:
	await _fixture(Grid.center(Vector2i(25,21)),Vector2.DOWN)
	var ore:=_ore(Vector2i(25,22));main.world.resources.append(ore)
	await driver.tap_key(KEY_SPACE);driver.step()
	_check(ore.hp==2 and is_equal_approx(game.energy,96),"Delta .5 crossing windup/contact/recovery still commits only once")

func _generation_regression() -> void:
	# Normal generation/reconstruction only; no simulation advances the insect
	# bases. Keep value signatures in memory, not another source snapshot batch.
	driver.release_all();game.new_game()
	var seed: int=game.world_seed
	var day: int=game.day
	for region: String in ["farm","town","forest","lake","marsh","stone","grove"]:
		game.removed.clear()
		main.set_region(region,Vector2(800,700),false)
		var resources_before: Array[Dictionary]=[]
		var bugs_before: Array[Dictionary]=[]
		var cells: Dictionary={}
		var ids: Dictionary={}
		var mineral_ids: Array[String]=[]
		var loose_count:=0
		_check(not main.world.resources.is_empty(),"Exterior generation produces resources: "+region)
		_check(not main.world.bugs.is_empty(),"Exterior generation produces insects: "+region)
		for resource: Dictionary in main.world.resources:
			var id:=str(resource.id)
			var cell:=Grid.cell_at(resource.pos)
			_check(not ids.has(id),"Generated resource IDs are unique: "+region+"/"+id)
			_check(not cells.has(cell),"Generated static resources occupy distinct cells: "+region+"/"+id)
			ids[id]=true;cells[cell]=true
			_check(resource.get("tile_origin")==cell and resource.get("tile_size")==Vector2i.ONE and resource.pos==Grid.center(cell),"Every static resource has an explicit centred1x1 footprint: "+region+"/"+id)
			resources_before.append({"id":id,"kind":str(resource.kind),"pos":resource.pos,"phase":resource.get("phase"),"tile_origin":resource.get("tile_origin"),"tile_size":resource.get("tile_size")})
			if Geometry.supports(str(resource.kind)):
				mineral_ids.append(id)
			else:
				loose_count+=1
				_check(main.world.walkable(resource.pos),"Loose resource is born on walkable ground outside every mineral: "+region+"/"+id)
		for bug: Dictionary in main.world.bugs:
			_check(main.world.walkable(bug.pos),"Insect base is born on walkable ground outside every mineral: "+region+"/"+str(bug.id))
			bugs_before.append({"id":str(bug.id),"kind":str(bug.kind),"pos":bug.pos,"phase":bug.phase})
		var rng_before: int=main.world.rng.state
		for id: String in mineral_ids: game.removed[id]=true
		main.set_region(region,Vector2(800,700),false)
		var resources_after: Array[Dictionary]=[]
		var bugs_after: Array[Dictionary]=[]
		for resource: Dictionary in main.world.resources:
			resources_after.append({"id":str(resource.id),"kind":str(resource.kind),"pos":resource.pos,"phase":resource.get("phase"),"tile_origin":resource.get("tile_origin"),"tile_size":resource.get("tile_size")})
			if not Geometry.supports(str(resource.kind)):
				_check(main.world.walkable(resource.pos),"Loose resource remains walkable after mineral removal/rebuild: "+region+"/"+str(resource.id))
		for bug: Dictionary in main.world.bugs:
			_check(main.world.walkable(bug.pos),"Insect base remains walkable after mineral removal/rebuild: "+region+"/"+str(bug.id))
			bugs_after.append({"id":str(bug.id),"kind":str(bug.kind),"pos":bug.pos,"phase":bug.phase})
		_check(game.world_seed==seed and game.day==day,"Generation/rebuild keeps identical seed/day: "+region)
		_check(resources_after==resources_before,"Removing minerals cannot reroll resource IDs/kinds/positions/phase/tile metadata: "+region)
		_check(bugs_after==bugs_before,"Removing minerals cannot reroll insect IDs/kinds/base positions/phases: "+region)
		_check(main.world.rng.state==rng_before,"Removal-dependent repair consumes no additional generation RNG: "+region)
		observations.append({"kind":"exterior_generation_regression","region":region,"seed":seed,"day":day,"resources":resources_before.size(),"minerals_marked_removed":mineral_ids.size(),"loose_resources":loose_count,"insects":bugs_before.size(),"resources_identical_after_removal":resources_after==resources_before,"insects_identical_after_removal":bugs_after==bugs_before,"rng_state_identical_after_removal":main.world.rng.state==rng_before})

func _picture(label: String) -> void:
	# Fixture state is assigned before simulation; invalidate cached CanvasItem
	# draws explicitly so a ready still cannot show the previous arena/direction.
	main.queue_redraw();main.world.queue_redraw()
	await driver.settle(3)
	await RenderingServer.frame_post_draw
	_check(DisplayServer.window_is_focused(),"Graphical indicator capture retains focus")
	DirAccess.make_dir_recursive_absolute(output_root+"/stills")
	var path:=output_root+"/stills/"+label+".png"
	_check(root.get_texture().get_image().save_png(path)==OK,"Save actual renderer still "+label)
	captures.append(path)
