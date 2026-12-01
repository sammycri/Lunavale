extends RefCounted
## Additional presentation follow-through after the original small-surface recipe.
const Grid = preload("res://scripts/world_grid.gd")
const South = preload("res://scripts/mining_frame_south.gd")
const REACHES := [
	Vector2.DOWN, Vector2.RIGHT, Vector2(1,1), Vector2(0,2),
	Vector2(1,2), Vector2(2,1), Vector2(2,2), Vector2(3,2), Vector2(3,3), Vector2(4,3), Vector2(4,4),
]

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	observer: RefCounted, resolver: Callable) -> Vector2:
	var bounds := Grid.rect(cell)
	if not geometry.get("valid",false) or geometry.get("footprint") != Rect2i(cell,Vector2i.ONE) \
		or geometry.get("tile_size") != Vector2i.ONE or not bounds.has_area():
		return Vector2.ZERO
	var actor_y: float = pose.feet.y
	var before: Dictionary = observer.evaluate(pose,head,geometry,actor_y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector2.ZERO
	for reach: Vector2 in REACHES:
		if Grid.cell_at(Vector2(pose.working_edge)+reach) != cell:
			continue
		var trial := pose.duplicate(true)
		trial["contact_bounds"] = bounds
		South.apply_small(trial,reach)
		var witness: Dictionary = observer.evaluate(trial,head,geometry,actor_y,resolver)
		if witness.get("kind","") in ["edge","overlap"]:
			return reach
	return Vector2.ZERO


## Selected upper-left 2x2 copper cell. Retain the authored high preparation.
const LARGE_REACH := Vector2(6,6)
const COPPER_2X2_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"

static func choose_large(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> bool:
	if (not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2)
		or geometry.get("variant_id")!=South.VARIANT or geometry.get("source")!=South.SURFACE
		or geometry.get("source_sha256")!=COPPER_2X2_SHA):
		return false
	var footprint: Rect2i = geometry.footprint
	if footprint.position!=cell or pose.get("start_ms")!=190 or not pose.commands.any(South.body_matches):
		return false
	var trial := pose.duplicate(true)
	var bounds := Grid.rect(cell)
	trial["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return false
	South.apply(trial,LARGE_REACH,LARGE_REACH)
	var hit: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
	return hit.get("kind") in ["edge","overlap"] and Grid.cell_at(hit.point)==cell

static func apply_large(pose: Dictionary, age: float, bounds: Rect2) -> void:
	if pose.start_ms<190:
		return
	pose["contact_bounds"] = bounds
	var shift := South.shift_at(age,pose.start_ms,LARGE_REACH)
	if shift!=Vector2.ZERO:
		South.apply(pose,shift,LARGE_REACH)

const DEEP_PATH := "res://assets/art/action_v6/mining_frame_family_candidate01/south_large_deep01/south_large_poses01.png"
const DEEP_BYTE_SHA := "9ddcfab1ac283db5c1012913a30a9a24d4d277c894b2b2f3e95d3f16e3a379ae"
const DEEP_PIXEL_SHA := "25e48b75974f4c7a9f42e720e73c5bc69793386f5af843e72a9dcda44203b24f"
const DEEP_REACHES := [Vector2(7,7),Vector2(7,9),Vector2(7,10),Vector2(7,12)]
const SOUTH_BASE := preload("res://scripts/review/mining_family.gd")

static func load_deep_atlas(resolver: Callable) -> Texture2D:
	if FileAccess.get_sha256(DEEP_PATH) != DEEP_BYTE_SHA:
		return null
	var texture: Texture2D = resolver.call(DEEP_PATH)
	var signed := SOUTH_BASE.canonical_texture_hash(texture)
	if not signed.get("valid",false) or signed.get("sha256","") != DEEP_PIXEL_SHA:
		return null
	return texture if texture.get_size() == Vector2(768,96) else null


static func choose_deep_large(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> int:
	if not geometry.get("valid",false) or geometry.get("tile_size") != Vector2i(2,2) 		or geometry.get("kind") != "copper" or geometry.get("variant_id") != South.VARIANT 		or geometry.get("source") != South.SURFACE or geometry.get("source_sha256") != COPPER_2X2_SHA 		or geometry.get("source_pixel_sha256") != South.SURFACE_PIXELS:
		return -1
	var area: Rect2i = geometry.footprint
	if area.position != cell or pose.get("start_ms") != 190 or not pose.commands.any(South.body_matches):
		return -1
	var bounds := Grid.rect(cell)
	var before: Dictionary = observer.evaluate(pose,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return -1
	for index: int in DEEP_REACHES.size():
		var trial := pose.duplicate(true)
		apply_deep_large(trial,.190,bounds,index)
		var witness: Dictionary = observer.evaluate(trial,head,geometry,Vector2(pose.feet).y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point)==cell:
			return index
	return -1

static func apply_deep_large(pose: Dictionary, age: float, bounds: Rect2, index: int) -> void:
	var reach: Vector2 = DEEP_REACHES[index]
	var stage := 0
	if pose.start_ms == 190:
		pose["contact_bounds"] = bounds
	elif pose.start_ms == 230 and age < .285:
		stage = 1 if age < .250 else 2
		reach = (reach * (.5 if stage == 1 else .25)).round()
	else:
		return
	South.apply_small(pose,reach)
	for command: Dictionary in pose.commands:
		if command.kind == "body" and command.depth == 0:
			command.path = DEEP_PATH
			command.source = Rect2(float(index*3+stage)*64.0,0.0,64.0,96.0)
