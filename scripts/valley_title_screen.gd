extends Control
## Full-screen front end. The parent owns saves, confirmations and scene changes.

const Widgets := preload("res://scripts/ui_components.gd")
const Landscape := preload("res://scripts/title_landscape.gd")
const WORDMARK := "res://assets/art/opening/valley_wordmark.png"

const GOLD := Color("#f6d69a")
const CREAM := Color("#fff1cf")
const INK := Color("#152d32")
var _landscape: Landscape
var _logo: TextureRect
var _subtitle: Label
var _primary: Array[Button] = []
var _links: Array[Button] = []
var _version: Label
var _insets := Vector4.ZERO
var _clock := 0.0
var _last_tick := -1
var _still := false
var _large := false
var _touch := false
var _has_save := false

func _ready() -> void:
	name = "ValleyTitle"
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_landscape = Landscape.new()
	resized.connect(_layout)

func configure(data: Dictionary, callbacks: Dictionary) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_primary.clear()
	_links.clear()
	_still = bool(data.get("reduced_motion", false))
	_large = bool(data.get("large_text", false))
	_touch = bool(data.get("touch", false))
	_has_save = bool(data.get("has_save", false))
	_insets = data.get("safe_insets", Vector4.ZERO)
	_clock = 0.0
	_last_tick = -1
	set_process(not _still)
	_logo = TextureRect.new()
	_logo.name = "LunavaleWordmark"
	_logo.texture = load(WORDMARK) as Texture2D
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo)
	_subtitle = Widgets.label("RAÍZES DO AMANHÃ", 16, CREAM)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_subtitle.add_theme_color_override("font_outline_color", Color("#253332"))
	_subtitle.add_theme_constant_override("outline_size", 3)
	var subtitle_font := FontVariation.new()
	subtitle_font.base_font = ThemeDB.fallback_font
	subtitle_font.spacing_glyph = 2
	_subtitle.add_theme_font_override("font", subtitle_font)
	add_child(_subtitle)
	if _has_save:
		_add_action("Continuar", "continue", callbacks, true)
		_add_action("Nova história", "new_game", callbacks, true)
	else:
		_add_action("Nova história", "new_game", callbacks, true)
		_add_action("Continuar", "continue", callbacks, true, true)
	_add_action("Opções", "settings", callbacks)
	_add_action("Como jogar", "help", callbacks)
	if _has_save and callbacks.get("replay", Callable()).is_valid():
		_add_action("Rever prólogo", "replay", callbacks)
	_add_action("Sair", "quit", callbacks)
	_version = Widgets.label("v" + str(ProjectSettings.get_setting("application/config/version", "")), 12, Color("#e3debd"))
	_version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_version.add_theme_color_override("font_outline_color", Color("#192a30"))
	_version.add_theme_constant_override("outline_size", 4)
	add_child(_version)
	_layout()
	_link_focus()
	queue_redraw()

func set_safe_insets(insets: Vector4) -> void:
	_insets = insets
	_layout()

func _add_action(title: String, key: String, callbacks: Dictionary, major := false, unavailable := false) -> void:
	var action: Callable = callbacks.get(key, Callable())
	var button := Widgets.action(title, action, Vector2.ZERO)
	button.name = "Action_" + key
	button.disabled = unavailable or not action.is_valid()
	button.mouse_default_cursor_shape = Control.CURSOR_ARROW if button.disabled else Control.CURSOR_POINTING_HAND
	button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
	var lead := major and _primary.is_empty()
	var normal_fill := Color("#213d3e") if lead else Color("#192f33d9")
	var normal_edge := Color("#b39762") if lead else Color("#758272")
	if not major:
		normal_fill = Color("#10282ecd")
		normal_edge = Color("#87948045")
	button.add_theme_stylebox_override("normal", _button_box(normal_fill, normal_edge, major))
	button.add_theme_stylebox_override("hover", _button_box(Color("#345051"), GOLD, major))
	button.add_theme_stylebox_override("pressed", _button_box(Color("#192b2d"), GOLD, major))
	button.add_theme_stylebox_override("disabled", _button_box(Color("#1b3035a6"), Color("#6472708a"), major))
	var focus := _button_box(Color.TRANSPARENT, Color("#ffdf91"), major)
	focus.set_border_width_all(2)
	focus.set_expand_margin_all(2)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_focus_color", Color("#ffedbf"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color("#afbeb6"))
	add_child(button)
	if major:
		var engraving := ButtonEngraving.new()
		engraving.configure(button, key)
		_primary.append(button)
	else:
		_links.append(button)

func _button_box(fill: Color, edge: Color, major: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(3 if major else 2)
	box.corner_detail = 1
	box.anti_aliasing = false
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 3
	box.content_margin_bottom = 3
	if major and fill.a > 0.0:
		box.shadow_size = 1
		box.shadow_offset = Vector2(1, 2)
		box.shadow_color = Color("#132626c0")
	return box

func _link_focus() -> void:
	var enabled: Array[Button] = []
	for group: Array in [_primary, _links]:
		for button: Button in group:
			if not button.disabled:
				enabled.append(button)
	for index in enabled.size():
		var item := enabled[index]
		var after := enabled[(index + 1) % enabled.size()]
		var before := enabled[posmod(index - 1, enabled.size())]
		item.focus_next = item.get_path_to(after)
		item.focus_previous = item.get_path_to(before)
		item.focus_neighbor_bottom = item.get_path_to(after)
		item.focus_neighbor_top = item.get_path_to(before)
		if item in _links:
			item.focus_neighbor_left = item.get_path_to(before)
			item.focus_neighbor_right = item.get_path_to(after)
	if not enabled.is_empty():
		enabled[0].call_deferred("grab_focus")

func _layout() -> void:
	if not is_instance_valid(_version):
		return
	var room := Rect2(Vector2(_insets.x, _insets.y),
		size - Vector2(_insets.x + _insets.z, _insets.y + _insets.w))
	var w := room.size.x
	var h := room.size.y
	var left := room.position.x + clampf(w * 0.066, 12, 98)
	var top := room.position.y
	var short := h < 355
	var brand_w := minf(w * (0.58 if w < 640 else 0.47), h * 0.88)
	brand_w = minf(brand_w, 515.0)
	var brand_h := brand_w * 0.215
	var small_type := 13 if short else 15
	var large_type := 17 if short else 19
	var primary_h := clampf(h * 0.086, 39, 57)
	var foot_h := 43.0 if _touch else clampf(h * 0.071, 34, 45)
	if _large:
		primary_h = maxf(primary_h, 46)
		foot_h = maxf(foot_h, 40)
		large_type += 3
		small_type += 2
	var gap := 6.0 if short else 9.0
	var footer_y := room.end.y - foot_h - clampf(h * 0.046, 7, 30)
	var brand_y := top + clampf(h * (0.10 if short else 0.19), 6, 155)
	brand_y = minf(brand_y, footer_y - 2 * primary_h - brand_h - 35 - gap * 4)
	brand_y = maxf(top + 6, brand_y)
	_logo.position = Vector2(left, brand_y).round()
	_logo.size = Vector2(brand_w, brand_h).round()
	_subtitle.add_theme_font_size_override("font_size", clampi(roundi(brand_w / 24.0) + (2 if _large else 0), 11, 23))
	_subtitle.position = Vector2(left, brand_y + brand_h + 2).round()
	_subtitle.size = Vector2(brand_w, 25).round()
	var main_w := clampf(brand_w * 0.67, 156, 304)
	var menu_y := minf(footer_y - 2 * primary_h - gap * 2,
		maxf(brand_y + brand_h + 27 + h * 0.035, top + h * 0.49))
	for index in _primary.size():
		var item := _primary[index]
		item.add_theme_font_size_override("font_size", large_type)
		item.position = Vector2(left + (brand_w - main_w) / 2, menu_y + index * (primary_h + gap)).round()
		item.size = Vector2(main_w, primary_h).round()
	var widths: Array[float] = []
	var total := 0.0
	for item in _links:
		item.add_theme_font_size_override("font_size", small_type)
		var length := item.get_theme_font("font").get_string_size(item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, small_type).x
		var unit := ceilf(maxf(length + (20 if short else 27), foot_h))
		widths.append(unit)
		total += unit
	var foot_gap := clampf((w - 12.0 - total) / maxi(1, _links.size() - 1), 2.0, 6.0)
	total += foot_gap * (_links.size() - 1)
	var foot_x := minf(left, room.end.x - 7.0 - total)
	for index in _links.size():
		_links[index].position = Vector2(foot_x, footer_y).round()
		_links[index].size = Vector2(widths[index], foot_h).round()
		foot_x += widths[index] + foot_gap
	_version.visible = room.end.x - foot_x > 100
	_version.position = Vector2(room.end.x - 110 - w * 0.035, footer_y + (foot_h - 22) / 2).round()
	_version.size = Vector2(110, 22)
	queue_redraw()

func _process(delta: float) -> void:
	_clock += minf(delta, 0.1)
	var tick := floori(_clock * 12)
	if tick != _last_tick:
		_last_tick = tick
		queue_redraw()

func _draw() -> void:
	if _landscape == null or size.x < 1 or size.y < 1:
		draw_rect(Rect2(Vector2.ZERO, size), INK)
		return
	var plate_size := Landscape.NATIVE
	var scale_factor := maxf(size.x / plate_size.x, size.y / plate_size.y)
	var shown := (plate_size * scale_factor).ceil()
	var offset := ((size - shown) * Vector2(0.57, 0.45)).floor()
	var clock := 0.0 if _still else floorf(_clock * 12) / 12.0
	_landscape.draw(self, Rect2(offset, shown), clock, _still)
	if not _still:
		_draw_birds(clock, offset, shown)
		_draw_petals(clock, offset, shown)
	var points := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	var tint := PackedColorArray([Color("#10263c12"), Color.TRANSPARENT, Color.TRANSPARENT, Color("#09232e4c")])
	draw_polygon(points, tint)

func _draw_birds(clock: float, offset: Vector2, shown: Vector2) -> void:
	# Two swallows cross the gap between the tree and the distant blue ridge.
	var phase := fmod(clock + 6.5, 31.0) / 14.0
	if phase > 1.0:
		return
	var px := maxf(1, roundf(shown.y / 570.0))
	for bird in 2:
		var center := (offset + shown * Vector2(0.19 + phase * 0.56 - bird * 0.018,
			0.265 - phase * 0.045 + sin(phase * TAU) * 0.015 + bird * 0.013)).round()
		var wing := -1.0 if sin(clock * 5.2 + bird * 1.7) > 0.35 else 0.0
		var ink := Color("#44526bbd")
		draw_rect(Rect2(center, Vector2(2, 1) * px), ink)
		draw_rect(Rect2(center + Vector2(-2, wing) * px, Vector2(2, 1) * px), ink)
		draw_rect(Rect2(center + Vector2(2, wing - 1) * px, Vector2(2, 1) * px), ink)

func _draw_petals(clock: float, offset: Vector2, shown: Vector2) -> void:
	# Petals originate on the photographed yellow ipê, in several depth planes.
	for i in 9:
		var duration := 7.8 + fmod(i * 1.73, 3.5)
		var age := fmod(clock + i * 3.18, duration + 5.0) / duration
		if age > 1.0:
			continue
		var from := Vector2(0.54 + fmod(i * 0.113, 0.43), 0.09 + fmod(i * 0.047, 0.11))
		var drift := Vector2(age * 0.105 + sin(age * TAU * 1.85 + i) * 0.013, age * (0.39 + fmod(i * 0.079, 0.24)))
		var p := (offset + shown * (from + drift)).round()
		var px := maxf(1, roundf(shown.y / (390.0 if i % 3 == 0 else 640.0)))
		var flip := sin(age * TAU * 3.4 + i)
		var alpha := minf(1.0, minf(age * 12.0, (1.0 - age) * 10.0))
		var color := Color("#ffe391") if flip > 0 else Color("#e9aa50")
		draw_rect(Rect2(p, Vector2(px, px)), Color(color, alpha))
		if absf(flip) > 0.35:
			draw_rect(Rect2(p + Vector2(px, -px if flip > 0 else 0.0), Vector2(px, px)), Color(color.darkened(0.12), alpha))

class ButtonEngraving extends Control:
	# Small brass inlays on the two campaign choices. The sprout and open book
	# also differentiate the actions when read from the corner of the eye.
	const SPROUT := [
		".......xx", "......xxx", "xx...xxx.", ".xx.xx...", "..xxx....",
		"....x....", "....x....", "...xxx...", ".xxxxxxx.",
	]
	const BOOK := [
		".xx..xx..", "xxxx.xxxx", "x..xxx..x", "x...x...x", "x...x...x",
		"x...x...x", "x..xxx..x", "xxxx.xxxx", "....x....",
	]
	var _button: Button
	var _glyph: Array

	func configure(button: Button, key: String) -> void:
		_button = button
		_glyph = SPROUT if key == "new_game" else BOOK
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(self)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		button.focus_entered.connect(queue_redraw)
		button.focus_exited.connect(queue_redraw)
		button.mouse_entered.connect(queue_redraw)
		button.mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var bright := _button.has_focus() or _button.is_hovered()
		var color := Color("#edd090") if bright else Color("#aeaf89")
		if _button.disabled:
			color = Color("#85938b")
		var origin := Vector2(11, floorf((size.y - 9) * 0.5))
		for row in _glyph.size():
			for column in 9:
				if _glyph[row][column] == "x":
					draw_rect(Rect2(origin + Vector2(column, row), Vector2.ONE), color)
		var rivet := Vector2(size.x - 10, floorf(size.y * 0.5))
		draw_rect(Rect2(rivet, Vector2(2, 2)), color.darkened(0.2))
