extends RefCounted
## Exact S×4 forwarding, all six authored Arc profiles. E is inherited separately.
const South = preload("res://scripts/review/melee_contact_s_materials01.gd")
const Arc = preload("res://scripts/review/melee_contact_arc6_profiles01.gd")
const Backend = Arc.Backend

static func supports_tier(tier: Variant) -> bool:
	return South.supports_tier(tier)

static func capture(view: String, tier: Variant) -> Dictionary:
	if view == "down":
		return South.capture(view,tier)
	return Arc.capture(view,tier)

static func local_shape(profile: Dictionary) -> Dictionary:
	if profile.get("view") == "down":
		return {"a":South.A,"b":South.B,"radius":South.RADIUS}
	return Arc.local_shape(profile)

static func evaluate(profile: Dictionary, origin: Vector2, kind: String, feet: Vector2) -> Dictionary:
	if profile.get("view") == "down":
		return South.evaluate(profile,origin,kind,feet)
	return Arc.evaluate(profile,origin,kind,feet)

