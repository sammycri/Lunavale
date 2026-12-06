extends RefCounted
const Parts := preload("parts.gd")
var hint: Label
var notice: Label
var _float: TextureRect
var _stamp: TextureRect
var _cue: StyleBoxTexture
var _fish: StyleBoxTexture
var _slip: StyleBoxTexture
var _landing := false
var _bite := false
var _is_notice := false
var _last_text := ""
var _last_pickup := false
var _last_modal := false
var _extent := Vector2.ZERO
var _safe := Rect2()
var _places: Array[Vector2]
var _weight: Array[float]
var _pick := 0
var _context: Label
var _raw := ""


func mount(ui: CanvasLayer) -> void:
	hint = ui.hint_label
	hint.name = "ActionHint"
	notice = ui.toast_label
	notice.name = "ResultNotice"
	Parts.typeface(hint, Parts.Atelier.button_font(), 14, Parts.INK)
	Parts.typeface(notice, Parts.Atelier.body_font(), 14, Parts.CHARCOAL)
	_cue = Parts.skin("enamel", 10, Vector4(14, 6, 14, 7))
	_fish = Parts.skin("enamel", 10, Vector4(36, 6, 13, 6))
	_slip = Parts.skin("note", 10, Vector4(35, 6, 14, 8))
	hint.add_theme_stylebox_override("normal", _cue)
	notice.add_theme_stylebox_override("normal", _slip)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_context = Label.new()
	Parts.mount(hint, _context)
	Parts.typeface(_context, Parts.Atelier.body_font(), 13, Parts.SKY)
	_context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_context.hide()
	_float = Parts.stamp(hint, "float22")
	_float.hide()
	_stamp = Parts.stamp(notice, "quill16")
	hint.hide()


func changed(text: String, focus: bool, bite: bool, shown: bool, pickup: bool, modal: bool) -> bool:
	var dirty := (
		_raw != text
		or _landing != focus
		or _bite != bite
		or _is_notice != shown
		or _last_pickup != pickup
		or _last_modal != modal
		or _last_text != notice.text
	)
	if not dirty:
		return false
	_raw = text
	hint.text = text.get_slice("\n", 0) if focus else text
	_context.text = text.get_slice("\n", 1) if focus and "\n" in text else ""
	_context.visible = not _context.text.is_empty()
	hint.accessibility_description = _context.text
	_landing = focus
	_bite = bite
	_is_notice = shown
	_last_pickup = pickup
	_last_modal = modal
	_last_text = notice.text
	hint.add_theme_stylebox_override("normal", _fish if focus else _cue)
	hint.add_theme_color_override("font_color", Color("fff0a3") if bite else Parts.INK)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_TOP if _context.visible else VERTICAL_ALIGNMENT_CENTER
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if focus else HORIZONTAL_ALIGNMENT_CENTER
	_float.visible = focus
	_stamp.texture = Parts.tile("inventory16" if pickup else "quill16")
	return dirty


func allowed_hint(touch: bool) -> bool:
	return not hint.text.is_empty() and (_landing or not (touch and _is_notice))


func tip_size(label: Label, width: float, pt: int) -> Vector2:
	var font := label.get_theme_font("font")
	var raw_width := 1.0
	for row: String in label.text.split("\n"):
		raw_width = maxf(raw_width, Parts.text_width(font, pt, row))
	var slots := label.get_theme_stylebox("normal").get_minimum_size()
	var w := maxf(16, minf(raw_width + 2, width - slots.x))
	var h := Parts.measure(font, pt, label.text, w).y
	return Vector2(w, h) + slots


func lay(
	area: Vector2,
	strip: Vector2,
	bottom: float,
	small: bool,
	large: bool,
	touch: bool,
	occupied: Array[Rect2],
	controls: Array[Rect2],
	actor: Rect2
) -> void:
	_safe = Rect2(Vector2(5, 4), area - Vector2(10, 8))
	var pt := 16 if large else 13 if small else 14
	if _landing:
		pt += 2 if _bite else 0
	Parts.size_type(hint, pt)
	var max_width := minf(strip.y - strip.x, 460) if not _landing else minf(440, _safe.size.x)
	var label_size := tip_size(hint, max_width, pt)
	if _context.visible:
		var keys_size := 15 if large else 12 if small else 13
		Parts.size_type(_context, keys_size)
		var extra := _fish.get_minimum_size()
		var line := tip_size(_context, max_width - extra.x, keys_size)
		var y1 := label_size.y - _fish.get_content_margin(SIDE_BOTTOM) - 1
		label_size.x = maxf(label_size.x, line.x + extra.x)
		label_size.y += line.y - 1
		Parts.place(_context, _fish.get_content_margin(SIDE_LEFT), y1, label_size.x - extra.x, line.y)
	var x := floorf((strip.x + strip.y - label_size.x) / 2.0)
	var y := bottom - label_size.y - 4
	if _landing:
		x = floorf((area.x - label_size.x) * .5)
		y = area.y - label_size.y - 4
		Parts.place(_float, 11, (label_size.y - 22) * .5 + (-2 if _bite else 1), 22, 22)
	Parts.place(hint, x, y, label_size.x, label_size.y)
	hint.visible = allowed_hint(touch)
	if hint.visible:
		occupied.append(hint.get_rect())
	if notice.text.is_empty():
		_places.clear()
		return
	var body := 16 if large else 13 if small else 14
	Parts.size_type(notice, body)
	var cap := minf(_safe.size.x * .62, 336)
	if _last_modal:
		cap = minf(_safe.size.x, 442)
	if _last_pickup:
		cap = minf(cap, area.x * .46)
	_extent = tip_size(notice, cap, body)
	Parts.place(_stamp, 11, (_extent.y - 16) * .5, 16, 16)
	if _last_modal:
		_places.clear()
		Parts.place(
			notice, (_safe.end.x - _extent.x) / 2.0, _safe.end.y - _extent.y - 6, _extent.x, _extent.y
		)
	else:
		_arrange(occupied, controls, actor)


func _arrange(hud: Array[Rect2], buttons: Array[Rect2], actor: Rect2) -> void:
	_places.clear()
	_weight.clear()
	var edges := _safe.end - _extent
	var xs := [_safe.position.x, edges.x, floorf((_safe.position.x + edges.x) / 2.0)]
	var lines: Array[float] = [edges.y]
	# Prefer the outer margins, then positions at the edges of other
	# instruments. The chosen slot stays put unless the actor passes it.
	for item: Rect2 in hud + buttons:
		if item.position.y > _safe.get_center().y:
			lines.append(item.position.y - _extent.y - 4)
	for item: Rect2 in hud:
		if item.position.y <= _safe.get_center().y:
			lines.append(item.end.y + 3)
	lines.append(_safe.position.y)
	for x: float in xs:
		for y: float in lines:
			if y > edges.y:
				continue
			var pos := Vector2(x, maxf(y, _safe.position.y)).floor()
			if _places.has(pos):
				continue
			var r := Rect2(pos, _extent)
			var penalty := 0.0
			for a: Rect2 in hud:
				penalty += r.intersection(a.grow(2)).get_area()
			for a: Rect2 in buttons:
				penalty += r.intersection(a).get_area()
			_places.append(pos)
			_weight.append(penalty)
	_pick = 0
	_find(actor, true)


func _find(actor: Rect2, force: bool = false) -> void:
	if _places.is_empty():
		return
	if not force and not Rect2(_places[_pick], _extent).intersects(actor.grow(5)):
		return
	var score := INF
	for i: int in _places.size():
		var value := _weight[i] + Rect2(_places[i], _extent).intersection(actor.grow(5)).get_area() * 6.0
		if score > value:
			score = value
			_pick = i
		if score == 0.0:
			break
	Parts.place(notice, _places[_pick].x, _places[_pick].y, _extent.x, _extent.y)


## Cast, nibble and bite share one waterline. During a bite the
## brass pin rises once and stays still for the whole response window.
static func draw_float(stage: CanvasItem, point: Vector2, depth: float, age: float, quiet: bool) -> void:
	var at := point.round()
	var lowered := clampf(depth, 0.0, 1.0)
	if lowered < .9:
		var part := Parts.region("float16")
		var rise := roundf(10 * lowered)
		var size := Vector2(16, 14 - rise)
		stage.draw_texture_rect_region(
			Parts.ATLAS, Rect2(at - Vector2(8, 13 - rise), size), Rect2(part.position, size)
		)
		return
	var spring := 0.0 if quiet else 4 * sin(clampf(age, 0, .24) * PI / .24)
	var y := at.y - 30 - roundf(spring)
	var center := Vector2(at.x, y)
	for step in 4:
		stage.draw_rect(Rect2(center.x - 4 + step, center.y + 9 + step, 9 - 2 * step, 2), Parts.FOREST)
		stage.draw_rect(Rect2(center.x - 3 + step, center.y + 9 + step, 7 - 2 * step, 1), Parts.BRASS)
	Parts.paint(stage, "round", Rect2(center - Vector2(12, 11), Vector2(24, 23)))
	stage.draw_rect(Rect2(center.x - 1, center.y - 7, 3, 7), Parts.INK)
	stage.draw_rect(Rect2(center.x, center.y, 1, 2), Parts.BRASS)
	stage.draw_rect(Rect2(center.x - 1, center.y + 3, 3, 2), Parts.INK)


func avoid(actor: Rect2) -> void:
	if notice.visible and not _last_modal:
		_find(actor)
