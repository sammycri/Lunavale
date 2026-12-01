class_name WorkIntent
extends RefCounted
## Value-only snapshot for soil work and mining. Rod/sword/net retain their
## session/sweep domains. An empty cast can use this immutable ground heading
## without creating a fishing session. Rendering never retargets a pose.
const REVISION := "work-intent-1"
const REACH := 25.0
const CELL_SIZE := 32.0
const ORIGIN_TOLERANCE := 0.01 # logical pixels; not a movement allowance
const FAMILIES := ["hoe","seed","watering","pickaxe","rod"]
const DIAGONAL := 0.7071067811865476
const DIRECTIONS := [Vector2.RIGHT,Vector2(DIAGONAL,DIAGONAL),Vector2.DOWN,Vector2(-DIAGONAL,DIAGONAL),Vector2.LEFT,Vector2(-DIAGONAL,-DIAGONAL),Vector2.UP,Vector2(DIAGONAL,-DIAGONAL)]

static func heading(aim: Vector2) -> Vector2:
	if not aim.is_finite(): return Vector2.INF
	if aim.length_squared()<0.000001: return Vector2.DOWN
	# Exact zero components in cardinal views avoid a tiny cos(PI/2) moving Q
	# across a cell boundary before floor(), especially at negative coordinates.
	return DIRECTIONS[posmod(roundi(aim.angle()/(PI/4.0)),8)]

static func preview(origin: Vector2, aim: Vector2) -> Dictionary:
	var direction:=heading(aim)
	if not origin.is_finite() or not direction.is_finite(): return {}
	var point:=origin+direction*REACH
	return {"origin":origin,"heading":direction,"work_point":point,"cell":Vector2i((point/CELL_SIZE).floor())}

static func capture(origin: Vector2, aim: Vector2, region: String, family: String, tier: int, sequence: int = 0) -> Dictionary:
	var result:=preview(origin,aim)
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
	if Vector2(intent.heading).distance_squared_to(heading(intent.heading))>0.00000001: return false
	var expected:=preview(intent.origin,intent.heading)
	return Vector2(intent.work_point).distance_squared_to(expected.work_point)<0.00000001 and intent.cell==expected.cell

static func revalidate(intent: Dictionary, current_origin: Vector2, current_region: String) -> Dictionary:
	if not validate(intent): return {"allowed":false,"reason_code":"invalid_intent"}
	if current_region!=intent.region: return {"allowed":false,"reason_code":"region_changed"}
	if not current_origin.is_finite() or current_origin.distance_squared_to(intent.origin)>ORIGIN_TOLERANCE*ORIGIN_TOLERANCE:
		return {"allowed":false,"reason_code":"actor_moved"}
	return {"allowed":true,"reason_code":""}
