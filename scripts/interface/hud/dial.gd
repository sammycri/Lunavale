extends Control
## A small view of the original farm shows the weather beyond the door.
## All motion is tied to the gameplay clock, which stops while paused.
const Parts := preload("parts.gd")
const STATES = ["dawn", "day", "day", "dusk", "evening", "night", "night"]
const BANDS = [420, 580, 925, 1054, 1140, 1230, 1440]
const LIGHT = [
	Color(1, .88, .77),
	Color.WHITE,
	Color(1, .98, .88),
	Color(1, .74, .58),
	Color(.70, .71, .86),
	Color(.54, .64, .81),
	Color(.54, .64, .81)
]
const INTERVAL := 0.32
const OPEN := Vector2(11, 10)
var season := 0
var weather := "clear"
var minute := -1
var phase := 0
var still := true


func reflect(s: int, w: String, time: float, reduced: bool) -> void:
	var tick := 0 if reduced or w == "clear" else floori(time / INTERVAL)
	var mark := int(time)
	if s == season and w == weather and mark == minute and tick == phase and still == reduced:
		return
	season = s
	weather = w
	minute = mark
	phase = tick
	still = reduced
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(size.x / 60.0, size.y / 62.0))
	Parts.at(self, "rim", Vector2.ZERO)
	var index := 0
	while index < BANDS.size() - 2 and minute > BANDS[index + 1]:
		index += 1
	var fade := smoothstep(float(BANDS[index]), float(BANDS[index + 1]), float(minute))
	var tint: Color = LIGHT[index].lerp(LIGHT[index + 1], fade)
	Parts.at(self, STATES[index], OPEN)
	if fade > 0 and STATES[index] != STATES[index + 1]:
		Parts.at(self, STATES[index + 1], OPEN, Color(1, 1, 1, fade))
	var clouded := weather == "rain" or weather == "snow"
	if clouded:
		Parts.at(self, "cloudy", OPEN, Color(tint, .74))
	if minute < 1125:
		var a := clampf(float(minute - 365) / 760.0, 0, 1)
		var aim := Vector2(6.0 + 27.0 * a, 24.0 - 16 * sin(a * PI))
		Parts.center(self, "sun", OPEN + aim, Color(1, 1, 1, .58 if clouded else 1.0))
	else:
		var b := clampf(float(minute - 1125) / 400.0, 0, 1)
		var aim := Vector2(6.0 + 23.0 * b, 24.0 - 15 * sin(b * PI))
		var stars := smoothstep(1125.0, 1230.0, float(minute))
		for pos: Vector2 in [Vector2(14, 7), Vector2(27, 6), Vector2(33, 12), Vector2(9, 13)]:
			Parts.at(self, "flake", OPEN + pos, Color(1, 1, 1, stars))
		Parts.center(self, "moon", OPEN + aim, Color(1, 1, 1, .65 if clouded else 1.0))
	if clouded:
		Parts.at(self, "cloud", OPEN + Vector2(7, 9), tint)
		Parts.at(self, "cloud", OPEN + Vector2(19, 12), tint)
	if weather == "wind":
		Parts.at(self, "cloud", OPEN + Vector2(19, 12), tint)
	Parts.at(self, "orchard" + str(season), OPEN, tint)
	if minute >= 1100:
		# A single bright pane in the house, after dusk.
		var warm := smoothstep(1100.0, 1210.0, float(minute))
		draw_rect(Rect2(OPEN + Vector2(27, 27), Vector2(2, 2)), Color(1, .77, .35, warm))
	if weather == "wind":
		for i: int in 2:
			var x := float(posmod(phase * 2 + 11 * i, 22) + 5)
			Parts.at(self, "gust", OPEN + Vector2(x, 13 + 8 * i), Color(1, 1, 1, .83))
	if clouded:
		var rain := weather == "rain"
		for i: int in 6 if rain else 10:
			var step := posmod(phase * (2 if rain else 1) + i * 9, 18)
			var x := 8 + posmod(i * 13 - (step / 4 if rain else step / 6), 23)
			Parts.at(
				self,
				"drip" if rain else "flake",
				OPEN + Vector2(x, 14 + step),
				Color(1, 1, 1, .83 if rain else .95)
			)
	draw_set_transform(Vector2.ZERO)
