extends RefCounted
## Private contacts for the eight signed inward rims.
const Southeast = preload("res://scripts/review/net_se_vertical_opening01.gd")
const CENTERS = {"right": Vector2(66, 58), "down": Vector2(34, 83), "down_right": Vector2(56, 84), "left": Vector2(-2, 58), "down_left": Vector2(8, 84), "up": Vector2(42, 18), "up_right": Vector2(62, 31), "up_left": Vector2(2, 31)}
const RIMS = {
	"right": [Vector2(58, 59), Vector2(60, 57), Vector2(65, 55), Vector2(71, 55),
		Vector2(74, 57), Vector2(72, 59), Vector2(67, 61), Vector2(61, 61)],
	"down": [Vector2(26, 83), Vector2(29, 80), Vector2(35, 79), Vector2(40, 80),
		Vector2(42, 83), Vector2(39, 86), Vector2(33, 87), Vector2(28, 86)],
	"down_right": [Vector2(48, 84), Vector2(50, 81), Vector2(55, 80), Vector2(61, 81), Vector2(64, 84), Vector2(62, 87), Vector2(57, 88), Vector2(51, 87)],
	"left": [Vector2(-10, 57), Vector2(-7, 55), Vector2(-1, 55), Vector2(4, 57), Vector2(6, 59), Vector2(3, 61), Vector2(-3, 61), Vector2(-8, 59)],
	"down_left": [Vector2(0, 84), Vector2(3, 81), Vector2(9, 80), Vector2(14, 81), Vector2(16, 84), Vector2(13, 87), Vector2(7, 88), Vector2(2, 87)],
	"up": [Vector2(34, 18), Vector2(36, 15), Vector2(41, 14), Vector2(47, 15), Vector2(50, 18), Vector2(48, 21), Vector2(43, 22), Vector2(37, 21)],
	"up_right": [Vector2(54, 31), Vector2(56, 28), Vector2(61, 27), Vector2(67, 28), Vector2(70, 31), Vector2(68, 34), Vector2(63, 35), Vector2(57, 34)],
	"up_left": [Vector2(-6, 31), Vector2(-3, 28), Vector2(3, 27), Vector2(8, 28), Vector2(10, 31), Vector2(7, 34), Vector2(1, 35), Vector2(-4, 34)],
}

static func _registration(view: String) -> Vector2:
	return Vector2(0, 2) if view == "up" else Vector2.ZERO

static func center_offset(view: String) -> Vector2:
	if not CENTERS.has(view): return Vector2.INF
	return (Vector2(CENTERS[view]) - Southeast.PIVOT + _registration(view)) * Southeast.SCALE

static func choose(view: String, actor: Vector2, candidates: Array[Dictionary]) -> Dictionary:
	if not CENTERS.has(view) or not Southeast._in_domain(actor): return {"valid": false, "reason": "invalid_view_or_actor"}
	var center := actor + center_offset(view)
	var rim: Array[Vector2] = []
	for vertex: Vector2 in RIMS[view]:
		rim.append(actor + (vertex - Southeast.PIVOT + _registration(view)) * Southeast.SCALE)
	var seen: Dictionary = {}
	var selected := -1
	var best_distance := INF
	var best_opening_distance := INF
	for index: int in range(candidates.size()):
		var candidate := candidates[index]
		if not candidate.get("id") is String or candidate.id.is_empty() or candidate.id.length() > 200 or seen.has(candidate.id):
			return {"valid": false, "reason": "invalid_insect_id"}
		if not candidate.get("position") is Vector2 or not Southeast._in_domain(candidate.position) or not candidate.get("LOS") is bool or not candidate.get("removed") is bool:
			return {"valid": false, "reason": "invalid_insect_value"}
		seen[candidate.id] = true
		if candidate.removed or not candidate.LOS: continue
		var point: Vector2 = candidate.position
		var inside := true
		var boundary := INF
		for i: int in range(rim.size()):
			var a := rim[i]
			var b := rim[(i + 1) % rim.size()]
			if Southeast._cross(a, b, point) < 0: inside = false
			boundary = minf(boundary, Southeast._distance_to_edge_squared(a, b, point))
		var opening_distance := 0.0 if inside else boundary
		if opening_distance > Southeast.INSECT_RADIUS * Southeast.INSECT_RADIUS: continue
		var dx := float(point.x) - float(center.x)
		var dy := float(point.y) - float(center.y)
		var distance := dx * dx + dy * dy
		if distance < best_distance:
			selected = index
			best_distance = distance
			best_opening_distance = opening_distance
	return {"valid": true, "found": selected >= 0, "index": selected,
		"id": str(candidates[selected].id) if selected >= 0 else "", "center": center, "polygon": rim,
		"distance_squared": best_distance, "opening_distance_squared": best_opening_distance}
