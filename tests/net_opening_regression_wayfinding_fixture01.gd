extends RefCounted
## Test fixtures read the signed aperture independently of the controller.
## The world still advances its own orbit and makes the capture decision.

const PROFILE := "res://assets/art/net_actions_v1/vertical_retake_candidate03.json"
const PROFILE_SHA := "83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6"
const MAIN_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const CONTACT := 0.16
const PIVOT := Vector2(32, 60)
const SCALE := 47.0 / 56.0

var directions: Dictionary = {}

func ready(main: Node) -> bool:
	if FileAccess.get_sha256("res://scripts/main.gd") != MAIN_SHA or FileAccess.get_sha256(PROFILE) != PROFILE_SHA:
		return false
	if not main._net_selected or main._net_motion == null or not main._rod_selected or main._rod_presentation == null:
		return false
	var source: Variant = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if not source is Dictionary or not source.get("directions") is Dictionary or source.directions.size() != 8:
		return false
	directions = source.directions
	return true

static func _vector(coords: Array) -> Vector2:
	return Vector2(float(coords[0]), float(coords[1]))

func center(view: String, feet: Vector2) -> Vector2:
	var row: Dictionary = directions[view]
	return feet + (_vector(row.opening.center) - PIVOT + _vector(row.registration_offset)) * SCALE

func intersects(view: String, feet: Vector2, point: Vector2) -> bool:
	var row: Dictionary = directions[view]
	var registration := _vector(row.registration_offset)
	var polygon := PackedVector2Array()
	for vertex: Array in row.opening.vertices:
		polygon.append(feet + (_vector(vertex) - PIVOT + registration) * SCALE)
	if Geometry2D.is_point_in_polygon(point, polygon):
		return true
	for index: int in range(polygon.size()):
		var closest := Geometry2D.get_closest_point_to_segment(point, polygon[index], polygon[(index + 1) % polygon.size()])
		if closest.distance_to(point) <= float(row.opening.insect_radius):
			return true
	return false

static func contact_step(dt: float) -> float:
	# Mirror the tick boundary using remaining time to handle floating-point equality.
	var remaining := 0.32
	var delay := 0.0
	while remaining > 0.32 - CONTACT:
		remaining -= dt
		delay += dt
	return delay

static func _orbit(clock: float, phase: float) -> Vector2:
	return Vector2(sin(clock * 0.8 + phase) * 20, cos(clock + phase) * 9)

func aimed(main: Node, id: String, view: String, delay: float, phase: float = 0.0) -> Dictionary:
	var contact_point := center(view, main.hero)
	return {"id": id, "kind": "butterfly", "phase": phase, "pos": contact_point - _orbit(main.elapsed + delay, phase)}

static func future(main: Node, bug: Dictionary, delay: float) -> Vector2:
	return Vector2(bug.pos) + _orbit(main.elapsed + delay, float(bug.phase))

static func in_legacy_cone(feet: Vector2, facing: Vector2, point: Vector2) -> bool:
	var offset := point - feet
	var distance := offset.length()
	return distance < 68.0 and (distance <= 12.0 or facing.dot(offset.normalized()) >= 0.5)

