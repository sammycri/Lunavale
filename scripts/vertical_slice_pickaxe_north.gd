extends RefCounted
## North mining keeps the body facing away from the camera. The shoulders,
## sleeves and palms change independently around the planted foot plane.
const BODY := "res://assets/art/e5_pickaxe/north/corpo.png"
const SLEEVES := "res://assets/art/e5_pickaxe/north/mangas.png"
const BODY_CELL := 56
const SLEEVE_CELL := 42
const SLEEVE_ORIGIN := Vector2(20, 20)
const BODY_PIVOT := Vector2(27, 50)
const BASE_SHOULDERS := [Vector2(-7, -28), Vector2(6, -28)]
const UPPER_GRIP := Vector2(0.6, -4.5)
const LOWER_GRIP := Vector2(0.6, 0.5)
const EXTENSION_REFERENCE := 23.0
const MAX_CANDIDATES := 24
const CONTACT_DEPTH := 10
const MAX_SHIFT := 14.0
const COLS := 15
static var _source_pixels: Dictionary = {}


static func solve(contact_pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Rect2,
		feet: Vector2, resolver: Callable, observer: RefCounted = null) -> Dictionary:
	if feet.x >= cell.position.x and feet.x < cell.end.x and observer != null:
		var tucked := _solve(contact_pose, head, geometry, cell, feet, resolver, observer, true)
		if tucked.has("witness"):
			return tucked
	return _solve(contact_pose, head, geometry, cell, feet, resolver, observer, false)


static func _solve(contact_pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Rect2,
		feet: Vector2, resolver: Callable, observer: RefCounted, tucked: bool) -> Dictionary:
	if not contact_pose.get("valid", false) or not geometry.get("valid", false) or not cell.has_area():
		return {}
	var definition: Dictionary = head.get("definition", {})
	var tool := _equipment(contact_pose, str(definition.get("source", "")))
	if tool.is_empty():
		return {}
	var source := _get_image(resolver, str(geometry.get("source", "")))
	var tool_source := _get_image(resolver, str(tool.path))
	var tip := _tip_local(tool, definition, tool_source)
	var points := _rock_edge_points(source, geometry.get("draw_rect", Rect2()), cell, feet)
	if points.is_empty() or not tip.is_finite():
		return {}

	var side := -1.0 if cell.get_center().x < feet.x else 1.0
	var aim_x := absf(cell.get_center().x - feet.x)
	var angle_hint := clampf(aim_x * 1.35, 0.0, 65.0)
	var angle_cost := lerpf(0.115, 0.028, clampf(aim_x / 32.0, 0.0, 1.0))
	var candidates: Array[Dictionary] = []
	var turns := [-45, -40, -35, -30, -25, -20, -10, 0, 10, 20] if tucked else [-10, 0, 10, 20, 30, 40, 50, 60, 70]
	var fringe := _get_image(resolver, BODY) if tucked else null
	for degrees: int in turns:
		var angle := deg_to_rad(degrees * side)
		var adjusted_tip: Vector2 = tip.rotated(angle) * float(tool.factor)
		var primary := LOWER_GRIP.rotated(angle) * float(tool.factor)
		var secondary := UPPER_GRIP.rotated(angle) * float(tool.factor)
		for point: Vector2 in points:
			var relative := (point - adjusted_tip).round() - feet.round()
			var desired := clampf(relative.x * 0.60, -MAX_SHIFT, MAX_SHIFT)
			var shift := 0 if tucked else _nearest_shift(desired)
			var lift := clampi(roundi((-relative.y - 31.0) * 0.36), 0, 4)
			if tucked and _behind_hair(fringe, point, feet.round(), lift):
				continue
			var shoulders := _shoulders(feet.round(), shift, lift)
			var grips := _assigned_grips(feet.round() + relative + primary,
				feet.round() + relative + secondary, relative.x)
			var reach := maxf(shoulders[0].distance_to(grips[0]), shoulders[1].distance_to(grips[1]))
			var score := reach + absf(degrees - angle_hint) * angle_cost + float(abs(shift)) * 0.055 \
				+ absf(point.y - clampf(feet.y - 42.0, cell.position.y, cell.end.y - 1.0)) * 0.02
			# A normal windup can bend the elbow. The reach penalty only ranks
			# alternatives once the established north silhouette starts to stretch.
			score += maxf(0.0, reach - EXTENSION_REFERENCE) * 0.85
			if tucked:
				score += absf(relative.x - side * 13.0) * 1.3
			_keep_candidate(candidates, {
				"origin": relative, "angle": angle, "shift": shift, "lift": lift,
				"tip": tip, "cell": cell, "reach": reach, "score": score, "tucked": tucked,
			}, 48 if tucked else MAX_CANDIDATES)

	for candidate: Dictionary in candidates:
		candidate["head"] = head
		if definition.is_empty() or observer == null:
			return candidate
		var probe := prepare(contact_pose, candidate, feet, 0.14, 0.14)
		var witness: Dictionary = observer.evaluate(
			probe, probe.get("contact_head", {}), geometry, feet.y, resolver)
		if witness.get("witness", false) and witness.kind != "vertex":
			if tucked:
				var full_head: Dictionary = probe.contact_head.duplicate(true)
				full_head.definition.head_region = definition.head_region
				var visible: Dictionary = observer.evaluate(probe, full_head, geometry, feet.y, resolver)
				if visible.get("visible_head_pixels", 0) < 14:
					continue
				candidate["visible_metal"] = visible.visible_head_pixels
			candidate["witness"] = witness.point
			return candidate
	# A valid but unsigned rectangular resource still receives the north stance.
	# Its impact feedback is resolved by the caller against its own surface policy.
	return candidates.front() if not candidates.is_empty() else {}


static func prepare(pose: Dictionary, solution: Dictionary, feet: Vector2, elapsed: float,
		contact_seconds: float) -> Dictionary:
	if not pose.get("valid", false) or solution.is_empty() or contact_seconds <= 0.0:
		return pose
	var start_tool := _equipment(pose)
	if start_tool.is_empty():
		return pose
	var weight := _swing_weight(elapsed, contact_seconds)
	if weight <= 0.015:
		return pose

	var tool := start_tool.duplicate()
	var goal: Vector2 = feet.round() + Vector2(solution.origin)
	var origin: Vector2 = Vector2(tool.origin).lerp(goal, weight).round()
	var angle := lerp_angle(float(tool.rotation), float(solution.angle), weight)
	var tucked: bool = solution.get("tucked", false)
	var contact_depth := -10 if tucked else CONTACT_DEPTH
	var depth: int = contact_depth if elapsed >= contact_seconds - 0.0001 else int(tool.depth)
	tool.origin = origin
	tool.rotation = angle
	tool.depth = depth
	var shift := _nearest_shift(float(solution.shift) * weight)
	var lift := roundi(float(solution.lift) * weight)
	var grip_bottom := origin + LOWER_GRIP.rotated(angle) * float(tool.factor)
	var grip_top := origin + UPPER_GRIP.rotated(angle) * float(tool.factor)
	var shoulders := _shoulders(feet.round(), shift, lift)
	var hands := _assigned_grips(grip_bottom, grip_top, origin.x - feet.x)
	var commands := _body_commands(feet.round(), shoulders, hands, shift, lift, tool, depth, tucked)

	var result := pose.duplicate()
	result.commands = commands
	result.working_edge = origin + Vector2(solution.tip).rotated(angle) * float(tool.factor)
	result.contact_bounds = solution.cell
	var original_head: Dictionary = pose.get("contact_head", solution.head)
	if not original_head.is_empty() and is_equal_approx(elapsed, contact_seconds):
		var projected_head := original_head.duplicate(true)
		projected_head.expected_depth = depth
		projected_head.definition.rotation = angle
		projected_head.definition.head_region = _tip_region(tool, projected_head.definition, solution)
		result.contact_head = projected_head
	return result


static func _body_commands(feet: Vector2, shoulders: Array[Vector2], hands: Array[Vector2],
		shift: int, lift: int, tool: Dictionary, depth: int, tucked: bool) -> Array[Dictionary]:
	var canvas := feet - BODY_PIVOT
	var commands: Array[Dictionary] = []
	if depth < 0:
		commands.append(tool)
	var left_is_near := Vector2(tool.origin).x < feet.x
	var far_index := 1 if left_is_near else 0
	var near_index := 1 - far_index
	_arm(commands, shoulders[far_index], hands[far_index], -1.0 if far_index == 0 else 1.0)
	var body_index := floori((float(shift) + MAX_SHIFT) * 0.5)
	commands.append(_part(BODY, Rect2(body_index * BODY_CELL, lift * BODY_CELL, BODY_CELL, BODY_CELL), canvas, 0))
	_arm(commands, shoulders[near_index], hands[near_index], -1.0 if near_index == 0 else 1.0)
	var head_offset := Vector2(roundf(float(shift) * 0.96), -lift).round()
	var head := _part(BODY, Rect2(BODY_CELL, 5 * BODY_CELL, BODY_CELL, BODY_CELL), canvas + head_offset, 0)
	if not tucked:
		commands.append(head)
	if depth >= 0:
		commands.append(tool)
	var palm := Rect2(2 * BODY_CELL, 5 * BODY_CELL, 5, 5)
	for hand: Vector2 in [hands[far_index], hands[near_index]]:
		var anchor := hand.round() - Vector2(2, 2)
		commands.append(_part(BODY, palm, anchor, -5 if tucked else 20))
	if tucked:
		commands.append(head)
	return commands


static func _behind_hair(image: Image, point: Vector2, feet: Vector2, lift: int) -> bool:
	if image == null:
		return false
	var local := (point - (feet - BODY_PIVOT + Vector2(0, -lift))).floor()
	var bounds := Rect2(0, 0, BODY_CELL, BODY_CELL)
	return bounds.has_point(local) and image.get_pixelv(Vector2i(local + Vector2(BODY_CELL, 5 * BODY_CELL))).a > 0.0


static func _shoulders(feet: Vector2, shift: int, lift: int) -> Array[Vector2]:
	var lean := Vector2(roundf(float(shift) * 0.94), -lift)
	var near_height := float(signi(shift))
	return [
		feet + BASE_SHOULDERS[0] + lean,
		feet + BASE_SHOULDERS[1] + lean + Vector2(0, -near_height),
	]


static func _assigned_grips(lower: Vector2, upper: Vector2, side: float) -> Array[Vector2]:
	var hands: Array[Vector2] = [lower, upper]
	if side < 0.0:
		hands.reverse()
	return hands


static func _arm(commands: Array[Dictionary], shoulder: Vector2, hand: Vector2, side: float) -> void:
	var stretch := hand - shoulder
	var tangent := stretch.normalized()
	var reach := stretch.length()
	var elbow := (shoulder.lerp(hand, 0.52) + tangent.orthogonal() * side \
		* clampf(7.2 - reach * 0.23, 1.0, 4.8)).round()
	commands.append(_sleeve_segment(shoulder, elbow, false))
	commands.append(_sleeve_segment(elbow, hand, true))


static func _sleeve_segment(from: Vector2, to: Vector2, forearm: bool) -> Dictionary:
	var delta := to - from
	var index := posmod(roundi(delta.angle() / TAU * 32.0), 32)
	var length := clampi(roundi(delta.length()), 2, 15)
	var row := (int(forearm) * 14 + length - 2) * 2 + (index >> 4)
	var region := Rect2((index % 16) * SLEEVE_CELL, row * SLEEVE_CELL, SLEEVE_CELL, SLEEVE_CELL)
	return _part(SLEEVES, region, from.round() - SLEEVE_ORIGIN, 0)


static func _part(path: String, region: Rect2, at: Vector2, depth: int) -> Dictionary:
	return {"kind": "body", "path": path, "source": region,
		"destination": Rect2(at, region.size), "depth": depth}


static func _swing_weight(elapsed: float, contact: float) -> float:
	var windup := contact * 0.43
	if elapsed <= contact + 0.012:
		return smoothstep(windup, contact, elapsed)
	return 1.0 - smoothstep(contact + 0.012, 0.385, elapsed)


static func _nearest_shift(shift: float) -> int:
	var column := clampi(roundi((shift + MAX_SHIFT) * 0.5), 0, COLS - 1)
	return column * 2 - roundi(MAX_SHIFT)


static func _equipment(pose: Dictionary, path: String = "") -> Dictionary:
	for command: Dictionary in pose.get("commands", []):
		if command.kind == "equipment" and (path.is_empty() or command.path == path):
			return command
	return {}


static func _get_image(resolver: Callable, path: String) -> Image:
	if path.is_empty():
		return null
	if _source_pixels.has(path):
		return _source_pixels[path]
	var image: Image
	if FileAccess.file_exists(path):
		var raw := Image.new()
		if raw.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) == OK:
			image = raw
	if image == null:
		var texture: Variant = resolver.call(path)
		if texture is Texture2D:
			image = texture.get_image()
	if image != null:
		if _source_pixels.size() >= 32:
			_source_pixels.clear()
		_source_pixels[path] = image
	return image


static func _tip_local(tool: Dictionary, definition: Dictionary, source: Image) -> Vector2:
	var from: Rect2 = tool.source
	var destination: Rect2 = tool.destination
	var region: Rect2 = definition.get("head_region", Rect2(from.position + Vector2(19, 35), Vector2(8, 15)))
	var ink: Array = definition.get("metal_rgba32", [])
	if source == null:
		return destination.position + Vector2(21.5, 41.5)
	for y: int in range(int(region.position.y), int(region.end.y)):
		for x: int in range(int(region.position.x), int(region.end.x)):
			var pixel := source.get_pixel(x, y)
			if pixel.a <= 0.0 or (not ink.is_empty() and int(pixel.to_rgba32()) not in ink):
				continue
			return destination.position + (Vector2(x + 0.5, y + 0.5) - from.position) \
				* destination.size / from.size
	return Vector2.INF


static func _tip_region(tool: Dictionary, definition: Dictionary, solution: Dictionary) -> Rect2:
	var destination: Rect2 = tool.destination
	var source: Rect2 = tool.source
	var pixel := source.position + (Vector2(solution.tip) - destination.position) * source.size / destination.size
	var region: Rect2 = definition.head_region
	return region.intersection(Rect2(pixel.floor() - Vector2(2, 0), Vector2(6, 6)))


static func _rock_edge_points(image: Image, display: Rect2, cell: Rect2, feet: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var bounds := display.intersection(cell)
	if image == null or not bounds.has_area():
		return points
	var from_left := feet.x < bounds.get_center().x
	var scale := Vector2(image.get_size()) / display.size
	for y: int in range(ceili(bounds.position.y), floori(bounds.end.y)):
		var samples := 0
		for offset: int in range(floori(bounds.size.x)):
			var x := ceili(bounds.position.x) + offset if from_left else ceili(bounds.end.x) - 1 - offset
			var point := Vector2(x + 0.5, y + 0.5)
			var pixel := Vector2i(((point - display.position) * scale).floor())
			if image.get_pixelv(pixel).a <= 0.0:
				continue
			points.append(point)
			samples += 1
			if samples == 3:
				break
	return points


static func _keep_candidate(candidates: Array[Dictionary], candidate: Dictionary, limit: int) -> void:
	if candidates.size() == limit and candidate.score >= candidates.back().score:
		return
	for saved: Dictionary in candidates:
		if candidate.origin == saved.origin and candidate.angle == saved.angle:
			return
	var index := candidates.bsearch_custom(candidate,
		func(a: Dictionary, b: Dictionary) -> bool: return a.score < b.score)
	candidates.insert(index, candidate)
	if candidates.size() > limit:
		candidates.pop_back()
