extends RefCounted
## Location plate. Opening the calendar uses the same route as the social menu.
const Parts := preload("parts.gd")
const Dial := preload("dial.gd")
const Weather := preload("res://scripts/vale_weather.gd")
var _base: Control
var _frame: Panel
var panel: PanelContainer
var _place: Label
var _clock: Label
var _arrow: Label
var _watch: Dial
var _agenda: Button
var _date := ""
var _hour := ""
var _weather_name := ""
var _previous_day := -1
var _previous_mark := -1
var _previous_inside := false
var _previous_climate := ""
var _body_width := 1.0
var _clock_size := 13
var _extra := false
var _narrow_date := false


func mount(ui: CanvasLayer, action: Callable) -> void:
	panel = ui._location_panel
	panel.name = "TimeAndPlace"
	_base = Parts.pane(panel)
	_place = ui.location_label
	_clock = ui.time_label
	_frame = Panel.new()
	_frame.add_theme_stylebox_override("panel", Parts.skin("enamel", 10))
	Parts.mount(_base, _frame)
	_base.move_child(_frame, 0)
	_watch = Dial.new()
	_watch.name = "Orchard"
	Parts.mount(_base, _watch)
	Parts.typeface(_place, Parts.Atelier.heading_font(), 16, Parts.INK)
	_place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Parts.typeface(_clock, Parts.Atelier.body_font(), 13, Parts.SKY)
	_clock.autowrap_mode = TextServer.AUTOWRAP_OFF
	_arrow = Label.new()
	_arrow.text = "›"
	Parts.mount(_base, _arrow)
	Parts.typeface(_arrow, Parts.Atelier.button_font(), 15, Parts.BRASS)
	_agenda = Parts.tab(_base, "OpenCalendar", action, "Abrir a agenda")
	Parts.tone_button(_agenda, _base)


func change(
	name: String,
	season: int,
	season_name: String,
	day: int,
	minute: float,
	climate: String,
	inside: bool,
	reduced: bool
) -> bool:
	_watch.reflect(season, climate, minute, reduced)
	var dirty := (
		_place.text != name
		or day != _previous_day
		or inside != _previous_inside
		or climate != _previous_climate
	)
	if dirty:
		_previous_day = day
		_previous_inside = inside
		_previous_climate = climate
		_place.text = name
		_date = "%s %d" % [season_name, day]
		_weather_name = Weather.LABELS.get(climate, "tempo firme")
		var forecast := _weather_name + (" lá fora" if inside else "")
		var description := "%s\n%s, dia %d · %s" % [name, season_name, day, forecast]
		_agenda.tooltip_text = "%s\nAbrir a agenda" % description
		_agenda.accessibility_description = description
	if int(minute) != _previous_mark or dirty:
		_previous_mark = int(minute)
		_hour = "%02d:%02d" % [int(minute) / 60, int(minute) % 60]
		_caption()
	return dirty


func _caption() -> void:
	if _narrow_date:
		_clock.text = "Dia %d · %s" % [_previous_day, _hour]
	else:
		_clock.text = "%s · %s" % [_date, _hour] + ("  ·  " + _weather_name if _extra else "")


func lay(max_width: float, small: bool, large: bool, margin: Vector2) -> void:
	var pt := 19 if large else 15 if small else 17
	_clock_size = 15 if large else 12 if small else 13
	var title := Parts.Atelier.heading_font()
	var body := Parts.Atelier.body_font()
	var watch_width := 46 if small else 60
	var inset := watch_width + 2
	var desc := "%s · 00:00" % _date
	var widest := desc
	if _previous_climate != "clear":
		widest += "  ·  " + _weather_name
	var ideal := maxf(
		Parts.text_width(body, _clock_size, widest) + 4, Parts.text_width(title, pt, _place.text)
	)
	var width := floorf(minf(max_width, maxf(ideal + inset + 18, 149)))
	_body_width = width - inset - 18
	var lower_limit := 16 if large else 14
	while pt > lower_limit and Parts.text_width(title, pt, _place.text) > _body_width:
		pt -= 1
	_extra = (
		_previous_climate != "clear" and Parts.text_width(body, _clock_size, widest) + 4 <= _body_width
	)
	_narrow_date = Parts.text_width(body, _clock_size, desc) > _body_width
	if _narrow_date and not large and _clock_size > 11:
		_clock_size -= 1
		_narrow_date = Parts.text_width(body, _clock_size, desc) > _body_width
	_caption()
	Parts.size_type(_place, pt)
	Parts.size_type(_clock, _clock_size)
	var h1 := Parts.measure(title, pt, _place.text, _body_width).y
	var h2 := ceilf(body.get_height(_clock_size))
	var total := h1 + h2
	var watch_height := watch_width + 2
	var extra := 12 if small else 14
	var height := maxf(watch_height, total + extra)
	var top := floorf((height - total) / 2.0)
	Parts.place(panel, margin.x, margin.y, width, height)
	Parts.place(
		_frame,
		watch_width * .46,
		(height - total - extra) / 2.0,
		width - floorf(watch_width * .46),
		total + extra
	)
	Parts.place(_place, inset, top - 1, _body_width, h1)
	Parts.place(_clock, inset, top + h1, _body_width, h2)
	Parts.place(_watch, 0, (height - watch_height) / 2.0, watch_width, watch_height)
	Parts.place(_arrow, width - 14, top + h1, 6, h2)
	Parts.place(_agenda, 0, 0, width, height)


func disable(block: bool) -> void:
	if _agenda.disabled != block:
		_agenda.disabled = block
