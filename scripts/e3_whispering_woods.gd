extends RefCounted

const Waymark := preload("res://scripts/world_waymark.gd")

const TREE := "whispering_fig"
const TREE_SOURCE := "res://assets/art/e3_bosque/whispering_fig.geometry.json"
const TREE_FOOT := Vector2(691, 472)
const FORK := Vector2(744, 552)
const TRAILPOST := Vector2(857, 520)
const TRAILPOST_ID := "forest_trailpost"
const DIRECTIONS: Array[String] = ["↑ Lunavale", "← Verdelume", "Brejo Manso →"]
const FERNS := [Vector2(531, 414), Vector2(547, 420), Vector2(565, 428),
	Vector2(624, 474), Vector2(638, 480), Vector2(649, 476),
	Vector2(711, 491), Vector2(701, 503),
	Vector2(813, 415), Vector2(817, 429), Vector2(830, 438), Vector2(840, 433),
	Vector2(1040, 647), Vector2(1070, 649), Vector2(1081, 675)]
const LITTER := [
	[Vector2(661, 486), Vector2(45, 16), 38],
	[Vector2(709, 502), Vector2(24, 15), 22],
	[Vector2(559, 495), Vector2(30, 15), 15],
	[Vector2(832, 456), Vector2(25, 20), 18],
	[Vector2(892, 589), Vector2(32, 12), 18],
]
const FORK_FLOOR := Rect2i(440, 304, 680, 400)
const FLOOR_TRANSITION := 36
const FLOOR_TEXTURE := "res://assets/art/e7_woodland/fork_floor/figueira-%s.png"
const FLOOR_SEASONS := ["primavera", "verao", "outono", "inverno"]
static var _floor_image: Image
static var _floor_season := -1

static func apply_fork_floor(ground: Image, season: int) -> void:
	if _floor_season != season:
		var source := load(FLOOR_TEXTURE % FLOOR_SEASONS[season]) as Texture2D
		if source == null:
			push_error("Não foi possível carregar o terreno da clareira.")
			return
		var patch := source.get_image()
		patch.convert(Image.FORMAT_RGBA8)
		patch.resize(FORK_FLOOR.size.x, FORK_FLOOR.size.y, Image.INTERPOLATE_NEAREST)
		_floor_image = patch
		_floor_season = season
	var patch := _floor_image
	var margin := FLOOR_TRANSITION
	var size := FORK_FLOOR.size
	var inner := Rect2i(margin, margin, size.x - margin * 2, size.y - margin * 2)
	ground.blit_rect(patch, inner, FORK_FLOOR.position + inner.position)
	for edge: Rect2i in [
		Rect2i(0, 0, size.x, margin), Rect2i(0, size.y - margin, size.x, margin),
		Rect2i(0, margin, margin, inner.size.y), Rect2i(size.x - margin, margin, margin, inner.size.y),
	]:
		ground.blend_rect(patch, edge, FORK_FLOOR.position + edge.position)

static func draw_ferns(canvas: Node2D, season: int) -> void:
	var leaf := [Color("6b8b5c"), Color("708c55"), Color("8b7953"), Color("829390")][season] as Color
	var litter := [Color("86744e"), Color("a88851"), Color("b59159"), Color("7f8070")][season] as Color
	for cluster: Array in LITTER:
		for i in range(int(cluster[2])):
			var angle := float(i) * 2.39996
			var at := (Vector2(cluster[0]) + Vector2(cos(angle), sin(angle)) * Vector2(cluster[1]) * sqrt(float(i) / float(cluster[2]))).round()
			canvas.draw_rect(Rect2(at, Vector2(2 + i % 3, 1 + i % 2)), litter.darkened(0.13 * float(i % 3)))
			if i % 4 == 0:
				canvas.draw_rect(Rect2(at - Vector2(0, 1), Vector2(2, 1)), litter.lightened(0.10))
	for index in FERNS.size():
		var at: Vector2 = FERNS[index]
		_draw_fern(canvas, at, leaf, index % 3)

static func draw_trailpost(canvas: CanvasItem, at: Vector2, names: Array[String] = DIRECTIONS,
		wood: Color = Color("785c3f"), width: float = 126.0) -> void:
	Waymark.draw_route_post(canvas, at, names, width, wood)

static func _draw_fern(canvas: Node2D, at: Vector2, tint: Color, shape: int) -> void:
	canvas.draw_rect(Rect2(at + Vector2(-4, 0), Vector2(9, 2)), Color("354638"))
	canvas.draw_line(at, at + Vector2(-1, -10 - shape), tint.lightened(0.12), 1.0)
	for side: int in [-1, 1]:
		var bend := 1 if (shape == 1 and side < 0) or (shape == 2 and side > 0) else 0
		for level in range(3):
			var start := at + Vector2(0, -2 - 2 * level)
			var tip := start + Vector2(side * (7 - level + bend), -2 - level)
			canvas.draw_line(start, tip, tint.darkened(0.09 * float(level)), 1.0)
			canvas.draw_rect(Rect2(tip + Vector2(-1, -1), Vector2(2, 1)), tint.lightened(0.07))
