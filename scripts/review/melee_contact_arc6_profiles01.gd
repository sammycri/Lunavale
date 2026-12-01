extends RefCounted
## Pure candidate contact for W/SE/SW/N/NE/NW. No Main or texture dependency.
const Backend = preload("res://scripts/review/melee_contact_e05.gd")
const REVISION := 1
const SCALE := 47.0 / 56.0
const PROFILES := {
	"left": {"id": "family.W.impact01", "a": Vector2(-24.0*SCALE,-23.0*SCALE), "b": Vector2(-45.0*SCALE,-21.0*SCALE), "radius": 3.6*SCALE},
	"down_right": {"id": "family.SE.impact01", "a": Vector2(15.0*SCALE,-12.0*SCALE), "b": Vector2(31.0*SCALE,5.0*SCALE), "radius": 3.8*SCALE},
	"down_left": {"id": "family.SW.impact01", "a": Vector2(-23.0*SCALE,-12.0*SCALE), "b": Vector2(-39.0*SCALE,5.0*SCALE), "radius": 3.8*SCALE},
	"up": {"id": "family.N.impact01", "a": Vector2(7.0*SCALE,-50.0*SCALE), "b": Vector2(1.0*SCALE,-66.0*SCALE), "radius": 4.1*SCALE},
	"up_right": {"id": "family.NE.impact01", "a": Vector2(24.0*SCALE,-37.0*SCALE), "b": Vector2(40.0*SCALE,-49.0*SCALE), "radius": 3.4*SCALE},
	"up_left": {"id": "family.NW.impact01", "a": Vector2(-16.0*SCALE,-41.0*SCALE), "b": Vector2(-33.0*SCALE,-55.0*SCALE), "radius": 3.6*SCALE},
}

static func capture(view: Variant, tier: Variant) -> Dictionary:
	if not view is String or not PROFILES.has(view) or not tier is int or int(tier) < 0 or int(tier) > 3:
		return {}
	return {"id": PROFILES[view].id, "revision": REVISION, "view": view, "tier": tier}

static func local_shape(profile: Dictionary) -> Dictionary:
	var expected := capture(profile.get("view"), profile.get("tier"))
	if expected.is_empty() or not profile.get("revision") is int or profile != expected:
		return {}
	return PROFILES[expected.view].duplicate()

static func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	var shape := local_shape(profile)
	if shape.is_empty():
		return {"valid": false, "hit": false, "reason": "unsupported_profile"}
	if not origin.is_finite():
		return {"valid": false, "hit": false, "reason": "nonfinite_origin"}
	var target := Backend.body(kind, feet)
	if not target.valid:
		return {"valid": false, "hit": false, "reason": target.reason}
	var axis_a: Vector2 = origin + shape.a
	var axis_b: Vector2 = origin + shape.b
	var closest := Backend.segment_rectangle(axis_a, axis_b, target.rect)
	var radius: float = shape.radius
	var hit: bool = float(closest.distance_squared) <= radius * radius
	return {
		"valid": true, "hit": hit, "reason": "intersection" if hit else "outside_volume",
		"profile": shape.id, "revision": REVISION, "axis_a": axis_a, "axis_b": axis_b,
		"radius": radius, "body": target.rect, "distance_squared": closest.distance_squared,
		"axis_point": Vector2(closest.axis), "body_point": Vector2(closest.target),
		"impact_point": Vector2(closest.target) if hit else Vector2.INF,
	}

