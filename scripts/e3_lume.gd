extends RefCounted

const Cottage := preload("res://scripts/e3_tidal_cottage.gd")
const HOME_FLAG := "e3_lume_stays_home"
const TRAIL_RECEIPT := "story:e3:lume_marsh_relic"
const TRAIL_ID := "marsh_moss_relic"
const TRAIL_REGION := "marsh"
const TRAIL_SITE := Vector2(976, 592)
const SCENT_STANCE := Vector2(956, 592)
const REST_STANCE := Cottage.BASKET_FOOT + Vector2(-21, 15)
const ATLAS := preload("res://assets/art/e3_lume/lume_motion01.png")
const CELL := 28
const BASELINE := 25
const KEEP_BACK := 38.0
const SEARCH_RADIUS := 112.0

var feet := Vector2.INF
var sniffing := false
var _facing := Vector2.DOWN
var _router := NPCRoutine.new()
var _router_revision := -1
var _path := PackedVector2Array()
var _destination := Vector2.INF
var _walking := false
var _distance := 0.0
var _idle := 0.0
var _retry := 0.0

func reset() -> void:
	feet = Vector2.INF
	sniffing = false
	_facing = Vector2.DOWN
	_router_revision = -1
	_clear_path()
	_walking = false
	_distance = 0.0
	_idle = 0.0
	_retry = 0.0

func _clear_path() -> void:
	_path.clear()
	_destination = Vector2.INF

func update(world: Node2D, hero: Vector2, delta: float, adopted: bool, stays_home: bool, uncollected: bool) -> void:
	if not adopted or world.region == "mine" or (stays_home and world.region != Cottage.AREA):
		if feet.is_finite():
			reset()
		return
	if not feet.is_finite():
		feet = world.nearest_walkable(REST_STANCE if stays_home else world.move_actor(hero, Vector2(-27, 23)))
		if not feet.is_finite():
			return
	_retry = maxf(0.0, _retry - delta)
	var near_scent: bool = uncollected and not stays_home and world.region == TRAIL_REGION \
		and hero.distance_to(TRAIL_SITE) <= SEARCH_RADIUS and world.has_line_of_sight(hero, TRAIL_SITE)
	var target := REST_STANCE if stays_home else (SCENT_STANCE if near_scent else hero)
	var reach := 2.0 if stays_home or near_scent else KEEP_BACK
	var previous := feet
	if feet.distance_to(target) <= reach and world.has_line_of_sight(feet, target):
		_clear_path()
	else:
		_move_toward(world, target, delta, reach)
	var motion := feet - previous
	_walking = motion.length_squared() > 0.0001
	if _walking:
		_facing = motion.normalized()
		_distance += motion.length()
		_idle = 0.0
	else:
		_idle += delta
		_distance = 0.0
	sniffing = near_scent and feet.distance_to(SCENT_STANCE) <= 2.5
	if sniffing:
		_facing = feet.direction_to(TRAIL_SITE)

func _move_toward(world: Node2D, target: Vector2, delta: float, reach: float) -> void:
	if _router_revision != world.navigation_revision:
		_router.configure(world, true, world.interior_data.is_empty())
		_router_revision = world.navigation_revision
		_clear_path()
		_retry = 0.0
	if _retry <= 0.0 and (_path.is_empty() or _destination.distance_squared_to(target) >= 24.0 * 24.0):
		_destination = target
		_path = _router.route(feet, target)
		_retry = 0.21
	while not _path.is_empty() and feet.distance_to(_path[0]) < 1.4:
		_path.remove_at(0)
	if _path.is_empty():
		return
	var speed := lerpf(91.0, 162.0, clampf((feet.distance_to(target) - reach) / 142.0, 0.0, 1.0))
	var next := feet.move_toward(_path[0], delta * speed)
	var moved: Vector2 = world.move_actor(feet, next - feet)
	if moved.is_equal_approx(feet):
		_clear_path()
		return
	feet = moved

func draw(canvas: CanvasItem, at: Vector2) -> void:
	var side := absf(_facing.x) >= absf(_facing.y)
	var row := 0 if side else (1 if _facing.y >= 0.0 else 2)
	var column := 1 + posmod(floori(_distance / 6.5), 4) if _walking else 0
	if sniffing and fposmod(_idle, 1.18) < 0.88:
		column = 5
	var sprite_rect := Rect2(Vector2(column, row) * CELL, Vector2.ONE * CELL)
	var origin := at.round() - Vector2(CELL * 0.5, BASELINE)
	canvas.draw_set_transform(at.round(), 0.0, Vector2(-1.0, 1.0) if side and _facing.x < 0.0 else Vector2.ONE)
	canvas.draw_texture_rect_region(ATLAS, Rect2(origin - at.round(), Vector2.ONE * CELL), sprite_rect)
	canvas.draw_set_transform(Vector2.ZERO)

static func draw_trail(canvas: CanvasItem, collected: bool, signaled: bool, elapsed: float) -> void:
	var at := TRAIL_SITE
	canvas.draw_rect(Rect2(at + Vector2(-7, -2), Vector2(14, 5)), Color("4d5240"))
	canvas.draw_rect(Rect2(at + Vector2(-5, -3), Vector2(9, 2)), Color("7c7c52"))
	if collected:
		return
	canvas.draw_rect(Rect2(at + Vector2(0, -1), Vector2(4, 2)), Color("b49963"))
	if signaled:
		var ripple := fposmod(elapsed * 0.73, 1.0)
		canvas.draw_arc(at, 9.0 + ripple * 8.0, 0.0, TAU, 24, Color(0.79, 0.87, 0.78, 0.76 * (1.0 - ripple)), 1.0)

