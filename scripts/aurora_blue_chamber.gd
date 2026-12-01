extends RefCounted
## Marks the recovery bay without moving saved terrain, ore, enemies or loot.
const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const FLOOR := 8
const PHASE_FLAG := "e3_clovis_recovery"
enum Phase { SEALED, IDENTIFIED, SENT }
const CRADLE := "blue_chamber_cradle"
const CONTROL := "blue_chamber_control"
const INSPECT := "blue_chamber_inspect"
const SEND := "blue_chamber_send"
const HOIST_SECONDS := 0.85

static func phase(flags: Dictionary) -> Phase:
	if flags.has(PHASE_FLAG):
		return clampi(int(flags[PHASE_FLAG]), Phase.SEALED, Phase.SENT) as Phase
	# Earlier journeys unlocked the workshop directly on defeating the guardian.
	return Phase.SENT if flags.get("boss8", false) else Phase.SEALED

static func place(data: Dictionary, roster: Dictionary, return_cell: Vector2i) -> Dictionary:
	var geometry := Layout.reserve(data, roster, return_cell)
	var unavailable: Dictionary = geometry.occupied
	var nav: AStarGrid2D = geometry.nav
	var found := {}
	var best_score := -INF
	for y in range(1, int(data.height) - 1):
		for x in range(2, int(data.width) - 2):
			var dock := Vector2i(x, y)
			if unavailable.has(dock) or not Layout.has_floor(data, dock) or not _mounting_wall(data, dock):
				continue
			if return_cell != Grid.INVALID_CELL and return_cell.distance_to(dock) < 2.0:
				continue
			for side: int in [-1, 1]:
				var switch := dock + Vector2i(side * 2, 0)
				var aisle := dock + Vector2i(side, 0)
				if unavailable.has(switch) or not Layout.has_floor(data, switch) or not Layout.has_floor(data, aisle):
					continue
				if Layout.has_floor(data, switch + Vector2i.UP) or unavailable.has(aisle):
					continue
				var dock_front := dock + Vector2i.DOWN
				var control_front := switch + Vector2i.DOWN
				var roomy := Layout.has_floor(data, dock_front) and not unavailable.has(dock_front) \
					and Layout.has_floor(data, control_front) and not unavailable.has(control_front)
				var score := (70.0 if roomy else 0.0) - dock.distance_to(data.exit)
				if score <= best_score:
					continue
				var path := nav.get_id_path(data.spawn, dock)
				if path.is_empty():
					continue
				best_score = score
				var stand_off := Vector2(0, 30) if roomy else Vector2.ZERO
				found = {
					"dock": Grid.center(dock) - Vector2(0, 12),
					"inspection": Grid.center(dock) + stand_off,
					"control": Grid.center(switch) - Vector2(0, 12),
					"lever": Grid.center(switch) + stand_off,
					"trail": Layout.trail_markers(path, unavailable),
				}
	return found

static func draw_trail(canvas: CanvasItem, marks: Array[Dictionary]) -> void:
	for mark: Dictionary in marks:
		var direction: Vector2 = mark.forward
		var across := direction.orthogonal()
		var at: Vector2 = mark.at
		var tip := at + direction * 7.0
		var base := at - direction * 3.0
		var guide := PackedVector2Array([base - across * 4.0, tip, base + across * 4.0])
		canvas.draw_polyline(guide, Color("253d46"), 4.0)
		canvas.draw_polyline(guide, Color("749295"), 1.0)

static func _mounting_wall(data: Dictionary, dock: Vector2i) -> bool:
	for dy: int in [-2, -1]:
		for dx: int in [-1, 0, 1]:
			if Layout.has_floor(data, dock + Vector2i(dx, dy)):
				return false
	return true

static func draw_cradle(canvas: CanvasItem, at: Vector2, unlocked: bool, stage: Phase, hoist: float) -> void:
	var shaft := Rect2(at - Vector2(17, 66), Vector2(34, 25))
	canvas.draw_rect(shaft, Color("3d494b"))
	canvas.draw_rect(shaft.grow(-3), Color("1c2b35"))
	canvas.draw_rect(Rect2(shaft.position + Vector2(2, 2), Vector2(30, 2)), Color("6c766d"))
	for x: float in [-12.0, 11.0]:
		canvas.draw_rect(Rect2(at + Vector2(x, -61), Vector2(2, 13)), Color("647877"))
	var recess := Rect2(at - Vector2(27, 50), Vector2(54, 51))
	canvas.draw_rect(recess.grow(2), Color("414f52"))
	canvas.draw_rect(recess, Color("222c34"))
	canvas.draw_rect(recess.grow(-5), Color("131c25"))
	for x: float in [-25.0, 22.0]:
		canvas.draw_rect(Rect2(at + Vector2(x, -47), Vector2(4, 46)), Color("536063"))
		canvas.draw_rect(Rect2(at + Vector2(x + 1, -45), Vector2(1, 41)), Color("727f76"))
	canvas.draw_rect(Rect2(at - Vector2(28, 3), Vector2(56, 5)), Color("535e58"))
	canvas.draw_rect(Rect2(at - Vector2(22, 0), Vector2(44, 2)), Color("817f65"))
	canvas.draw_rect(Rect2(at - Vector2(13, 46), Vector2(26, 3)), Color("77867f"))
	canvas.draw_rect(Rect2(at - Vector2(8, 45), Vector2(16, 3)), Color("85a8a3"))
	if not unlocked:
		for y: int in range(-40, -4, 7):
			canvas.draw_rect(Rect2(at + Vector2(-21, y), Vector2(42, 6)), Color("404b50"))
			canvas.draw_rect(Rect2(at + Vector2(-21, y), Vector2(42, 1)), Color("596167"))
		canvas.draw_rect(Rect2(at - Vector2(3, 24), Vector2(6, 6)), Color("a76c57"))
		return
	canvas.draw_rect(Rect2(at - Vector2(17, 40), Vector2(34, 38)), Color("243843"))
	canvas.draw_rect(Rect2(at - Vector2(14, 39), Vector2(28, 35)), Color("2b4750"))
	if stage < Phase.SENT or hoist < 1.0:
		var sled := at - Vector2(0, roundf(hoist * 42.0))
		canvas.draw_rect(Rect2(sled - Vector2(19, 8), Vector2(38, 7)), Color("8e8367"))
		canvas.draw_rect(Rect2(sled - Vector2(17, 9), Vector2(34, 2)), Color("b0a586"))
		# Draw the same character used by the workshop, seated low in the cradle.
		if hoist < 0.78:
			canvas.call("draw_actor", "clovis", sled - Vector2(0, 6), Vector2.DOWN, 0.0, false, 36.0,
				Color(0.72, 0.83, 0.85, 1.0 - smoothstep(0.34, 0.78, hoist)))
	elif stage == Phase.SENT:
		canvas.draw_rect(Rect2(at - Vector2(13, 18), Vector2(26, 2)), Color("5f8d85"))

static func draw_control(canvas: CanvasItem, at: Vector2, unlocked: bool, stage: Phase) -> void:
	canvas.draw_rect(Rect2(at - Vector2(11, 23), Vector2(22, 23)), Color("353c39"))
	canvas.draw_rect(Rect2(at - Vector2(9, 21), Vector2(18, 17)), Color("6b6855"))
	canvas.draw_rect(Rect2(at - Vector2(7, 19), Vector2(14, 7)), Color("242f32"))
	var light := Color("926255")
	if unlocked and stage == Phase.IDENTIFIED:
		light = Color("d7b47a")
	elif stage == Phase.SENT:
		light = Color("81baaa")
	canvas.draw_rect(Rect2(at - Vector2(5, 17), Vector2(10, 3)), light)
	var tip := at + Vector2(5 if stage == Phase.SENT else -5, -7)
	canvas.draw_line(at - Vector2(0, 3), tip, Color("b1a080"), 2.0)
	canvas.draw_rect(Rect2(tip - Vector2(2, 2), Vector2(4, 4)), light)
