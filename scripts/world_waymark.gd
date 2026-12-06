extends RefCounted
## Shared drawing and close-range readability for physical wayfinding.

const ARROWS := {"←": Vector2.LEFT, "↑": Vector2.UP, "→": Vector2.RIGHT, "↓": Vector2.DOWN,
	"↖": Vector2(-1, -1), "↗": Vector2(1, -1), "↘": Vector2(1, 1), "↙": Vector2(-1, 1)}

static func waymark_opacity(hero: Vector2, mark: Dictionary) -> float:
	var distance := hero.distance_to(mark.foot)
	return 1.0 - smoothstep(48.0, 117.0, distance) if mark.has("direction") else \
		1.0 - smoothstep(35.0, 83.0, distance)

static func caption_bounds(at: Vector2, mark: Dictionary, actor: Vector2) -> Rect2:
	var width := float(mark.width)
	var height := 30.0 if mark.has("subline") else 20.0
	if mark.has("directory"):
		height = 8.0 + float(mark.directory.size()) * 12.0
	var bounds := Rect2((at - Vector2(width * 0.5, height + 39.0)).round(), Vector2(width, height))
	var silhouette := Rect2(actor - Vector2(14, 46), Vector2(28, 45))
	if bounds.intersects(silhouette):
		bounds.position.x = roundf(at.x + 19.0 if actor.x <= at.x else at.x - width - 19.0)
	return bounds

static func draw_waymark(canvas: CanvasItem, at: Vector2, mark: Dictionary, opacity: float,
		actor: Vector2, shore: bool = false) -> void:
	var board := Rect2(at.round() - Vector2(18, 35), Vector2(36, 22))
	var icon_center := board.get_center().round()
	var direction := Vector2(mark.get("direction", Vector2.ZERO))
	var default_color := Color("456462") if shore else (Color("536756") if direction != Vector2.ZERO else Color("705745"))
	var varnish := Color(mark.get("varnish", default_color))
	var grain := Color("b39365") if shore else Color("ac8052")
	var mark_color := Color("f2d6a2")
	var world: Variant = canvas.get("world")
	if world is Node2D and world.has_method("use_painted_signs") and world.use_painted_signs():
		icon_center = world.draw_painted_sign(canvas,at,mark)
	else:
		if not mark.get("mounted", false):
			canvas.draw_rect(Rect2(at + Vector2(-8, -3), Vector2(17, 5)), Color("382d2852"))
			canvas.draw_rect(Rect2(at + Vector2(-4, -21), Vector2(8, 21)), Color("413228"))
			canvas.draw_rect(Rect2(at + Vector2(-3, -20), Vector2(3, 17)), grain.darkened(0.21))
			canvas.draw_rect(Rect2(at + Vector2(-4, -5), Vector2(8, 3)), Color("777569"))
		var edge := PackedVector2Array([board.position + Vector2(0, 3), board.position + Vector2(4, 0),
			Vector2(board.end.x - 4, board.position.y), Vector2(board.end.x, board.position.y + 4),
			board.end - Vector2(0, 4), board.end - Vector2(4, 0),
			Vector2(board.position.x + 4, board.end.y), Vector2(board.position.x, board.end.y - 4)])
		canvas.draw_colored_polygon(edge, Color("3d3129"))
		canvas.draw_rect(board.grow_individual(-3, -2, -3, -2), grain)
		canvas.draw_rect(board.grow_individual(-4, -5, -4, -4), varnish)
		canvas.draw_line(board.position + Vector2(5, 6), Vector2(board.end.x - 6, board.position.y + 6),
			varnish.lightened(0.22))
		canvas.draw_line(board.position + Vector2(7, 17), board.end - Vector2(7, 5), varnish.darkened(0.26))
		canvas.draw_rect(Rect2(board.position + Vector2(6, 2), Vector2(8, 1)), grain.lightened(0.26))
		canvas.draw_rect(Rect2(board.end - Vector2(14, 3), Vector2(9, 1)), grain.darkened(0.22))
		for side: float in [board.position.x + 2, board.end.x - 3]:
			canvas.draw_rect(Rect2(Vector2(side, icon_center.y - 1), Vector2(2, 2)), Color("d8b476"))
	if world is Node2D and world.has_method("draw_local_symbol") and world.draw_local_symbol(canvas,icon_center,mark):
		pass
	elif mark.has("arrows"):
		var arrows: Array[Vector2] = mark.arrows
		for index: int in arrows.size():
			var position := icon_center + Vector2((float(index) - (arrows.size() - 1) * 0.5) * 9.0, 0)
			_draw_arrow(canvas, position, arrows[index], mark_color, 0.72)
	elif direction != Vector2.ZERO:
		_draw_arrow(canvas, icon_center, direction, mark_color, 1.37)
	else:
		_draw_service_icon(canvas, icon_center, str(mark.icon), mark_color)
	if opacity < 0.16:
		return
	var caption := caption_bounds(at, mark, actor)
	var alpha := smoothstep(0.16, 0.80, opacity)
	var background := Color("243530")
	background.a = alpha * 0.94
	var stroke := Color("c9a776")
	stroke.a = alpha
	canvas.draw_rect(caption, background)
	canvas.draw_rect(caption, stroke, false)
	var tether := Vector2(clampf(at.x, caption.position.x + 3, caption.end.x - 3), caption.end.y)
	canvas.draw_line(tether, board.get_center() - Vector2(0, 11), stroke)
	var font := ThemeDB.fallback_font
	var ink := Color("ffebbb")
	ink.a = alpha
	var origin := caption.position + Vector2(5, 13)
	var run_width := caption.size.x - 10.0
	if mark.has("directory"):
		for index: int in mark.directory.size():
			canvas.draw_string(font, origin + Vector2(0, index * 12), mark.directory[index],
				HORIZONTAL_ALIGNMENT_CENTER, run_width, 10, ink)
		return
	canvas.draw_string(font, origin, mark.label, HORIZONTAL_ALIGNMENT_CENTER, run_width, 10, ink)
	if mark.has("subline") and opacity >= 0.87:
		ink.a *= smoothstep(0.87, 1.0, opacity)
		canvas.draw_string(font, origin + Vector2(0, 11), mark.subline, HORIZONTAL_ALIGNMENT_CENTER, run_width, 9, ink)

static func _draw_arrow(canvas: CanvasItem, center: Vector2, direction: Vector2, color: Color, scale: float = 1.0) -> void:
	var cross := direction.orthogonal() * scale
	direction *= scale
	var points := PackedVector2Array([
		center + direction * 5, center + direction + cross * 4,
		center + direction + cross * 1.5, center - direction * 5 + cross * 1.5,
		center - direction * 5 - cross * 1.5, center + direction - cross * 1.5,
		center + direction - cross * 4,
	])
	canvas.draw_colored_polygon(points, color)

static func _draw_service_icon(canvas: CanvasItem, center: Vector2, icon: String, ink: Color) -> void:
	match icon:
		"mail", "book":
			canvas.draw_rect(Rect2(center - Vector2(5, 3), Vector2(10, 7)), ink, false)
			if icon == "mail":
				canvas.draw_polyline(PackedVector2Array([center - Vector2(4, 2), center + Vector2(0, 1),
					center + Vector2(4, -2)]), ink)
			else:
				canvas.draw_line(center + Vector2(0, -3), center + Vector2(0, 4), ink)
		"home":
			canvas.draw_polyline(PackedVector2Array([center + Vector2(-5, 0), center - Vector2(0, 4),
				center + Vector2(5, 0)]), ink, 2)
			canvas.draw_rect(Rect2(center + Vector2(-3, 0), Vector2(7, 4)), ink, false)
		"seed":
			canvas.draw_rect(Rect2(center + Vector2(0, -4), Vector2(4, 2)), ink)
			canvas.draw_rect(Rect2(center + Vector2(-4, -2), Vector2(4, 2)), ink)
			canvas.draw_line(center + Vector2(0, -3), center + Vector2(0, 5), ink)
		"anchor":
			canvas.draw_circle(center + Vector2(0, -4), 1.5, ink, false, 1.0)
			canvas.draw_line(center + Vector2(0, -3), center + Vector2(0, 4), ink)
			canvas.draw_polyline(PackedVector2Array([center + Vector2(-5, 1), center + Vector2(-3, 4),
				center + Vector2(3, 4), center + Vector2(5, 1)]), ink)
		"star":
			canvas.draw_line(center + Vector2(-5, 0), center + Vector2(5, 0), ink)
			canvas.draw_line(center + Vector2(0, -5), center + Vector2(0, 5), ink)
			canvas.draw_circle(center, 2.0, ink)
		"trail":
			canvas.draw_circle(center, 5.0, ink, false, 1.0)
			canvas.draw_circle(center, 2.0, ink)
		"bowl", "bell":
			var dome := PackedVector2Array([center + Vector2(-5, -2), center + Vector2(5, -2),
				center + Vector2(3, 2), center + Vector2(-3, 2)])
			if icon == "bell":
				dome = PackedVector2Array([center + Vector2(-3, -2), center + Vector2(3, -2),
					center + Vector2(5, 2), center + Vector2(-5, 2)])
				canvas.draw_rect(Rect2(center + Vector2(-1, 3), Vector2(2, 2)), ink)
			else:
				canvas.draw_rect(Rect2(center + Vector2(-3, 3), Vector2(6, 1)), ink)
			canvas.draw_colored_polygon(dome, ink)

static func draw_direction_inlays(canvas: CanvasItem, signs: Dictionary) -> void:
	for mark: Dictionary in signs.values():
		for at: Vector2 in mark.stones:
			var shape := PackedVector2Array([at + Vector2(-12, -5), at + Vector2(-8, -8), at + Vector2(8, -8),
				at + Vector2(12, -5), at + Vector2(12, 4), at + Vector2(7, 7), at + Vector2(-8, 7), at + Vector2(-12, 4)])
			canvas.draw_colored_polygon(shape, Color("797362"))
			canvas.draw_line(at + Vector2(-7, -7), at + Vector2(7, -7), Color("b4a483"))
			canvas.draw_line(at + Vector2(-8, 6), at + Vector2(7, 6), Color("5d5b4d"))
			_draw_arrow(canvas, at, mark.direction, Color("dccea7"))

static func inscription_visible(canvas: CanvasItem, board: Rect2) -> bool:
	return not canvas.has_method("world_label_visible") or canvas.world_label_visible(board)

static func draw_route_post(canvas: CanvasItem, at: Vector2, names: Array[String], width: float, tint: Color) -> void:
	if names.is_empty():
		return
	var mark := {"foot": at, "width": width, "label": names[0], "varnish": tint, "icon": "trail"}
	var arrows: Array[Vector2] = []
	for title: String in names:
		var arrow := _arrow_symbol(title)
		if not arrow.is_empty():
			arrows.append(Vector2(ARROWS[arrow]).normalized())
	if names.size() > 1:
		mark.directory = names
		if not arrows.is_empty():
			mark.arrows = arrows
	if not arrows.is_empty():
		mark.direction = arrows[0]
	var feet: Variant = canvas.get("hero")
	var actor := Vector2(feet) if feet is Vector2 else at
	var opacity := waymark_opacity(actor, mark)
	if opacity > 0.0 and not inscription_visible(canvas, caption_bounds(at, mark, actor)):
		opacity = 0.0
	var world:Variant=canvas.get("world")
	if world is Node2D and world.has_method("stage_route") and world.stage_route(at,mark,opacity):return
	draw_waymark(canvas, at, mark, opacity, actor)

static func draw_inscription(canvas: CanvasItem, board: Rect2, origin: Vector2, label: String, width: float,
		font_size: int, ink: Color, direction: String = "") -> void:
	var shown := label if inscription_visible(canvas, board) else direction
	if shown.is_empty():
		shown = _arrow_symbol(label)
	if not shown.is_empty():
		canvas.draw_string(ThemeDB.fallback_font, origin, shown, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, ink)

static func _arrow_symbol(label: String) -> String:
	var first := label.left(1)
	if ARROWS.has(first):
		return first
	var last := label.right(1)
	return last if ARROWS.has(last) else ""

