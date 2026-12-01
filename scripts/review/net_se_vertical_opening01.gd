extends RefCounted
## Candidate SE contact derived from the signed inward rim of the 160ms source.
## No Game, sprite alpha, legacy reach, or tier-dependent scale.
const PIVOT := Vector2(32, 60)
const CENTER_NATIVE := Vector2(65, 69)
const POLYGON_NATIVE := [Vector2(57, 69), Vector2(59, 66), Vector2(64, 65), Vector2(70, 66),
	Vector2(73, 69), Vector2(71, 72), Vector2(66, 73), Vector2(60, 72)]
const SCALE := 47.0 / 56.0
const INSECT_RADIUS := 3.0
const DOMAIN_LIMIT := 4096.0

static func center_offset() -> Vector2:
	return (CENTER_NATIVE - PIVOT) * SCALE

static func _in_domain(point: Vector2) -> bool:
	return point.is_finite() and absf(point.x) <= DOMAIN_LIMIT and absf(point.y) <= DOMAIN_LIMIT

static func _cross(a: Vector2, b: Vector2, p: Vector2) -> float:
	return (float(b.x) - float(a.x)) * (float(p.y) - float(a.y)) - (float(b.y) - float(a.y)) * (float(p.x) - float(a.x))

static func _distance_to_edge_squared(a: Vector2, b: Vector2, p: Vector2) -> float:
	var dx := float(b.x) - float(a.x)
	var dy := float(b.y) - float(a.y)
	var px := float(p.x) - float(a.x)
	var py := float(p.y) - float(a.y)
	var t := clampf((px * dx + py * dy) / (dx * dx + dy * dy), 0.0, 1.0)
	var ex := px - t * dx
	var ey := py - t * dy
	return ex * ex + ey * ey

static func choose(actor: Vector2, candidates: Array[Dictionary]) -> Dictionary:
	if not _in_domain(actor): return {"valid": false, "reason": "invalid_actor"}
	var center := actor + center_offset()
	var opening: Array[Vector2] = []
	for vertex: Vector2 in POLYGON_NATIVE:
		opening.append(actor + (vertex - PIVOT) * SCALE)
	var seen: Dictionary = {}
	var closest := -1
	var best_distance := INF
	var best_opening_distance := INF
	for index: int in range(candidates.size()):
		var candidate := candidates[index]
		if not candidate.get("id") is String or candidate.id.is_empty() or candidate.id.length() > 200 or seen.has(candidate.id):
			return {"valid": false, "reason": "invalid_insect_id"}
		if not candidate.get("position") is Vector2 or not _in_domain(candidate.position) or not candidate.get("LOS") is bool or not candidate.get("removed") is bool:
			return {"valid": false, "reason": "invalid_insect_value"}
		seen[candidate.id] = true
		if candidate.removed or not candidate.LOS: continue
		var point: Vector2 = candidate.position
		var inside := true
		var edge_distance := INF
		for i: int in range(opening.size()):
			var a := opening[i]
			var b := opening[(i + 1) % opening.size()]
			if _cross(a, b, point) < 0: inside = false
			edge_distance = minf(edge_distance, _distance_to_edge_squared(a, b, point))
		var opening_distance := 0.0 if inside else edge_distance
		if opening_distance > INSECT_RADIUS * INSECT_RADIUS: continue
		var dx := float(point.x) - float(center.x)
		var dy := float(point.y) - float(center.y)
		var distance := dx * dx + dy * dy
		if distance < best_distance:
			closest = index
			best_distance = distance
			best_opening_distance = opening_distance
	return {"valid": true, "found": closest >= 0, "index": closest,
		"id": str(candidates[closest].id) if closest >= 0 else "", "center": center,
		"polygon": opening, "distance_squared": best_distance, "opening_distance_squared": best_opening_distance}
