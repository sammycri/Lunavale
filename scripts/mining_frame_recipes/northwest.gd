extends RefCounted
## Minor rigid arc corrections on an already admitted one-cell Northwest impact.
const Grid = preload("res://scripts/world_grid.gd")
const Northwest = preload("res://scripts/mining_frame_northwest.gd")
const CORRECTIONS := [
	Vector3i(0,0,-4), Vector3i(0,0,4), Vector3i(0,0,8), Vector3i(0,0,14),
	Vector3i(0,-1,0), Vector3i(-1,-1,0), Vector3i(-1,-1,5), Vector3i(0,-2,2), Vector3i(-1,-2,0),
]

static func choose(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	observer: RefCounted, resolver: Callable) -> Vector3i:
	if not geometry.get("valid",false) or geometry.get("tile_size") != Vector2i.ONE \
		or geometry.get("footprint") != Rect2i(cell,Vector2i.ONE):
		return Vector3i.ZERO
	var feet: Vector2 = pose.feet
	var head: Dictionary = pose.get("contact_head",{})
	var before: Dictionary = observer.evaluate(pose,head,geometry,feet.y,resolver)
	if before.get("reason_code") != "PresentationRefused:no_closed_pixel_contact":
		return Vector3i.ZERO
	var bounds := Grid.rect(cell)
	for correction: Vector3i in CORRECTIONS:
		if not grips_fit(pose,grip,plan,.14,correction):
			continue
		var trial := pose.duplicate(true)
		apply(trial,grip,.14,correction,bounds)
		var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,feet.y,resolver)
		if witness.get("kind","") in ["edge","overlap"] and int(witness.get("visible_head_pixels",0))>=20:
			return correction
	return Vector3i.ZERO

static func correction_at(age: float, key: int, correction: Vector3i) -> Vector3i:
	if key==140:
		return correction
	if key==180:
		return Vector3i((Vector3(correction)*(1.0-smoothstep(.18,.246,age))).round())
	return Vector3i.ZERO

static func grips_fit(pose: Dictionary, grip: Dictionary, plan: Dictionary, age: float, correction: Vector3i) -> bool:
	var gear: Dictionary = {}
	var body: Dictionary = {}
	for command: Dictionary in pose.commands:
		if command.kind=="equipment" and command.depth==-10:
			gear = command
		elif command.kind=="body":
			body = command
	if gear.is_empty() or body.is_empty():
		return false
	var shift: Vector2 = Northwest.at_time(plan,age).shift
	var anchor: Vector2 = body.destination.position
	if shift!=Vector2.ZERO:
		anchor += Vector2(5,5)+shift
	var origin: Vector2 = gear.origin + Vector2(correction.x,correction.y)
	var angle: float = gear.rotation + deg_to_rad(correction.z)
	var secondary := origin + Vector2(grip.secondary_native).rotated(angle)*float(gear.factor)
	return origin.distance_to(anchor+Vector2(grip.primary))<=2.0 \
		and (not grip.secondary_active or secondary.distance_to(anchor+Vector2(grip.secondary))<=2.0)

static func apply(pose: Dictionary, grip: Dictionary, age: float, correction: Vector3i, bounds: Rect2) -> void:
	var offset := correction_at(age,pose.start_ms,correction)
	if offset==Vector3i.ZERO:
		return
	for command: Dictionary in pose.commands:
		if command.kind!="equipment":
			continue
		command.origin += Vector2(offset.x,offset.y)
		command.rotation += deg_to_rad(offset.z)
		pose.working_edge = command.origin + Vector2(grip.edge_native).rotated(command.rotation)*float(command.factor)
		if pose.start_ms==140 and command.depth==-10:
			var head: Dictionary = pose.contact_head.duplicate(true)
			head.definition.rotation = command.rotation
			pose["contact_head"] = head
			pose["contact_bounds"] = bounds

