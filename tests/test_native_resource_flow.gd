extends SceneTree
## Tile-contract retest through Main and normal keyboard/mouse events. Candidate
## stone03 is a declared draw fixture; its face never authorizes a mining hit.
## Floor fixtures isolate routing from combat/automatic portals. No personal save.
const Geometry=preload("res://scripts/resource_geometry.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Intent=preload("res://scripts/work_intent.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Approach=preload("res://tests/work_contact_approach.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const NormalClock=preload("res://tests/normal_mining_test_contract.gd")
const METADATA="res://assets/art/kit_v1/geometry/stone_03.json"
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var before: Dictionary={}
var mined:=0

func _initialize() -> void: _run.call_deferred()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [METADATA,"res://assets/art/kit_v1/sources/stone_authored_03.png","res://scripts/main.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/work_intent.gd","res://scripts/action_definitions.gd","res://scripts/game_state.gd","res://tests/work_contact_approach.gd","res://tests/real_input_driver.gd","res://tests/normal_mining_test_contract.gd","res://tests/test_native_resource_flow.gd"]: result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	before=_hashes()
	var installed:=_configure_profiles(false)
	_check(installed.valid,"Install declared initial profiles before Main/world creation")
	if not installed.valid:
		print("FAIL: initial test profiles unavailable; "+str(installed))
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://native_resource_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	main.mineral_profile_fixture=true # Declared authoring profile installed above; normal startup is a separate test.
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.music.set_volume(0)
	driver=Driver.new(main)
	await _eight_way_input()
	if failures.is_empty(): await _floors()
	for error: String in driver.failures: _check(false,"Input driver: "+error)
	var after:=_hashes()
	_check(before==after,"Runtime/source/harness hashes stay frozen through the round")
	var report: Dictionary={"checks":checks,"failures":failures,"observations":observations,"mined_resources":mined,"events":driver.event_count,"frames":driver.frame_count,"simulated_seconds":driver.simulated_seconds,"trace":driver.trace,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":_scope()}
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	_check(teardown.released,"Scene/audio released after native contact round")
	report.teardown=teardown
	report.checks=checks
	report.failures=failures
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/"+_report_name()+".json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	Geometry.use_legacy_fixture()
	print("%s: %d native Main resource checks; %d events; %d mined; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,report.events,mined,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _report_name() -> String: return "native_resource_flow"

func _scope() -> String:
	return "New work-intent-2-tile retest, separate from historical physical-face/Q25 proofs. Stage1: candidate native stone03 draw metadata installed before Main creation, other materials explicitly legacy; eight selected neighbouring cells at30/60/144Hz. Arena feet are first centred by144Hz normal input walking, then action timing uses the declared rate. Stage2: draw-profile clones of candidate stone03 installed for all four kinds BEFORE constructing each generated dungeon; no final material appearance/publication claim. Occupancy/full-tile mineral collision, captured cell and LOS authorize hits, never art faces or Q25. Original generator distribution/IDs/HP/rewards retained. Isolated slots, normal InputEvent walking/tool use;12 independent floor fixtures, combat/portals disabled, energy restored before strikes. No actor-position writes during a route, campaign/survival or artistic approval claim."

func _floor_scope() -> String:
	return "New tile-contract route retest: independent floor spawn through set_region; no position assignments afterward. Candidate draw-profile clones, original material IDs/rewards/distribution and full-cell collision retained; art face is not a hit gate."

func _configure_profiles(for_floors: bool) -> Dictionary:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(METADATA))
	if not for_floors: return Geometry.configure_profiles({"stone":raw},true)
	# The real generator has copper/iron/crystal, never stone. In this narrowly
	# declared draw-only fixture, retain the old shared art metadata. Gameplay
	# occupancy/collision comes from tiles. No generated entity is renamed/inserted.
	var fixtures: Dictionary={}
	for kind: String in Geometry.KINDS:
		var fixture:=raw.duplicate(true)
		fixture.id=kind
		fixture.geometry_revision="test_geometry_only_stone03_"+kind
		fixtures[kind]=fixture
	return Geometry.configure_profiles(fixtures)

func _prepare_tile_arena() -> bool:
	driver.release_all()
	game.new_game()
	main.set_region("farm",Vector2(800,700),false)
	main.ui.close()
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array()
	main.enemies.clear()
	driver.nav_key=""
	# Arrival(800,700) lies near a tile edge. Walk to its centre BEFORE adding
	# a solid neighbouring mineral; never move the actor to fit the resource.
	var center:=Grid.center(Grid.cell_at(main.hero))
	var original_dt: float=driver.dt
	driver.dt=1.0/144.0
	var reached: bool=await driver.walk_to(center,0.8)
	driver.dt=original_dt
	_check(reached and main.hero.distance_to(center)<=0.8,"Arena actor reaches cell interior through normal walking")
	return reached and main.hero.distance_to(center)<=0.8

func _tile_resource(id: String, kind: String, origin: Vector2, heading: Vector2, hp: int) -> Dictionary:
	var cell:=Grid.target_cell(origin,heading)
	return {"id":id,"kind":kind,"pos":Grid.center(cell),"tile_origin":cell,"tile_size":Vector2i.ONE,"hp":hp}

func _eight_way_input() -> void:
	for rate: int in [30,60,144]:
		driver.dt=1.0/rate
		for index: int in Approach.HEADINGS.size():
			if not await _prepare_tile_arena(): return
			var origin: Vector2=main.hero
			var heading: Vector2=Approach.HEADINGS[index]
			var resource:=_tile_resource("test:native_%d_%d"%[rate,index],"stone",origin,heading,4)
			main.world.resources.assign([resource])
			main.world.refresh_resource_navigation()
			_check(main.world.walkable(origin) and not main.world.walkable(resource.pos),"Eight-way fixture starts outside the whole solid mineral cell")
			await driver.tap_key(KEY_4)
			var energy_before: float=game.energy
			await driver.mouse_click_world(origin+heading*60)
			_check(main.tool_action_timer>0 and main.active_mining_contact.get("resource_id","")==resource.id,"Normal input selects intended cell owner in direction%d at%dHz"%[index,rate])
			_check(NormalClock.capture_matches(main,NormalClock.expected(main,heading)),"Normal native-resource capture follows literal directional clock")
			_check(main.active_work_intent.get("cell")==resource.tile_origin and main.active_mining_contact.get("cell")==resource.tile_origin,"Captured intent and preview keep the neighbouring tile")
			_check(main.active_mining_contact.get("tile_contract","")==Intent.REVISION and main.active_mining_contact.get("intersection",PackedVector2Array()).is_empty(),"Tile preview does not require a fabricated face intersection")
			_check(resource.hp==4 and game.energy==energy_before,"Native ore/energy stay intact during windup")
			await driver.advance(0.1)
			_check(resource.hp==4 and game.energy==energy_before,"No damage/cost before the action contact boundary")
			await driver.advance(0.13)
			_check(resource.hp==3 and main.hero==origin,"One native contact damages once without moving actor")
			_check(game.energy==energy_before-float(Actions.definition("pickaxe").energy_cost) and main.pending_tool_action.is_empty(),"Tile contact consumes one token and one energy cost")
			_check(not main.contact_marks.is_empty() and main.contact_marks.back().kind=="mineral","Native contact emits mineral feedback")
			await driver.advance(0.25)
			_check(resource.hp==3 and game.energy==energy_before-float(Actions.definition("pickaxe").energy_cost) and main.tool_action_timer<=0,"Complete recovery cannot duplicate native ore damage/cost")
			observations.append({"kind":"eight_way_tile_contact","contract":Intent.REVISION,"rate":rate,"setup_walk_rate":144,"direction":index,"origin":str(origin),"selected_cell":str(resource.tile_origin),"tile_size":str(resource.tile_size),"resource_pos":str(resource.pos),"hp_after":resource.hp,"draw_revision":Geometry.revision("stone")})

func _walkable_anchor() -> bool:
	driver._prepare_nav()
	var options:=Approach.anchors(main.world,main.hero,Driver.GRID)
	if options.is_empty(): return false
	# The nearest rounded cell can be solid beside an ore. Walk to a verified
	# connected anchor before invoking AStar; never assign a replacement position.
	var target: Vector2=options[0]
	var original_dt: float=driver.dt
	driver.dt=1.0/144.0
	for step: int in 80:
		if main.hero.distance_to(target)<0.8: break
		driver.steer(target-main.hero)
		driver.step()
	driver.release_all()
	driver.dt=original_dt
	return main.hero.distance_to(target)<0.8

func _flood() -> Dictionary:
	driver._prepare_nav()
	var start: Vector2i=Vector2i((main.hero/Driver.GRID).round())
	var reached: Dictionary={}
	if not driver.nav.is_in_boundsv(start) or driver.nav.is_point_solid(start): return reached
	var queue: Array[Vector2i]=[start]
	reached[start]=true
	var cursor:=0
	while cursor<queue.size():
		var cell:=queue[cursor]
		cursor+=1
		for direction: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next:=cell+direction
			if reached.has(next) or not driver.nav.is_in_boundsv(next) or driver.nav.is_point_solid(next): continue
			var from:=Vector2(cell)*Driver.GRID
			var to:=Vector2(next)*Driver.GRID
			if main.world.move_actor(from,to-from).distance_to(to)>0.01: continue
			reached[next]=true
			queue.append(next)
	return reached

func _all_rooms(reached: Dictionary) -> bool:
	for y: int in main.world.data.height:
		for x: int in main.world.data.width:
			if main.world.data.tiles[y][x]!=1: continue
			var center:=Vector2(x*32+16,y*32+16)
			if main.world.walkable(center) and not reached.has(Vector2i(center/Driver.GRID)): return false
	return true

func _mine(resource: Dictionary, approach: Dictionary) -> bool:
	await driver.tap_key(KEY_4)
	var reached:=false
	for attempt: int in 3:
		# Walk to a point one physical step before the intended origin, then take
		# that normal step to establish facing. This works without an OS cursor
		# warp or direct actor/facing assignment on every rendering backend.
		var original_dt: float=driver.dt
		driver.dt=1.0/144.0
		var lead: Vector2=Vector2(approach.feet)-Vector2(approach.heading)*main.WALK_SPEED*driver.dt
		if not await driver.walk_to(lead,0.9):
			driver.dt=original_dt
			return false
		driver.steer(approach.heading)
		driver.step()
		driver.release_all()
		driver.dt=original_dt
		var preview: Dictionary=main.mining_preview()
		observations.append({"kind":"actual_preview","resource_id":str(resource.id),"planned_origin":str(approach.feet),"actual_origin":str(main.hero),"actual_facing":str(main.facing),"preview_resource_id":preview.get("resource_id",""),"attempt":attempt,"input_margin":approach.get("input_margin",0)})
		if preview.get("resource_id","")==resource.id:
			reached=true
			break
		# A valid planned origin is not a guarantee after physical movement.
		# Replan from the real position; do not press Use at an invalid preview.
		approach=Approach.input_candidate(main,driver,resource)
		if approach.is_empty(): break
	_check(reached,"Actual input-facing preview names intended generated ore: "+str(resource.id))
	if not reached: return false
	var start: Vector2=main.hero
	var initial: int=resource.hp
	for hit: int in range(initial+1):
		if game.removed.has(resource.id): break
		game.energy=game.max_energy() # Declared isolated input fixture; no survival claim.
		var hp_before: int=resource.hp
		var energy_before: float=game.energy
		var intent:=Intent.preview(main.hero,main.facing)
		var selected:=Grid.resource_at(main.world.resources,intent.cell,game.removed)
		var preview: Dictionary=main.mining_preview()
		observations.append({"kind":"generated_tile_strike","contract":Intent.REVISION,"resource_id":str(resource.id),"hp":resource.hp,"actual_origin":str(main.hero),"planned_origin":str(approach.feet),"heading":str(approach.heading),"selected_cell":str(intent.cell),"footprint":str(Grid.footprint(resource)),"preview":preview,"pre_action_timer":main.tool_action_timer,"pre_attack_timer":main.attack_timer,"modal":main.ui.modal,"energy":game.energy})
		_check(selected.valid and selected.status=="found" and selected.resource.id==resource.id,"Actual adjacent cell has exactly the intended resource owner")
		_check(preview.get("resource_id","")==resource.id and preview.get("cell")==intent.cell,"Revalidated tile preview remains exact before normal Use input")
		_check(preview.get("tile_contract","")==Intent.REVISION and preview.get("los_to")==Grid.center(intent.cell),"Generated route uses cell contract and cell-centre LOS")
		await driver.tap_key(KEY_SPACE)
		_check(main.tool_action_timer>0,"Normal input starts generated ore action: "+str(resource.id))
		_check(main.active_mining_contact.get("resource_id","")==resource.id and main.active_work_intent.get("cell")==intent.cell,"Generated ore action freezes exact cell ownership: "+str(resource.id))
		if main.tool_action_timer<=0 or main.active_mining_contact.get("resource_id","")!=resource.id: return false
		var strength: int=main.pending_tool_action.get("strength",1)
		await driver.advance(0.5)
		_check(main.hero==start,"Mining recovery preserves physical origin")
		_check(resource.hp==maxi(0,hp_before-strength) and game.get_resource_hp(str(resource.id),hp_before)==resource.hp,"Generated hit updates live and persistent HP exactly once")
		_check(game.energy==energy_before-float(Actions.definition("pickaxe").energy_cost) and main.pending_tool_action.is_empty(),"Generated hit charges once and consumes the pending token")
	if not game.removed.has(resource.id): return false
	mined+=1
	if main.world.region=="mine":
		var occupied:=Grid.footprint(resource)
		for y: int in range(occupied.position.y,occupied.end.y):
			for x: int in range(occupied.position.x,occupied.end.x):
				_check(not main.world.navigation.is_point_solid(Vector2i(x,y)),"Native depletion clears every occupied navigation cell: "+str(resource.id))
	return true

func _floors() -> void:
	var installed:=_configure_profiles(true)
	_check(installed.valid,"Install declared floor profiles before generating dungeon worlds")
	if not installed.valid: return
	driver.dt=1.0/60.0
	game.new_game()
	for floor_index: int in range(1,13):
		driver.release_all()
		game.minutes=480.0
		main.set_region("mine",Vector2.ZERO,false,floor_index)
		main.ui.close()
		main.enemies.clear()
		main.world.portals.clear()
		driver.nav_key=""
		var spawn: Vector2=main.hero
		var mined_before:=mined
		for ore_index: int in main.world.data.ores.size():
			var ore: Dictionary=main.world.data.ores[ore_index]
			var id: String="ore:%d:%d:%s:%d"%[game.day,floor_index,str(main.world.endless),ore_index]
			var actual: Dictionary={}
			for resource: Dictionary in main.world.resources:
				if str(resource.id)==id: actual=resource;break
			_check(not actual.is_empty(),"Generated ore ID/order remains original: "+id)
			if actual.is_empty(): return
			_check(actual.kind==ore.kind and actual.hp==game.get_resource_hp(id,int(ore.hp)),"Generated material/default HP remain original: "+id)
			_check(actual.get("tile_origin")==ore.cell and actual.get("tile_size")==Vector2i.ONE and actual.pos==Grid.center(ore.cell),"Generated ore is aligned to its original whole cell: "+id)
			_check(not main.world.walkable(actual.pos) and main.world.navigation.is_point_solid(ore.cell),"Generated mineral cell blocks feet and navigation before depletion: "+id)
		_check(main.world.walkable(spawn),"Native profile preserves generated floor spawn%d"%floor_index)
		_check(_walkable_anchor(),"Floor%d actor walks to its connected grid anchor"%floor_index)
		var reached:=_flood()
		var first_mineral:=false
		for attempt: int in range(main.world.resources.size()+1):
			if first_mineral and _all_rooms(reached): break
			var progressed:=false
			for resource: Dictionary in main.world.resources:
				if not Geometry.supports(str(resource.kind)) or game.removed.has(resource.id): continue
				var approach:=Approach.input_candidate(main,driver,resource)
				if approach.is_empty(): continue
				if not await _mine(resource,approach):
					_check(false,"Floor%d normal-input tile route/contact failed for%s"%[floor_index,resource.id])
					return
				first_mineral=true
				_check(_walkable_anchor(),"Post-mining actor walks to connected anchor")
				reached=_flood()
				progressed=true
				break
			if not progressed: break
		_check(first_mineral,"Floor%d mines a real generated tile owner through the declared draw fixture"%floor_index)
		_check(_all_rooms(reached),"Floor%d all free tile centers connected after progressive tile mining"%floor_index)
		for resource: Dictionary in main.world.resources:
			if not Geometry.supports(str(resource.kind)) or game.removed.has(resource.id): continue
			_check(not Approach.input_candidate(main,driver,resource).is_empty(),"Remaining mineral retains a connected neighbouring-cell approach: "+str(resource.id))
		observations.append({"kind":"generated_floor","contract":Intent.REVISION,"floor":floor_index,"spawn":str(spawn),"final":str(main.hero),"resources_mined":mined-mined_before,"tile_owners_mined":first_mineral,"all_rooms_connected":_all_rooms(reached),"resource_count":main.world.resources.size(),"seed":main.world.data.get("seed",0),"scope":_floor_scope()})
		print("NATIVE FLOOR%d: %d mined; rooms=%s"%[floor_index,mined-mined_before,str(_all_rooms(reached))])
