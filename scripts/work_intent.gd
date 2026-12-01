class_name WorkIntent
extends RefCounted
## Value-only snapshot for soil work and mining. Rod/sword/net retain their
## session/sweep domains. An empty cast can use this immutable ground heading
## without creating a fishing session. Explicit nearby pointer aim selects a
## value-only cell, never an entity. Rendering never retargets a pose.
const Grid = preload("res://scripts/world_grid.gd")
const REVISION := "work-intent-3-tile-aim"
const REACH := 25.0 # presentation point, never a second radial gameplay gate
const CELL_SIZE := float(Grid.SIZE)
const ORIGIN_TOLERANCE := 0.01 # logical pixels; not a movement allowance
const FAMILIES := ["hoe","seed","watering","pickaxe","rod","axe"]
const DIAGONAL := 0.7071067811865476
const DIRECTIONS := [Vector2.RIGHT,Vector2(DIAGONAL,DIAGONAL),Vector2.DOWN,Vector2(-DIAGONAL,DIAGONAL),Vector2.LEFT,Vector2(-DIAGONAL,-DIAGONAL),Vector2.UP,Vector2(DIAGONAL,-DIAGONAL)]

static func heading(aim: Vector2) -> Vector2:
	if not aim.is_finite(): return Vector2.INF
	if aim.length_squared()<0.000001: return Vector2.DOWN
	# Exact zero components in cardinal views avoid a tiny cos(PI/2) moving Q
	# across a cell boundary before floor(), especially at negative coordinates.
	return DIRECTIONS[posmod(roundi(aim.angle()/(PI/4.0)),8)]

static func preview(origin: Vector2, aim: Vector2, pointer_world: Vector2 = Vector2.INF) -> Dictionary:
	var direction:=heading(aim)
	if not origin.is_finite() or not direction.is_finite(): return {}
	if pointer_world!=Vector2.INF and not pointer_world.is_finite(): return {}
	var point:=origin+direction*REACH
	var cell:=Grid.target_cell(origin,direction)
	var pointed:=_pointer_cell(origin,pointer_world) if pointer_world.is_finite() else Grid.INVALID_CELL
	if pointed!=Grid.INVALID_CELL: cell=pointed
	if cell==Grid.INVALID_CELL: return {}
	var result: Dictionary={"origin":origin,"heading":direction,"work_point":point,"cell":cell}
	if pointed!=Grid.INVALID_CELL: result.pointer_point=pointer_world
	return result

static func capture(origin: Vector2, aim: Vector2, region: String, family: String, tier: int, sequence: int = 0, pointer_world: Vector2 = Vector2.INF) -> Dictionary:
	if pointer_world!=Vector2.INF and not pointer_world.is_finite(): return {}
	# Rod owns its cast/shoreline session. A valid pointer cannot create tile-aim
	# metadata for fishing; malformed nonfinite input is still rejected above.
	var result:=preview(origin,aim,Vector2.INF if family=="rod" else pointer_world)
	if result.is_empty() or region.is_empty() or family not in FAMILIES or tier<0 or sequence<0: return {}
	result.merge({"revision":REVISION,"region":region,"family":family,"tier":tier,"sequence":sequence})
	return result

static func validate(intent: Dictionary) -> bool:
	if str(intent.get("revision",""))!=REVISION or intent.get("family","") not in FAMILIES: return false
	if not intent.get("region") is String or str(intent.region).is_empty(): return false
	if not intent.get("tier") is int or int(intent.tier)<0 or not intent.get("sequence") is int or int(intent.sequence)<0: return false
	for key: String in ["origin","heading","work_point"]:
		if not intent.get(key) is Vector2 or not (intent[key] as Vector2).is_finite(): return false
	if not intent.get("cell") is Vector2i: return false
	if Vector2(intent.heading)!=heading(intent.heading): return false
	var pointer:=Vector2.INF
	if intent.has("pointer_point"):
		if intent.family=="rod" or not intent.pointer_point is Vector2 or not Vector2(intent.pointer_point).is_finite(): return false
		pointer=intent.pointer_point
	var expected:=preview(intent.origin,intent.heading,pointer)
	if expected.is_empty(): return false
	# A fallback never stores rejected pointer metadata. Requiring the field in
	# the recomputed result rejects out-of-range/self/forged stored pointers.
	if intent.has("pointer_point") and (not expected.has("pointer_point") or expected.pointer_point!=intent.pointer_point): return false
	return Vector2(intent.work_point).distance_squared_to(expected.work_point)<0.00000001 and intent.cell==expected.cell

static func _pointer_cell(origin: Vector2, pointer_world: Vector2) -> Vector2i:
	var current:=Grid.cell_at(origin)
	var pointed:=Grid.cell_at(pointer_world)
	if current==Grid.INVALID_CELL or pointed==Grid.INVALID_CELL or pointed==current: return Grid.INVALID_CELL
	# Subtract int64 components, not Vector2i, so distant finite pointers cannot
	# wrap into the neighbouring range at the edge of the representable grid.
	var dx: int=int(pointed.x)-int(current.x)
	var dy: int=int(pointed.y)-int(current.y)
	return pointed if absi(dx)<=1 and absi(dy)<=1 else Grid.INVALID_CELL

static func revalidate(intent: Dictionary, current_origin: Vector2, current_region: String) -> Dictionary:
	if not validate(intent): return {"allowed":false,"reason_code":"invalid_intent"}
	if current_region!=intent.region: return {"allowed":false,"reason_code":"region_changed"}
	if not current_origin.is_finite() or current_origin.distance_squared_to(intent.origin)>ORIGIN_TOLERANCE*ORIGIN_TOLERANCE:
		return {"allowed":false,"reason_code":"actor_moved"}
	return {"allowed":true,"reason_code":""}
