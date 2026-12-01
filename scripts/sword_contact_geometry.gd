extends RefCounted
## Fixed vulnerable bodies and closed sword-capsule contact. No Game or textures.
const BODIES := {
	"slime": Rect2(-10,-18,20,16),
	"bat": Rect2(-7,-25,14,18),
	"machine": Rect2(-12,-24,24,18),
	"seam_digger": Rect2(-10,-15,20,14),
	"shard_spitter": Rect2(-9.5,-14.5,19,13),
	"slate_warden": Rect2(-10.5,-20,21,20),
	"guardian": Rect2(-29,-56,58,54),
}

static func evaluate(shape: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	if not origin.is_finite() or not feet.is_finite() or not BODIES.has(kind):
		return {"valid":false,"hit":false,"impact_point":Vector2.INF}
	var local: Rect2 = BODIES[kind]
	var target := Rect2(feet+local.position,local.size)
	var a: Vector2 = origin+shape.a
	var b: Vector2 = origin+shape.b
	var radius: float = shape.radius
	var closest := segment_rectangle(a,b,target)
	var hit: bool = float(closest.distance_squared)<=radius*radius
	return {
		"valid":true,"hit":hit,"reason":"intersection" if hit else "outside_volume",
		"profile":shape.id,"revision":shape.revision,"axis_a":a,"axis_b":b,"radius":radius,
		"body":target,"distance_squared":closest.distance_squared,"axis_point":Vector2(closest.axis),
		"body_point":Vector2(closest.target),"impact_point":Vector2(closest.target) if hit else Vector2.INF,
	}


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
