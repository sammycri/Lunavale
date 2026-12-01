extends RefCounted
## South-facing reach for the signed pickaxe atlases. The target freezes once
## per stroke. The feet and every equipment texture retain native scale.

const TUNIC := preload("res://assets/art/action_v6/net_south_cycle01/rig_cycle01/torso.png")
const BODY := "res://assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/export01/body_atlas.png"
const BODY_ATLAS := preload(BODY)
const BRIDGE_BODY := preload("res://assets/art/action_v6/mining_frame_family_candidate01/south_bridge/bridge_body01.png")
const FEET := preload("res://assets/art/action_v6/net_south_cycle01/rig_cycle01/body_base.png")
const PALMS := "res://assets/art/action_v6/mining_reach_pilot01/body/down/cycle_manual03_01/export01/hands_atlas.png"
const ATLAS_ORIGIN := Vector2(-48, -67)
const ATLAS_SIZE := Vector2i(96, 104)
const PIVOT := Vector2(0, -8)
const CONTACT_ANGLES := [0, -12, 12, -24, 24, -36, 36, -48, 48, -60, 60, -72, 72, -84, 84]
const CONTACT_OFFSETS := [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const HANDS := {
	150: [Vector2(22.6, 17.0), Vector2(33.7, 15.1)],
	164: [Vector2(26.5, 35.0), Vector2(33.5, 38.6)],
	190: [Vector2(27.7, 61.1), Vector2(32.82, 66.91)],
	230: [Vector2(27.7, 55.1), Vector2(32.82, 60.91)],
}
const PALM_ART := [Rect2(153, 58, 5, 6), Rect2(158, 64, 5, 6)]
const BOOTS := [Rect2(22, 46, 9, 14), Rect2(31, 46, 9, 14)]
# Meet the ground by sliding both palms towards the butt of the real handle.
# The lower grip still leaves two native pixels of wood beyond the fist.
const REACH_GRIPS := [Vector2(0.3, 0.2), Vector2(0.3, -5.1)]
const OUTLINE := Color("18191a")
const CLOTH := Color("254b48")
const FOLD := Color("386761")
const LINEN := Color("d1ab72")
const CUFF := Color("795234")
const PANTS := Color("5f4932")
static var _tunic_image: Image
static var _body_image: Image
static var _bridge_image: Image
static var _feet_image: Image


static func solve(pose: Dictionary, head: Dictionary, geometry: Dictionary, bounds: Rect2,
		feet: Vector2, resolver: Callable, observer: RefCounted = null) -> Dictionary:
	if not pose.get("valid", false) or head.is_empty() or not geometry.get("valid", false):
		return {}
	var parts := _parts(pose)
	if parts.size() != 3:
		return {}
	var untouched := pose.duplicate()
	untouched.contact_bounds = bounds
	if observer != null:
		var original: Dictionary = observer.evaluate(untouched, head, geometry, feet.y, resolver)
		if original.get("kind", "") in ["overlap", "edge"]:
			return {"witness": original, "bounds": bounds}
	var targets := _surface_points(geometry, bounds, feet, resolver, observer)
	if targets.is_empty():
		return {}
	var tool: Dictionary = parts.tool
	var edge: Vector2 = Vector2(pose.working_edge) - Vector2(tool.origin)
	var reservation: Rect2 = geometry.get("reservation_world",bounds)
	var options: Array[Dictionary] = []
	var visited := {}
	for turn: int in CONTACT_ANGLES:
		var angle := deg_to_rad(turn)
		var tip := edge.rotated(angle)
		var grips := [
			(REACH_GRIPS[0] * float(tool.factor)).rotated(float(tool.rotation) + angle),
			(REACH_GRIPS[1] * float(tool.factor)).rotated(float(tool.rotation) + angle),
		]
		for target: Vector2 in targets:
			for delta: Vector2 in CONTACT_OFFSETS:
				var origin := (target + delta - tip).round()
				var identity := Vector3i(int(origin.x), int(origin.y), turn)
				if visited.has(identity) or not bounds.has_point(origin + tip):
					continue
				visited[identity] = true
				var palms := [origin + grips[0], origin + grips[1]]
				var stance := _brace(bounds.get_center() - feet, palms, feet, reservation)
				var posture := _posture(feet, palms, 190, 1.0, stance)
				var reach := _span(posture.shoulders, palms)
				var shift := origin - Vector2(tool.origin)
				var score := reach * 1.35 + shift.length() * 0.44 + absf(turn) * 0.067
				options.append({"shift":shift, "angle":angle, "bounds":bounds,
					"score":score, "reach":reach, "stance":stance})
	options.sort_custom(func(left: Dictionary, right: Dictionary) -> bool: return left.score < right.score)
	for index in mini(options.size(), 40):
		var option := options[index]
		# Exact signed witness determines the world effect at the impact frame.
		var adjusted := _retarget(pose, option, 1.0)
		var authority := head.duplicate(true)
		authority.definition.rotation = float(tool.rotation) + float(option.angle)
		adjusted.contact_head = authority
		var witness: Dictionary = observer.evaluate(adjusted, authority, geometry, feet.y, resolver) if observer != null else {}
		if observer == null or witness.get("kind", "") in ["overlap", "edge"]:
			option.witness = witness
			option.head = authority
			option.rasters = {}
			option.athletic = _athletic_stance(option,feet)
			return option
	return {}


static func prepare(pose: Dictionary, solution: Dictionary, feet: Vector2, elapsed: float,
		contact: float) -> Dictionary:
	if solution.is_empty():
		return pose
	var result := pose.duplicate()
	result.contact_bounds = solution.bounds
	if not solution.has("shift"):
		return result
	var athletic: Dictionary = solution.athletic
	var load_step := snappedf(smoothstep(0.065, 0.169, elapsed),1.0 / 24.0)
	if int(pose.start_ms) < 164:
		return _load_pose(result, solution, athletic, feet, load_step)
	if not HANDS.has(int(pose.start_ms)):
		return result
	var weight := snappedf(_envelope(elapsed, contact), 1.0 / 24.0)
	if weight <= 0.0:
		return result
	var parts := _parts(pose)
	if parts.size() != 3:
		return result
	var recovery := 1.0 - weight if int(pose.start_ms) >= 230 else 0.0
	var pull := Vector2(signf(Vector2(solution.shift).x) * -2.5, -9.0) * sin(PI * recovery)
	result = _retarget(pose, solution, weight, pull)
	if int(pose.start_ms) == 190 and is_equal_approx(weight, 1.0):
		result.contact_head = solution.head
	var placements: Array = result.palms
	var posture := _posture(feet, placements, int(pose.start_ms), weight, solution.stance)
	if not athletic.is_empty():
		_athletic_posture(posture, athletic, weight, elapsed, contact)
	var body: Dictionary = parts.body
	var step: Vector2 = posture.step
	var key := Vector4i(int(pose.start_ms), roundi(weight * 24.0), int(step.x), int(step.y))
	var rasters: Dictionary = solution.rasters
	if not rasters.has(key):
		var source := _source_body(body.path)
		var body_raster := _body_raster(feet, posture)
		var arms_raster := _arms_raster(feet, posture.shoulders, placements)
		if not athletic.is_empty():
			_draw_neck(arms_raster, feet, posture)
		_draw_head(arms_raster, source, body.source, feet, posture, int(pose.start_ms))
		var raster_origin := feet.round() + ATLAS_ORIGIN
		rasters[key] = [_layer(raster_origin, body_raster, 0), _layer(raster_origin, arms_raster, 5)]
	var art: Array = rasters[key]
	var layers: Array[Dictionary] = []
	for command: Dictionary in result.commands:
		if command.kind == "body" and command.depth == 0:
			layers.append(art[0])
		else:
			layers.append(command)
	layers.append(art[1])
	layers.sort_custom(func(left: Dictionary, right: Dictionary) -> bool: return left.depth < right.depth)
	result.commands = layers
	result.shoulders = posture.shoulders
	result.step = posture.step
	result.lead_foot = posture.lead_foot
	return result


static func _athletic_stance(solution: Dictionary, feet: Vector2) -> Dictionary:
	var heading: Vector2 = Rect2(solution.bounds).get_center() - feet
	var stance: Dictionary = solution.stance
	if absf(heading.x) < 30.0 or Vector2(stance.advance).length() < 6.0:
		return {}
	var side := signf(heading.x)
	var advance := Vector2(-side * 3.0, 12.5)
	var lead_sole := feet + Vector2(-side * 5.0,-1.0)
	var border := Rect2(stance.reservation).grow(2.0)
	var safe := 0.0
	for tick in range(1,13):
		var fraction := float(tick) / 12.0
		if border.has_point(lead_sole + advance * fraction):
			break
		safe = fraction
	return {"advance":advance*safe,"lead_foot":0 if side > 0.0 else 1,"side":side}


static func _load_pose(pose: Dictionary, solution: Dictionary, athletic: Dictionary, feet: Vector2,
		progress: float) -> Dictionary:
	if athletic.is_empty() or progress <= 0.0:
		return pose
	var parts := _parts(pose)
	if parts.size() != 3:
		return pose
	var ray := Vector2(athletic.advance) * 0.58
	var step := (ray * progress - Vector2(0.0,sin(progress * PI) * 2.0)).round()
	if step == Vector2.ZERO:
		return pose
	var key := Vector2i(int(pose.start_ms), -roundi(progress * 24.0))
	var cache: Dictionary = solution.rasters
	if not cache.has(key):
		var body: Dictionary = parts.body
		var source := _source_body(body.path)
		var native: Rect2 = body.source
		var destination: Rect2 = body.destination
		var scale := destination.size / native.size
		var cut := Rect2(native.position,Vector2(native.size.x,46.0))
		var target := Image.create_empty(ATLAS_SIZE.x,ATLAS_SIZE.y,false,Image.FORMAT_RGBA8)
		var origin := feet.round() + ATLAS_ORIGIN
		var sole := feet - origin
		var pelvis := sole + Vector2(0.0,-10.0) + step * Vector2(0.13,0.25)
		_draw_legs(target,sole,pelvis,{"step":step,"lead_foot":athletic.lead_foot})
		_blit(target,source,cut,destination.position-origin,scale,0.0)
		cache[key] = _layer(origin,target,0)
	var commands: Array[Dictionary] = []
	for command: Dictionary in pose.commands:
		commands.append(cache[key] if command == parts.body else command)
	pose.commands = commands
	return pose


static func _athletic_posture(posture: Dictionary, athletic: Dictionary,
		weight: float, elapsed: float, contact: float) -> void:
	var projection := smoothstep(0.08,0.83,weight)
	var extension := projection
	if elapsed < contact:
		extension = lerpf(0.58,1.0,smoothstep(0.164,contact,elapsed))
	else:
		extension = 1.0 - smoothstep(contact + 0.038,0.354,elapsed)
	var side: float = athletic.side
	var step := (Vector2(athletic.advance) * extension -
		Vector2(0.0,sin(extension * PI) * 2.0)).round()
	posture.step = step
	posture.lead_foot = athletic.lead_foot
	posture.athletic = true
	var chest: Vector2 = posture.chest
	var pivot: Vector2 = posture.pivot
	# Keep the knees forward with the lead foot and the shoulder mount over
	# the supporting knee. Height comes from the neck instead of a stretched sleeve.
	var pelvis := Vector2(minf(absf(chest.x) * 0.31,5.0) * side,chest.y + 7.0)
	posture.pivot = pivot.lerp(pelvis,projection)
	posture.chest = chest + Vector2(-side * 1.1,-3.8) * projection
	posture.head = Vector2(posture.head) + Vector2(-side * 2.0,-4.5) * projection


static func _draw_neck(target: Image, feet: Vector2, posture: Dictionary) -> void:
	var origin := feet.round() + ATLAS_ORIGIN
	var head := feet + Vector2(posture.head) - origin
	var chest := feet + Vector2(posture.chest) - origin
	var nape := head + Vector2(0.0,3.0)
	_stroke(target,nape,chest,2.9,OUTLINE)
	_stroke(target,nape,chest,1.65,CLOTH)



static func _parts(pose: Dictionary) -> Dictionary:
	var parts := {}
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and (not parts.has("tool") or command.depth > parts.tool.depth):
			parts.tool = command
		elif command.kind == "body" and command.depth == 0:
			parts.body = command
		elif command.kind == "body" and command.depth == 20:
			parts.palms = command
	return parts


static func _palms(layer: Dictionary, start_ms: int) -> Array[Vector2]:
	var native: Array = HANDS[start_ms]
	var destination: Rect2 = layer.destination
	var scale := destination.size / Rect2(layer.source).size
	return [destination.position + Vector2(native[0]) * scale, destination.position + Vector2(native[1]) * scale]


static func _retarget(pose: Dictionary, solution: Dictionary, weight: float, pull: Vector2 = Vector2.ZERO) -> Dictionary:
	var parts := _parts(pose)
	var tool: Dictionary = parts.tool
	var origin: Vector2 = tool.origin
	var changed := (origin + Vector2(solution.shift) * weight + pull).round()
	var angle := float(solution.angle) * weight
	var hands := _palms(parts.palms, int(pose.start_ms))
	var scale: Vector2 = Rect2(parts.palms.destination).size / Rect2(parts.palms.source).size
	var ordered: Array[Dictionary] = []
	for index in hands.size():
		var butt_grip := (Vector2(REACH_GRIPS[index]) * float(tool.factor)).rotated(float(tool.rotation))
		var center := changed + (hands[index] - origin).lerp(butt_grip, weight).rotated(angle)
		hands[index] = center
		var crop: Rect2 = PALM_ART[index]
		var anchor := Vector2(2.7, 3.10) if index == 0 else Vector2(2.82, 2.91)
		ordered.append({
			"kind":"body", "path":PALMS, "depth":20, "source":crop,
			"destination":Rect2(center - anchor * scale, crop.size * scale),
		})
	var commands: Array[Dictionary] = []
	for original: Dictionary in pose.commands:
		if original.kind == "equipment":
			var gear := original.duplicate()
			gear.origin = (changed + (Vector2(original.origin) - origin).rotated(angle)).round()
			gear.rotation += angle
			commands.append(gear)
		elif original.depth == 20:
			commands.append_array(ordered)
		else:
			commands.append(original)
	var result := pose.duplicate()
	result.commands = commands
	result.working_edge = changed + (Vector2(pose.working_edge) - origin).rotated(angle)
	result.contact_bounds = solution.bounds
	result.palms = hands
	return result


static func _surface_points(geometry: Dictionary, bounds: Rect2, feet: Vector2,
		resolver: Callable, observer: RefCounted) -> Array[Vector2]:
	var texture: Texture2D = resolver.call(geometry.source)
	var points: Array[Vector2] = []
	if texture == null:
		return points
	var image := texture.get_image()
	var draw: Rect2 = geometry.draw_rect
	var area := draw.intersection(bounds)
	if image == null or not area.has_area():
		return points
	var definition: Dictionary = observer._surfaces.get(geometry.source, {}) if observer != null else {}
	var exclusions: Array = definition.get("excluded_native_rects", [])
	var factor := Vector2(image.get_size()) / draw.size
	for y in range(ceili(area.position.y), floori(area.end.y)):
		for x in range(ceili(area.position.x), floori(area.end.x)):
			var point := Vector2(x + 0.5, y + 0.5)
			var native := ((point - draw.position) * factor).floor()
			if image.get_pixelv(Vector2i(native)).a < 0.9:
				continue
			if not exclusions.any(func(excluded: Rect2) -> bool: return excluded.has_point(native + Vector2(0.5, 0.5))):
				points.append(point)
	var nearer := feet + Vector2(0, 12)
	points.sort_custom(func(left: Vector2, right: Vector2) -> bool:
		return left.distance_squared_to(nearer) < right.distance_squared_to(nearer))
	if points.size() > 28:
		points.resize(28)
	return points


static func _envelope(elapsed: float, contact: float) -> float:
	if elapsed < contact:
		return smoothstep(contact * 0.60, contact, elapsed)
	return 1.0 - smoothstep(contact + 0.024, 0.365, elapsed)


static func _brace(heading: Vector2, hands: Array, feet: Vector2, reservation: Rect2) -> Dictionary:
	var center := (Vector2(hands[0]) + Vector2(hands[1])) * 0.5 - feet
	var strength := smoothstep(9.0, 31.0, center.length())
	var lead_foot := 0 if heading.x < -4.0 else 1
	var advance := Vector2(heading.normalized().x * 6.5, 8.0) * strength
	var lead_sole := feet + Vector2(-5.0 if lead_foot == 0 else 5.0, -1.0)
	var safe := 1.0
	var border := reservation.grow(2.0)
	if border.has_point(lead_sole + advance):
		safe = 0.0
		for sample in range(1,9):
			var fraction := float(sample) / 8.0
			if border.has_point(lead_sole + advance * fraction):
				break
			safe = fraction
	return {"lead_foot":lead_foot, "advance":advance * safe, "reservation":reservation}


static func _posture(feet: Vector2, hands: Array, key: int, weight: float, stance: Dictionary) -> Dictionary:
	var palm_center := (Vector2(hands[0]) + Vector2(hands[1])) * 0.5 - feet
	# The rear sole never moves. The support step lands before impact, lets
	# the chest follow the pick and returns only after the hit has settled.
	var advance := smoothstep(0.07, 0.93, weight)
	var lift := -sin(advance * PI) * 3.0 if Vector2(stance.advance).length_squared() > 4.0 else 0.0
	var step := (Vector2(stance.advance) * advance + Vector2(0.0,lift)).round()
	var reach := Vector2(palm_center.x, maxf(0.0,palm_center.y)).length()
	var fold := smoothstep(7.0, 27.0, reach) * smoothstep(0.0, 0.42, weight)
	var lead := clampf(palm_center.x * 0.35, -11.5, 11.5)
	var pivot := PIVOT.lerp(Vector2(step.x * 0.44, -5.0 + step.y * 0.4), fold)
	var chest := Vector2(0.0, -21.0).lerp(
		Vector2(lead + step.x * 0.38, clampf(palm_center.y * 0.8 - 15.0, -9.0, 9.0) + step.y * 0.29), fold)
	var roll := clampf(palm_center.x * 0.017, -0.40, 0.40) * fold
	var shoulders: Array[Vector2] = [
		feet + chest + Vector2(-6.5, 0.0).rotated(roll),
		feet + chest + Vector2(6.5, 0.0).rotated(roll),
	]
	var neck := Vector2(0.0, -10.0 if key == 190 else -11.5)
	var head_follow := neck.lerp(Vector2(lead * 0.18, -13.0), fold)
	return {"pivot":pivot, "chest":chest, "shoulders":shoulders, "head":chest + head_follow,
		"step":step, "lead_foot":stance.lead_foot}


static func _span(shoulders: Array, hands: Array) -> float:
	var left: Vector2 = hands[0] if hands[0].x < hands[1].x else hands[1]
	var right: Vector2 = hands[1] if hands[0].x < hands[1].x else hands[0]
	return maxf(Vector2(shoulders[0]).distance_to(left), Vector2(shoulders[1]).distance_to(right))


static func _body_raster(feet: Vector2, posture: Dictionary) -> Image:
	var target := Image.create_empty(ATLAS_SIZE.x, ATLAS_SIZE.y, false, Image.FORMAT_RGBA8)
	var world_origin := feet.round() + ATLAS_ORIGIN
	var pivot: Vector2 = feet + Vector2(posture.pivot) - world_origin
	var chest: Vector2 = feet + Vector2(posture.chest) - world_origin
	_draw_legs(target, feet - world_origin, pivot, posture)
	var cloth := Rect2(151, 27, 19, 19)
	var torso_axis := chest.direction_to(pivot)
	var torso_angle := torso_axis.angle() - PI * 0.5
	var across := Vector2.RIGHT.rotated(torso_angle)
	var torso := PackedVector2Array([
		chest - across * 5.5 - torso_axis * 2.0,
		chest + across * 5.5 - torso_axis * 2.0,
		chest + across * 8.0 + torso_axis * 2.0,
		pivot + across * 5.0,
		pivot - across * 5.0,
		chest - across * 8.0 + torso_axis * 2.0,
	])
	_fill_tunic(target,torso,chest,pivot)
	var taper := clampf(chest.distance_to(pivot) / 17.0, 0.35, 1.0)
	if _tunic_image == null:
		_tunic_image = TUNIC.get_image()
	_blit(target, _tunic_image, cloth, chest + Vector2(-7, -2).rotated(torso_angle),
		Vector2(0.76, taper), torso_angle)
	var collar := chest + torso_axis
	_stroke(target, collar - across * 2.0, collar + across * 2.0, 0.65, LINEN)
	return target


static func _draw_legs(target: Image, foot_origin: Vector2, pelvis: Vector2, posture: Dictionary) -> void:
	if _feet_image == null:
		_feet_image = FEET.get_image()
	for index in [1 - int(posture.lead_foot), int(posture.lead_foot)]:
		var side := -1.0 if index == 0 else 1.0
		var step: Vector2 = posture.step if index == posture.lead_foot else Vector2.ZERO
		var ankle := foot_origin + Vector2(5.0 * side, -3.0) + step
		var hip := pelvis + Vector2(side * 4.0, 0.0)
		var knee := hip.lerp(ankle, 0.58) + Vector2(side * 2.0, -2.0)
		if posture.get("athletic",false) and index == posture.lead_foot:
			knee += Vector2(side * 1.5,1.0)
		_stroke(target, hip, knee, 3.5, OUTLINE)
		_stroke(target, knee, ankle, 3.0, OUTLINE)
		_stroke(target, hip, knee, 2.2, PANTS)
		_stroke(target, knee, ankle, 1.7, CUFF)
		_blit(target, _feet_image, BOOTS[index], ankle + Vector2(-3.6, -9.0), Vector2.ONE * 0.84, 0.0)


static func _draw_head(target: Image, source: Image, frame: Rect2, feet: Vector2, posture: Dictionary, key: int) -> void:
	var world_origin := feet.round() + ATLAS_ORIGIN
	var head_y := 21 if key == 190 else (12 if key == 230 else (10 if key == 164 else 5))
	var head := Rect2(frame.position + Vector2(17, head_y), Vector2(30, 22))
	var head_center := feet + Vector2(posture.head) - world_origin
	_blit(target, source, head, head_center - Vector2(12.7, 11.0), Vector2.ONE * 0.844, 0.0)


static func _source_body(path: String) -> Image:
	if path == BRIDGE_BODY.resource_path:
		if _bridge_image == null:
			_bridge_image = BRIDGE_BODY.get_image()
		return _bridge_image
	if _body_image == null:
		_body_image = BODY_ATLAS.get_image()
	return _body_image


static func _arms_raster(feet: Vector2, shoulders: Array, hands: Array) -> Image:
	var target := Image.create_empty(ATLAS_SIZE.x, ATLAS_SIZE.y, false, Image.FORMAT_RGBA8)
	var origin := feet.round() + ATLAS_ORIGIN
	var sorted := hands.duplicate()
	sorted.sort_custom(func(left: Vector2, right: Vector2) -> bool: return left.x < right.x)
	for index in [1, 0]:
		var start: Vector2 = shoulders[index] - origin
		var wrist: Vector2 = sorted[index] - origin
		var direction := -1.0 if index == 0 else 1.0
		var forearm := wrist - start
		var bend := clampf(sqrt(maxf(0.0, 13.5 * 13.5 - forearm.length_squared() * 0.25)), 0.0, 5.0)
		var normal := forearm.normalized().orthogonal()
		if normal.x * direction < 0.0:
			normal *= -1.0
		var elbow := start.lerp(wrist, 0.49) + normal * bend
		var cuff := wrist.move_toward(elbow, 1.6)
		_stroke(target, start, elbow, 3.0, OUTLINE)
		_stroke(target, elbow, cuff, 2.5, OUTLINE)
		_stroke(target, start, elbow, 2.0, CLOTH)
		_stroke(target, elbow, cuff, 1.6, FOLD)
		_stroke(target, cuff.move_toward(elbow, 2.0), cuff, 1.1, CUFF)
	return target


static func _stroke(image: Image, start: Vector2, finish: Vector2, radius: float, color: Color) -> void:
	var span := Rect2(start.min(finish), (start - finish).abs()).grow(radius)
	for y in range(maxi(0, floori(span.position.y)), mini(image.get_height(), ceili(span.end.y))):
		for x in range(maxi(0, floori(span.position.x)), mini(image.get_width(), ceili(span.end.x))):
			var center := Vector2(x + 0.5, y + 0.5)
			if Geometry2D.get_closest_point_to_segment(center, start, finish).distance_squared_to(center) <= radius * radius:
				image.set_pixel(x, y, color)


static func _fill_tunic(target: Image, outline: PackedVector2Array, chest: Vector2, pivot: Vector2) -> void:
	var area := Rect2(chest.min(pivot),(chest - pivot).abs()).grow(9.0)
	for y in range(maxi(0,floori(area.position.y)),mini(target.get_height(),ceili(area.end.y))):
		for x in range(maxi(0,floori(area.position.x)),mini(target.get_width(),ceili(area.end.x))):
			var point := Vector2(x + 0.5, y + 0.5)
			if Geometry2D.is_point_in_polygon(point,outline):
				target.set_pixel(x,y,OUTLINE)


static func _blit(target: Image, source: Image, region: Rect2, origin: Vector2,
		scale: Vector2, angle: float) -> void:
	var right := Vector2(region.size.x * scale.x, 0.0).rotated(angle)
	var down := Vector2(0.0, region.size.y * scale.y).rotated(angle)
	var top_left := origin.min(origin + right).min(origin + down).min(origin + right + down)
	var bottom_right := origin.max(origin + right).max(origin + down).max(origin + right + down)
	for y in range(maxi(0, floori(top_left.y)), mini(target.get_height(), ceili(bottom_right.y))):
		for x in range(maxi(0, floori(top_left.x)), mini(target.get_width(), ceili(bottom_right.x))):
			var local := (Vector2(x + 0.5, y + 0.5) - origin).rotated(-angle) / scale
			if local.x < 0.0 or local.y < 0.0 or local.x >= region.size.x or local.y >= region.size.y:
				continue
			var color := source.get_pixelv(Vector2i((region.position + local).floor()))
			if color.a > 0.0:
				target.set_pixel(x, y, color)


static func _layer(origin: Vector2, raster: Image, depth: int) -> Dictionary:
	return {
		"kind":"body", "depth":depth, "path":BODY,
		"source":Rect2(Vector2.ZERO, ATLAS_SIZE), "destination":Rect2(origin, ATLAS_SIZE),
		"texture":ImageTexture.create_from_image(raster),
	}
