extends RefCounted
## Northwest strike against the upper-right cell of the authored copper deposit.
const ATLAS := "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_front01/body_140ms.png"
const SIZE := Vector2(54,54)
const AUTHORITY := {ATLAS:{"sha256":"8d43a9f7d67e9db6dae5697aa56c90f0b66a746d1867ce1dbb83708ccaa8bb7c",
	"pixel_sha256":"a5bcd919b396cfcc399e57fe4658440d4f2036edab848ea6b65de268abf35ab6"}}
const SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SOURCE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const ANGLES := {23:-27,24:-24,25:-22,26:-19,27:-17,28:-14,29:-11,30:-9,31:-4}
const SLEEVES := {Vector2i.ZERO:0,Vector2i(-1,0):1,Vector2i(-1,1):2,Vector2i(-2,1):3}

static func applicable(geometry: Dictionary, footprint: Rect2i, cell: Vector2i, feet: Vector2) -> bool:
	return geometry.get("valid",false) and geometry.get("kind") == "copper" and geometry.get("source") == SOURCE \
		and geometry.get("source_sha256") == SOURCE_SHA and geometry.get("variant_id") == "copper_2x2_large01_take02" \
		and geometry.get("footprint") == footprint and footprint.size == Vector2i(2,2) \
		and cell == footprint.position + Vector2i(1,0) and geometry.sort_position.y > feet.y

static func angle_for(pose: Dictionary, geometry: Dictionary) -> int:
	for command: Dictionary in pose.get("commands",[]):
		if command.kind != "equipment" or command.depth != -10:
			continue
		var local := Vector2i(Vector2(command.origin) - Rect2(geometry.draw_rect).position)
		return ANGLES.get(local.y,0) if local.x == 62 else 0
	return 0

static func _rotation_at(key: int, age: float, angle: int) -> int:
	if key == 0:
		return -90
	if key == 100:
		return -90 + roundi(5.0 * smoothstep(.112,.14,age))
	if key == 140:
		return roundi(angle * (1.0 - smoothstep(.168,.181,age)))
	return 0

static func apply(pose: Dictionary, age: float, angle: int, grip: Dictionary) -> bool:
	var degrees := _rotation_at(pose.start_ms,age,angle)
	if degrees == 0:
		return true
	var turn := deg_to_rad(degrees)
	var sleeve := 0
	if pose.start_ms == 140:
		for command: Dictionary in pose.commands:
			if command.kind == "equipment" and command.depth == -10:
				var native: Vector2 = grip.secondary_native
				var before: float = command.rotation
				var delta := (native.rotated(before+turn) - native.rotated(before))*float(command.factor)
				sleeve = SLEEVES.get(Vector2i(delta.round()),-1)
				break
		if sleeve < 0:
			return false
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.rotation += turn
			pose.working_edge = command.origin + Vector2(grip.edge_native).rotated(command.rotation)*command.factor
			if pose.start_ms == 140 and command.depth == -10:
				var head: Dictionary = pose.contact_head.duplicate(true)
				head.definition.rotation = command.rotation
				pose["contact_head"] = head
		elif sleeve != 0 and command.kind == "body":
			command.path = ATLAS
			command.source = Rect2(Vector2(sleeve * SIZE.x,0),SIZE)
			command.destination = Rect2(Rect2(command.destination).position,SIZE)
	return true
