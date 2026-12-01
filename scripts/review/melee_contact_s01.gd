extends RefCounted
## Own S/starter authored contact120 data. No alpha, target search or mutation.
## Scalar predicate and four stable species bodies are reused literally from E05.
const Backend=preload("res://scripts/review/melee_contact_e05.gd")
const PROFILE_ID="family.S.impact01"
const REVISION=1
const A=Vector2(-47.0/14.0,-423.0/56.0)
const B=Vector2(47.0/28.0,141.0/14.0)
const RADIUS=47.0/14.0
static func capture(view: Variant,tier: Variant) -> Dictionary:
	if not view is String or view!="down" or not tier is int or int(tier)!=0:return {}
	return {"id":PROFILE_ID,"revision":REVISION,"view":"down","tier":0}
static func valid_profile(profile: Dictionary) -> bool:
	return profile.size()==4 and profile.get("id") is String and profile.id==PROFILE_ID and profile.get("revision") is int and int(profile.revision)==REVISION and profile.get("view") is String and profile.view=="down" and profile.get("tier") is int and int(profile.tier)==0
static func body(kind: String,feet: Vector2) -> Dictionary:
	return Backend.body(kind,feet)
static func evaluate(profile: Dictionary,origin: Vector2,kind: String,feet: Vector2) -> Dictionary:
	if not valid_profile(profile):return {"valid":false,"hit":false,"reason":"unsupported_profile"}
	if not origin.is_finite():return {"valid":false,"hit":false,"reason":"nonfinite_origin"}
	var target: Dictionary=body(kind,feet)
	if not target.valid:return {"valid":false,"hit":false,"reason":target.reason}
	# Public world F32 geometry is shared by predicate/witness; scalar math unchanged.
	var axis_a: Vector2=origin+A
	var axis_b: Vector2=origin+B
	var closest: Dictionary=Backend.segment_rectangle(axis_a,axis_b,target.rect)
	var accepted: bool=float(closest.distance_squared)<=RADIUS*RADIUS
	return {"valid":true,"hit":accepted,"reason":"intersection" if accepted else "outside_volume","profile":PROFILE_ID,"revision":REVISION,"axis_a":axis_a,"axis_b":axis_b,"radius":RADIUS,"body":target.rect,"distance_squared":closest.distance_squared,"axis_point":Vector2(closest.axis),"body_point":Vector2(closest.target),"impact_point":Vector2(closest.target) if accepted else Vector2.INF}
