extends RefCounted
## Rigid east contact inside the upper-left cell of the signed 2x2 copper.
const Grid = preload("res://scripts/world_grid.gd")
const Copper = preload("res://scripts/mining_frame_south.gd")
const SOURCE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const REACHES := [
	Vector3i(0,0,4), Vector3i(0,0,8), Vector3i(0,0,12), Vector3i(1,1,12),
	Vector3i(1,2,8), Vector3i(0,0,20), Vector3i(2,2,8), Vector3i(2,1,20),
	Vector3i(2,2,16), Vector3i(3,1,16), Vector3i(3,1,20), Vector3i(3,2,8), Vector3i(3,2,12), Vector3i(3,2,16),
]

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
		observer: RefCounted, resolver: Callable) -> Vector3i:
	if (not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2)
		or geometry.get("variant_id")!=Copper.VARIANT or geometry.get("source")!=Copper.SURFACE
		or geometry.get("source_sha256")!=SOURCE_SHA):
		return Vector3i.ZERO
	var footprint: Rect2i = geometry.footprint
	var local: Vector2 = pose.feet - Grid.rect(cell).position
	if cell!=footprint.position or not Rect2(-22,17,14,10).has_point(local):
		return Vector3i.ZERO
	var bounds := Grid.rect(cell)
	var original := pose.duplicate(true)
	original["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(original,head,geometry,Vector2(pose.feet).y,resolver)
	if before.get("reason_code")!="PresentationRefused:no_closed_pixel_contact":
		return Vector3i.ZERO
	for reach: Vector3i in REACHES:
		var trial := original.duplicate(true)
		apply(trial,head,bounds,.14,reach)
		var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,Vector2(pose.feet).y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point)==cell:
			return reach
	return Vector3i.ZERO

static func apply(pose: Dictionary, head: Dictionary, bounds: Rect2, age: float, reach: Vector3i) -> void:
	if pose.start_ms not in [140,180]:
		return
	var impact: bool = pose.start_ms == 140
	var factor := 1.0 if impact else .5 * (1.0 - smoothstep(.18,.246,age))
	var shift := Vector2(reach.x,reach.y) if impact else Vector2.ZERO
	var angle := deg_to_rad(float(roundi(float(reach.z)*factor)))
	var feet: Vector2 = pose.feet
	if not impact and feet.y-bounds.position.y>=24.0:
		shift = Vector2(-3,0)
		angle = 0.0
	var pivot := Vector2.INF
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":
			pivot = command.origin
			command.origin += shift
			command.rotation += angle
		elif command.depth==20:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	pose.working_edge = pivot + shift + (Vector2(pose.working_edge)-pivot).rotated(angle)
	if impact:
		var adjusted := head.duplicate(true)
		adjusted.definition.rotation += angle
		pose["contact_head"] = adjusted
		pose["contact_bounds"] = bounds
