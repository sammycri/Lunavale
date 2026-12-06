extends RefCounted
## Coordinator for the visible field instruments. No gameplay rules are
## stored here; owner callbacks still own navigation and inventory actions.
const Place := preload("place.gd")
const Vitals := preload("vitals.gd")
const Note := preload("note.gd")
const Belt := preload("belt.gd")
const Messages := preload("messages.gd")
const TOOLS = ["Enxada", "Sementes", "Regador", "Picareta", "Espada", "Vara", "Rede"]
var _place := Place.new()
var _vitals := Vitals.new()
var _note := Note.new()
var _belt := Belt.new()
var _messages := Messages.new()
var _ui: CanvasLayer
var _shell: Control
var _app: Node
var _large := false
var _measure := Vector2.ZERO
var _last_region := ""
var _touch := false
var _compact := false
var _reduced := false
var _mounted := false
var _menu_lock := false
var _top_dirty := true
var layout_count := 0
var _prompt := ""


func mount(ui: CanvasLayer) -> void:
	_ui = ui
	_shell = ui.root
	_app = ui.get_parent()
	_place.mount(ui, open.bind(&"show_social_calendar"))
	_vitals.mount(ui, open.bind(&"show_inventory"))
	_note.mount(ui, open.bind(&"show_journal"))
	_belt.mount(ui)
	_messages.mount(ui)
	_mounted = true


func draw_enemy_meter(stage: CanvasItem, at: Rect2, fraction: float) -> void:
	Vitals.Band.draw_subject(stage, at, fraction)


## The first shortcut press can be followed immediately by a touch.
## Materialize the case as soon as that first selection is committed.
func open_case_at(slot: int) -> void:
	if _belt.panel.visible or _ui.fishing_focus:
		return
	_ui._hud_selected_tool = slot
	_belt.open_at(slot)
	layout()


func draw_float(stage: CanvasItem, at: Vector2, depth: float, age: float) -> void:
	Messages.draw_float(stage, at, depth, age, _reduced)


func open(method: StringName) -> void:
	if not _app.has_method(method) or not _app.started or _ui.modal or _ui.fishing_focus:
		return
	_app.call(method)


func report(
	world: ValeWorld,
	tool: int,
	hint: String,
	objective: String,
	access: int,
	slots: Array,
	position: int
) -> void:
	_reduced = (
		_app.get("preferences") != null and bool(_app.preferences.values.get("reduced_effects", false))
	)
	var place: String = ValeWorld.NAMES.get(world.region, "Lunavale")
	if world.region == "mine":
		place = world.abyss_caption() if world.endless else "Mina da Aurora • %d" % world.floor_index
	var changed := _place.change(
		place,
		Game.season_index(),
		Game.season_name(),
		Game.day,
		Game.minutes,
		Game.weather_kind(),
		not world.interior_data.is_empty() or world.region == "mine",
		_reduced
	)
	if _vitals.change(
		Game.hp,
		Game.max_hp(),
		Game.energy,
		Game.max_energy(),
		Game.hunger,
		Game.money,
		_reduced or _last_region != world.region
	):
		changed = true
	var q := Game.current_quest()
	if objective.is_empty():
		objective = (
			"Concluída • abra o Diário para continuar"
			if Game.quest_ready()
			else str(q.get("objective", ""))
		)
	if _note.change(q.title, objective):
		changed = true
	_top_dirty = _top_dirty or changed
	var selected := tool if slots.is_empty() else position
	var caption := _item_caption(tool, selected, slots)
	_ui._hud_selected_tool = selected
	var show_caption := hint.is_empty()
	if _belt.change(slots, access, selected, caption, show_caption, _ui.fishing_focus):
		changed = true
	if _menu_lock != _ui.fishing_focus:
		_menu_lock = _ui.fishing_focus
		_place.disable(_menu_lock)
		_vitals.disable(_menu_lock)
	_prompt = hint
	if changed or _large != _ui.large_story_text:
		layout()
	else:
		refresh()
	if _ui.touch_hints:
		var controls: Control = _app.get("touch_controls")
		if controls and controls.has_method("reflect_hud"):
			var texture: Texture2D = (
				_ui.tool_icons[selected].texture if selected >= 0 and selected < 7 else null
			)
			controls.reflect_hud(texture, _ui._actor_on_screen, _ui.fishing_focus, _ui.large_story_text)
	_last_region = world.region


func _item_caption(tool: int, selected: int, slots: Array) -> String:
	if tool == 1:
		var count := Game.count(Game.selected_seed)
		return "%s ×%d" % [Game.item_name(Game.selected_seed), count]
	if tool >= 0 and tool < TOOLS.size():
		return TOOLS[tool]
	if selected >= 0 and selected < slots.size() and not slots[selected].is_empty():
		var slot: Dictionary = slots[selected]
		return "%s ×%d" % [Game.item_name(slot.id), slot.quantity]
	return ""


func _lay_reminder(car: Vector2, pad: int) -> void:
	var anchor := Vector2(pad + 3, pad + _place.panel.size.y + 2)
	var width := minf(car.x * .62, 285 if _compact else 311)
	if car.y < 309 and _large and not _touch:
		width = maxf(width, _vitals.panel.position.x - anchor.x - 2)
	_note.lay(width, _compact, _large, anchor)
	if not _compact:
		return
	var note: Label = _ui.quest_label
	var breakpoints: Array[Rect2]
	if _touch:
		for key: String in ["inventory", "journal", "pause"]:
			var rect: Rect2 = _ui._touch_rects[key]
			breakpoints.append(Rect2(rect.position - _shell.position, rect.size))
	else:
		breakpoints.append(_ui.pause_button.get_rect())
	breakpoints.append(_vitals.panel.get_rect())
	for panel: Rect2 in breakpoints:
		if note.get_rect().grow(1).intersects(panel):
			note.position.y = panel.end.y + 3
	if _touch and _ui._touch_rects.has("run"):
		var button: Rect2 = _ui._touch_rects.run
		button.position -= _shell.position
		if note.get_rect().grow(1).intersects(button):
			var limit := (
				_vitals.panel.position.x - 3
				if _vitals.panel.get_rect().end.y > note.position.y
				else car.x - 4
			)
			var low: Rect2 = _ui._touch_rects.interact
			var y := note.position.y
			_note.lay(minf(limit - 3, 338), true, _large, note.position)
			if note.get_rect().grow(1).intersects(button):
				var pos := Vector2(ceilf(button.end.x) + 3, y)
				_note.lay(minf(limit, low.position.x - _shell.position.x) - pos.x - 3, true, _large, pos)


func _update_text() -> bool:
	return _messages.changed(
		_prompt,
		_ui.fishing_focus,
		_ui.fishing_bite,
		_ui.toast_label.visible,
		_ui._pickup_notice_active,
		_ui.modal
	)


func refresh() -> void:
	if not _mounted:
		return
	if _update_text():
		layout()
	else:
		_messages.hint.visible = _messages.allowed_hint(_ui.touch_hints)


func avoid(body: Rect2) -> void:
	var local := Rect2(body.position - _shell.global_position, body.size)
	_messages.avoid(local)


func layout() -> void:
	if not _mounted:
		return
	layout_count += 1
	var car: Vector2 = _shell.size
	if car.x < 330 or car.y < 180:
		return
	var buttons_active: bool = (
		_ui.touch_hints and _ui._touch_rects.has("inventory") and _ui._touch_rects.has("dash")
	)
	_top_dirty = (
		_top_dirty or _measure != car or buttons_active != _touch or _large != _ui.large_story_text
	)
	_measure = car
	_touch = buttons_active
	_large = _ui.large_story_text
	_compact = car.x < (770 if _touch else 690) or car.y < 375
	_ui._compact_hud = _compact
	var pad := 6 if _compact else 10
	var margin := Vector2(pad, pad)
	var side := minf(car.x * .48, 276 if _large else 259)
	var right := minf(220, car.x * .46)
	var strip := Vector2(5, car.x - 5)
	var buttons: Array[Rect2]
	if _touch:
		var left: Rect2 = _ui._touch_rects.inventory
		var other: Rect2 = _ui._touch_rects.pause
		side = minf(side, left.position.x - _shell.position.x - pad - 4)
		right = minf(right, car.x - (other.end.x - _shell.position.x) - pad - 4)
		var analog: Rect2 = _ui._touch_rects.joystick
		var dash: Rect2 = _ui._touch_rects.dash
		strip = Vector2(analog.end.x - _shell.position.x + 4, dash.position.x - _shell.position.x - 4)
		for rec: Rect2 in _ui._touch_rects.values():
			buttons.append(Rect2(rec.position - _shell.position, rec.size))
	if _top_dirty:
		_place.lay(side, _compact, _large, margin)
		_vitals.lay(right, _compact, _large, Vector2(car.x - pad, pad))
		_lay_reminder(car, pad)
		_top_dirty = false
	_belt.lay(strip.x, strip.y, car.y - pad, _compact, _large, _touch)
	var occupied: Array[Rect2]
	for widget: Control in [
		_place.panel, _vitals.panel, _ui.pause_button, _ui.quest_label, _belt.panel, _belt.label
	]:
		if widget.visible:
			occupied.append(_belt.bounds() if widget == _belt.panel else widget.get_rect())
	var bottom := _belt.panel.position.y if _belt.panel.visible else car.y - pad
	_ui._notice_bottom = bottom
	_update_text()
	var body: Rect2 = _ui._actor_on_screen
	_messages.lay(
		car,
		strip,
		bottom,
		_compact,
		_large,
		_touch,
		occupied,
		buttons,
		Rect2(body.position - _shell.global_position, body.size)
	)
