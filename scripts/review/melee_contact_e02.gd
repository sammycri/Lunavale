extends RefCounted
## Experimental authored combat geometry. No texture/alpha, target search or mutation.
## E/starter + slime only; unsupported profiles fail explicitly.
const PROFILE_ID := "starter.E.impact02"
const REVISION := 2
const A := Vector2(17.0, -18.0)
const B := Vector2(33.0, -6.0)
const RADIUS := 3.0
const SLIME_BODY := Rect2(-10.0, -18.0, 20.0, 16.0)

static func capture(view: String, tier: int) -> Dictionary:
	if view != "right" or tier != 0: return {}
	return {"id": PROFILE_ID, "revision": REVISION, "view": view, "tier": tier}

static func valid_profile(profile: Dictionary) -> bool:
	return profile.size() == 4 and profile.get("id") == PROFILE_ID and profile.get("revision") == REVISION and profile.get("view") == "right" and profile.get("tier") == 0

static func body(kind: String, feet: Vector2) -> Dictionary:
	if not feet.is_finite(): return {"valid": false, "reason": "nonfinite_enemy"}
	if kind != "slime": return {"valid": false, "reason": "unsupported_body:" + kind}
	return {"valid": true, "rect": Rect2(feet + SLIME_BODY.position, SLIME_BODY.size)}

static func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	if not valid_profile(profile): return {"valid": false, "hit": false, "reason": "unsupported_profile"}
	if not origin.is_finite(): return {"valid": false, "hit": false, "reason": "nonfinite_origin"}
	var target := body(kind, feet)
	if not target.valid: return {"valid": false, "hit": false, "reason": target.reason}
	# The public attack axes and enemy body are the authoritative F32 geometry.
	# Use that same world frame in the predicate and its witness; a separately
	# rounded relative frame can put the witness outside the reported body.
	var axis_a: Vector2 = origin + A
	var axis_b: Vector2 = origin + B
	var closest := segment_rectangle(axis_a, axis_b, target.rect)
	var accepted: bool = float(closest.distance_squared) <= RADIUS * RADIUS
	return {"valid": true, "hit": accepted, "reason": "intersection" if accepted else "outside_volume", "profile": PROFILE_ID, "revision": REVISION, "axis_a": axis_a, "axis_b": axis_b, "radius": RADIUS, "body": target.rect, "distance_squared": closest.distance_squared, "axis_point": Vector2(closest.axis), "body_point": Vector2(closest.target), "impact_point": Vector2(closest.target) if accepted else Vector2.INF}

static func closed_contains(rect: Rect2, point: Vector2) -> bool:
	return point.x >= rect.position.x and point.y >= rect.position.y and point.x <= rect.end.x and point.y <= rect.end.y

static func closest_on_segment(point: Vector2, start: Vector2, finish: Vector2) -> Vector2:
	var delta := finish - start
	var length_squared := delta.length_squared()
	if length_squared == 0.0: return start
	return start + delta * clampf((point - start).dot(delta) / length_squared, 0.0, 1.0)

static func segment_rectangle(start: Vector2, finish: Vector2, rect: Rect2) -> Dictionary:
	# Closed slab intersection covers interior, tangency, degenerate axes and
	# parallel edges without a permissive epsilon or a grown rectangle.
	var delta := finish - start
	var enter := 0.0
	var leave := 1.0
	var intersects := true
	for axis: int in range(2):
		if delta[axis] == 0.0:
			if start[axis] < rect.position[axis] or start[axis] > rect.end[axis]: intersects = false
		else:
			var t0: float = (rect.position[axis] - start[axis]) / delta[axis]
			var t1: float = (rect.end[axis] - start[axis]) / delta[axis]
			enter = maxf(enter, minf(t0, t1))
			leave = minf(leave, maxf(t0, t1))
	if intersects and enter <= leave:
		var point := start + delta * enter
		# Clamp only representational rounding of the intersection point; it does
		# not participate in acceptance, which came from the closed slab interval.
		point = point.clamp(rect.position, rect.end)
		return {"distance_squared": 0.0, "axis": point, "target": point}
	var best := {"distance_squared": INF, "axis": Vector2.INF, "target": Vector2.INF}
	for endpoint: Vector2 in [start, finish]:
		var target := endpoint.clamp(rect.position, rect.end)
		var distance := endpoint.distance_squared_to(target)
		if distance < float(best.distance_squared): best = {"distance_squared": distance, "axis": endpoint, "target": target}
	for corner: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		var nearest := closest_on_segment(corner, start, finish)
		var distance := nearest.distance_squared_to(corner)
		if distance < float(best.distance_squared): best = {"distance_squared": distance, "axis": nearest, "target": corner}
	return best
