extends RefCounted
## Schedule and physical paths between staffed interiors and their streets.
const ShopInteriors := preload("res://scripts/e3_shop_interiors.gd")
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")
const ROOM := {"celia":"celia_house","bento":"bento_workshop"}
const AREAS := ["town","celia_house","bento_workshop"]
const PACE := 44.0
const BACKGROUND_INTERVAL := 0.125
const PASSING_RADIUS := 20.0
const PASSING_PAUSE := 0.18
const MARKET_PERIOD := 7
const MARKET_START := 570.0
const MARKET_END := 660.0
const WORK_POINTS := {
	"celia": [
		{"target":Vector2(736,480),"label":"Organizando a praça"},
		{"target":Vector2(817,554),"label":"Conferindo as bancas"},
		{"target":Vector2(927,563),"label":"Preparando a mesa comunitária"},
	],
	"bento": [
		{"target":Vector2(448,448),"label":"Revisando ferramentas na bancada"},
		{"target":Vector2(418,475),"label":"Separando as encomendas"},
	],
}
const HOME_POINTS := {
	"celia":[Vector2(402,409),Vector2(638,373),Vector2(518,435)],
	"bento":[Vector2(704,346),Vector2(445,410),Vector2(599,342)],
}

var geometry: Dictionary = {}
var navigation: Dictionary = {}
var expanded_simulation := false

func configure(world_script: GDScript, areas: Array = AREAS) -> void:
	for area: String in areas:
		var world: Node2D = world_script.new()
		world.navigation_only = true
		world.configure(area)
		var router := NPCRoutine.new()
		router.configure(world, true, expanded_simulation and world.interior_data.is_empty())
		geometry[area] = world
		navigation[area] = router

func release() -> void:
	navigation.clear()
	for world: Node2D in geometry.values():
		world.free()
	geometry.clear()

static func destination(npc: Dictionary, minutes: float, raining: bool) -> Dictionary:
	var id: String = npc.id
	var home: String = ROOM[id]
	var home_stations: Array = HOME_POINTS[id]
	var base := NPCRoutine.schedule(npc,minutes,false)
	if minutes < 405.0 or minutes >= 1230.0:
		return _task(home,"rest",home_stations[0],"Recolhendo-se para descansar")
	if raining:
		# Two indoor stations allow shelter without suspending the work day.
		var slot := posmod(floori(minutes / 18.0),2)
		var activities := ["Preparando chá","Conferindo o caderno da praça"] if id == "celia" else ["Na bigorna","Na bancada da ferraria"]
		return _task(home,"shelter:%d" % slot,home_stations[slot+1],activities[slot])
	if base.key == "break" or base.key == "evening":
		return _task("town",base.key,base.target,base.label)
	if id == "bento" and minutes >= 480.0:
		var slot := posmod(floori(minutes / 18.0),2)
		var activities := ["Trabalhando na bigorna","Conferindo as encomendas"]
		return _task(home,"%s:%d" % [base.key,slot],home_stations[slot+1],activities[slot])
	var stations: Array = WORK_POINTS[id]
	var slot := posmod(floori((minutes - 420.0) / 9.0),stations.size())
	var work: Dictionary = stations[slot]
	return _task("town","%s:%d" % [base.key,slot],work.target,work.label)

static func market_destination(id: String, day: int, minutes: float, raining: bool) -> Dictionary:
	if day % MARKET_PERIOD != 0 or minutes < MARKET_START or minutes >= MARKET_END or raining:
		return {}
	match id:
		"celia":
			return _task("town", "market:bread", WORK_POINTS.celia[2].target, "Arrumando os pães na feira")
		"bento":
			return _task("town", "market:repairs", WORK_POINTS.celia[0].target, "Conferindo as ferragens da feira")
	return {}

static func _task(area: String, key: String, target: Vector2, label: String) -> Dictionary:
	return {"area":area,"key":key,"target":target,"label":label}

static func _at_card_table(id: String, state: Dictionary) -> bool:
	return state.area == BoardingHouse.AREA and state.get("routine_key") == "leisure" \
		and state.pos.distance_to(BoardingHouse.CARD_SEATS.get(id, Vector2.INF)) < 0.1

static func _work_surface(id: String, state: Dictionary) -> Vector2:
	if _at_card_table(id, state):
		return BoardingHouse.TABLE_FOOT
	if ShopInteriors.RESIDENTS.has(id):
		var profile: GDScript = ShopInteriors.RESIDENTS[id]
		if state.area == profile.AREA:
			for station: Vector2 in profile.WORK_SURFACES:
				if state.pos.distance_to(station) < 0.1:
					return profile.WORK_SURFACES[station]
	if id == "bento" and state.area == ROOM.bento and state.pos.distance_to(HOME_POINTS.bento[1]) < 0.1:
		return Vector2(418,370)
	if id == "celia" and state.area == "town" and state.pos.distance_to(WORK_POINTS.celia[2].target) < 0.1:
		return Vector2(928,522)
	if id == "celia" and state.area == ROOM.celia and state.pos.distance_to(HOME_POINTS.celia[1]) < 0.1:
		return Vector2(623,309)
	return Vector2.INF

static func draw_work(owner: CanvasItem, id: String, state: Dictionary) -> void:
	if _at_card_table(id, state):
		BoardingHouse.draw_cards(owner, id, fposmod(float(state.idle_time), 1.5))
		return
	var surface := _work_surface(id,state)
	if not surface.is_finite():
		return
	var phase := fposmod(float(state.idle_time),1.5)
	if id == "bento":
		if phase > 0.22:
			return
		var t := phase / 0.22
		for direction: Vector2 in [Vector2(-9,-8),Vector2(4,-12),Vector2(10,-5)]:
			var center := (surface + direction * t + Vector2(0,6 * t * t)).round()
			owner.draw_rect(Rect2(center,Vector2(2,2)),Color(1,0.71,0.30,1.0 - t))
	else:
		# The folded cloth or open page is placed on the work surface while she stays.
		var laid := Vector2(9,5) if phase >= 0.26 else Vector2(5,5)
		owner.draw_rect(Rect2(surface,laid),Color("ddc7a0"))
		owner.draw_line(surface + Vector2(1,1),surface + Vector2(laid.x-1,1),Color("f2debd"))

func elapsed_for_step(state: Dictionary, delta: float, player_area: String) -> float:
	if not expanded_simulation:
		return delta
	var elapsed := float(state.get("background_elapsed", 0.0)) + delta
	if state.area == player_area or elapsed + 0.0001 >= BACKGROUND_INTERVAL:
		state.background_elapsed = 0.0
		return elapsed
	state.background_elapsed = elapsed
	return 0.0

func step(state: Dictionary, goal: Dictionary, delta: float, player_area: String, player: Vector2) -> void:
	var area: String = state.area
	var world: Node2D = geometry[area]
	var crossing := {}
	var point: Vector2 = goal.target
	var contact := Vector2.INF
	var key: String = goal.key
	var label: String = goal.label
	if goal.area != area:
		if expanded_simulation:
			if state.get("crossing_goal", "") != goal.area or state.crossing.is_empty():
				state.crossing_goal = goal.area
				state.crossing = _crossing_toward(area, goal.area)
			crossing = state.crossing
		else:
			crossing = _door_toward(world, goal.area)
		point = state.pos
		key = "waiting:" + str(goal.area)
		label = "Aguardando passagem"
		if crossing.has("contact"):
			contact = crossing.contact
			point = contact - crossing.outward * 24.0
			key = "road:" + str(crossing.target)
			label = "Pela estrada de %s" % crossing.label
		elif not crossing.is_empty():
			var door: Rect2 = crossing.trigger
			var leaving_room: bool = not world.interior_data.is_empty()
			var position_y := door.position.y - 5.0 if leaving_room else door.end.y + 5.0
			contact = door.get_center()
			point = Vector2(contact.x, position_y)
			key = "door:" + str(crossing.target)
			label = crossing.label if leaving_room else "Indo para dentro"
	state.activity = label
	if key != state.get("routine_key",""):
		state.routine_key = key
		state.route = navigation[area].route(state.pos, point)
		if contact.is_finite() and not state.route.is_empty() \
				and world.move_actor(point, contact - point).distance_to(contact) < 0.05:
			state.route.append(contact)

	var previous: Vector2 = state.pos
	var visible := area == player_area
	var route: PackedVector2Array = state.route
	_discard_reached_points(route, previous)
	var move_seconds := delta
	var pace := float(goal.get("pace", PACE))
	if visible:
		if expanded_simulation:
			move_seconds = _passing_time(state, route, player, delta)
		elif player.distance_to(previous) <= PASSING_RADIUS:
			move_seconds = 0.0
	else:
		state.passing_nearby = false
	if move_seconds > 0.0 and not route.is_empty():
		if expanded_simulation and not visible:
			state.pos = _walk_background(world, route, previous, pace * move_seconds)
		else:
			var next := previous.move_toward(route[0], pace * move_seconds)
			state.pos = world.move_actor(previous, next - previous)
	state.route = route
	if _at_crossing(world, crossing, state.pos):
		var arrival: Vector2 = crossing.arrival
		var receiving_world: Node2D = geometry[crossing.target]
		# Transfer only after physically reaching the opening, using its paired arrival.
		if receiving_world.walkable(arrival):
			state.area = crossing.target
			state.pos = arrival
			state.routine_key = ""
			state.crossing_goal = ""
			state.route = PackedVector2Array()
			state.moving = false
			state.distance = 0.0
			state.time = 0.0
			return

	var velocity: Vector2 = state.pos - previous
	state.moving = velocity.length_squared() > 0.001
	if state.moving:
		state.facing = velocity.normalized()
		state.distance = float(state.distance) + velocity.length()
		state.time = float(state.distance) / 30.0
		state.idle_time = 0.0
	else:
		state.idle_time = float(state.idle_time) + delta
		state.distance = 0.0
		state.time = 0.0
		var surface := _work_surface(str(state.id),state)
		if surface.is_finite():
			state.facing = previous.direction_to(Vector2(surface.x,previous.y - 12.0))
		elif area == player_area and player.distance_to(previous) < 82.0:
			state.facing = previous.direction_to(player)

func _passing_time(state: Dictionary, route: PackedVector2Array, player: Vector2, delta: float) -> float:
	var feet: Vector2 = state.pos
	var nearby := feet.distance_squared_to(player) <= PASSING_RADIUS * PASSING_RADIUS
	if nearby and not state.get("passing_nearby", false):
		state.passing_pause = PASSING_PAUSE
	state.passing_nearby = nearby
	if route.is_empty() or not nearby or (route[0] - feet).dot(player - feet) <= 0.0:
		state.passing_pause = 0.0
	var wait := minf(float(state.get("passing_pause", 0.0)), delta)
	state.passing_pause = float(state.get("passing_pause", 0.0)) - wait
	return delta - wait

func _discard_reached_points(route: PackedVector2Array, position: Vector2) -> void:
	while not route.is_empty() and position.distance_to(route[0]) < 0.05:
		route.remove_at(0)

func _walk_background(world: Node2D, route: PackedVector2Array, feet: Vector2, budget: float) -> Vector2:
	# Spend the remaining distance on the next leg only after reaching the corner.
	while budget > 0.0 and not route.is_empty():
		var target := feet.move_toward(route[0], budget)
		var advanced: Vector2 = world.move_actor(feet, target - feet)
		budget -= feet.distance_to(advanced)
		feet = advanced
		if feet.distance_to(route[0]) >= 0.05:
			break
		_discard_reached_points(route, feet)
	return feet

func _at_crossing(world: Node2D, crossing: Dictionary, feet: Vector2) -> bool:
	if crossing.is_empty():
		return false
	if crossing.has("trigger"):
		return (crossing.trigger as Rect2).has_point(feet)
	return world.boundary_transition(feet).get("target") == crossing.target

func _crossing_toward(from: String, destination: String) -> Dictionary:
	# Doors are endpoints. Travel can exit the current room and take a chain of
	# roads, but it never cuts through an unrelated building or the mine.
	var pending: Array[String] = [from]
	var first_leg := {from: {}}
	while not pending.is_empty():
		var current: String = pending.pop_front()
		var world: Node2D = geometry[current]
		var links: Array = world.exits.duplicate()
		for door: Dictionary in world.portals:
			if door.target == destination or not world.interior_data.is_empty():
				links.append(door)
		for link: Dictionary in links:
			var target: String = link.target
			if first_leg.has(target) or not geometry.has(target):
				continue
			if link.has("requires") and not Game.flag(link.requires):
				continue
			first_leg[target] = link if current == from else first_leg[current]
			if target == destination:
				return first_leg[target]
			pending.append(target)
	return {}

func _door_toward(world: Node2D, destination: String) -> Dictionary:
	for door: Dictionary in world.portals:
		if door.target == destination:
			return door
	if world.interior_data.is_empty():
		return {}
	# Two buildings in one district meet outside before the resident enters the second door.
	for exit: Dictionary in world.portals:
		var outside: Node2D = geometry.get(exit.target)
		if not is_instance_valid(outside) or not outside.interior_data.is_empty():
			continue
		for entrance: Dictionary in outside.portals:
			if entrance.target == destination:
				return exit
	return {}

func restore(id: String, goal: Dictionary, saved: Dictionary, day: int) -> Dictionary:
	var area: String = goal.area
	var feet: Vector2 = goal.target
	if saved.get("day") == day:
		var saved_area: String = saved.area
		var saved_feet := Vector2(saved.x,saved.y)
		if geometry.has(saved_area) and geometry[saved_area].walkable(saved_feet):
			area = saved_area
			feet = saved_feet
	return {"id":id,"area":area,"pos":feet,"facing":Vector2.DOWN,"moving":false,
		"time":0.0,"idle_time":0.0,"distance":0.0,"route":PackedVector2Array(),
		"routine_key":"","activity":goal.label}
