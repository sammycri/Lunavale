extends RefCounted
const Parts := preload("parts.gd")
const Band := preload("band.gd")
const SIGNS := ["heart", "leaf", "bread"]
const NAMES := ["Vida", "Energia", "Saciedade"]
const WIDTH := [120, 144, 168]
var panel: PanelContainer
var _base: Control
var _channels: TextureRect
var _bands: Array[Band]
var _measures: Array[ProgressBar]
var _icons: Array[TextureRect]
var _numbers: Array[Label]
var _recorded: Array[Vector2i]
var _money: Panel
var _caption: Label
var _penny: TextureRect
var _wallet: Button
var _pause: Button
var _pause_icon: TextureRect
var _value := -1
var _limit := 0
var _last_style := -1


func mount(ui: CanvasLayer, action: Callable) -> void:
	panel = ui._stats_panel
	panel.name = "Gauges"
	_base = Parts.pane(panel)
	_channels = Parts.stamp(_base, "meter144")
	_base.move_child(_channels, 0)
	for i: int in 3:
		var progress: ProgressBar = ui.bars[i]
		progress.mouse_filter = Control.MOUSE_FILTER_PASS
		progress.add_theme_stylebox_override("fill", Parts.clear())
		progress.add_theme_stylebox_override("background", Parts.clear())
		progress.accessibility_name = NAMES[i]
		_measures.append(progress)
		_recorded.append(Vector2i(-1, -1))
		var band := Band.new()
		band.kind = i
		Parts.mount(progress, band)
		_bands.append(band)
		_icons.append(Parts.stamp(_base, SIGNS[i] + "16"))
		var count := Label.new()
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Parts.mount(_base, count)
		Parts.typeface(count, Parts.Atelier.button_font(), 12, Parts.INK)
		_numbers.append(count)
	_money = Panel.new()
	_money.add_theme_stylebox_override("panel", Parts.skin("enamel", 9))
	Parts.mount(_base, _money)
	_base.move_child(_money, 0)
	_caption = ui.status_label
	_caption.reparent(_money)
	Parts.typeface(_caption, Parts.Atelier.button_font(), 13, Parts.INK)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_penny = Parts.stamp(_money, "gold16")
	_wallet = Parts.tab(_money, "OpenPack", action, "Abrir a mochila")
	Parts.tone_button(_wallet, _money)
	_pause = ui.pause_button
	_pause.text = ""
	_pause.tooltip_text = "Pausa"
	_pause.accessibility_name = "Pausa"
	Parts.silent(_pause)
	var cover := Parts.stamp(_pause, "round")
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Parts.tone_button(_pause, cover)
	_pause_icon = Parts.stamp(_pause, "pause12")


func _one(i: int, actual: float, total: float, instant: bool) -> void:
	var sample := Vector2i(ceili(actual), ceili(total))
	if _recorded[i] != sample:
		_recorded[i] = sample
		_numbers[i].text = str(sample.x)
		var copy := "%s · %d de %d" % [NAMES[i], sample.x, sample.y]
		_measures[i].accessibility_description = copy
		_measures[i].tooltip_text = copy
		_numbers[i].modulate = Color("ffd690") if sample.x <= ceilf(total * .15) else Color.WHITE
	var ratio := clampf(actual / maxf(total, 1), 0, 1)
	_bands[i].change(ratio, instant)
	_measures[i].value = ratio * 100


func change(
	hp: float, max_hp: float, stamina: float, max_stamina: float, food: float, money: int, instant: bool
) -> bool:
	_one(0, hp, max_hp, instant)
	_one(1, stamina, max_stamina, instant)
	_one(2, food, 100.0, instant)
	if money == _value:
		return false
	_value = money
	_caption.text = str(money)
	_wallet.tooltip_text = "%d ouros\nAbrir a mochila" % money
	_wallet.accessibility_description = "%d ouros" % money
	return true


func lay(room: float, small: bool, large: bool, edge: Vector2) -> void:
	var form := 2 if large else 0 if small else 1
	while form > 0 and WIDTH[form] > room:
		form -= 1
	var dim: int = WIDTH[form]
	var key := "meter" + str(dim)
	var side := Parts.region(key).size
	var px := edge.x - side.x
	var face: Font = Parts.Atelier.button_font()
	var pt := 12 + form
	var money_pt := 13 if not large else 15
	var money_w := minf(room, maxf(56, Parts.text_width(face, money_pt, _caption.text) + 35))
	var money_h := 26 if not large else 29
	if form != _last_style:
		_channels.texture = Parts.tile(key)
		_last_style = form
	Parts.place(panel, px, edge.y, side.x, side.y + money_h - 3)
	Parts.place(_channels, 0, 0, side.x, side.y)
	for i: int in 3:
		var mid := roundf(side.y * (.256 + .256 * i))
		var h := float([7, 9, 11][form])
		var x := ceilf(.184 * side.x)
		var w := floorf(.492 * side.x)
		Parts.place(_measures[i], x, mid - floorf(h / 2), w, h)
		Parts.place(_bands[i], 0, 0, w, h)
		var iw := 12 if not form else 16
		_icons[i].texture = Parts.tile(SIGNS[i] + str(iw))
		Parts.place(_icons[i], floorf(.137 * side.x) - iw * .5, mid - iw * .5, iw, iw)
		Parts.size_type(_numbers[i], pt)
		var num_height := face.get_height(pt)
		Parts.place(
			_numbers[i], floorf(side.x * .699), mid - num_height / 2, roundf(side.x * .204), num_height
		)
	Parts.size_type(_caption, money_pt)
	Parts.place(_money, side.x - money_w - 5, side.y - 3, money_w, money_h)
	Parts.place(_caption, 25, 0, money_w - 35, money_h)
	Parts.place(_penny, 7, (money_h - 16) * .5, 16, 16)
	Parts.place(_wallet, 0, 1, money_w, money_h)
	var diam := 38 if small else 42
	Parts.place(_pause, px - diam - 4, edge.y + (side.y - diam) / 2, diam, diam)
	Parts.place(_pause_icon, (diam - 12) / 2, (diam - 12) / 2 - 1, 12, 12)


func disable(block: bool) -> void:
	if _wallet.disabled != block:
		_wallet.disabled = block
