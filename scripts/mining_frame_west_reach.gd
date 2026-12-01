extends RefCounted
## Signed reach and recovery for the authored 2×2 copper deposit.
const Grid = preload("res://scripts/world_grid.gd")
const ROOT := "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/"
const IMPACT := ROOT + "impact.png"
const RECOVERY := ROOT + "recovery.png"
const REGISTRATION := ROOT + "registration01.json"
const REGISTRATION_SHA := "dd3ea4e7415f9286c5a8f06322f4c7b5c3d0e62f8284bc407ef31968ca0cf259"
const TEXTURES := {
	IMPACT:{"size":Vector2(320,512),"sha256":"570e52553e285b3ed5d5093d72e5c1a8d53a3bd5aecd48a2d91c8617260d95d4",
		"pixel_sha256":"61d064308dc0d398eb08f84997aec3682d55441fd3e994c980a0ff1854006176"},
	RECOVERY:{"size":Vector2(512,1392),"sha256":"454456d5996d6f237ba4bb55dee949cd5b9f728243874836bd7d27f8962d83bf",
		"pixel_sha256":"e708ef4eade26ca4d42bba17de8e6fafe104104be08d591ea50ac428eb2611a8"},
}
const SURFACE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SURFACE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const PADDING := Vector2(4,4)
const IMPACT_SIZE := Vector2(64,64)
const RECOVERY_CROP := Vector2(6,32)
const RECOVERY_SIZE := Vector2(32,24)

static func registration() -> Dictionary:
	if FileAccess.get_sha256(REGISTRATION) != REGISTRATION_SHA:
		return {}
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGISTRATION))
	var options: Array[Dictionary] = []
	for row: Array in data.options:
		options.append({"slot":_vector(row[0]),"pivot":_vector(row[1]),"shift":_vector(row[2]),
			"turn":deg_to_rad(row[3]),"crown":row[4]})
	var slots := {}
	for key: String in data.recovery:
		slots[key] = _vector(data.recovery[key])
	return {"options":options,"slots":slots}

static func _vector(row: Array) -> Vector2:
	return Vector2(row[0],row[1])

static func apply_impact(pose: Dictionary, head: Dictionary, recipe: Dictionary, bounds: Rect2) -> Dictionary:
	var result := pose.duplicate(true)
	var origin: Vector2 = result.commands[0].origin
	var shift: Vector2 = recipe.shift
	var turn: float = recipe.turn
	var slot: Vector2 = recipe.slot
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			command.origin += shift
			command.rotation += turn
		elif command.kind == "body":
			command.path = IMPACT
			command.source = Rect2(slot + (Vector2.ZERO if command.depth == 0 else Vector2(0,64)),IMPACT_SIZE)
			command.destination = Rect2(command.destination.position - PADDING,IMPACT_SIZE)
	var contact_head := head.duplicate(true)
	contact_head.definition.rotation += turn
	result.working_edge = origin + shift + (Vector2(result.working_edge) - origin).rotated(turn)
	result["contact_head"] = contact_head
	result["contact_bounds"] = bounds
	return result

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i,
	options: Array, observer: RefCounted, resolver: Callable) -> Dictionary:
	if geometry.get("variant_id") != "copper_2x2_large01_take02" or geometry.get("source") != SURFACE \
		or geometry.get("source_sha256") != SURFACE_SHA or pose.commands.size() != 4:
		return {}
	var stone: Rect2 = geometry.draw_rect
	var bounds := Grid.rect(cell)
	var feet: Vector2 = pose.feet
	if bounds.get_center().x <= stone.get_center().x or feet.y >= stone.get_center().y:
		return {}
	var pivot := Vector2(pose.commands[0].origin) - Vector2(pose.commands[1].destination.position) + PADDING
	var crown := feet.y - bounds.position.y < 12.0
	for recipe: Dictionary in options:
		if recipe.pivot != pivot or recipe.crown != crown:
			continue
		var candidate := apply_impact(pose,head,recipe,bounds)
		if Grid.cell_at(candidate.working_edge) != cell:
			continue
		var witness: Dictionary = observer.evaluate(candidate,candidate.contact_head,geometry,feet.y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point) == cell:
			return recipe
	return {}

static func apply_recovery(pose: Dictionary, plan: Dictionary, slots: Dictionary, age: float) -> void:
	if age >= .260:
		return
	var handle: Dictionary = pose.commands[0]
	var palm: Dictionary = pose.commands[3]
	var origin: Vector2 = handle.origin
	var weight := 1.0 - smoothstep(.180,.260,age)
	var offset := ((Vector2(plan.origin) - origin) * weight).round()
	var relative := origin - Vector2(pose.commands[1].destination.position) + PADDING
	var turn := roundi(rad_to_deg(float(plan.rotation) + deg_to_rad(7.75) - float(handle.rotation)) * weight * .5) * 2
	if offset == Vector2.ZERO and turn == 0:
		return
	var key := "%d,%d|%d,%d|%d" % [int(relative.x),int(relative.y),int(offset.x),int(offset.y),turn]
	if not slots.has(key):
		pose["west_recovery_missing"] = key
		return
	var slot: Vector2 = slots[key]
	var angle := deg_to_rad(float(turn))
	pose.working_edge = origin + offset + (Vector2(pose.working_edge) - origin).rotated(angle)
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += offset
			command.rotation += angle
	var destination := Rect2(Vector2(palm.destination.position) - PADDING + RECOVERY_CROP,RECOVERY_SIZE)
	var sleeve := {"kind":"body","path":RECOVERY,"source":Rect2(slot,RECOVERY_SIZE),"destination":destination,"depth":0}
	palm.path = RECOVERY
	palm.source = Rect2(slot + Vector2(0,RECOVERY_SIZE.y),RECOVERY_SIZE)
	palm.destination = destination
	pose.commands.insert(2,sleeve)
	pose["west_recovery"] = key
