extends RefCounted
## Authored southwest follow-through for an admitted copper strike.
const Grid = preload("res://scripts/world_grid.gd")
const PALMS := [
	"res://assets/art/action_v6/mining_southwest_cycle01/native01/hands_K1.png",
	"res://assets/art/action_v6/mining_SW_fixed_gesture01/contact01/hands.png",
	"res://assets/art/action_v6/mining_southwest_cycle01/native01/hands_K3.png",
]

const SMALL_SHIFTS := [
	Vector2.DOWN, Vector2.UP, Vector2(0,-2), Vector2(2,1), Vector2(2,-2), Vector2(3,1), Vector2(2,3),
	Vector2(2,-4), Vector2(2,-5), Vector2(2,-6),
]
const LARGE_SHIFTS := [
	Vector2.DOWN, Vector2(-1,1), Vector2(1,1), Vector2(1,2), Vector2(-2,2), Vector2(2,2),
	Vector2(2,3), Vector2(-3,3), Vector2(3,3), Vector2(7,4),
]

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> Vector2:
	if not geometry.get("valid",false) or geometry.get("kind") != "copper":
		return Vector2.ZERO
	var size: Vector2i = geometry.tile_size
	if size not in [Vector2i.ONE,Vector2i(2,2)]:
		return Vector2.ZERO
	var choices: Array = SMALL_SHIFTS if size == Vector2i.ONE else _large_shifts(geometry)
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	for shift: Vector2 in choices:
		var trial := pose.duplicate(true)
		apply(trial,shift)
		if Grid.cell_at(trial.working_edge) != cell:
			continue
		trial["contact_bounds"] = Grid.rect(cell)
		var after: Dictionary = observer.evaluate(trial,head,geometry,feet.y,resolver)
		if after.get("witness",false):
			return shift
	return Vector2.ZERO

static func _large_shifts(geometry: Dictionary) -> Array:
	if geometry.get("variant_id") == "copper_2x2_large01_take02" \
		and geometry.get("source") == "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png" \
		and geometry.get("source_pixel_sha256") == "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1":
		return LARGE_SHIFTS
	return [Vector2.DOWN]

static func shift_at(reach: Vector2, age: float, key_ms: int) -> Vector2:
	if key_ms < 150:
		return Vector2.ZERO
	var half := (reach*.5).round()
	if key_ms < 190:
		return (half*clampf(inverse_lerp(.15,.19,age),0.0,1.0)).round()
	if key_ms < 230:
		return reach
	var recovery_end := .27 if reach == Vector2.DOWN else .31
	var recovery := Vector2(2,2) if reach == Vector2(7,4) else half
	return (recovery*(1.0-clampf(inverse_lerp(.23,recovery_end,age),0.0,1.0))).round()

static func apply(pose: Dictionary, shift: Vector2) -> void:
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.depth == 20 and command.path in PALMS:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	pose.working_edge += shift

