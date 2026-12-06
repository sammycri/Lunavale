extends RefCounted
## A paper bookmark carrying one story heading and its next action.
const Parts := preload("parts.gd")
var _goal: Label
var _heading: Label
var _mark: TextureRect
var _tab: Button
var _arrow: Label
var _style: StyleBoxTexture
var _heading_text := ""


func mount(ui: CanvasLayer, action: Callable) -> void:
	_goal = ui.quest_label
	_goal.name = "PinnedStory"
	Parts.typeface(_goal, Parts.Atelier.body_font(), 13, Parts.CHARCOAL)
	_goal.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_style = Parts.skin("note", 10)
	_goal.add_theme_stylebox_override("normal", _style)
	_heading = Label.new()
	Parts.mount(_goal, _heading)
	Parts.typeface(_heading, Parts.Atelier.heading_font(), 13, Parts.CLAY)
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mark = Parts.stamp(_goal, "quill16")
	_arrow = Label.new()
	_arrow.text = "›"
	Parts.mount(_goal, _arrow)
	Parts.typeface(_arrow, Parts.Atelier.button_font(), 15, Parts.CLAY)
	_tab = Parts.tab(_goal, "OpenJournal", action, "Abrir o diário")
	# Keep the note's actor-proximity transparency independent from hover.
	Parts.tone_button(_tab, _mark)


func change(title: String, what: String) -> bool:
	if what == _goal.text and _heading_text == title:
		return false
	_goal.text = what
	_heading_text = title
	_heading.text = title
	_tab.tooltip_text = "%s\n%s\nAbrir o diário" % [title, what]
	_tab.accessibility_description = title + ". " + what
	return true


func lay(max_width: float, small: bool, large: bool, position: Vector2) -> void:
	var pt := 16 if large else 14
	var body_pt := (15 if small else 17) if large else 13 if small else 14
	var title := Parts.Atelier.heading_font()
	var body := Parts.Atelier.body_font()
	var pad := 9 if small else 12
	var left := pad + 17
	var body_left := pad + 16 if small else pad
	var edge := body_left + pad + (5 if small else 0)
	var copy := "" if small else _heading_text
	_heading.visible = not small
	Parts.size_type(_heading, pt)
	Parts.size_type(_goal, body_pt)
	var heading_w := Parts.text_width(title, pt, copy) + left + 20
	var body_w := Parts.text_width(body, body_pt, _goal.text) + edge + 2
	var w := ceilf(minf(max_width, maxf(heading_w, body_w)))
	# Reflow a hanging word by trimming spare paper. Both lines keep
	# the same height or improve at the final width.
	var first_h := Parts.measure(title, pt, copy, w - left - 20).y
	var second_h := Parts.measure(body, body_pt, _goal.text, w - edge).y
	if w >= max_width - 1:
		var lower := floorf(w * .65)
		var upper := w
		for i in 4:
			var mid := ceilf((lower + upper) * .5)
			if (
				Parts.measure(title, pt, copy, mid - left - 20).y <= first_h
				and Parts.measure(body, body_pt, _goal.text, mid - edge).y <= second_h
			):
				upper = mid
			else:
				lower = mid
		w = minf(w, upper + 2)
	var title_width := w - left - 20
	var h1 := 0.0 if small else maxf(16, Parts.measure(title, pt, copy, title_width).y)
	var h2 := Parts.measure(body, body_pt, _goal.text, w - edge).y
	# Where the small quill occupies the margin, line the copy up with
	# the heading if it still fits without an additional row.
	if not small and Parts.measure(body, body_pt, _goal.text, title_width).y <= h2:
		body_left = left
		edge = left + 20
		if h2 > ceilf(body.get_height(body_pt)):
			for shortfall: int in [38, 24, 12]:
				if Parts.measure(body, body_pt, _goal.text, title_width - shortfall).y <= h2:
					edge += shortfall
					break
	var margin := 5 if small else 6
	var top := margin + h1
	_style.set_content_margin(SIDE_TOP, top)
	_style.set_content_margin(SIDE_BOTTOM, margin)
	_style.set_content_margin(SIDE_LEFT, body_left)
	_style.set_content_margin(SIDE_RIGHT, edge - body_left)
	Parts.place(_goal, position.x, position.y, w, top + h2 + margin)
	Parts.place(_heading, left, 6, title_width, h1)
	var line_height := body.get_height(body_pt) if small else h1
	Parts.place(_mark, pad, 6 + (line_height - 12) * .5, 12, 12)
	Parts.place(_arrow, w - 14, 6, 8, line_height)
	Parts.place(_tab, 0, 0, w, top + h2 + margin)
