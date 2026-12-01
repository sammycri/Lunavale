extends RefCounted
## Layout for mining feedback. The scene owns damage, inventory, action and particle clocks.
const Layout = preload("res://scripts/combat_feedback_layout.gd")
const FONT_SIZE := 14
const RISE := 26.4
const WORLD_LIMIT := 96.0
const MAX_CORRECTION := 16.0
const CARD_INSET := Vector2(7, 4)
const CARD_COUNT_WIDTH := 35.0

var bar_layout := Layout.new()
var _notice_layout := Layout.new()
var _hud: NoticeHud

class NoticeHud extends Node2D:
	var rows: Array[Dictionary] = []
	var backdrop: StyleBoxFlat

	func _draw() -> void:
		var font := ThemeDB.fallback_font
		for row: Dictionary in rows:
			var area: Rect2 = row.placed
			if row.mode != "hud" or not row.group_leader or not area.has_area():
				continue
			draw_style_box(backdrop, area)
			var suffix := "  ×%d" % row.group_count if row.group_count > 1 else ""
			draw_string(font, area.position + Vector2(CARD_INSET.x, CARD_INSET.y + font.get_ascent(FONT_SIZE)),
				row.text + suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, row.color)

func install_hud(owner: Node, backdrop: StyleBoxFlat) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 7
	owner.add_child(layer)
	_hud = NoticeHud.new()
	_hud.backdrop = backdrop
	layer.add_child(_hud)

func wants_bars(started: bool, visible: bool, region: String, has_enemies: bool, tool: int, family: String) -> bool:
	return started and visible and region == "mine" and has_enemies and (tool == 3 or family == "pickaxe")

func hero_bounds(at: Vector2, sample: Dictionary, texture: Callable, prepared: Dictionary,
	pickaxe_active: bool) -> Array[Rect2]:
	if prepared.get("valid", false):
		var bounds := _notice_layout.hero_bounds(prepared.commands, prepared.texture)
		if not bounds.is_empty():
			return bounds
	if pickaxe_active:
		# Covers the legacy body and replaceable rig when there is no semantic pose.
		return [Rect2(at - Vector2(36, 57), Vector2(72, 67))]
	if not sample.is_empty():
		var scale: float = 47.0 / float(sample.scale_height)
		var source: Rect2 = sample.rect
		var registration := Vector2(sample.get("registration_offset", Vector2.ZERO)) - Vector2(sample.pivot)
		var destination := Rect2((at + registration * scale).round(), (source.size * scale).round())
		var bounds := _notice_layout.image_bounds(sample.path, source, destination, texture)
		if bounds.has_area():
			return [bounds]
	return [Rect2(at - Vector2(18, 47), Vector2(36, 47))]

func stamp_notice(particle: Dictionary, resource_id: String, source: Vector2, feet: Vector2,
	bounds: Array[Rect2], transform: Transform2D, safe: Rect2) -> void:
	var envelope := Rect2(feet - Vector2(18, 47), Vector2(36, 47))
	for rect: Rect2 in bounds:
		envelope = envelope.merge(rect)
	var desired := _text_rect(particle)
	var trajectory := Rect2(desired.position - Vector2(0, RISE), desired.size + Vector2(0, RISE))
	var lane := 0.0
	if trajectory.intersects(envelope.grow(Layout.MARGIN)):
		var left := Rect2(Vector2(envelope.position.x - Layout.GAP - desired.size.x, desired.position.y), desired.size)
		var right := Rect2(Vector2(envelope.end.x + Layout.GAP, desired.position.y), desired.size)
		var prefer_left := source.x < feet.x
		var requested := left if prefer_left else right
		var other := right if prefer_left else left
		var candidate := other if not safe.encloses(transform * requested) and safe.encloses(transform * other) else requested
		lane = candidate.position.x - desired.position.x
	particle["mineral_notice_id"] = resource_id
	particle["mineral_notice_envelope"] = envelope
	particle["mineral_notice_lane"] = lane

func holds_clock(particle: Dictionary) -> bool:
	var state: Dictionary = particle.get("mineral_notice_state", {})
	return state.get("mode") == "queued"

func mark_bounds(mark: Dictionary) -> Rect2:
	return Rect2(Vector2(mark.position) - Vector2(6, 6), Vector2(12, 8))

func layout_notices(particles: Array, transform: Transform2D, safe: Rect2, feet: Vector2,
	actor: Array[Rect2], marks: Array[Dictionary], screen_blockers: Array[Rect2]) -> Array[Dictionary]:
	_notice_layout.begin(transform, safe, feet)
	for bounds: Rect2 in actor:
		_notice_layout.block(_notice_layout.screen(bounds))
	for mark: Dictionary in marks:
		_notice_layout.block(_notice_layout.screen(mark_bounds(mark)))
	# Combat layout has already applied its padding to these blockers.
	_notice_layout.blockers.append_array(screen_blockers)
	var groups: Dictionary = {}
	var rows: Array[Dictionary] = []
	for particle: Dictionary in particles:
		if not particle.has("mineral_notice_id"):
			continue
		var rect := _text_rect(particle)
		rect.position.x += float(particle.mineral_notice_lane)
		var preferred := _notice_layout.screen(rect)
		var state: Dictionary = particle.get("mineral_notice_state", {})
		if state.is_empty():
			state = _initial(preferred, particle, marks)
		else:
			state = _continue(state, preferred, particle)
		var leader_index: int = groups.get(particle.text, -1)
		var shared: bool = state.mode != "world" and leader_index >= 0
		if shared:
			var leader: Dictionary = rows[leader_index]
			state = {"mode":"hud", "anchor":leader.placed, "locked":true}
			leader.group_count += 1
		var anchor: Rect2 = state.anchor
		var placed: Rect2 = _notice_layout.screen(anchor) if state.mode == "world" else anchor
		particle["mineral_notice_state"] = state
		if placed.has_area() and not shared:
			_notice_layout.block(placed)
			if state.mode == "hud":
				groups[particle.text] = rows.size()
		rows.append({"id":particle.mineral_notice_id, "text":particle.text, "color":particle.color,
			"mode":state.mode, "placed":placed, "local":_notice_layout.local(placed) if placed.has_area() else Rect2(),
			"group_leader":not shared, "group_count":1})
	return rows

func draw_notices(owner: Node2D, rows: Array[Dictionary]) -> void:
	var font := ThemeDB.fallback_font
	for row: Dictionary in rows:
		var area: Rect2 = row.local
		if row.mode == "world" and area.has_area():
			owner.draw_string(font, area.position + Vector2(0, font.get_ascent(FONT_SIZE)), row.text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, row.color)
	if is_instance_valid(_hud) and (not _hud.rows.is_empty() or not rows.is_empty()):
		_hud.rows = rows
		_hud.queue_redraw()

func _text_rect(particle: Dictionary) -> Rect2:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(str(particle.text), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	return Rect2(Vector2(particle.pos) - Vector2(width * .5, font.get_ascent(FONT_SIZE)),
		Vector2(width, font.get_height(FONT_SIZE)))

func _initial(preferred: Rect2, particle: Dictionary, marks: Array[Dictionary]) -> Dictionary:
	var safe: Rect2 = _notice_layout.safe
	var avoid: Array[Rect2] = _notice_layout.blockers
	var at_edge := preferred.position.x < safe.position.x or preferred.end.x > safe.end.x
	var choice := Rect2()
	if at_edge and preferred.size.x <= safe.size.x:
		var envelope := _notice_layout.screen(particle.mineral_notice_envelope)
		var lower: float = envelope.end.y
		for mark: Dictionary in marks:
			lower = maxf(lower, _notice_layout.screen(mark_bounds(mark)).end.y)
		var x := clampf(preferred.position.x, safe.position.x, safe.end.x - preferred.size.x)
		var below := Rect2(Vector2(x, ceilf(lower + Layout.GAP + 1.0)), preferred.size)
		if Layout.fits(below, safe, avoid):
			choice = below
	elif not at_edge:
		choice = _notice_layout._place_near_anchor(preferred, avoid)
	if choice.has_area() and choice.position.distance_to(preferred.position) <= WORLD_LIMIT:
		return {"mode":"world", "anchor":_notice_layout.local(choice), "locked":at_edge, "world_y":Vector2(particle.pos).y}
	return _hud_state(preferred.size)

func _hud_state(text_size: Vector2) -> Dictionary:
	var safe: Rect2 = _notice_layout.safe
	var size := text_size + CARD_INSET * 2.0 + Vector2(CARD_COUNT_WIDTH, 0)
	var wanted := Rect2(Vector2(safe.get_center().x - size.x * .5, safe.end.y - size.y - 8.0), size)
	var anchor := Layout.place(wanted, safe, _notice_layout.blockers)
	return {"mode":"hud" if anchor.has_area() else "queued", "anchor":anchor, "locked":true}

func _continue(state: Dictionary, preferred: Rect2, particle: Dictionary) -> Dictionary:
	var safe: Rect2 = _notice_layout.safe
	var avoid: Array[Rect2] = _notice_layout.blockers
	if state.mode != "world":
		var hud: Rect2 = state.anchor
		return state if hud.has_area() and Layout.fits(hud, safe, avoid) else _hud_state(preferred.size)
	var last: Rect2 = state.anchor
	var wanted := last
	if not state.locked:
		wanted.position.y += Vector2(particle.pos).y - float(state.world_y)
	var candidate: Rect2 = _notice_layout.screen(wanted)
	if Layout.fits(candidate, safe, avoid):
		state.anchor = wanted
	elif not Layout.fits(_notice_layout.screen(last), safe, avoid):
		var previous := _notice_layout.screen(last)
		var near := Layout.place(previous, safe.intersection(previous.grow(MAX_CORRECTION)), avoid)
		if not near.has_area() or near.position.distance_to(previous.position) > MAX_CORRECTION:
			return _hud_state(preferred.size)
		state.anchor = _notice_layout.local(near)
	state.world_y = Vector2(particle.pos).y
	return state
