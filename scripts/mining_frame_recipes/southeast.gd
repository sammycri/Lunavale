extends RefCounted
## Authored reach corrections for the admitted southeast copper gesture.
const Grid = preload("res://scripts/world_grid.gd")
const PALMS := [
	"res://assets/art/action_v6/mining_SE_fixed_gesture01/contact01/hands.png",
	"res://assets/art/action_v6/mining_reach_pilot01/body/down_right/cycle_manual01/native03/hands_atlas.png",
]
const LEFT_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_left.png"
const RIGHT_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_right.png"
const SHORT_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_short01/body.png"
const SHORT_CUFF_SIZE := Vector2(96,96)
const LONG_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_long01/body.png"
const LONG_CUFF_SIZE := SHORT_CUFF_SIZE
const CUFF_SIZE := Vector2(64,96)
const RIGHT_DEEP_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_right_deep01/poses.png"
const RIGHT_DEEP_SIZE := Vector2(192,96)
const RIGHT_DEEP := Vector2(0,7)
const RIGHT_MARGIN_CUFF := "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_right_margin01/poses.png"
const RIGHT_MARGIN_SIZE := Vector2(192,96)
const RIGHT_MARGIN := Vector2(0,9)
const CUFFS := {
	RIGHT_MARGIN_CUFF:{"size":[192,96],"sha256":"372bdf2534f700b8d4d98713cd0e6acd5bf1b235eb208bae404f727bff8f67ec",
		"pixel_sha256":"a78e0880d52ba7d5425f06c700bee785492cd6d3144f987d84768ba205f87bd0"},
	RIGHT_DEEP_CUFF:{"size":[192,96],"sha256":"d2dd2809c798b4ee6487bf98d27f37d3c826562d136d5ed6be8148a5721e4b23",
		"pixel_sha256":"093b5cba8dd854c9d3cfae8c3f92c8801e8291bf5f7f249d3ea583618b1b60d0"},
	LONG_CUFF:{"size":[96,96],"sha256":"237e9d0d411baf40e3fb5763fd7f920f948a0234201035efd3e93f9207cf7608",
		"pixel_sha256":"9c2f2c53f86e33a1a11fc5eaa3738fd08b43fb4640314bb18ef69266c87c1f8f"},
	SHORT_CUFF:{"size":[96,96],"sha256":"34432d326f270d436349b211b7e2782d344623914f408e5f2a2a1979bf1e40e4",
		"pixel_sha256":"a19bd3a4c86f4e8f3cf027beb9fe88566bc982b19f63f5814ed3da612233f62d"},
	LEFT_CUFF:{"size":[64,96],"sha256":"096c91138efcda540117f3035a69fc066f8e31dd3d721ef19c9d9219a8b2835d",
		"pixel_sha256":"3cf59fd1ad52eac6cc52098d05753e477a0c202ea13019250c82e9dcef89ba6c"},
	RIGHT_CUFF:{"size":[64,96],"sha256":"a8cb844c1d516490947e0e6f64c590157197cddc5e5857a0fa1081db46e88a98",
		"pixel_sha256":"256782e7f68aa6139ac1e4c35ca52820c8fa176397f01208969c423f0799f094"},
}
const CONTACT_BODY := "res://assets/art/action_v6/mining_SE_fixed_gesture01/contact01/body.png"
const LARGE_LEFT := Vector2(4,5)
const LARGE_RIGHT := Vector2(-5,3)
const LARGE_TOP_LEFT := [Vector2(1,0), Vector2(2,2)]
const HOLDOUT_SHORT := Vector2(6,6)
const HOLDOUT_LONG := Vector2(8,9)
const HOLDOUT_LEFT := [Vector2(4,6), HOLDOUT_SHORT, HOLDOUT_LONG]
const LARGE_TOP_RIGHT := [
	Vector2(-1,0), Vector2(0,1), Vector2(-1,1), Vector2(-2,0),
	Vector2(-1,2), Vector2(-2,2), Vector2(-2,3),
]
const NO_CONTACT := "PresentationRefused:no_closed_pixel_contact"
const SHIFTS := [Vector2.UP, Vector2(-1,1), Vector2(0,-2), Vector2(0,-3), Vector2(0,-4), Vector2(0,-5)]

const SIGNED_SMALL_SURFACES := {
 "stone_1x1_tile01": {
  "source": "res://assets/art/tile_resources_v1/pilot_stone01/source.png",
  "pixels": "88235be6296ad3b2ddc512d434a38b5411b19bd9646d4bfe334d536c37093ed2"
 },
 "copper_1x1_small02_take01": {
  "source": "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png",
  "pixels": "6320f981c670e60ebcae82977ffb086779a3a0319b434e7bf00886143b4bea09"
 },
 "iron_1x1_small02_take01": {
  "source": "res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png",
  "pixels": "7525908e0db2a5e34412f7a6072494b12948d76a098764e6290b471f337c8913"
 },
 "crystal_1x1_small02_take02": {
  "source": "res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png",
  "pixels": "95ad753c0b77a3f576dbb4dba83b611d4edfd3f4448bd263d7bad6342423a250"
 }
}
const SMALL_CENTER_SHIFTS := [
	Vector2.DOWN, Vector2(1,1), Vector2(2,2),
]

const HOLDOUT_SMALL_UPPER := Vector2(0,-6)
const SMALL_CENTER_CUFF := Vector2(3,3)
const SMALL_OUTER_CUFF := Vector2(4,4)

const STONE_IRON_SHIFTS := [Vector2.UP,Vector2(-1,1),Vector2(0,-2),Vector2(-2,-3),Vector2(-3,-5)]
const STONE_IRON_PREPARATION := {
	Vector2(0,-2):Vector2(0,-1),
	Vector2(-2,-3):Vector2(-4,-3),
	Vector2(-3,-5):Vector2(-6,-4),
}

static func _wide_preparation_surface(geometry: Dictionary) -> bool:
	return (geometry.get("tile_size") == Vector2i.ONE and geometry.get("kind") in ["stone","iron"]
		and _signed_small(geometry))

static func small_preparation(geometry: Dictionary, reach: Vector2) -> Vector2:
	if _wide_preparation_surface(geometry):
		return STONE_IRON_PREPARATION.get(reach,Vector2.ZERO)
	return Vector2.ZERO

static func _signed_small(geometry: Dictionary) -> bool:
	var surface: Dictionary = SIGNED_SMALL_SURFACES.get(geometry.get("variant_id",""),{})
	return (not surface.is_empty() and geometry.get("source") == surface.source
		and geometry.get("source_pixel_sha256") == surface.pixels)

static func _shifts_for(geometry: Dictionary, cell: Vector2i, cuffs_ready: bool) -> Array:
	if geometry.get("tile_size") != Vector2i.ONE:
		return _large_shifts(geometry,cell,cuffs_ready) if geometry.get("kind") == "copper" else []
	if _signed_small(geometry):
		var shifts: Array = STONE_IRON_SHIFTS if _wide_preparation_surface(geometry) else SHIFTS
		var reaches := shifts + SMALL_CENTER_SHIFTS + ([SMALL_CENTER_CUFF,SMALL_OUTER_CUFF] if cuffs_ready else []) + [HOLDOUT_SMALL_UPPER]
		# These cuffs already support the extended southeast wrist.
		if cuffs_ready and geometry.get("kind") == "crystal":
			reaches.append(HOLDOUT_SHORT)
		return reaches
	return SHIFTS if geometry.get("kind") == "copper" else []


static func body_matches(command: Dictionary) -> bool:
	return command.kind == "body" and command.depth == 0 and command.path == CONTACT_BODY \
		and command.source == Rect2(Vector2.ZERO,CUFF_SIZE)

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable, cuffs_ready: bool) -> Vector2:
	if not geometry.get("valid",false):
		return Vector2.ZERO
	var shifts: Array = _shifts_for(geometry,cell,cuffs_ready)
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
		if shift in HOLDOUT_LEFT or shift == HOLDOUT_SMALL_UPPER:
			trial["contact_bounds"] = Grid.rect(cell)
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
	return shifts + [LARGE_LEFT] + HOLDOUT_LEFT if left else shifts + [LARGE_RIGHT,RIGHT_DEEP,RIGHT_MARGIN]

static func shift_at(contact_shift: Vector2, age: float, key_ms: int, preparation := Vector2.ZERO) -> Vector2:
	if contact_shift == RIGHT_MARGIN:
		if key_ms == 190:
			return RIGHT_MARGIN
		if key_ms == 230 and age < .280:
			return Vector2(0,5 if age < .255 else 2)
		return Vector2.ZERO
	if contact_shift == RIGHT_DEEP:
		if key_ms == 190:
			return RIGHT_DEEP
		if key_ms == 230 and age < .280:
			return Vector2(0,4 if age < .255 else 2)
		return Vector2.ZERO
	if contact_shift == HOLDOUT_SMALL_UPPER:
		var setup := Vector2(-6,-3)
		if key_ms < 150:
			return (setup * clampf(inverse_lerp(.08,.15,age),0.0,1.0)).round()
		if key_ms < 190:
			return setup
		if key_ms < 230:
			return contact_shift
		return (Vector2(-6,1)*(1.0-clampf(inverse_lerp(.23,.31,age),0.0,1.0))).round()
	if preparation != Vector2.ZERO:
		if key_ms < 150:
			return (preparation * clampf(inverse_lerp(.08,.15,age),0.0,1.0)).round()
		if key_ms < 190:
			return preparation
		if key_ms < 230:
			return contact_shift
		return ((contact_shift*.5).round() * (1.0-clampf(inverse_lerp(.23,.31,age),0.0,1.0))).round()
	if contact_shift == HOLDOUT_LONG:
		if key_ms < 150:
			return Vector2.ZERO
		if key_ms < 190:
			return (Vector2(4,4)*clampf(inverse_lerp(.15,.19,age),0.0,1.0)).round()
		if key_ms < 230:
			return HOLDOUT_LONG
		return (Vector2(4,2)*(1.0-clampf(inverse_lerp(.23,.31,age),0.0,1.0))).round()
	if contact_shift in [LARGE_LEFT,LARGE_RIGHT,SMALL_CENTER_CUFF,SMALL_OUTER_CUFF] or contact_shift in HOLDOUT_LEFT:
		if key_ms < 150:
			return Vector2.ZERO
		if key_ms < 190:
			return ((contact_shift*.5).round()*clampf(inverse_lerp(.15,.19,age),0.0,1.0)).round()
		if key_ms < 230:
			return contact_shift
		var reach := Vector2(4,1) if contact_shift == LARGE_LEFT or contact_shift in HOLDOUT_LEFT else contact_shift
		if contact_shift in [SMALL_CENTER_CUFF,SMALL_OUTER_CUFF]:
			reach = Vector2(2,2)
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
		elif reach == RIGHT_MARGIN and command.kind == "body" and command.depth == 0 and pose.start_ms in [190,230]:
			command.path = RIGHT_MARGIN_CUFF
			command.source = Rect2(0 if pose.start_ms == 190 else 64 if shift.y == 5 else 128,0,64,96)
		elif reach == RIGHT_DEEP and command.kind == "body" and command.depth == 0 and pose.start_ms in [190,230]:
			command.path = RIGHT_DEEP_CUFF
			command.source = Rect2(0 if pose.start_ms == 190 else 64 if shift.y == 4 else 128,0,64,96)
		elif pose.start_ms == 190 and body_matches(command):
			if reach in [HOLDOUT_SHORT,HOLDOUT_LONG]:
				command.path = LONG_CUFF if reach == HOLDOUT_LONG else SHORT_CUFF
				command.source = Rect2(Vector2.ZERO,SHORT_CUFF_SIZE)
				var destination: Rect2 = command.destination
				destination.size.x *= SHORT_CUFF_SIZE.x / CUFF_SIZE.x
				command.destination = destination
			elif reach in [LARGE_LEFT,SMALL_CENTER_CUFF,SMALL_OUTER_CUFF] or reach in HOLDOUT_LEFT:
				command.path = LEFT_CUFF
			elif reach == LARGE_RIGHT:
				command.path = RIGHT_CUFF
	result.working_edge += shift
	return result

