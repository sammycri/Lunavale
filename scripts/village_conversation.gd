extends HBoxContainer

const Widgets := preload("res://scripts/ui_components.gd")
const Portrait := preload("res://scripts/dialogue_portrait.gd")
const LINE_COLOR := Color("f3e9d9")
const SHADE_COLOR := Color("cdbcae")
const FRAME_MARGIN := 13
const PORTRAIT_WIDTH := 102
const PORTRAIT_PADDING := 6
const COLUMN_GAP := 16
# Header, primary actions, footer, spacing and frame in a compact conversation.
const COMPACT_FRAME_HEIGHT := 150.0
const SUBJECT_GAP := 6
const SPEAKER_TONES := {
	"celia": Color("f3cf9d"),
	"bento": Color("f5b58e"),
	"iara": Color("b9ded8"),
	"rony": Color("d3dcab"),
}

var content: VBoxContainer
var footer: Label
var _reading: Label
var _subject_widths := PackedFloat32Array()
var _subject_height := 0.0

static func frame_style() -> StyleBoxFlat:
	var style := Widgets.box(Color(0.125, 0.103, 0.095, 0.97), Color("9e8068"), 0)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 4)
	style.shadow_color = Color(0.04, 0.03, 0.025, 0.48)
	style.set_corner_radius_all(8)
	return style

func configure(speaker: String, speaker_id: String, source: Texture2D, frames: Array[Dictionary],
		line: String, choices: Array[Dictionary], line_size: int, action_size: int, on_close: Callable) -> void:
	add_theme_constant_override("separation", COLUMN_GAP)
	var accent: Color = SPEAKER_TONES.get(speaker_id, Color("ead2ac"))
	_add_portrait(speaker_id, source, frames, accent)

	content = Widgets.vertical(self, 7)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var header := Widgets.horizontal(content, 8)
	var nameplate := Widgets.label(speaker, maxi(23, line_size + 1), accent, true)
	nameplate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nameplate.size_flags_vertical = Control.SIZE_EXPAND_FILL
	header.add_child(nameplate)
	var close := _button({"label":"×", "callback":on_close}, 20, 40, accent, false)
	close.name = "CloseScreen"
	close.custom_minimum_size.x = 40
	close.tooltip_text = "Voltar · Esc / B"
	header.add_child(close)

	var reading := Widgets.scroll(content)
	reading.name = "ConversationReading"
	reading.custom_minimum_size.y = 49
	var paragraphs := Widgets.vertical(reading, 7)
	var text := Widgets.label(line, line_size, LINE_COLOR, true)
	_reading = text
	text.name = "NarrativeText"
	text.add_theme_constant_override("line_spacing", 2)
	paragraphs.add_child(text)

	var topics: Array[Button] = []
	if choices.size() > 2:
		var flow := HFlowContainer.new()
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		flow.add_theme_constant_override("h_separation", SUBJECT_GAP)
		flow.add_theme_constant_override("v_separation", 5)
		paragraphs.add_child(flow)
		for index: int in range(1, choices.size() - 1):
			var topic := _button(choices[index], action_size, 33, accent, false)
			var caption_width := ThemeDB.fallback_font.get_string_size(topic.text, HORIZONTAL_ALIGNMENT_LEFT,
				-1, action_size).x
			topic.custom_minimum_size.x = clampf(ceilf(caption_width) + 22.0, 74.0, 242.0)
			_subject_widths.append(topic.custom_minimum_size.x)
			_subject_height = maxf(_subject_height, topic.get_combined_minimum_size().y)
			flow.add_child(topic)
			Widgets.keep_focus_visible(reading, topic)
			topics.append(topic)

	var pinned: Array[Button] = []
	if not choices.is_empty():
		var actions := Widgets.horizontal(content, 8)
		actions.name = "ConversationActions"
		var main := _button(choices[0], action_size, 43, accent, true)
		main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(main)
		pinned.append(main)
		if choices.size() > 1:
			var last := _button(choices.back(), action_size, 43, accent, false)
			last.custom_minimum_size.x = 92
			actions.add_child(last)
			pinned.append(last)

	footer = Widgets.label("", 11, SHADE_COLOR, true)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(footer)
	var route: Array[Control] = [close, reading]
	route.append_array(topics)
	route.append_array(pinned)
	_link_focus(route)
	if pinned.size() > 1:
		pinned[0].focus_neighbor_right = pinned[0].get_path_to(pinned[1])
		pinned[1].focus_neighbor_left = pinned[1].get_path_to(pinned[0])
	_initial_focus(reading, text, pinned[0] if not pinned.is_empty() else close)

func extra_height(panel_width: float, preferred_height: float) -> float:
	var span := panel_width - 2 * FRAME_MARGIN - PORTRAIT_WIDTH - 2 * PORTRAIT_PADDING - COLUMN_GAP - 12.0
	if _subject_widths.is_empty():
		# Fit three complete lines in a compact conversation, accounting for the
		# scroll track during initial layout. Longer speeches keep their scrolling.
		var font := _reading.get_theme_font("font")
		var point := _reading.get_theme_font_size("font_size")
		var flags := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
		var text_size := font.get_multiline_string_size(_reading.text, HORIZONTAL_ALIGNMENT_LEFT, maxf(1, span), point, 3, flags)
		var reserved := preferred_height - COMPACT_FRAME_HEIGHT
		return maxf(0.0, text_size.y + 2 * _reading.get_theme_constant("line_spacing") - reserved)
	if panel_width < 700.0:
		return 0.0
	var rows := 1
	var used := 0.0
	for width: float in _subject_widths:
		if used > 0.0 and used + SUBJECT_GAP + width > span:
			rows += 1
			used = 0.0
		used += width if used == 0.0 else SUBJECT_GAP + width
	return (rows - 1) * (_subject_height + 5.0)

func _add_portrait(speaker_id: String, source: Texture2D, frames: Array[Dictionary], accent: Color) -> void:
	var tray := PanelContainer.new()
	tray.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var edge := Widgets.box(Color("4a352e").lerp(accent, 0.07), accent.darkened(0.55), PORTRAIT_PADDING)
	edge.set_corner_radius_all(6)
	tray.add_theme_stylebox_override("panel", edge)
	add_child(tray)
	var image: TextureRect
	if frames.is_empty():
		image = TextureRect.new()
		image.texture = Portrait.resident_bust(speaker_id, source)
	else:
		var animated := Portrait.new()
		animated.play(frames)
		image = animated
	image.name = "VillagePortrait"
	image.custom_minimum_size = Vector2(PORTRAIT_WIDTH, 118)
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.add_child(image)

static func _button(option: Dictionary, font: int, height: int, accent: Color, primary: bool) -> Button:
	var button := Widgets.action(str(option.label), option.callback, Vector2(0, height))
	button.add_theme_font_size_override("font_size", font)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var fill := accent if primary else Color("3b2e27")
	var text := Color("281e17") if primary else LINE_COLOR
	var frame := Widgets.box(fill, accent.darkened(0.48), 8)
	var hover: StyleBoxFlat = frame.duplicate()
	hover.bg_color = fill.lightened(0.11)
	hover.border_color = accent
	var pressed: StyleBoxFlat = hover.duplicate()
	pressed.bg_color = fill.darkened(0.11)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, text)
	button.add_theme_stylebox_override("normal", frame)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	var focus := Widgets.box(Color.TRANSPARENT, Color("ffe1ab"), 0)
	focus.set_border_width_all(2)
	button.add_theme_stylebox_override("focus", focus)
	return button

func _link_focus(route: Array[Control]) -> void:
	for index: int in route.size():
		var widget := route[index]
		var previous := route[posmod(index - 1, route.size())]
		var next := route[(index + 1) % route.size()]
		widget.focus_previous = widget.get_path_to(previous)
		widget.focus_next = widget.get_path_to(next)
		widget.focus_neighbor_top = widget.get_path_to(previous)
		widget.focus_neighbor_bottom = widget.get_path_to(next)

func _initial_focus(reading: ScrollContainer, text: Label, action: Button) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion():
		return
	reading.scroll_vertical = 0
	if reading.get_global_rect().end.y + 1.0 < text.get_global_rect().end.y:
		reading.grab_focus()
	else:
		action.grab_focus()
