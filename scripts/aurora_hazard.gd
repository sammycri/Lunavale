extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")
const Layout := preload("res://scripts/aurora_landmark_layout.gd")
const PROFILES := [
	{"title": "Queda de ardósia", "warning": 1.05, "sound": "stone_tap", "impact": "stone_break",
		"rims": Color("d6a67a"), "health": 7.0, "energy": 0.0},
	{"title": "Descarga na galeria", "warning": 0.90, "sound": "threat", "impact": "reject",
		"rims": Color("f5ce84"), "health": 10.0, "energy": 0.0},
	{"title": "Pulso das raízes", "warning": 1.25, "sound": "water", "impact": "threat",
		"rims": Color("b0dfcf"), "health": 0.0, "energy": 18.0},
]
const APRON := Rect2i(-1, -1, 3, 3)
const AFTERSHOCK := 0.46
const REARM := 2.8

static func place(data: Dictionary, roster: Dictionary, reserved: Array[Rect2i],
		floor_index: int, return_cell: Vector2i) -> Dictionary:
	var geometry := Layout.reserve(data, roster, return_cell)
	var occupied: Dictionary = geometry.occupied
	var nav: AStarGrid2D = geometry.nav
	for area in reserved:
		for y in range(area.position.y, area.end.y):
			for x in range(area.position.x, area.end.x):
				occupied[Vector2i(x, y)] = true
	var center := Grid.INVALID_CELL
	var score := -1
	for y in range(2, int(data.height) - 2):
		for x in range(2, int(data.width) - 2):
			var cell := Vector2i(x, y)
			if not _clear_apron(data.tiles, occupied, cell):
				continue
			# Favor places deep enough to read the gallery before reaching the hazard.
			var space := mini(cell.distance_squared_to(data.spawn), cell.distance_squared_to(data.exit))
			var candidate := mini(space, 160) * 103 + posmod(hash(Vector3i(x, y, int(data.seed))), 103)
			if candidate > score and not nav.get_id_path(data.spawn, cell).is_empty():
				score = candidate
				center = cell
	if center == Grid.INVALID_CELL:
		return {}
	return {"cell": center, "position": Grid.center(center), "band": floori((floor_index - 1) / 4.0),
		"vertical": posmod(int(data.seed) + center.x + center.y, 2) == 0,
		"started": -INF, "burst": -INF, "armed": true}

static func _clear_apron(tiles: Array, occupied: Dictionary, center: Vector2i) -> bool:
	for y in range(center.y + APRON.position.y, center.y + APRON.end.y):
		for x in range(center.x + APRON.position.x, center.x + APRON.end.x):
			if int(tiles[y][x]) == 0 or occupied.has(Vector2i(x, y)):
				return false
	return true

static func contains(site: Dictionary, feet: Vector2) -> bool:
	var offset: Vector2 = feet - site.position
	match int(site.band):
		0: return offset.length_squared() <= 17.0 * 17.0
		1: return absf(offset.y if site.vertical else offset.x) <= 33.0 \
			and absf(offset.x if site.vertical else offset.y) <= 8.0
		_: return absf(offset.x) + absf(offset.y) <= 30.0

static func step(site: Dictionary, feet: Vector2, elapsed: float) -> Dictionary:
	if site.is_empty():
		return {}
	var profile: Dictionary = PROFILES[int(site.band)]
	if is_finite(site.started):
		if elapsed - float(site.started) < float(profile.warning):
			return {}
		site.started = -INF
		site.burst = elapsed
		return {"sound": profile.impact, "health": profile.health, "energy": profile.energy,
			"hit": contains(site, feet)}
	if not site.armed:
		if elapsed - float(site.burst) >= REARM and not contains(site, feet):
			site.armed = true
		return {}
	if not contains(site, feet):
		return {}
	site.armed = false
	site.started = elapsed
	return {"sound": profile.sound, "warning": profile.title}

static func draw(canvas: CanvasItem, site: Dictionary, elapsed: float) -> void:
	if site.is_empty():
		return
	var profile: Dictionary = PROFILES[int(site.band)]
	var ink: Color = profile.rims
	var at: Vector2 = site.position
	var charge := (elapsed - float(site.started)) / float(profile.warning) if is_finite(site.started) else 0.0
	var spark := 1.0 - (elapsed - float(site.burst)) / AFTERSHOCK
	var warning := charge > 0.0
	var active := spark > 0.0
	var rim := Color(ink, 0.90 if warning else 0.44)
	var shadow := Color(ink, 0.12 + clampf(charge, 0.0, 1.0) * 0.23)
	match int(site.band):
		0:
			canvas.draw_circle(at, 17.0, shadow)
			canvas.draw_arc(at, 17.0, 0.0, TAU, 24, Color(ink, 0.55), 1.0)
			if warning:
				canvas.draw_arc(at, 17.0, -PI, -PI + TAU * charge, 24, rim, 2.0)
			_draw_fracture(canvas, at, rim)
			if warning or active:
				_draw_debris(canvas, at, charge, spark, ink)
		1:
			var axis := Vector2.DOWN if site.vertical else Vector2.RIGHT
			var across := axis.orthogonal()
			var size := Vector2(16, 66) if site.vertical else Vector2(66, 16)
			canvas.draw_rect(Rect2(at - size * 0.5, size), shadow)
			for side: float in [-1.0, 1.0]:
				var edge := at + across * (side * 8.0)
				canvas.draw_line(edge - axis * 33.0, edge + axis * 33.0, rim, 1.0)
				var node := at + axis * (side * 32.0)
				canvas.draw_rect(Rect2(node - Vector2(3, 3), Vector2(6, 6)), rim)
				canvas.draw_rect(Rect2(node - Vector2.ONE, Vector2(2, 2)), Color("373b42"))
			if warning or active:
				var pulse := 33.0 * (1.0 if active else charge)
				canvas.draw_line(at - axis * pulse, at + axis * pulse, Color(ink, 0.88), 2.0)
		2:
			var outline := _diamond(at, 30.0)
			canvas.draw_colored_polygon(outline.slice(0, 4), shadow)
			canvas.draw_polyline(outline, rim, 1.0)
			for direction: Vector2 in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
				var root := PackedVector2Array([at, at + direction * 15.0 + direction.orthogonal() * 4.0,
					at + direction * 25.0])
				canvas.draw_polyline(root, rim, 1.0)
			if warning or active:
				var radius := lerpf(5.0, 30.0, 1.0 if active else charge)
				canvas.draw_polyline(_diamond(at, radius), Color(ink, 0.8 * (spark if active else 1.0)), 2.0)

static func _diamond(at: Vector2, radius: float) -> PackedVector2Array:
	return PackedVector2Array([at + Vector2.UP * radius, at + Vector2.RIGHT * radius,
		at + Vector2.DOWN * radius, at + Vector2.LEFT * radius, at + Vector2.UP * radius])

static func _draw_fracture(canvas: CanvasItem, at: Vector2, ink: Color) -> void:
	var crack := PackedVector2Array([at + Vector2(-11, 4), at + Vector2(-4, -2), at + Vector2(2, 2),
		at + Vector2(7, -4), at + Vector2(11, -2)])
	canvas.draw_polyline(crack, ink, 1.0)

static func _draw_debris(canvas: CanvasItem, at: Vector2, charge: float, spark: float, ink: Color) -> void:
	for index in 6:
		var angle := float(index) * TAU / 6.0 + 0.32
		var away := Vector2.from_angle(angle)
		var point := at + away * (lerpf(3.0, 15.0, 1.0 - spark) if spark > 0.0 else 10.0)
		if spark <= 0.0:
			point.y -= lerpf(26.0, 2.0, charge) * (0.73 + 0.09 * index)
		canvas.draw_rect(Rect2(point.round(), Vector2(2, 2)), ink)

