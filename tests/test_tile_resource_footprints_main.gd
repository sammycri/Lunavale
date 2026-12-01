extends SceneTree
## Opt-in logical rectangle fixture, not resource-art/generator acceptance.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const ORIGIN:=Vector2i(25,21)
var main: Node
var game: Node
var driver: RefCounted
var directory:=""
var output_root:=""
var checks:=0
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
var contacts: Array[Dictionary]=[]
var sources_before: Dictionary={}

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures.append(label);push_error(label)
func _xy(p: Vector2) -> Array: return [p.x,p.y]
func _cell(p: Vector2i) -> Array: return [p.x,p.y]
func _center(origin: Vector2i,size: Vector2i) -> Vector2:
	return Vector2(origin)*32.0+Vector2(size)*16.0

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument=="--capture": push_error("Logical rectangle fixtures cannot certify/capture resource artwork");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/tile_footprints_main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a new project-local evidence directory");quit(1);return
	for path: String in ["res://tests/test_tile_resource_footprints_main.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/normal_mining_test_contract.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/game_state.gd","res://scripts/tool_action_rules.gd","res://scripts/dungeon_generator.gd","res://scripts/dungeon_persistence.gd","res://assets/art/kit_v1/manifest.json","res://assets/art/action_v6/mining_publication.json","res://project.godot"]: sources_before[path]=FileAccess.get_sha256(path)
	Geometry.use_legacy_fixture()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://tile_footprints_main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();main.mineral_profile_fixture=true
	root.add_child(main);main.set_process(false);driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Real isolated title input")
	_check(await driver.activate_button("Abrir a porta"),"Real prologue input")
	main.music.set_volume(0)
	await _rectangle(Vector2i(2,1),0)
	await _rectangle(Vector2i(1,2),2)
	_check(cases.size()==2 and contacts.size()==6,"Two rectangles complete two hits and one empty gesture each")
	for message: String in driver.failures: _check(false,"Input: "+message)
	var after: Dictionary={}
	for path: String in sources_before: after[path]=FileAccess.get_sha256(path)
	_check(sources_before==after,"Runtime, normal catalogs and project bytes remain unchanged")
	_check(main.tile_resource_review_snapshot().is_empty(),"No synthetic rectangle is published as tile-resource art")
	var report: Dictionary={"checks":checks,"failures":failures,"logic_passed":failures.is_empty(),"resource_art_or_generation_accepted":false,"cases":cases,"contacts":contacts,"input_events":driver.event_count,"updates":driver.frame_count,"sources_before":sources_before,"sources_after":after,"hashes_stable":sources_before==after,"required_feedback":{"status":"OPEN_SEPARATE_REQUIREMENT","observed_legacy_points":contacts.map(func(row: Dictionary): return {"id":row.resource_id,"cell":row.cell,"point":row.impact_point}),"scope":"Fixture uses one legacy presentation face; registered larger variants also had one fixed anchor at audit time. The pure per-cell feedback helper/registered-source proof is a separate increment, never inferred from this logical pass."},"scope":"Opt-in Main/InputEvents2x1 and1x2 logic only. Declared initial forest arenas; subsequent approaches, circling and traversal use actual input, no actor/facing/camera assignment. Synthetic geometry explicitly reuses the legacy draw profile at larger footprints; no art capture/publication/PNG/export. Each entity has one ID/HP; two cells share captured force/cost and one reward, unrelated neighbor stays intact, and actual walking traverses both cells after depletion. Existing World.walkable/driver path planner are covered; mine AStarGrid, generator distribution and save reconstruction/migration are not. Current generator/build_mine still reconstruct1x1, so no invented rectangular persistence pass. The isolated slot is temporary and no personal save is accessed."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write rectangle report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d logical rectangle checks; %d cases; feedback/art/generation remain separate"%["PASS_LOGIC_ONLY" if failures.is_empty() else "FAIL",checks,cases.size()])
	quit(0 if failures.is_empty() else 1)

func _approach(cell: Vector2i,heading: Vector2) -> bool:
	var step:=Vector2i(int(heading.x),int(heading.y))
	var reached: bool=await driver.walk_to(Grid.center(cell-step*2),2.5)
	_check(reached,"Real input walks around the full reservation to staging")
	if not reached: return false
	driver.steer(heading)
	var touched:=false
	for tick: int in range(180):
		var before: Vector2=main.hero
		driver.step()
		if Vector2(main.hero-before).distance_to(heading*float(main.WALK_SPEED)*float(driver.dt))>0.001: touched=true;break
	driver.release_all();driver.step()
	_check(touched and Intent.heading(main.facing)==heading and Grid.cell_at(main.hero)+step==cell,"Actual collision/feet select the intended neighboring cell without fitting")
	return touched and Grid.cell_at(main.hero)+step==cell

func _rectangle(size: Vector2i,tier: int) -> void:
	var label: String="%dx%d"%[size.x,size.y]
	var before_failures: int=failures.size()
	driver.release_all();main.ui.close();game.new_game();game.equipment=tier;driver.dt=1.0/60.0
	var spawn:=Grid.center(ORIGIN-Vector2i(0,2))
	main.set_region("forest",spawn,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.autosave=0
	game.energy=100;game.action_rest=30
	var resource: Dictionary={"id":"fixture:rectangle:"+label,"kind":"stone","tile_origin":ORIGIN,"tile_size":size,"pos":_center(ORIGIN,size),"hp":2*(1+tier)}
	var neighbor: Dictionary={"id":"fixture:neighbor:"+label,"kind":"stone","tile_origin":ORIGIN+Vector2i(4,4),"tile_size":Vector2i.ONE,"pos":_center(ORIGIN+Vector2i(4,4),Vector2i.ONE),"hp":7}
	main.world.resources.assign([neighbor,resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	_check(main.hero==spawn and Grid.footprint(resource)==Rect2i(ORIGIN,size),"Declared spawn and strict rectangular ownership")
	var cells: Array[Vector2i]=[ORIGIN,ORIGIN+Vector2i(size.x-1,size.y-1)]
	for cell: Vector2i in cells: _check(not main.world.walkable(Grid.center(cell)),"Both occupied cells block the actor")
	var items: int=game.count("stone");var xp: int=game.skills.mining
	for index: int in range(2):
		var cell: Vector2i=cells[index]
		var heading:=Vector2.DOWN if index==0 or size.y==1 else Vector2.LEFT
		if not await _approach(cell,heading): return
		var owner: Dictionary=Grid.resource_at(main.world.resources,cell,game.removed)
		_check(owner.valid and owner.status=="found" and owner.resource==resource and int(resource.hp)==(2-index)*(1+tier),"Each distinct cell addresses the same existing ID/HP pool")
		_check(main.world.has_line_of_sight(main.hero,Grid.center(cell),str(resource.id)),"LOS ignores only the selected entity's full reservation")
		await _gesture(resource,cell,true)
		_check(neighbor.hp==7 and not game.removed.has(neighbor.id),"Same-kind unrelated neighbor remains intact")
		if index==0: _check(int(resource.hp)==1+tier and game.count("stone")==items and not game.removed.has(resource.id),"First cell preserves one partial HP pool with no premature reward")
	_check(resource.hp==0 and game.removed.get(resource.id,false) and game.count("stone")==items+2 and int(game.skills.mining)==xp+8,"Second cell depletes one entity and rewards exactly once")
	await _gesture(resource,cells[1],false)
	_check(game.count("stone")==items+2 and int(game.skills.mining)==xp+8 and neighbor.hp==7,"Empty gesture cannot repeat loot or redirect to a neighbor")
	for cell: Vector2i in cells:
		_check(main.world.walkable(Grid.center(cell)),"All cells release together after removal")
		_check(await driver.walk_to(Grid.center(cell),2.5),"Real movement traverses the released footprint")
	cases.append({"size":_cell(size),"tier":tier,"entity_id":resource.id,"initial_hp":2*(1+tier),"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"cells":cells.map(func(cell: Vector2i): return _cell(cell)),"items_gained":game.count("stone")-items,"xp_gained":int(game.skills.mining)-xp,"passed":before_failures==failures.size()})

func _tick(cost: float) -> Dictionary:
	# Literal one-step recurrence checks every update, including natural regen
	# BEFORE contact. It never forces energy/rest during an action.
	var dt: float=driver.dt;var before: float=game.energy
	var rest: float=maxf(0,float(game.action_rest)-dt)
	var hunger: float=maxf(0,float(game.hunger)-dt*0.035)
	var buff: float=maxf(0,float(game.food_buff)-dt)
	var precontact: float=minf(100.0+15.0*int(game.house_level)+(20.0 if buff>0 else 0.0),before+dt*(6.0 if hunger>=15 else 2.5)) if rest<=0 else before
	driver.step()
	_check(absf(float(game.energy)-(precontact-cost))<=0.00001 and absf(float(game.action_rest)-(0.7 if cost>0 else rest))<=0.000000001,"Independent per-update regeneration/cost ledger")
	return {"regen":precontact-before,"cost":precontact-float(game.energy)}

func _gesture(resource: Dictionary,cell: Vector2i,hit: bool) -> void:
	await driver.tap_key(KEY_4)
	var feet: Vector2=main.hero;var facing: Vector2=main.facing
	var clock: Dictionary=NormalClock.expected(main,Intent.heading(facing))
	var hp: int=resource.hp;var force: int=1+int(game.equipment);var sequence: int=main.work_sequence
	await driver.tap_key(KEY_SPACE)
	_check(NormalClock.capture_matches(main,clock) and main.active_work_intent.get("cell")==cell and main.active_work_intent.get("origin")==feet and main.work_sequence==sequence+1,"Real Space captures one cell/origin and literal normal clock")
	_check(int(main.pending_tool_action.get("strength",-1))==force,"Captured force remains independent of rectangle area")
	var row: Dictionary={"resource_id":resource.id,"cell":_cell(cell),"actual_feet":_xy(feet),"hp_before":hp,"force":force,"expected_hit":hit,"token_events":0,"cost":0.0,"regeneration":0.0,"impact_point":null}
	var contact_tick: int=ceili(float(clock.contact_seconds)*60.0-0.000000001)
	var end_tick: int=ceili(float(clock.duration_seconds)*60.0-0.000000001)
	for tick: int in range(1,end_tick+1):
		var pending: bool=not main.pending_tool_action.is_empty()
		var energy: Dictionary=_tick(4.0 if hit and tick==contact_tick else 0.0)
		row.cost+=float(energy.cost);row.regeneration+=float(energy.regen)
		if pending and main.pending_tool_action.is_empty():
			row.token_events+=1
			if main.active_mining_contact.get("impact_point") is Vector2: row.impact_point=_xy(main.active_mining_contact.impact_point)
		_check(main.pending_tool_action.is_empty()==(tick>=contact_tick) and int(resource.hp)==(maxi(0,hp-force) if hit and tick>=contact_tick else hp),"One independent contact changes one shared HP pool, without early/duplicate effect")
		_check(main.hero==feet and main.facing==facing,"Tool gesture never relocates or retargets the actor")
	_check(row.token_events==1 and main.tool_action_timer==0 and main.attack_timer==0 and main.work_sequence==sequence+1,"Exactly one input token completes at the normal endpoint")
	row.hp_after=resource.hp;row.duration_seconds=clock.duration_seconds;row.contact_seconds=clock.contact_seconds
	contacts.append(row)
