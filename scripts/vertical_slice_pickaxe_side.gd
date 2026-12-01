extends RefCounted
## East and west retain the authored side silhouette and grip layers.
## A small rigid follow-through aligns the steel to the selected mineral face.

const TURNS := [0.0, 6.0, -6.0, 12.0, -12.0, 18.0, -18.0, 24.0, -24.0]
const ADJUSTMENTS := [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN,
	Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]
const MAX_SHIFT := Vector2(8, 11)

static func solve(pose: Dictionary, head: Dictionary, geometry: Dictionary, bounds: Rect2,
		feet: Vector2, resolver: Callable, observer: RefCounted) -> Dictionary:
	if observer == null or not pose.working_edge.is_finite():
		return {}
	var original := pose.duplicate()
	original.contact_bounds = bounds
	var witness: Dictionary = observer.evaluate(original, head, geometry, feet.y, resolver)
	if witness.get("kind") in ["edge", "overlap"]:
		return {}
	var surface: PackedVector2Array = observer.surface_points(geometry, bounds, resolver)
	var metal := _steel_command(pose.commands, head)
	if surface.is_empty() or metal.is_empty():
		return {}
	var pivot: Vector2 = metal.origin
	var radius: Vector2 = pose.working_edge - pivot
	var candidates: Array[Dictionary] = []
	for degrees: float in TURNS:
		var turn := deg_to_rad(degrees)
		var edge := pivot + radius.rotated(turn)
		var nearest := _nearest_point(surface, edge)
		var delta := (nearest - edge).round()
		for adjustment: Vector2 in ADJUSTMENTS:
			var shift := delta + adjustment
			if absf(shift.x) > MAX_SHIFT.x or absf(shift.y) > MAX_SHIFT.y:
				continue
			candidates.append({"shift": shift, "angle": turn, "bounds": bounds, "head": head,
				"cost": shift.length_squared() + pow(degrees * 0.29, 2.0) + adjustment.length_squared()})
	candidates.sort_custom(func(first: Dictionary, second: Dictionary) -> bool: return first.cost < second.cost)
	for candidate: Dictionary in candidates:
		var adjusted := _offset_pose(pose, candidate, 1.0)
		witness = observer.evaluate(adjusted, adjusted.contact_head, geometry, feet.y, resolver)
		if witness.get("kind") in ["edge", "overlap"]:
			return candidate
	return {}

static func prepare(pose: Dictionary, solution: Dictionary, _feet: Vector2, age: float, contact: float) -> Dictionary:
	var weight := smoothstep(contact - 0.055, contact, age) * (1.0 - smoothstep(contact + 0.022, contact + 0.140, age))
	return _offset_pose(pose, solution, weight) if weight > 0.0 else pose

static func _offset_pose(pose: Dictionary, solution: Dictionary, weight: float) -> Dictionary:
	var metal := _steel_command(pose.commands, solution.head)
	var matches_contact := not metal.is_empty()
	if not matches_contact:
		for command: Dictionary in pose.commands:
			if command.kind == "equipment":
				metal = command
				break
	if metal.is_empty():
		return pose
	var changed := pose.duplicate(true)
	var shift := (Vector2(solution.shift) * weight).round()
	var angle := float(solution.angle) * weight
	var pivot: Vector2 = metal.origin
	for command: Dictionary in changed.commands:
		if command.kind == "equipment":
			command.origin = pivot + shift + (Vector2(command.origin) - pivot).rotated(angle).round()
			command.rotation += angle
		elif command.depth == 20:
			command.destination.position += shift
	changed.working_edge = pivot + shift + (Vector2(pose.working_edge) - pivot).rotated(angle)
	if matches_contact:
		var adjusted_head: Dictionary = solution.head.duplicate(true)
		adjusted_head.definition.rotation = float(metal.rotation) + angle
		changed.contact_head = adjusted_head
	changed.contact_bounds = solution.bounds
	return changed

static func _steel_command(commands: Array, head: Dictionary) -> Dictionary:
	for command: Dictionary in commands:
		if command.kind == "equipment" and command.path == head.definition.source \
				and command.source == head.definition.command_source and command.depth == head.expected_depth:
			return command
	return {}

static func _nearest_point(surface: PackedVector2Array, edge: Vector2) -> Vector2:
	var nearest := surface[0]
	var cost := nearest.distance_squared_to(edge)
	for point: Vector2 in surface:
		var candidate := point.distance_squared_to(edge)
		if candidate < cost:
			nearest = point
			cost = candidate
	return nearest
