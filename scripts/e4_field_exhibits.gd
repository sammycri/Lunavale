extends RefCounted

const MARKER := "field_exhibits"
const APPROACH := Vector2(629, 393)
const SERIES := {
	"wings": {"title":"Asas do vale", "hint":"Três espécies de inseto registradas. Observe flores durante o dia e procure lampejos perto da água depois das 18h.", "money":90, "ink":"c9a068"},
	"waters": {"title":"As águas do vale", "hint":"Quatro espécies de peixe registradas, com pelo menos uma do Lago e uma do Brejo. Compare margens ao anoitecer e em dias de chuva.", "money":120, "ink":"8eb2b6"},
	"memory": {"title":"Vestígios dos mediadores", "hint":"Uma relíquia para a vitrine. Os baús da Aurora e do Abismo guardam vestígios da rede antiga.", "money":110, "ink":"b5a2ca"},
}

static func receipt(series: String) -> String:
	return "archive-exhibit:" + series

static func draw_case(owner: CanvasItem, receipts: Dictionary) -> void:
	var top := APPROACH - Vector2(46, 50)
	owner.draw_rect(Rect2(top + Vector2(0, 10), Vector2(92, 31)), Color("3c352d"))
	owner.draw_rect(Rect2(top, Vector2(92, 26)), Color("755d44"))
	owner.draw_rect(Rect2(top + Vector2(3, 3), Vector2(86, 18)), Color("222d2a"))
	var column := 0
	for series: String in SERIES:
		var center := top + Vector2(17 + 29 * column, 12)
		owner.draw_rect(Rect2(center - Vector2(12, 7), Vector2(24, 15)), Color("37413b"))
		if receipts.has(receipt(series)):
			var ink := Color(SERIES[series].ink)
			match series:
				"wings":
					owner.draw_rect(Rect2(center + Vector2(-8, -4), Vector2(6, 8)), ink)
					owner.draw_rect(Rect2(center + Vector2(2, -4), Vector2(6, 8)), ink)
					owner.draw_line(center + Vector2(0, -5), center + Vector2(0, 5), ink.darkened(0.28), 2)
				"waters":
					owner.draw_line(center + Vector2(-8, 2), center + Vector2(7, -1), ink, 3)
					owner.draw_line(center + Vector2(3, 0), center + Vector2(8, 4), ink.darkened(0.15), 2)
				"memory":
					owner.draw_rect(Rect2(center - Vector2(6, 5), Vector2(12, 10)), ink.darkened(0.25))
					owner.draw_rect(Rect2(center - Vector2(4, 4), Vector2(7, 6)), ink)
		column += 1
	owner.draw_line(top + Vector2(3, 22), top + Vector2(89, 22), Color("bb9870"), 2)
