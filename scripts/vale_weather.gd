extends RefCounted
## Weather is derived from the saved calendar. Drawing is anchored to world
## coordinates so particles and ground marks don't follow the player.

const REGIONS := ["farm", "town", "forest", "lake", "marsh", "stone", "grove"]
const LABELS := {"rain": "chuva", "snow": "neve", "wind": "vento forte"}
const LIGHT_RAIN := Color("a4d0dc")
const SNOW_LIGHT := Color("e0f2ef")
const WIND_LEAF := Color("c5ae6e")
static var _frosted: Dictionary = {}

static func kind_for_day(day: int) -> String:
	# Keep existing rain dates because watering and species schedules use them.
	if day % 4 == 0:
		return "rain"
	if floori(float(day - 1) / 14.0) % 4 == 3 and day % 3 != 0:
		return "snow"
	if day > 7 and day % 6 == 3:
		return "wind"
	return "clear"

static func is_exterior(world: Node) -> bool:
	return world.region in REGIONS and world.interior_data.is_empty()

static func outdoor_light(kind: String, dusk: float) -> Color:
	match kind:
		"rain": return Color(0.12, 0.26, 0.33, dusk + 0.07)
		"snow": return Color(0.53, 0.65, 0.72, dusk + 0.06)
		"wind": return Color(0.28, 0.26, 0.21, dusk + 0.03)
	return Color(0.025, 0.05, 0.13, dusk)

static func sway(at: Vector2, time: float, kind: String) -> float:
	var strength := 0.025 if kind == "wind" else 0.009 if kind == "rain" else 0.0
	return strength * (0.33 + sin(time * 4.1 + at.x * 0.013) * 0.67)

static func frosted(texture: Texture2D, source_path: String) -> Texture2D:
	if _frosted.has(source_path):
		return _frosted[source_path]
	var bitmap := texture.get_image()
	if bitmap == null or bitmap.is_empty():
		return texture
	if bitmap.is_compressed() and bitmap.decompress() != OK:
		return texture
	bitmap.convert(Image.FORMAT_RGBA8)
	var image_size := bitmap.get_size()
	var high_limit := floori(image_size.y * 0.38)
	for x in image_size.x:
		for y in high_limit:
			if bitmap.get_pixel(x, y).a < 0.65:
				continue
			var depth := 2 + posmod(x / 5, 4)
			for row in range(y, mini(high_limit, y + depth)):
				var pixel := bitmap.get_pixel(x, row)
				if pixel.a < 0.65:
					break
				bitmap.set_pixel(x, row, pixel.lerp(Color(SNOW_LIGHT, pixel.a), 0.76 - float(row - y) * 0.11))
			break
	var result := ImageTexture.create_from_image(bitmap)
	_frosted[source_path] = result
	return result

static func draw_ground(canvas: CanvasItem, world: Node, view: Rect2, time: float, kind: String, reduced: bool) -> void:
	# New outdoor paintings accumulate snow and animate wet patches in
	# their own material. The separate precipitation layer still draws.
	if world.has_method("has_painted_terrain") and world.has_painted_terrain():
		return
	if kind not in ["rain", "snow"]:
		return
	var profile := 90 if kind == "snow" else 74
	var cells := _visible_cells(view, profile)
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			var cell := Vector2i(x, y)
			var variation := _variation(cell)
			var point := Vector2(cell * profile) + Vector2(variation % (profile - 12), variation / 97 % (profile - 12))
			if world.water_at(point):
				if kind == "rain" and not reduced:
					var pulse := fposmod(time * 1.4 + float(variation % 283) / 283.0, 1.0)
					canvas.draw_set_transform(point.round(), 0.0, Vector2(1.0, 0.42))
					canvas.draw_arc(Vector2.ZERO, 2.0 + 9.0 * pulse, 0.0, TAU, 10,
						Color(LIGHT_RAIN, 0.35 * (1.0 - pulse)), 1.0)
					canvas.draw_set_transform(Vector2.ZERO)
				continue
			if kind == "snow":
				var size := 8 + variation % 17
				canvas.draw_rect(Rect2(point.round(), Vector2(size, 3)), Color(SNOW_LIGHT, 0.29))
				canvas.draw_rect(Rect2(point.round() + Vector2(3, -2), Vector2(size - 5, 2)), Color(SNOW_LIGHT, 0.39))
				canvas.draw_rect(Rect2(point.round() + Vector2(6, -3), Vector2(size - 7, 2)), Color(SNOW_LIGHT, 0.43))
			elif variation % 3 == 0:
				canvas.draw_rect(Rect2(point.round(), Vector2(12, 3)), Color("425b6260"))
				canvas.draw_rect(Rect2(point.round() + Vector2(2, 0), Vector2(6, 1)), Color(LIGHT_RAIN, 0.19))

static func draw_air(canvas: CanvasItem, view: Rect2, time: float, kind: String, reduced: bool) -> void:
	if reduced or kind == "clear":
		return
	var spacing := 58 if kind == "wind" else 49
	var cells := _visible_cells(view.grow(54), spacing)
	for y in range(cells.position.y, cells.end.y):
		for x in range(cells.position.x, cells.end.x):
			var cell := Vector2i(x, y)
			var variation := _variation(cell)
			var point := Vector2(cell * spacing) + Vector2(variation % spacing, (variation / 101) % spacing)
			var shift := float(variation % 289) / 289.0
			match kind:
				"rain":
					var drop := fposmod(time * (2.1 + shift * 1.1) + shift, 1.0)
					point = (point + Vector2(16, -55) * (1.0 - drop)).round()
					canvas.draw_line(point, point + Vector2(-3, 11), Color(LIGHT_RAIN, 0.21 + shift * 0.17), 1.0)
				"snow":
					var drift := fposmod(time * (0.19 + shift * 0.14) + shift, 1.0)
					point = (point + Vector2(sin(time * 1.8 + shift * TAU) * 10.0, -49 * (1.0 - drift))).round()
					var opacity := clampf(minf(drift, 1.0 - drift) * 4.0, 0.0, 1.0)
					var size := Vector2(3, 2) if variation % 3 == 0 else Vector2(2, 2)
					canvas.draw_rect(Rect2(point, size), Color(SNOW_LIGHT, opacity * 0.80))
				"wind":
					if variation % 3 == 0:
						var flight := fposmod(time * 0.65 + shift, 1.0)
						point = (point + Vector2(flight * 91.0, -11.0 + sin(flight * TAU + shift) * 10.0)).round()
						var opacity := clampf(minf(flight, 1.0 - flight) * 5.0, 0.0, 0.72)
						canvas.draw_rect(Rect2(point, Vector2(4, 2)), Color(WIND_LEAF, opacity))
					elif variation % 7 == 0:
						var gust := fposmod(time * 0.46 + shift, 1.0)
						point = (point + Vector2(gust * 112, -5)).round()
						canvas.draw_line(point, point + Vector2(24, -2), Color(SNOW_LIGHT, sin(gust * PI) * 0.24), 1.0)

static func _visible_cells(view: Rect2, spacing: int) -> Rect2i:
	var begin := Vector2i((view.position / spacing).floor())
	var end := Vector2i((view.end / spacing).ceil())
	return Rect2i(begin, end - begin)

static func _variation(cell: Vector2i) -> int:
	return posmod(cell.x * 73856093 ^ cell.y * 19349663, 104729)
