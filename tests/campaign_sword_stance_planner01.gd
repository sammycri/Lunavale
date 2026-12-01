extends RefCounted
## Read-only stance planning extracted from the floor-2 native-input assay.

const DT := 1.0/60.0
const WALK_STEP := 112.0*DT
const CELL := 8
const MIN_MARGIN := 0.75
const DIRECTIONS := [Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2.UP,
	Vector2(-1,1),Vector2(1,1),Vector2(-1,-1),Vector2(1,-1)]

var main: Node
var game: Node
var navigation := AStarGrid2D.new()
var macro_waypoint := Vector2.INF
var macro_target := Vector2.INF
var macro_id := ""

func _init(controller: Node, game_state: Node) -> void:
	main=controller
	game=game_state
	prepare_navigation()

func prepare_navigation() -> void:
	navigation.region=Rect2i(Vector2i.ZERO,Vector2i(main.world.bounds/float(CELL)))
	navigation.cell_size=Vector2.ONE*CELL
	navigation.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	navigation.update()
	for y: int in range(navigation.region.size.y):
		for x: int in range(navigation.region.size.x):
			var pos := Vector2(x,y)*CELL
			navigation.set_point_solid(Vector2i(x,y),not main.world.walkable(pos) or portal_at(pos))

func portal_at(point: Vector2, allow_leaving: bool = false) -> bool:
	for portal: Dictionary in main.world.portals:
		if portal.get("kind","")!="dungeon":
			continue
		var trigger: Rect2 = portal.trigger
		if not trigger.has_point(point):
			continue
		if allow_leaving and main.portal_latches.has(str(portal.id)) and trigger.has_point(main.hero):
			continue
		return true
	return false

func predicted_step(feet: Vector2, direction: Vector2, step_size: float = WALK_STEP) -> Vector2:
	var next: Vector2 = main.world.move_actor(feet,direction.normalized()*step_size)
	return Vector2.INF if portal_at(next,true) else next

func reach_margin(enemy: Dictionary, feet: Vector2, facing: Vector2) -> float:
	var target: Vector2 = enemy.pos
	if facing.dot(feet.direction_to(target))<.70:
		return -INF
	var view: String = main.actor_direction(facing)
	var family: RefCounted = main._sword_family
	var geometry: Dictionary = family.evaluate(family.capture(view,game.equipment),feet,str(enemy.kind),target)
	if not geometry.valid:
		return -INF
	var margin: float = float(geometry.radius)-sqrt(float(geometry.distance_squared))
	return margin if margin>=MIN_MARGIN and main.world.has_line_of_sight(feet,target) else -INF

func local_contact_step(enemy: Dictionary) -> Vector2:
	var feet: Vector2 = main.hero
	var best := Vector2.ZERO
	var best_margin := MIN_MARGIN-.001
	for direction: Vector2 in DIRECTIONS:
		var next := predicted_step(feet,direction)
		if not next.is_finite() or next.is_equal_approx(feet):
			continue
		var margin := reach_margin(enemy,next,direction.normalized())
		if margin>best_margin:
			best_margin=margin
			best=direction
	if best!=Vector2.ZERO:
		return best
	# A short sidestep followed by one direction-setting input, at native step size.
	for distance: int in range(1,7):
		for lead: Vector2 in DIRECTIONS:
			var staging := feet
			for i: int in range(distance):
				var next := predicted_step(staging,lead)
				if not next.is_finite() or next.is_equal_approx(staging):
					staging=Vector2.INF
					break
				staging=next
			if not staging.is_finite():
				continue
			for final_step: Vector2 in DIRECTIONS:
				var finish_feet := predicted_step(staging,final_step)
				if finish_feet.is_finite() and not finish_feet.is_equal_approx(staging) and reach_margin(enemy,finish_feet,final_step.normalized())>=MIN_MARGIN:
					return lead
	return Vector2.ZERO

func next_macro_waypoint(enemy: Dictionary) -> Vector2:
	var origin: Vector2 = main.hero
	var rounded := Vector2i((origin/CELL).round())
	var start := Vector2i(-1,-1)
	var best_start := INF
	for y: int in range(-2,3):
		for x: int in range(-2,3):
			var cell := rounded+Vector2i(x,y)
			if not navigation.is_in_boundsv(cell) or navigation.is_point_solid(cell):
				continue
			var point := Vector2(cell)*CELL
			var distance := origin.distance_squared_to(point)
			if distance<best_start and main.world.has_line_of_sight(origin,point):
				best_start=distance
				start=cell
	if start.x<0:
		return Vector2.INF
	var target := Vector2i((Vector2(enemy.pos)/CELL).round())
	var destinations: Array[Dictionary] = []
	for y: int in range(-7,8):
		for x: int in range(-7,8):
			var cell := target+Vector2i(x,y)
			if not navigation.is_in_boundsv(cell) or navigation.is_point_solid(cell):
				continue
			var point := Vector2(cell)*CELL
			for direction: Vector2 in DIRECTIONS:
				var aimed := direction.normalized()
				var predecessor := point-aimed*WALK_STEP
				if not main.world.walkable(predecessor) or portal_at(predecessor):
					continue
				var finish_feet := predicted_step(predecessor,aimed)
				if finish_feet.is_equal_approx(point) and reach_margin(enemy,point,aimed)>=MIN_MARGIN:
					destinations.append({"cell":cell,"distance":origin.distance_squared_to(point)})
					break
	destinations.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.distance<b.distance)
	for i: int in range(mini(24,destinations.size())):
		var route: PackedVector2Array = navigation.get_point_path(start,destinations[i].cell)
		if not route.is_empty():
			return route[1] if route.size()>1 and origin.distance_to(route[0])<=3.0 else route[0]
	return Vector2.INF

func legal_steer(desired: Vector2, step_size: float = WALK_STEP) -> Vector2:
	if not desired.is_finite() or desired.length_squared()<.01:
		return Vector2.ZERO
	var feet: Vector2 = main.hero
	var best := Vector2.ZERO
	var best_score := .05
	for direction: Vector2 in DIRECTIONS:
		var next := predicted_step(feet,direction,step_size)
		if not next.is_finite() or next.is_equal_approx(feet):
			continue
		var score := feet.direction_to(next).dot(desired.normalized())
		if score>best_score:
			best=direction
			best_score=score
	return best

func approach_direction(enemy: Dictionary, tick: int) -> Vector2:
	var feet: Vector2 = main.hero
	var target: Vector2 = enemy.pos
	if feet.distance_to(target)<=62.0:
		var local := local_contact_step(enemy)
		if local!=Vector2.ZERO:
			return local
	if tick%8==0 or macro_id!=str(enemy.id) or not macro_waypoint.is_finite() or feet.distance_to(macro_waypoint)<=3.0 or target.distance_to(macro_target)>=8.0:
		macro_waypoint=next_macro_waypoint(enemy)
		macro_id=str(enemy.id)
		macro_target=target
	var planned := legal_steer(macro_waypoint-feet)
	if planned!=Vector2.ZERO:
		return planned
	if feet.distance_to(target)>54.0:
		return legal_steer(target-feet)
	# Leave the enemy's 25px standstill range when a nearby wall blocks the stance.
	return legal_steer(feet-target)

