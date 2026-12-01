extends RefCounted

const Lakeshore := preload("res://scripts/e3_lake_sereno.gd")
const Waymark := preload("res://scripts/world_waymark.gd")
const DECK := Rect2(1088, 672, 192, 64)
const DECK_LANTERN := Vector2(1116, 684)
const LANTERN_ID := "marsh_lantern"
const TRAIL_SIGNS := {
	"marsh_patrol_sign": {"foot": Vector2(542, 589), "label": "Patrulha de Rony",
		"direction": Vector2(0.707, -0.707), "width": 116, "stones": []},
	"marsh_cottage_sign": {"foot": Vector2(1094, 550), "label": "Casa das Marés",
		"direction": Vector2(0.707, -0.707), "width": 104, "stones": []},
	"marsh_pier_sign": {"foot": Vector2(968, 653), "label": "Remanso",
		"direction": Vector2.RIGHT, "width": 83, "stones": [Vector2(921, 675), Vector2(1072, 704)]},
}
const WEST_POST_ID := "marsh_west_post"
const WEST_POST := {"foot": Vector2(165, 590), "label": "Bosque dos Sussurros",
	"direction": Vector2.LEFT, "width": 126, "stones": [Vector2(166, 544)]}

const WATER_COLORS: Array[Color] = [Color("8e8d62"), Color("577a6b"), Color("416b6c"), Color("30545e")]
const PLANKS: Array[Color] = [Color("8b7655"), Color("947f5d"), Color("806d50"), Color("a18b63")]
const REMANSO_BANK := Rect2(1108, 572, 120, 324)
const REEDS := [Vector2(1154, 642), Vector2(1149, 759), Vector2(1160, 768), Vector2(1147, 779),
	Vector2(1160, 816), Vector2(1169, 824), Vector2(1179, 894), Vector2(1230, 988),
	Vector2(1223, 576), Vector2(1237, 576), Vector2(1382, 578), Vector2(1390, 585)]
const PADS := [Vector2(1200, 651), Vector2(1209, 656), Vector2(1254, 639), Vector2(1192, 780),
	Vector2(1202, 785), Vector2(1223, 789), Vector2(1268, 803), Vector2(1176, 751),
	Vector2(1307, 744), Vector2(1325, 754), Vector2(1219, 913), Vector2(1242, 900)]

static func draw_inlays(canvas: CanvasItem) -> void:
	Waymark.draw_direction_inlays(canvas, TRAIL_SIGNS)
	Waymark.draw_direction_inlays(canvas, {WEST_POST_ID: WEST_POST})

static func draw_water(canvas: Node2D, layers: Array[Dictionary]) -> void:
	Lakeshore.draw_water(canvas, layers, Color("426b72"), Color("66877e"))
	_draw_remanso_bank(canvas, layers[2].faces[0])
	for pad: Vector2 in PADS:
		canvas.draw_rect(Rect2(pad + Vector2(-5, -1), Vector2(10, 4)), Color("344e41"))
		canvas.draw_rect(Rect2(pad + Vector2(-3, -3), Vector2(7, 5)), Color("79905f"))
		canvas.draw_rect(Rect2(pad + Vector2(1, -1), Vector2(3, 1)), Color("496351"))
	for at: Vector2 in REEDS:
		_draw_reeds(canvas, at)

static func draw_pier(canvas: Node2D) -> void:
	var at := DECK.position
	# The existing path narrows into this landing. Worn banks follow the
	# sides of the path and leave the approach and the deck's walking area clear.
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-52, 8), at + Vector2(-33, 3),
		at + Vector2(-16, 3), at + Vector2(-12, -3), at + Vector2(17, -5),
		at + Vector2(17, 12), at + Vector2(-18, 14), at + Vector2(-43, 12)]), Color("777853"))
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-67, 60), at + Vector2(-34, 59),
		at + Vector2(-20, 55), at + Vector2(16, 56), at + Vector2(15, 72),
		at + Vector2(-14, 76), at + Vector2(-26, 70), at + Vector2(-57, 68)]), Color("827853"))
	Lakeshore.draw_pier(canvas, DECK, PLANKS, Color("a38e68"))
	# Extend the approach grain into the first boards, then show the outer beam
	# as the same structure as the three supports seen underneath.
	canvas.draw_rect(Rect2(at + Vector2(0, 9), Vector2(14, 46)), Color("8d7956"))
	for y: int in [11, 22, 34, 45, 55]:
		canvas.draw_rect(Rect2(at + Vector2(-2, y), Vector2(16, 1)), Color("6d5b42"))
	canvas.draw_rect(Rect2(at + Vector2(14, 3), Vector2(4, 58)), Color("594e3a"))
	canvas.draw_rect(Rect2(at + Vector2(14, 4), Vector2(2, 55)), Color("b09b70"))
	canvas.draw_rect(Rect2(at + Vector2(17, DECK.size.y - 4), Vector2(DECK.size.x - 17, 5)), Color("62513f"))
	canvas.draw_rect(Rect2(at + Vector2(17, DECK.size.y - 4), Vector2(DECK.size.x - 17, 1)), Color("c0a272"))
	for index: int in range(2, 24):
		var x := index * 8 + 4
		var y := 9 + posmod(index * 21, 42)
		canvas.draw_rect(Rect2(at + Vector2(x, y), Vector2(1, 4 + index % 6)), Color(0.33, 0.27, 0.19, 0.30))
		if index % 4 == 2:
			canvas.draw_rect(Rect2(at + Vector2(x, 57), Vector2(2, 2)), Color("574a39"))

static func _draw_remanso_bank(canvas: Node2D, shore: PackedVector2Array) -> void:
	for segment: int in range(shore.size()):
		var start := shore[segment]
		var finish := shore[(segment + 1) % shore.size()]
		if not REMANSO_BANK.has_point(start) or not REMANSO_BANK.has_point(finish):
			continue
		var along := start.direction_to(finish)
		var inland := along.orthogonal()
		# Use short groups of mud and moss rather than a uniform stroke.
		for step: int in range(8, floori(start.distance_to(finish)), 12):
			var bank := start + along * step
			var mud := (bank + inland * (4 + step % 3)).round()
			var moss := (bank + inland * (10 + step % 5)).round()
			canvas.draw_line(mud, (mud + along * (5 + step % 7)).round(), Color("76714f"), 2)
			if (step + segment) % 5 < 3:
				canvas.draw_rect(Rect2(moss, Vector2(4, 2)), Color("9a9863"))
				canvas.draw_rect(Rect2(moss + Vector2(2, -2), Vector2(5, 2)), Color("728056"))
			if (step + segment) % 7 == 0:
				var shallow := (bank - inland * 3.0).round()
				canvas.draw_rect(Rect2(shallow, Vector2(8, 1)), Color("74938a"))

static func draw_lantern(canvas: CanvasItem, at: Vector2, night: bool) -> void:
	canvas.draw_rect(Rect2(at - Vector2(3, 38), Vector2(6, 38)), Color("4d4837"))
	canvas.draw_rect(Rect2(at - Vector2(2, 36), Vector2(2, 33)), Color("8b7650"))
	if night:
		canvas.draw_rect(Rect2(at - Vector2(13, 58), Vector2(26, 26)), Color(0.95, 0.72, 0.30, 0.14))
		canvas.draw_rect(Rect2(at - Vector2(16, 53), Vector2(32, 16)), Color(0.95, 0.72, 0.30, 0.12))
	canvas.draw_rect(Rect2(at - Vector2(6, 55), Vector2(12, 18)), Color("54412d"))
	canvas.draw_rect(Rect2(at - Vector2(4, 52), Vector2(8, 12)), Color("fbd184") if night else Color("8f805d"))
	canvas.draw_rect(Rect2(at - Vector2(7, 55), Vector2(14, 3)), Color("4d4d3d"))
	canvas.draw_rect(Rect2(at - Vector2(2, 57), Vector2(4, 3)), Color("716c50"))
	canvas.draw_rect(Rect2(at - Vector2(1, 52), Vector2(2, 12)), Color("776044"))

static func _draw_reeds(canvas: Node2D, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at - Vector2(7, 1), Vector2(13, 3)), Color("4b6251"))
	canvas.draw_line(at - Vector2(4, 0), at - Vector2(7, 13), Color("667550"), 2)
	canvas.draw_line(at, at - Vector2(1, 19), Color("9a9b66"), 2)
	canvas.draw_line(at + Vector2(3, 0), at + Vector2(6, -13), Color("798b57"), 2)
	canvas.draw_rect(Rect2(at - Vector2(3, 22), Vector2(4, 6)), Color("7a6445"))
