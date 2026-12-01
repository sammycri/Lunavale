extends RefCounted
## Experimental authored combat geometry. No texture/alpha, target search or mutation.
## E/starter + slime only; unsupported profiles fail explicitly.
const PROFILE_ID := "starter.E.impact03"
const REVISION := 3
const A := Vector2(17.0, -18.0)
const B := Vector2(33.0, -6.0)
const RADIUS := 3.0
const SLIME_BODY := Rect2(-10.0, -18.0, 20.0, 16.0)

static func capture(view: String, tier: int) -> Dictionary:
	if view != "right" or tier != 0: return {}
	return {"id": PROFILE_ID, "revision": REVISION, "view": view, "tier": tier}

static func valid_profile(profile: Dictionary) -> bool:
	return profile.size() == 4 and profile.get("id") == PROFILE_ID and profile.get("revision") == REVISION and profile.get("view") == "right" and profile.get("tier") == 0

static func body(kind: String, feet: Vector2) -> Dictionary:
	if not feet.is_finite(): return {"valid": false, "reason": "nonfinite_enemy"}
	if kind != "slime": return {"valid": false, "reason": "unsupported_body:" + kind}
	return {"valid": true, "rect": Rect2(feet + SLIME_BODY.position, SLIME_BODY.size)}

static func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	if not valid_profile(profile): return {"valid": false, "hit": false, "reason": "unsupported_profile"}
	if not origin.is_finite(): return {"valid": false, "hit": false, "reason": "nonfinite_origin"}
	var target := body(kind, feet)
	if not target.valid: return {"valid": false, "hit": false, "reason": target.reason}
	# The public attack axes and enemy body are the authoritative F32 geometry.
	# Use that same world frame in the predicate and its witness; a separately
	# rounded relative frame can put the witness outside the reported body.
	var axis_a: Vector2 = origin + A
	var axis_b: Vector2 = origin + B
	var closest := segment_rectangle(axis_a, axis_b, target.rect)
	var accepted: bool = float(closest.distance_squared) <= RADIUS * RADIUS
	return {"valid": true, "hit": accepted, "reason": "intersection" if accepted else "outside_volume", "profile": PROFILE_ID, "revision": REVISION, "axis_a": axis_a, "axis_b": axis_b, "radius": RADIUS, "body": target.rect, "distance_squared": closest.distance_squared, "axis_point": Vector2(closest.axis), "body_point": Vector2(closest.target), "impact_point": Vector2(closest.target) if accepted else Vector2.INF}

static func closed_contains(rect: Rect2, point: Vector2) -> bool:
	return point.x >= rect.position.x and point.y >= rect.position.y and point.x <= rect.end.x and point.y <= rect.end.y

static func closest_on_segment(point: Vector2, start: Vector2, finish: Vector2) -> Vector2:
	var dx: float=float(finish.x)-float(start.x)
	var dy: float=float(finish.y)-float(start.y)
	var length_squared: float=dx*dx+dy*dy
	if length_squared==0.0: return start
	var t: float=clampf(((float(point.x)-float(start.x))*dx+(float(point.y)-float(start.y))*dy)/length_squared,0.0,1.0)
	return Vector2(float(start.x)+dx*t,float(start.y)+dy*t)

static func segment_rectangle(start: Vector2, finish: Vector2, rect: Rect2) -> Dictionary:
	# Inputs/visible geometry remain native F32. Scalar intermediates use float64
	# so a rounded projected Vector2/dot product does not change radius admission.
	# There is no permissive epsilon. Only the returned display witness is F32.
	var ax: float=start.x
	var ay: float=start.y
	var dx: float=float(finish.x)-ax
	var dy: float=float(finish.y)-ay
	var low: Vector2=rect.position
	var high: Vector2=rect.end
	var enter:=0.0
	var leave:=1.0
	var intersects:=true
	for axis: int in range(2):
		var value: float=ax if axis==0 else ay
		var delta: float=dx if axis==0 else dy
		if delta==0.0:
			if value<float(low[axis]) or value>float(high[axis]): intersects=false
		else:
			var t0: float=(float(low[axis])-value)/delta
			var t1: float=(float(high[axis])-value)/delta
			enter=maxf(enter,minf(t0,t1))
			leave=minf(leave,maxf(t0,t1))
	if intersects and enter<=leave:
		var point:=Vector2(ax+dx*enter,ay+dy*enter).clamp(low,high)
		return {"distance_squared":0.0,"axis":point,"target":point}
	var best: Dictionary={"distance_squared":INF,"axis":Vector2.INF,"target":Vector2.INF}
	for endpoint: Vector2 in [start,finish]:
		var ex: float=endpoint.x
		var ey: float=endpoint.y
		var qx: float=clampf(ex,float(low.x),float(high.x))
		var qy: float=clampf(ey,float(low.y),float(high.y))
		var distance: float=(ex-qx)*(ex-qx)+(ey-qy)*(ey-qy)
		if distance<float(best.distance_squared): best={"distance_squared":distance,"axis":endpoint,"target":Vector2(qx,qy).clamp(low,high)}
	var length_squared: float=dx*dx+dy*dy
	if length_squared==0.0: return best
	for corner: Vector2 in [low,Vector2(high.x,low.y),high,Vector2(low.x,high.y)]:
		var cx: float=float(corner.x)-ax
		var cy: float=float(corner.y)-ay
		var t: float=(cx*dx+cy*dy)/length_squared
		if t<0.0 or t>1.0: continue # Endpoints already covered.
		var cross: float=dx*cy-dy*cx
		var distance: float=cross*cross/length_squared
		if distance<float(best.distance_squared): best={"distance_squared":distance,"axis":Vector2(ax+dx*t,ay+dy*t),"target":corner}
	return best
