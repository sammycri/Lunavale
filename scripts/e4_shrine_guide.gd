extends RefCounted

static func step(world: Node, state: Dictionary, delta: float, player: Vector2,
		start: Vector2, destination: Vector2, activity: String) -> Dictionary:
	if state.get("area") != world.region:
		state = {"id": "clovis", "area": world.region, "pos": start, "facing": Vector2.DOWN,
			"moving": false, "time": 0.0, "idle_time": 0.0, "distance": 0.0, "routine_key": "shrine_observation"}
	var previous: Vector2 = state.pos
	var next := previous.move_toward(destination, delta * 48.0)
	state.pos = world.move_actor(previous, next - previous)
	state.activity = activity
	var motion: Vector2 = state.pos - previous
	state.moving = motion.length_squared() > 0.0001
	if state.moving:
		state.facing = motion.normalized()
		state.distance = float(state.distance) + motion.length()
		state.time = float(state.distance) / 30.0
		state.idle_time = 0.0
	else:
		state.distance = 0.0
		state.time = 0.0
		state.idle_time = float(state.idle_time) + delta
		if player.distance_to(previous) < 100.0:
			state.facing = previous.direction_to(player)
	return state

