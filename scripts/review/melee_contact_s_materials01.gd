extends RefCounted
## Four captured S material profiles share the accepted S0 geometry.
const Base = preload("res://scripts/review/melee_contact_s01.gd")
const Backend = Base.Backend
const A = Base.A
const B = Base.B
const RADIUS = Base.RADIUS

static func supports_tier(tier: Variant) -> bool:
	return tier is int and int(tier) >= 0 and int(tier) <= 3

static func capture(view: Variant, tier: Variant) -> Dictionary:
	if not supports_tier(tier):
		return {}
	var profile: Dictionary = Base.capture(view, 0)
	if not profile.is_empty():
		profile.tier = tier
	return profile

static func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	var expected := capture(profile.get("view"), profile.get("tier"))
	if expected.is_empty() or not profile.get("revision") is int or profile != expected:
		return {"valid": false, "hit": false, "reason": "unsupported_profile"}
	# The variant only expands the captured material identity. The native body
	# and all intersection/witness intermediates use the accepted S0 operation.
	return Base.evaluate(Base.capture(expected.view, 0), origin, kind, feet)

