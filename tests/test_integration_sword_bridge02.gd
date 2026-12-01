extends SceneTree
## Main-scene integration with explicit fixtures, not a claim of manual end-to-end play.
## Uses the real world collision, boundary travel, combat, fishing and insect capture.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
const WorkApproach = preload("res://tests/work_contact_approach.gd")
const NormalClock = preload("res://tests/normal_mining_test_contract.gd")
var game: Node
const NetFixture = preload("res://tests/net_opening_regression_fixture01.gd")
var net_fixture := NetFixture.new()
const Bridge = preload("res://tests/sword_private_regression_fixture01.gd")
var main: Node
var failures: Array[String] = []
var checks: int = 0
var test_directory: String
var flood_parents: Dictionary = {}
var flood_anchor_repairs: Array[Dictionary] = []
const GRID: int = 16
const DIRECTIONS: Array[Vector2i] = [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	game = root.get_node("Game")
	test_directory = "user://integration_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(test_directory)
	game.save_override = test_directory + "/state.json"
	main = Bridge.new_main()
	if main == null:
		push_error("Exact private sword bridge unavailable")
		quit(2)
		return
	root.add_child(main)
	if not Bridge.select_sword(main):
		push_error("Exact private sword profile unavailable")
		quit(2)
		return
	main.set_process(false)
	main.new_game()
	main.ui.close()
	_check(game.has_save(), "New game did not save into isolated slot")
	_test_outdoors()
	_test_overlapping_interaction()
	_test_mine_paths()
	_test_combat()
	_test_reconnect()
	_test_minigames()
	_test_fishing_shoreline()
	_test_activity_lifecycle()
	_test_tool_contact()
	_test_enemy_animation_motion()
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	_check(shutdown_result.released,"Scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override = ""
	for filename: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(test_directory+"/"+filename): DirAccess.remove_absolute(test_directory+"/"+filename)
	DirAccess.remove_absolute(test_directory)
	if failures.is_empty():
		print("PASS: %d Main integration checks: collision flood, automatic boundaries, 12 mine floors, combat, reconnect, world fishing and direct net capture. Isolated saves." % checks)
		quit(0)
	else:
		for message: String in failures: push_error(message)
		print("FAIL: %d / %d Main integration checks" % [failures.size(),checks])
		quit(1)

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition: failures.append(message)

func _collision_flood() -> Dictionary:
	var reachable: Dictionary = {}
	var rounded: Vector2=(main.hero/GRID).round()*GRID
	if not WorkApproach.connected(main.world,main.hero,rounded):
		# A body-valid exposed-face origin may round into a neighboring solid.
		# Reach a verified nearby grid anchor through collision before flooding;
		# replacing the actor with its rounded coordinate would be a teleport.
		var options:=WorkApproach.anchors(main.world,main.hero,GRID)
		if options.is_empty(): return reachable
		var before: Vector2=main.hero
		var reached: bool=_follow_contact_segment(options[0])
		_check(reached,"Flood planner physically reaches connected grid anchor")
		flood_anchor_repairs.append({"floor":main.world.floor_index,"from":str(before),"invalid_rounded":str(rounded),"anchor":str(options[0]),"actual":str(main.hero),"reached":reached,"method":"world.move_actor in <=2px steps, no position replacement"})
		print("FLOOD ANCHOR REPAIR: "+JSON.stringify(flood_anchor_repairs.back()))
		if not reached: return reachable
	var start: Vector2i = Vector2i((main.hero / GRID).round())
	flood_parents={start:start}
	if not main.world.walkable(Vector2(start)*GRID): return reachable
	var queue: Array[Vector2i] = [start]
	reachable[start] = true
	var cursor: int = 0
	while cursor < queue.size():
		var cell: Vector2i = queue[cursor]
		cursor += 1
		var from: Vector2 = Vector2(cell)*GRID
		for direction: Vector2i in DIRECTIONS:
			var next: Vector2i = cell+direction
			if reachable.has(next): continue
			var toward: Vector2 = Vector2(next)*GRID
			if not main.world.walkable(toward) or not main.world.walkable((from+toward)*0.5): continue
			if main.world.move_actor(from,toward-from).distance_to(toward) > 0.01: continue
			reachable[next] = true
			flood_parents[next]=cell
			queue.append(next)
	return reachable

func _interaction_reachable(reachable: Dictionary, target: Vector2, id: String, radius: float) -> bool:
	for cell: Vector2i in reachable:
		var position: Vector2 = Vector2(cell)*GRID
		if position.distance_to(target) >= radius: continue
		main.hero = position
		main.find_nearest()
		if str(main.nearest.get("id","")) == id: return true
	return false

func _test_outdoors() -> void:
	# Unlocking Clovis is a visibility fixture, not simulated story completion.
	game.set_flag("boss8")
	for region: String in ["farm","town","forest","lake","marsh","stone","grove"]:
		main.set_region(region,Vector2(800,800),false)
		var reachable: Dictionary = _collision_flood()
		_check(reachable.size()>1000,"Outdoor collision flood unexpectedly small: "+region)
		for npc: Dictionary in main.available_npcs():
			_check(_interaction_reachable(reachable,main.npc_position(npc),str(npc.id),66),"NPC unreachable through interaction selection: %s/%s" % [region,npc.id])
		for marker: Dictionary in main.world.interactions:
			_check(_interaction_reachable(reachable,marker.pos,str(marker.id),66),"Marker unreachable through interaction selection: %s/%s" % [region,marker.id])
		var routes: Array = main.world.exits.duplicate(true)
		for route: Dictionary in routes:
			main.set_region(region,route.pos,false)
			_check(main.world.walkable(Vector2(route.pos)),"Exit stand position collides: %s/%s" % [region,route.target])
			var boundary: Vector2 = route.pos
			match str(route.edge):
				"west": boundary.x = 24
				"east": boundary.x = main.world.bounds.x - 24
				"north": boundary.y = 32
				"south": boundary.y = main.world.bounds.y - 24
			_check(reachable.has(Vector2i((Vector2(route.pos)/GRID).round())),"Boundary corridor inaccessible from map interior: %s/%s" % [region,route.target])
			main.transition_cooldown = 0
			for step: int in range(50):
				main.hero = main.world.move_actor(main.hero,(boundary-main.hero).limit_length(4))
				main.check_map_transition()
				if main.world.region != region: break
			_check(main.world.region == route.target and not main.ui.modal,"Walking to boundary did not transition: %s/%s" % [region,route.target])
			main.transition_cooldown = 0
			main.check_map_transition()
			_check(main.world.region == route.target,"Arrival bounced back through boundary")
	game.new_game()

func _test_overlapping_interaction() -> void:
	main.set_region("town",Vector2(960,672),false)
	main.npc_states["teo"] = {"pos":main.hero,"facing":Vector2.DOWN,"moving":false,"time":0.0}
	main.world.resources = [{"id":"test:overlap_herb","kind":"herb","pos":main.hero}]
	main.find_nearest()
	_check(main.nearest.get("id","") == "test:overlap_herb","Resident standing on a resource prevents gathering")
	main.interact()
	main.find_nearest()
	_check(game.removed.has("test:overlap_herb") and main.nearest.get("id","") == "teo","Gathering overlap did not restore NPC interaction")

func _test_mine_paths() -> void:
	for floor_index in range(1,13):
		main.set_region("mine",Vector2.ZERO,false,floor_index)
		var reachable: Dictionary = _collision_flood()
		_check(main.world.walkable(main.hero),"Mine spawn collides at floor %d" % floor_index)
		for marker: Dictionary in main.world.interactions:
			_check(_interaction_reachable(reachable,marker.pos,str(marker.id),66),"Mine marker not interactable: floor %d/%s" % [floor_index,marker.id])
		main.hero=(Vector2(main.world.data.spawn)+Vector2(0.5,0.5))*32
		var path: PackedVector2Array = main.world.navigation.get_point_path(main.world.data.spawn,main.world.data.exit)
		for index in range(1,path.size()):
			for step in range(4): main.hero = main.world.move_actor(main.hero,(path[index]-main.hero).limit_length(8))
		_check(main.hero.distance_to(path[path.size()-1])<1,"Actor cannot follow actual AStar route to staircase on floor %d" % floor_index)
		# The staircase route above must be free BEFORE mining. Side rooms may
		# require mining, so prove progressive access using actual contacts.
		# Geometry fixture: remove combat/automatic transitions and restore energy
		# before each strike. This is not an earned campaign or survival test.
		main.enemies.clear()
		main.world.portals.clear()
		reachable=_collision_flood()
		for attempt in range(main.world.resources.size()):
			if _free_floor_reached(reachable): break
			var progressed := false
			for resource: Dictionary in main.world.resources:
				if resource.kind not in ["stone","copper","iron","crystal"] or game.removed.has(resource.id): continue
				var approach := _mining_approach(reachable,resource)
				if approach.is_empty(): continue
				var body_reached: bool=_follow_flood_to(approach.anchor) and _follow_contact_segment(approach.feet)
				_check(body_reached,"Body follows route to exposed face: %s actual=%s anchor=%s feet=%s"%[resource.id,main.hero,approach.anchor,approach.feet])
				if not body_reached: break
				main.facing=approach.heading
				main.tool=3
				for hit in 4:
					if game.removed.has(resource.id): break
					game.energy=game.max_energy()
					main.collect_resource(resource)
					_check(main.tool_action_timer>0,"Reachable ore starts contact: %s hero=%s heading=%s center_los=%s face_los=%s preview=%s"%[resource.id,main.hero,main.facing,main.world.has_line_of_sight(main.hero,resource.pos,str(resource.id)),main.world.has_line_of_sight(approach.geometry.los_from,approach.geometry.los_to,str(resource.id)),main.mining_preview().get("resource_id","")])
					_check(NormalClock.capture_matches(main,NormalClock.expected(main,approach.heading)),"Reachable ore captures the independent directional normal clock")
					main._process(0.5)
				if not game.removed.has(resource.id): continue
				var ore_cell := Vector2i(Vector2(resource.pos)/32)
				_check(not main.world.navigation.is_point_solid(ore_cell),"Depleted ore opens navigation immediately")
				reachable=_collision_flood()
				progressed=true
				break
			if not progressed: break
		_check(_free_floor_reached(reachable),"Every free room is reachable after mining accessible passages: floor%d"%floor_index)
		for resource: Dictionary in main.world.resources:
			if resource.kind not in ["stone","copper","iron","crystal"] or game.removed.has(resource.id): continue
			_check(not _mining_approach(reachable,resource).is_empty(),"Remaining solid mineral has a reachable neighbouring-cell approach: "+str(resource.id))

func _free_floor_reached(reachable: Dictionary) -> bool:
	for y in range(main.world.data.height):
		for x in range(main.world.data.width):
			if main.world.data.tiles[y][x]!=1: continue
			var sample := Vector2i(x*2+1,y*2+1)
			if main.world.walkable(Vector2(sample)*GRID) and not reachable.has(sample): return false
	return true

func _mining_approach(reachable: Dictionary, resource: Dictionary) -> Dictionary:
	for candidate: Dictionary in WorkApproach.candidates(main.world,resource):
		for anchor: Vector2 in WorkApproach.anchors(main.world,candidate.feet,GRID):
			if reachable.has(Vector2i((anchor/GRID).round())):
				candidate.anchor=anchor
				return candidate
	return {}

func _follow_contact_segment(feet: Vector2) -> bool:
	for step in range(64):
		if main.hero.distance_to(feet)<0.01: return true
		var motion: Vector2=(feet-main.hero).limit_length(2.0)
		var next: Vector2=main.world.move_actor(main.hero,motion)
		if next.distance_squared_to(main.hero+motion)>0.0001: return false
		main.hero=next
	return false

func _follow_flood_to(feet: Vector2) -> bool:
	var cursor := Vector2i((feet/GRID).round())
	var path: Array[Vector2] = []
	while flood_parents.has(cursor):
		path.push_front(Vector2(cursor)*GRID)
		if flood_parents[cursor]==cursor: break
		cursor=flood_parents[cursor]
	for point: Vector2 in path:
		main.hero=main.world.move_actor(main.hero,point-main.hero)
		if main.hero.distance_to(point)>0.01: return false
	return main.hero.distance_to(feet)<0.01

func _enemy(id: String, at: Vector2, health: float = 100) -> Dictionary:
	return {"id":id,"kind":"slime","pos":at,"hp":health,"max_hp":health,"cooldown":1.0,"windup":0.0,"hurt":0.0,"path":PackedVector2Array()}

func _test_sword_blocked_inside_volume() -> void:
	main.set_region("farm", Vector2(640.125, 640.375), false)
	main.facing = Vector2.RIGHT
	main.tool = 4
	var origin: Vector2 = main.hero
	var target := origin + Vector2(24,0)
	var blocker := Rect2(origin + Vector2(12,-2),Vector2(2,4))
	var family: RefCounted = main._sword_family
	var shape: Dictionary = family.capture("right",game.equipment)
	var signed_hit: Dictionary = family.evaluate(shape,origin,"slime",target)
	_check(signed_hit.valid and signed_hit.hit and main.world.has_line_of_sight(origin,target),
		"Blocked test starts with an otherwise valid signed sword contact")
	main.world.obstacles.append(blocker)
	_check(main.world.walkable(origin) and main.world.walkable(target)
		and not main.world.walkable(origin + Vector2(8, 0)) and not main.world.has_line_of_sight(origin,target),
		"The controlled obstacle blocks LOS between valid feet inside sword volume")
	var enemy := _enemy("test:blocked_signed_sword",target)
	main.enemies=[enemy]
	main.attack_timer=0
	var energy: float = game.energy
	main.use_tool()
	_check(main.sword_pending,"A blocked target still allows the paid windup")
	main._process(0.13)
	_check(not main.sword_pending and main._sword_action.consumed and main._sword_action.marks.is_empty()
		and enemy.hp==100 and game.energy==energy-5.0,"Actual signed contact refuses a blocked target exactly once")
	main.world.obstacles.erase(blocker)
	_check(main.world.has_line_of_sight(origin,target), "Removing the fixture restores LOS")
	main.set_region("mine", Vector2.ZERO, false, 1)

func _test_combat() -> void:
	game.new_game()
	main.set_region("mine",Vector2.ZERO,false,1)
	main.ui.close()
	main.hero=(Vector2(main.world.data.spawn)+Vector2(0.5,0.5))*32
	main.facing=Vector2.RIGHT
	main.tool=4
	main.attack_timer=0
	main.enemies=[_enemy("test:front",main.hero+Vector2(24,0)),_enemy("test:back",main.hero-Vector2(45,0))]
	var energy_before: float = game.energy
	main.use_tool()
	_check(main.enemies[0].hp==100,"Sword dealt damage before its contact animation")
	main.use_tool()
	_check(game.energy==energy_before-5,"Repeated press charged energy twice during sword windup")
	main._process(0.13)
	_check(main.enemies[0].hp<100 and main.enemies[1].hp==100,"Sword failed directional damage fixture")
	var damaged_health: float = main.enemies[0].hp
	main.use_tool()
	_check(main.enemies[0].hp==damaged_health and game.energy==energy_before-5,"Tool cooldown allowed duplicate swing")
	_test_sword_blocked_inside_volume()
	main.hurt_timer=0
	game.hp=100
	main.hurt(8)
	main.hurt(8)
	_check(game.hp==92,"Invulnerability failed to absorb immediate second damage")
	main.hurt_timer=0
	main.hurt(8)
	_check(game.hp==84,"Damage did not resume after invulnerability")
	# Deliberate wall-separation fixture: find floor-wall-floor in this real mine.
	var separated: bool = false
	for floor_index in range(1,13):
		main.set_region("mine",Vector2.ZERO,false,floor_index)
		for y in range(1,main.world.data.height-1):
			for x in range(1,main.world.data.width-3):
				if main.world.data.tiles[y][x]==1 and main.world.data.tiles[y][x+1]==0 and main.world.data.tiles[y][x+2]==1:
					main.hero=Vector2(x*32+16,y*32+16)
					main.facing=Vector2.RIGHT
					main.enemies=[_enemy("test:wall",main.hero+Vector2(64,0))]
					main.attack_timer=0
					game.energy=100
					main.use_tool()
					main._process(0.13)
					_check(main.enemies[0].hp==100,"Sword hits through solid wall at floor %d cell %d,%d" % [floor_index,x,y])
					var hidden_ore := {"id":"test:ore_behind_wall","kind":"copper","hp":3,"pos":main.hero+Vector2(64,0)}
					main.world.resources.append(hidden_ore)
					main.attack_timer=0
					main.tool=3
					var mining_energy: float=game.energy
					main.collect_resource(hidden_ore)
					_check(main.tool_action_timer>0 and hidden_ore.hp==3 and game.energy==mining_energy,"Blocked mining starts a free gesture without an early effect")
					main._process(0.5)
					_check(hidden_ore.hp==3 and main.tool_action_timer==0 and game.energy==mining_energy,"Mining reaches ore through a solid wall or charges for an impossible contact")
					main.find_nearest()
					_check(main.nearest.get("id","")!=hidden_ore.id,"Interaction selects resource behind a solid wall")
					main.enemies[0].kind="guardian"
					main.enemies[0].windup=0.01
					main.hurt_timer=0
					game.hp=100
					main.update_enemies(0.02)
					_check(game.hp==100,"Guardian attack crosses solid wall at floor %d cell %d,%d" % [floor_index,x,y])
					separated=true
					break
			if separated: break
		if separated: break
	_check(separated,"Could not construct wall-separation combat fixture")
	main.hurt_timer=0
	game.money=100
	game.hp=1
	var inventory_before: Dictionary=game.inventory.duplicate(true)
	main.hurt(20)
	_check(main.world.region=="farm" and game.hp>0 and game.inventory==inventory_before and game.money==90,"Defeat recovery lost items or failed to return safely")
	main.ui.close()

func _test_reconnect() -> void:
	main.set_region("mine",Vector2.ZERO,false,3)
	# Pick a genuine walkable non-entry cell for the saved-position fixture.
	var saved_position: Vector2=(Vector2(main.world.data.exit)+Vector2(0.5,0.5))*32
	main.hero=saved_position
	game.player_pos=saved_position
	game.add("fish",3)
	_check(game.save_game(),"Could not save main-scene reconnect fixture")
	main.set_region("farm",Vector2(800,700),false)
	main.continue_game()
	_check(main.world.region=="mine" and main.world.floor_index==3 and game.count("fish")==3,"Continue did not restore region/floor/inventory")
	_check(main.hero.distance_to(saved_position)<1,"Continue reset saved mine position to entrance")

func _test_minigames() -> void:
	var normal_active := net_fixture.ready(main)
	_check(normal_active,"Pinned normal net and rod are both active")
	main.set_region("lake",Vector2(1050,650),false)
	main.ui.close()
	game.energy=100
	main.start_fishing()
	var fish_before: int=game.count("fish")
	var session: RefCounted=main.fishing
	_check(session != null and not main.ui.modal,"Fishing did not start directly in world")
	if session == null: return
	var casting_position: Vector2 = main.hero
	Input.action_press("move_right")
	main._process(0.1)
	Input.action_release("move_right")
	_check(main.hero == casting_position,"Fishing allowed player to walk away from the float")
	var reel_release := InputEventAction.new()
	reel_release.action="use_tool"
	reel_release.pressed=false
	main._unhandled_input(reel_release)
	for step in range(700):
		if session.state == "bite": break
		main._process(1.0/60.0)
	var reel_press := InputEventAction.new()
	reel_press.action="use_tool"
	reel_press.pressed=true
	main._unhandled_input(reel_press)
	_check(session.state == "hooked" and game.count("fish")==fish_before+2 and not main.ui.modal,"World fishing did not reward successful reaction")
	main._process(0.36) # Complete the previous catch recovery before recasting.
	main.start_fishing()
	session=main.fishing
	_check(session!=null,"Fishing can recast after catch recovery")
	if session==null: return
	fish_before=game.count("fish")
	for step in range(900):
		if not session.is_active(): break
		main._process(1.0/60.0)
	_check(session.state == "escaped" and game.count("fish")==fish_before and not main.ui.modal,"Late fishing rewarded fish or left modal")
	main._process(0.36) # Complete escape recovery.
	main.start_fishing()
	session=main.fishing
	_check(session!=null,"Fishing can recast after escape recovery")
	if session==null: return
	session.set_reel_pressed(false)
	main.use_tool()
	_check(session.result_reason == "early" and game.count("fish")==fish_before,"Early fishing rewarded fish")
	main._process(0.36) # Complete early-reel recovery.
	main.start_fishing()
	_check(main.fishing!=null,"Fishing can recast before cancellation test")
	if main.fishing==null: return
	var cancel := InputEventAction.new()
	cancel.action="pause"
	cancel.pressed=true
	main._unhandled_input(cancel)
	_check(not main.ui.modal and main.fishing==null and game.count("fish")==fish_before,"Escape did not cancel world fishing without opening pause")
	# Capture is a directional world action: no UI, timing cursor or minigame.
	# Keep the existing arena and species. The fixture offsets only the orbit
	# origin so the living insect intersects the signed mouth on the native tick.
	if not normal_active: return
	main.world.resources.clear()
	game.minutes=480
	game.energy=100
	main.hero=Vector2(800,800)
	main.facing=Vector2.RIGHT
	main.tool=6
	var insect_before: int=game.count("butterfly")
	var bug := net_fixture.aimed(main, "test:bug", "right", 0.17)
	main.world.bugs=[bug]
	var contact_point := NetFixture.future(main, bug, 0.17)
	_check(main.world.walkable(main.hero) and main.world.has_line_of_sight(main.hero,contact_point),"Positive net fixture has an unobstructed physical arena")
	_check(net_fixture.intersects("right", main.hero, contact_point) and main.bug_species(bug).category=="butterfly","Moving insect reaches the signed aperture with the expected daytime species")
	main.attack_timer=0
	main.net_timer=0
	main.swing_net()
	_check(not game.removed.has("test:bug"),"Net windup must not capture before contact")
	main._process(0.17)
	_check(game.removed.has("test:bug") and game.count("butterfly")==insect_before+1 and not main.ui.modal,"Direct insect capture did not update collection")
	_check(main.bug_position(bug).distance_to(contact_point)<0.01,"The contact tick resolves the expected live position")
	main.attack_timer=0
	main.net_timer=0
	# Retain the old E anchor and choose a phase in which the orbit is still
	# in the former cone, but physically beyond the new mouth.
	var old_bug := {"id":"test:bug_old_cone","kind":"butterfly","pos":main.hero+Vector2(32,0),"phase":PI/2.0-main.elapsed*0.8}
	main.world.bugs=[old_bug]
	var old_point := NetFixture.future(main, old_bug, 0.17)
	_check(NetFixture.in_legacy_cone(main.hero, Vector2.RIGHT, old_point) and main.world.has_line_of_sight(main.hero, old_point),"Former E fixture is in its old unobstructed cone")
	_check(not net_fixture.intersects("right", main.hero, old_point),"Former E fixture lies outside the new aperture")
	var before_miss: float = game.energy
	main.swing_net()
	_check(main.net_pending,"The old cone still allows a swing in the empty aperture")
	main._process(0.17)
	_check(not main.net_pending and not game.removed.has(old_bug.id) and game.count("butterfly")==insect_before+1 and is_equal_approx(game.energy,before_miss),"Missing the visible mouth does not charge or award a capture")
	main.attack_timer=0
	main.net_timer=0
	main.world.bugs=[{"id":"test:bug_behind","kind":"butterfly","pos":main.hero-Vector2(48,0),"phase":0.0}]
	main.swing_net()
	main._process(0.17)
	_check(not game.removed.has("test:bug_behind") and not main.ui.modal,"Net captured an insect behind the player")
	main.attack_timer=0
	main.net_timer=0
	main.world.bugs=[{"id":"test:bug_far","kind":"butterfly","pos":main.hero+Vector2(100,0),"phase":0.0}]
	main.swing_net()
	main._process(0.17)
	_check(not game.removed.has("test:bug_far") and not main.ui.modal,"Net exceeded its physical reach")

func _reach_bite(session: RefCounted) -> void:
	for step: int in range(700):
		if session.state == "bite" or not session.is_active(): return
		main._process(1.0/60.0)
	_check(false,"Fishing input fixture never reached bite")

func _test_fishing_shoreline() -> void:
	for region: String in ["lake","marsh"]:
		main.set_region(region,Vector2(1000,700),false)
		var valid_casts := 0
		for y in range(560,1040,40):
			for x in range(1000,1560,40):
				var at := Vector2(x,y)
				if not main.world.walkable(at): continue
				main.hero=at
				var target: Vector2=main.fishing_target()
				if not target.is_finite(): continue
				valid_casts += 1
				_check(Geometry2D.is_point_in_polygon(target,main.world.water_polygon),"Bobber lands outside the rendered water: "+region)
				for deck: Rect2 in main.world.decks:
					_check(not deck.has_point(target),"Bobber lands on the pier")
		_check(valid_casts>=5,"Organic shoreline has too few usable fishing locations: "+region)
		main.hero=Vector2(800,800)
		_check(not main.fishing_target().is_finite(),"Fishing is allowed far from water")

func _shore_fixture() -> void:
	main.set_region("lake",Vector2(1088,640),false)
	main.ui.close()
	main.world.resources.clear() # Isolate the fishing marker from nearby forage.
	game.energy=100

func _test_activity_lifecycle() -> void:
	for controller: bool in [false,true]:
		_shore_fixture()
		var interact_event: InputEvent
		var reel_event: InputEvent
		if controller:
			interact_event=InputEventJoypadButton.new()
			interact_event.button_index=JOY_BUTTON_A
			reel_event=InputEventJoypadButton.new()
			reel_event.button_index=JOY_BUTTON_X
		else:
			interact_event=InputEventKey.new()
			interact_event.physical_keycode=KEY_E
			reel_event=InputEventKey.new()
			reel_event.physical_keycode=KEY_SPACE
		interact_event.pressed=true
		reel_event.pressed=true
		main._unhandled_input(interact_event)
		var session: RefCounted=main.fishing
		_check(session!=null,"Keyboard/controller interaction did not cast from marker")
		if session==null: continue
		var fish_before: int=game.count("fish")
		main.ui.on_tool.call(6)
		_check(main.tool==5 and session.is_active(),"HUD tool selection interrupted fishing")
		_check(main.ui.tools_row.get_child(5).focus_mode==Control.FOCUS_NONE,"HUD rod button steals space-key focus")
		_reach_bite(session)
		main._unhandled_input(reel_event)
		_check(session.state=="hooked" and game.count("fish")==fish_before+2,"Marker cast swallowed first keyboard/controller reel")
	_shore_fixture()
	main.tool=5
	Input.action_press("use_tool")
	main.use_tool()
	var held_session: RefCounted=main.fishing
	var echo:=InputEventKey.new()
	echo.physical_keycode=KEY_SPACE
	echo.pressed=true
	echo.echo=true
	main._unhandled_input(echo)
	_check(held_session!=null and held_session.is_active(),"Keyboard repeat reeled during the cast")
	_reach_bite(held_session)
	main.use_tool()
	_check(held_session.state=="bite","Holding tool automatically caught the fish")
	Input.action_release("use_tool")
	var mouse_release:=InputEventMouseButton.new()
	mouse_release.button_index=MOUSE_BUTTON_LEFT
	mouse_release.pressed=false
	main._input(mouse_release) # A HUD-consumed release never reaches _unhandled_input.
	var mouse_press:=InputEventMouseButton.new()
	mouse_press.button_index=MOUSE_BUTTON_LEFT
	mouse_press.pressed=true
	main._unhandled_input(mouse_press)
	_check(held_session.state=="hooked","GUI-consumed release left fishing input stuck")
	_shore_fixture()
	main.start_fishing()
	var transition_session: RefCounted=main.fishing
	var before_transition: int=game.count("fish")
	main.set_region("farm",Vector2(800,800),false)
	_check(main.fishing==null and transition_session.state=="cancelled" and game.count("fish")==before_transition,"Map change retained/rewarded unfinished fishing")
	_shore_fixture()
	main.start_fishing()
	var pause_session: RefCounted=main.fishing
	main.show_pause()
	_check(main.ui.modal and main.fishing==null and pause_session.state=="cancelled","Direct pause retained a hidden fishing session")
	_shore_fixture()
	main.start_fishing()
	var saved_session: RefCounted=main.fishing
	var saved_fish: int=game.count("fish")
	_check(game.save_game(),"Failed to save while fishing")
	main.show_title()
	_check(main.fishing==null and saved_session.state=="cancelled","Title screen retained fishing")
	main.continue_game()
	_check(main.fishing==null and game.count("fish")==saved_fish and not main.ui.modal,"Save/load restored transient fishing or granted fish")
	main.start_fishing()
	var new_game_session: RefCounted=main.fishing
	main.new_game()
	_check(main.fishing==null and new_game_session.state=="cancelled" and game.count("fish")==0,"New game leaked previous fishing activity")
	main.ui.close()
	main.set_region("mine",Vector2.ZERO,false,1)
	main.tool=4
	main.facing=Vector2.RIGHT
	main.enemies=[_enemy("test:departing",main.hero+Vector2(24,0))]
	main.use_tool()
	_check(main.sword_pending,"Sword transition fixture did not start windup")
	main.set_region("mine",Vector2.ZERO,false,2)
	main.enemies=[_enemy("test:arrival",main.hero+Vector2(24,0))]
	main._process(0.2)
	_check(not main.sword_pending and not main.sword_active and main.enemies[0].hp==100,"Pending sword contact damaged enemies after changing map")
	for fishing_position: Vector2 in [Vector2(1088,640),Vector2(1200,670),Vector2(1248,670)]:
		main.set_region("lake",fishing_position,false)
		game.energy=100
		main.start_fishing()
		_check(main.fishing!=null,"Cannot cast from valid shore or pier position %s" % fishing_position)
		_check(Rect2(1140,580,460,440).has_point(main.bobber),"Bobber landed outside the water")
		for deck: Rect2 in main.world.decks:
			_check(not deck.grow(4).has_point(main.bobber),"Bobber landed on the pier instead of water")
		main.cancel_fishing()
	main.hero=Vector2(1200,900) # Deliberately unsupported water position.
	var energy_before: float=game.energy
	main.start_fishing()
	_check(main.fishing==null and game.energy==energy_before,"Unsupported feet could cast and spend energy in water")
	_shore_fixture()
	main.show_pause()
	main.start_fishing()
	_check(main.fishing==null,"Fishing could start underneath a modal menu")
	main.ui.close()
	main.start_fishing()
	var released_session: WeakRef=weakref(main.fishing)
	main.cancel_fishing()
	_check(released_session.get_ref()==null,"Fishing signal captures retain completed sessions")

func _test_tool_contact() -> void:
	main.set_region("farm",Vector2(560,600),false)
	main.ui.close()
	game.energy=100
	game.plots.erase("17,19")
	main.facing=Vector2.DOWN
	main.tool=0
	main.use_tool()
	_check(main.tool_action=="hero_hoe" and not game.plots.has("17,19"),"Hoe changed soil before its contact frame")
	main.tool=2 # Changing the selected slot must not change an already committed action.
	var origin: Vector2=main.hero
	Input.action_press("move_right")
	main._process(0.13)
	Input.action_release("move_right")
	_check(main.hero==origin and not game.plots.has("17,19"),"Tool windup moved the actor or applied its effect too soon")
	var frozen_time: float=main.tool_action_timer
	main.show_pause()
	main._process(1.0)
	_check(main.tool_action_timer==frozen_time and not game.plots.has("17,19"),"Tool action advanced underneath pause menu")
	main.ui.close()
	main._process(0.09)
	_check(game.plots.get("17,19",{}).get("tilled",false) and not game.plots["17,19"].watered and game.energy==97,"Hoe contact used changed toolbar slot or wrong energy cost")
	_check(main.pending_tool_action.is_empty(),"Tool effect remained pending after contact")
	main._process(0.3)
	main.use_tool()
	_check(main.tool_action=="hero_watering" and not game.plots["17,19"].watered,"Watering happened before animation contact")
	main._process(0.22)
	_check(game.plots["17,19"].watered and game.energy==94,"Watering contact failed or changed energy cost")
	main._process(0.3)
	main.hero=Vector2(592,600)
	main.tool=0
	game.plots.erase("18,19")
	main.use_tool()
	main.set_region("town",Vector2(800,800),false)
	main._process(0.5)
	_check(not game.plots.has("18,19") and main.pending_tool_action.is_empty() and main.tool_action.is_empty(),"Pending cultivation survived map transition")
	main.set_region("mine",Vector2.ZERO,false,1)
	main.enemies=[]
	main.tool=3
	game.energy=100
	main.facing=Vector2.DOWN
	var ore: Dictionary={"id":"test:timed_ore","kind":"stone","pos":main.hero+Vector2(4,36),"hp":2}
	main.world.resources=[ore]
	var stone_before: int=game.count("stone")
	main.collect_resource(ore)
	_check(main.tool_action=="hero_pickaxe" and ore.hp==2 and game.energy==100,"Mining should defer both damage and energy to its contact pose")
	main.collect_resource(ore)
	_check(game.energy==100,"Repeated interaction spent energy during pickaxe windup")
	main._process(0.22)
	_check(ore.hp==1 and game.energy==96 and game.count("stone")==stone_before,"First pickaxe contact must charge once, damage once and not deliver premature loot")
	main._process(0.3)
	main.collect_resource(ore)
	main._process(0.22)
	_check(game.removed.has(ore.id) and game.count("stone")==stone_before+2,"Second mining contact failed to deliver original loot")
	main._process(0.3)
	var abandoned: Dictionary={"id":"test:abandoned_ore","kind":"stone","pos":main.hero+Vector2(4,36),"hp":2}
	main.world.resources=[abandoned]
	main.collect_resource(abandoned)
	main.set_region("town",Vector2(800,800),false)
	main._process(0.5)
	_check(abandoned.hp==2 and not game.removed.has(abandoned.id),"Pickaxe callback damaged a resource after leaving its map")

func _test_enemy_animation_motion() -> void:
	main.set_region("mine",Vector2.ZERO,false,1)
	var path: PackedVector2Array=main.world.navigation.get_point_path(main.world.data.spawn,main.world.data.exit)
	_check(path.size()>2,"Enemy animation fixture needs a walkable route")
	if path.size()<=2: return
	main.hero=path[2]
	var enemy: Dictionary=_enemy("test:animation",path[0])
	enemy.kind="machine"
	enemy.path=path
	main.enemies=[enemy]
	main.nav_timer=1.0
	main.update_enemies(0.05)
	_check(bool(enemy.get("moving",false)) and float(enemy.get("anim_time",0.0))>0,"Moving creature did not advance its walk animation")
	var active_time: float=enemy.get("anim_time",0.0)
	enemy.windup=0.4
	main.update_enemies(0.05)
	_check(not enemy.moving and enemy.anim_time==active_time,"Stationary windup continued creature walk animation")

