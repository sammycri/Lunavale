extends RefCounted
## Authored reach corrections for the admitted southeast copper gesture.
const Grid = preload("res://scripts/world_grid.gd")
const PALMS := [
	"res://assets/art/action_v6/mining_SE_fixed_gesture01/contact01/hands.png",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down_right/cycle_manual01/native03/hands_atlas.png",
]
const LEFT_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_left.png"
const RIGHT_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_right.png"
const CUFF_SIZE := Vector2(64,96)
const CUFFS := {
	LEFT_CUFF:{"size":[64,96],"sha256":"096c91138efcda540117f3035a69fc066f8e31dd3d721ef19c9d9219a8b2835d",
		"pixel_sha256":"3cf59fd1ad52eac6cc52098d05753e477a0c202ea13019250c82e9dcef89ba6c"},
	RIGHT_CUFF:{"size":[64,96],"sha256":"a8cb844c1d516490947e0e6f64c590157197cddc5e5857a0fa1081db46e88a98",
		"pixel_sha256":"256782e7f68aa6139ac1e4c35ca52820c8fa176397f01208969c423f0799f094"},
}
const CONTACT_BODY := "res://assets/art/action_v6/mining_SE_fixed_gesture01/contact01/body.png"
const LARGE_LEFT := Vector2(4,5)
const LARGE_RIGHT := Vector2(-5,3)
const LARGE_TOP_LEFT := [Vector2(1,0), Vector2(2,2)]
const LARGE_TOP_RIGHT := [
	Vector2(-1,0), Vector2(0,1), Vector2(-1,1), Vector2(-2,0),
	Vector2(-1,2), Vector2(-2,2), Vector2(-2,3),
]
const NO_CONTACT := "PresentationRefused:no_closed_pixel_contact"
const SHIFTS := [Vector2.UP, Vector2(-1,1), Vector2(0,-2), Vector2(0,-3), Vector2(0,-4), Vector2(0,-5)]

static func body_matches(command: Dictionary) -> bool:
	return command.kind == "body" and command.depth == 0 and command.path == CONTACT_BODY \
		and command.source == Rect2(Vector2.ZERO,CUFF_SIZE)

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable, cuffs_ready: bool) -> Vector2:
	if not geometry.get("valid",false) or geometry.get("kind") != "copper":
		return Vector2.ZERO
	var shifts: Array = SHIFTS if geometry.get("tile_size") == Vector2i.ONE else _large_shifts(geometry,cell,cuffs_ready)
	if shifts.is_empty():
		return Vector2.ZERO
	var feet: Vector2 = pose.feet
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code") != NO_CONTACT:
		return Vector2.ZERO
	for shift: Vector2 in shifts:
		var trial := translated(pose,shift,shift)
		if Grid.cell_at(trial.working_edge) != cell:
			continue
		var after: Dictionary = observer.evaluate(trial,head,geometry,feet.y,resolver)
		if after.get("witness",false) and Grid.cell_at(after.point) == cell:
			return shift
	return Vector2.ZERO

static func _large_shifts(geometry: Dictionary, cell: Vector2i, cuffs_ready: bool) -> Array:
	if geometry.get("tile_size") != Vector2i(2,2) or geometry.get("variant_id") != "copper_2x2_large01_take02" \
		or geometry.get("source") != "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png" \
		or geometry.get("source_pixel_sha256") != "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1":
		return []
	var footprint: Rect2i = geometry.footprint
	if not footprint.has_point(cell) or cell.y != footprint.position.y:
		return []
	var left := cell.x == footprint.position.x
	var shifts: Array = LARGE_TOP_LEFT if left else LARGE_TOP_RIGHT
	if not cuffs_ready:
		return shifts
	return shifts + [LARGE_LEFT if left else LARGE_RIGHT]

static func shift_at(contact_shift: Vector2, age: float, key_ms: int) -> Vector2:
	if contact_shift == LARGE_LEFT or contact_shift == LARGE_RIGHT:
		if key_ms < 150:
			return Vector2.ZERO
		if key_ms < 190:
			return ((contact_shift*.5).round()*clampf(inverse_lerp(.15,.19,age),0.0,1.0)).round()
		if key_ms < 230:
			return contact_shift
		var reach := Vector2(4,1) if contact_shift == LARGE_LEFT else contact_shift
		return (reach*(1.0-clampf(inverse_lerp(.23,.31,age),0.0,1.0))).round()
	var approach_start := Vector2.ZERO
	var approach_end := contact_shift
	if contact_shift.y == -3.0:
		approach_start = Vector2.UP
		approach_end = Vector2(0,-2)
	elif contact_shift.y <= -4.0:
		# Clear the side of the stone during the downswing while the wrist
		# still joins the sleeve. The impact key has its own arm silhouette.
		approach_start = Vector2(-5,contact_shift.y+2)
		approach_end = approach_start
	if key_ms < 150:
		return (approach_start*clampf(inverse_lerp(.08,.15,age),0.0,1.0)).round()
	if key_ms < 190:
		return approach_start + ((approach_end-approach_start)*clampf(inverse_lerp(.15,.19,age),0.0,1.0)).round()
	if key_ms < 230:
		return contact_shift
	return contact_shift + (-contact_shift*clampf(inverse_lerp(.23,.31,age),0.0,1.0)).round()

static func translated(pose: Dictionary, shift: Vector2, reach: Vector2 = Vector2.ZERO) -> Dictionary:
	var result := pose.duplicate(true)
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif command.depth == 20 and command.path in PALMS:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
		elif pose.start_ms == 190 and body_matches(command):
			if reach == LARGE_LEFT:
				command.path = LEFT_CUFF
			elif reach == LARGE_RIGHT:
				command.path = RIGHT_CUFF
	result.working_edge += shift
	return result

