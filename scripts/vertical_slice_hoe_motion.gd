extends RefCounted
## Authored cardinal hoe poses and projections for an adjacent target cell.
const Renderer := preload("res://scripts/semantic_renderer.gd")
const IDLE := preload("res://assets/art/motion_v3/hero/idle/up/00.png")
const BACK := preload("res://assets/art/action_v6/net_north_flow01/private01/up/body_base.png")
const TUNIC := preload("res://assets/art/action_v6/net_north_flow01/private01/up/chest.png")
const HEAD := preload("res://assets/art/action_v6/net_north_flow01/private01/up/head.png")
const METAL := [
	[Color("49585d"),Color("788c8f"),Color("b9c8bd")],
	[Color("6e3727"),Color("b56b3a"),Color("f4b96b")],
	[Color("687e91"),Color("abbcc8"),Color("edf1e9")],
	[Color("23516a"),Color("39adc1"),Color("bef3dc")],
]
const NORTH_WRIST_REACH := 18.0
const NORTH_RETARGET := [0.0,0.0,0.0,0.0,0.08,0.18,0.54,1.0,1.0,0.82,0.58,0.33,0.15,0.0,0.0]
const WRISTS := [Vector2(44,42),Vector2(45,35),Vector2(43,28),Vector2(41,22),
	Vector2(39,21),Vector2(40,22),Vector2(41,27),Vector2(42,34),Vector2(42,35),
	Vector2(43,36),Vector2(43,35),Vector2(44,35),Vector2(45,37),Vector2(45,40),Vector2(44,42)]
const EDGE := [Vector2(48,23),Vector2(48,13),Vector2(45,1),Vector2(42,-8),
	Vector2(39,-10),Vector2(39,-6),Vector2(39,7),Vector2(39,28),Vector2(40,29),
	Vector2(42,29),Vector2(44,22),Vector2(47,16),Vector2(49,17),Vector2(50,22),Vector2(48,23)]
const FLEX := [0,0,0,0,1,2,4,6,6,5,4,3,2,1,0]
const BLADE_DEPTH := [4,4,5,5,5,4,3,2,2,2,3,3,4,4,4]

const SHORTENING := [0,6,11,16,15,10,5,0,0,0,0,3,7,9,0]
const FORWARD_SEGMENT := Rect2(0,24,48,56)
const FREE_SHAFT_START := 18.0

static func draw(canvas: CanvasItem, authored: Dictionary, feet: Vector2, height: float,
		tint: Color, tier: int, texture_resolver: Callable, reach: Vector2 = Vector2.ZERO, left_side: bool = false) -> bool:
	if authored.is_empty(): return false
	var sample: Dictionary = authored.sample
	if tier < 0 or tier >= METAL.size() or int(sample.frame_count) != WRISTS.size(): return false
	if sample.direction == "up" and sample.tool.visible:
		var scale_factor := height / 56.0
		var foot_pivot := Vector2(sample.pivot) - Vector2(sample.registration_offset)
		var native_canvas := Vector2(sample.canvas)
		# Match the rounded full-canvas raster used by the idle drawing.
		var raster_scale := (native_canvas * scale_factor).round() / native_canvas
		var origin := (feet - foot_pivot * scale_factor).round()
		var weight := float(NORTH_RETARGET[int(sample.frame)])
		var offset := reach * weight
		var grip_offset := offset - Vector2(maxf(0.0, reach.x - NORTH_WRIST_REACH) * weight, 0.0)
		var mirror_offset := Vector2(native_canvas.x * raster_scale.x, 0.0) if left_side else Vector2.ZERO
		var mirror_scale := raster_scale * Vector2(-1.0, 1.0) if left_side else raster_scale
		canvas.draw_set_transform(origin + mirror_offset, 0.0, mirror_scale)
		_draw_hoe(canvas,int(sample.frame),tier,tint,offset,grip_offset)
		_draw_north_arms(canvas,int(sample.frame),tint,offset,grip_offset)
		canvas.draw_set_transform(origin, 0.0, raster_scale)
		_draw_north_body(canvas,int(sample.frame),tint)
		canvas.draw_set_transform(Vector2.ZERO)
		return true
	if sample.direction == "down" and int(SHORTENING[sample.frame]) > 0:
		return _draw_south(canvas,sample,authored.equipment,feet,height,tint,texture_resolver)
	return Renderer.draw(canvas,sample,authored.equipment,feet,height,tint,texture_resolver)


static func solve_north(contact: Dictionary, feet: Vector2, target: Rect2, height: float = 47.0) -> Dictionary:
	if contact.is_empty() or contact.sample.direction != "up":
		return {}
	var sample: Dictionary = contact.sample
	var canvas: Vector2 = sample.canvas
	var factor := height / 56.0
	var pivot := Vector2(sample.pivot) - Vector2(sample.registration_offset)
	var origin := (feet - pivot * factor).round()
	var raster := (canvas * factor).round() / canvas
	var left_side := target.get_center().x < feet.x
	var edge: Vector2 = EDGE[int(sample.frame)]
	if left_side:
		edge.x = canvas.x - edge.x
	edge = origin + edge * raster
	var interior := target.grow(-1.0)
	var reach := ((edge.clamp(interior.position, interior.end) - edge) / raster).round()
	if left_side:
		reach.x *= -1.0
	if reach.x < 0.0 or reach.x > 33.0 or absf(reach.y) > 10.0:
		return {}
	var contact_edge := edge + raster * reach * Vector2(-1.0 if left_side else 1.0, 1.0)
	return {"reach":reach, "left_side":left_side, "edge":contact_edge}

static func _draw_south(canvas: CanvasItem, sample: Dictionary, equipment: Dictionary, feet: Vector2,
		height: float, tint: Color, texture_resolver: Callable) -> bool:
	var reduction: int = SHORTENING[sample.frame]
	var pose := Renderer.prepare(sample,equipment,feet,height)
	if not pose.valid: return false
	var commands: Array[Dictionary] = []
	var has_projected_shaft := false
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.source != FORWARD_SEGMENT:
			commands.append(command)
			continue
		# Keep both grips and the blade's pixels. Shorten the shaft between them.
		var handle := command.duplicate()
		handle.source.size.y = FREE_SHAFT_START
		handle.destination.size.y = FREE_SHAFT_START
		var blade := command.duplicate()
		blade.source.position.y += FREE_SHAFT_START + reduction
		blade.source.size.y -= FREE_SHAFT_START + reduction
		blade.destination.position.y += FREE_SHAFT_START
		blade.destination.size.y -= FREE_SHAFT_START + reduction
		commands.append(handle)
		commands.append(blade)
		has_projected_shaft = true
	if not has_projected_shaft: return false
	var resolved := Renderer.resolve_commands(commands,texture_resolver)
	return Renderer.draw_commands(canvas,resolved,tint)

static func _draw_north_arms(canvas: CanvasItem, key: int, tint: Color, offset: Vector2, grip_offset: Vector2) -> void:
	var bend: float = FLEX[key]
	var near: Vector2 = WRISTS[key] + grip_offset
	var far := near.lerp(_blade_socket(key) + offset,0.36).round()
	_sleeve(canvas, Vector2(24,30 - bend),Vector2(22,32 - bend) + grip_offset * 0.40,far,tint)
	var upper := clampf((35.0 - near.y) / 15.0,0.0,1.0)
	_sleeve(canvas, Vector2(39,30 - bend),Vector2(45,roundf(lerpf(33.0,27.0,upper))) + grip_offset * 0.40,near,tint)

static func _draw_north_body(canvas: CanvasItem, key: int, tint: Color) -> void:
	var bend: float = FLEX[key]
	# The soles, belt line and satchel keep the original sprite registration.
	_draw_fragment(canvas,IDLE,Rect2(0,46,64,18),Vector2(0,46),tint)
	var back_rect := Rect2(18,24,27,23)
	var body_rect := Rect2(Vector2(18,24 - bend),Vector2(27,23 + bend))
	canvas.draw_texture_rect_region(BACK,body_rect,back_rect,tint)
	canvas.draw_texture_rect_region(TUNIC,body_rect,back_rect,tint)
	_draw_fragment(canvas,HEAD,Rect2(18,4,26,23),Vector2(18,4 - bend),tint)

static func _sleeve(canvas: CanvasItem, shoulder: Vector2, elbow: Vector2, wrist: Vector2, tint: Color) -> void:
	var outline := Color("100b0a") * tint
	var sleeve := Color("1c4949") * tint
	canvas.draw_line(shoulder,elbow,outline,7)
	canvas.draw_line(elbow,wrist,outline,6)
	canvas.draw_rect(Rect2(elbow - Vector2(3,2),Vector2(6,5)),outline)
	canvas.draw_line(shoulder,elbow,sleeve,5)
	canvas.draw_line(elbow,wrist,Color("275754") * tint,4)
	canvas.draw_rect(Rect2(elbow - Vector2(2,2),Vector2(4,4)),sleeve)
	var cuff := wrist.move_toward(elbow,2.0).round()
	canvas.draw_rect(Rect2(cuff - Vector2(2,1),Vector2(4,3)),Color("7e572e") * tint)
	canvas.draw_rect(Rect2(wrist - Vector2(2,2),Vector2(5,5)),Color("160e0b") * tint)
	canvas.draw_rect(Rect2(wrist - Vector2(1,1),Vector2(3,3)),Color("e37a40") * tint)
	canvas.draw_rect(Rect2(wrist - Vector2(1,1),Vector2(2,1)),Color("f8c17d") * tint)

static func _draw_hoe(canvas: CanvasItem, key: int, tier: int, tint: Color, offset: Vector2, grip_offset: Vector2) -> void:
	var edge: Vector2 = EDGE[key] + offset
	var grip: Vector2 = WRISTS[key] + grip_offset
	var socket := _blade_socket(key) + offset
	var tail := (grip + socket.direction_to(grip) * 4.0).round()
	canvas.draw_line(tail,socket,Color("242a2a") * tint,4)
	canvas.draw_line(tail,socket,Color("8b5b34") * tint,2)
	canvas.draw_line(tail - Vector2(1,0),socket - Vector2(1,0),Color("bd8a4e") * tint,1)
	var top := -float(BLADE_DEPTH[key])
	var leading_corner := -7 if BLADE_DEPTH[key] == 2 else -4
	var vertices := PackedVector2Array([edge + Vector2(-4,top - 1),edge + Vector2(3,top - 1),
		edge + Vector2(7,top + 1),edge + Vector2(5,0),edge + Vector2(leading_corner,0),edge + Vector2(-6,top + 1)])
	canvas.draw_colored_polygon(vertices,Color("242a2a") * tint)
	canvas.draw_rect(Rect2(edge + Vector2(-4,top),Vector2(8,-top - 1)),METAL[tier][0] * tint)
	canvas.draw_rect(Rect2(edge + Vector2(-4,top),Vector2(6,1)),METAL[tier][1] * tint)
	canvas.draw_rect(Rect2(edge + Vector2(-1,-1),Vector2(6,1)),METAL[tier][2] * tint)

static func _blade_socket(key: int) -> Vector2:
	return EDGE[key] - Vector2(0,BLADE_DEPTH[key] + 1)

static func _draw_fragment(canvas: CanvasItem, texture: Texture2D, source: Rect2, at: Vector2, tint: Color) -> void:
	canvas.draw_texture_rect_region(texture,Rect2(at,source.size),source,tint)

const SOUTH_BODY := preload("res://assets/art/action_v6/net_south_cycle01/rig_cycle01/body_base.png")
const SOUTH_TORSO := preload("res://assets/art/action_v6/net_south_cycle01/rig_cycle01/torso.png")
const SOUTH_MOTION := preload("res://scripts/semantic_motion.gd")
const SOUTH_DATASET := "BL01102_hoe_family01_down_support01"
const SOUTH_RETARGET := [0.0,0.0,0.0,0.0,0.06,0.26,0.63,1.0,0.93,0.73,0.47,0.25,0.10,0.0,0.0]
const SOUTH_TURN_LIMIT := 0.79
const SOUTH_SHIFT_LIMIT := 22.0

static func solve_south(contact: Dictionary, feet: Vector2, target: Rect2, height: float = 47.0) -> Dictionary:
	if contact.is_empty() or contact.sample.direction != "down" or not contact.sample.tool.visible:
		return {}
	var pose := Renderer.prepare(contact.sample, contact.equipment, feet, height)
	if not pose.valid:
		return {}
	var equipment := _south_equipment(pose.commands)
	if equipment.is_empty():
		return {}
	var mirror := target.get_center().x < feet.x
	var grip := _south_origin(equipment.front().origin, feet, mirror)
	var angle := _south_angle(float(equipment.front().rotation), mirror)
	var rigid_edge: Vector2 = (contact.equipment.working_edge - contact.equipment.grip_primary) * pose.scale
	var interior := target.grow(-3.0)
	var desired := _south_clamp(grip + rigid_edge.rotated(angle), interior)
	var goal := clampf(wrapf(grip.direction_to(desired).angle() - rigid_edge.angle(), -PI, PI),
		-SOUTH_TURN_LIMIT, SOUTH_TURN_LIMIT)
	var edge := grip + rigid_edge.rotated(goal)
	var movement := _south_clamp(edge, interior) - edge
	if movement.length() > SOUTH_SHIFT_LIMIT:
		return {}
	return {"angle":goal, "shift":movement, "mirror":mirror}

static func south_pose(authored: Dictionary, feet: Vector2, height: float, solution: Dictionary) -> Dictionary:
	if authored.is_empty() or solution.is_empty() or authored.sample.direction != "down":
		return {}
	var sample: Dictionary = authored.sample
	if sample.dataset_id != SOUTH_DATASET or sample.frame_count != SOUTH_RETARGET.size():
		return {}
	var pose := Renderer.prepare(sample, authored.equipment, feet, height)
	if not pose.valid:
		return {}
	var key := int(sample.frame)
	var weight: float = SOUTH_RETARGET[key]
	var facing_side := -1.0 if solution.mirror else 1.0
	var canvas_size: Vector2 = sample.canvas
	var pivot := Vector2(sample.pivot) - Vector2(sample.registration_offset)
	var raster: Vector2 = (canvas_size * pose.scale).round() / canvas_size
	var origin: Vector2 = (feet - pivot * pose.scale).round()
	var result := {"visible":sample.tool.visible, "body_origin":origin, "raster":raster, "pivot":pivot}
	if not sample.tool.visible:
		return result
	var segments := _south_equipment(pose.commands)
	if segments.is_empty():
		return {}
	var transform := _south_mount(segments.front(), key, feet, solution)
	var angle: float = transform.angle
	var grip: Vector2 = transform.grip
	# From slots 1 through 13, the published phases are exactly k / 14.
	# Interpolate a rigid transform between visible keys, including through the
	# swing's largest angle changes. The 210 ms contact is an exact key.
	if key < 13:
		var blend := clampf(float(sample.phase) * 14.0 - key, 0.0, 1.0)
		var next := SOUTH_MOTION.sample("hero", "hoe", "down", (key + 1) / 14.0)
		if next.is_empty() or next.frame != key + 1 or not next.tool.visible:
			return {}
		var next_pose := Renderer.prepare(next, authored.equipment, feet, height)
		var next_segments := _south_equipment(next_pose.get("commands", []))
		if next_segments.is_empty():
			return {}
		var upcoming := _south_mount(next_segments.front(), key + 1, feet, solution)
		angle = lerp_angle(angle, upcoming.angle, blend)
		grip = grip.lerp(upcoming.grip, blend)
		weight = lerpf(weight, SOUTH_RETARGET[key + 1], blend)
	for segment: Dictionary in segments:
		segment.origin = grip
		segment.rotation = angle
	var equipment: Dictionary = authored.equipment
	var forward: Vector2 = grip + (Vector2(equipment.grip_secondary) - Vector2(equipment.grip_primary)).rotated(angle) * pose.scale
	var edge: Vector2 = grip + (Vector2(equipment.working_edge) - Vector2(equipment.grip_primary)).rotated(angle) * pose.scale
	var lean := Vector2(roundf(weight * (2.0 + minf(Vector2(solution.shift).length() / 7.0, 3.0)) * facing_side), roundf(weight * (3.0 + minf(Vector2(solution.shift).length() / 7.0, 3.0))))
	var shoulders := [Vector2(23,31) + lean, Vector2(40,31) + lean]
	var hands := [(forward - origin) / raster, (grip - origin) / raster] if solution.mirror else [(grip - origin) / raster, (forward - origin) / raster]
	result.merge({"segments":segments, "primary":grip, "secondary":forward, "edge":edge, "shoulders":shoulders, "hands":hands,
		"key":key, "lean":lean})
	return result

static func draw_south_target(canvas: CanvasItem, authored: Dictionary, feet: Vector2, height: float,
		tint: Color, tier: int, texture_resolver: Callable, solution: Dictionary) -> bool:
	var pose := south_pose(authored, feet, height, solution)
	if pose.is_empty():
		return false
	if not pose.visible:
		return draw(canvas, authored, feet, height, tint, tier, texture_resolver)
	var equipment := Renderer.resolve_commands(pose.segments, texture_resolver)
	if equipment.is_empty():
		return false
	var behind := equipment.filter(func(piece: Dictionary) -> bool: return piece.depth < 0)
	var front := equipment.filter(func(piece: Dictionary) -> bool: return piece.depth >= 0)
	Renderer.draw_commands(canvas, behind, tint)
	canvas.draw_set_transform(pose.body_origin, 0.0, pose.raster)
	var lean: Vector2 = pose.lean
	_draw_fragment(canvas, SOUTH_BODY, Rect2(0,44,64,20), Vector2(0,44), tint)
	canvas.draw_texture_rect_region(SOUTH_TORSO, Rect2(lean + Vector2(0,27), Vector2(64,19 - lean.y)),
		Rect2(0,27,64,19), tint)
	_draw_fragment(canvas, SOUTH_BODY, Rect2(0,0,64,28), lean, tint)
	Renderer.draw_commands(canvas, front, tint)
	canvas.draw_set_transform(pose.body_origin, 0.0, pose.raster)
	for arm in range(2):
		var shoulder: Vector2 = pose.shoulders[arm]
		var hand: Vector2 = pose.hands[arm]
		var bend_direction := -1.0 if arm == 0 else 1.0
		var elbow := shoulder.lerp(hand, 0.47) + Vector2(bend_direction * 3.4, 2.7)
		_sleeve(canvas, shoulder, elbow.round(), hand.round(), tint)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

static func _south_mount(piece: Dictionary, key: int, feet: Vector2, solution: Dictionary) -> Dictionary:
	var weight: float = SOUTH_RETARGET[key]
	var base := _south_angle(float(piece.rotation), solution.mirror)
	return {"angle":lerp_angle(base, solution.angle, weight),
		"grip":_south_origin(piece.origin, feet, solution.mirror) + Vector2(solution.shift) * weight}

static func _south_equipment(commands: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for piece: Dictionary in commands:
		if piece.kind == "equipment":
			result.append(piece.duplicate())
	return result

static func _south_origin(position: Vector2, feet: Vector2, mirror: bool) -> Vector2:
	return Vector2(2.0 * feet.x - position.x, position.y) if mirror else position

static func _south_angle(angle: float, mirror: bool) -> float:
	return wrapf(-angle if mirror else angle, -PI, PI)

static func _south_clamp(position: Vector2, inside: Rect2) -> Vector2:
	return position.clamp(inside.position, inside.end - Vector2(0.01,0.01))
