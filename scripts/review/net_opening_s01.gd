extends RefCounted
## Private own S/starter convex mouth. Data only: no Game, PNG, alpha, timing or target state.
const PROFILE_ID := "net.S.starter.opening01"
const REVISION := 1
const INSECT_RADIUS := 3.0
const INSECT_RADIUS_SQUARED := 9.0
const COMPONENT_LIMIT := 4096.0
const NATIVE_PIVOT := Vector2(32,60)
const NATIVE_CENTER := Vector2(34,85)
const SOURCE_SCALE := 47.0/56.0
const NATIVE_POLYGON := [Vector2(28,78),Vector2(35,78),Vector2(42,80),Vector2(46,83),Vector2(46,87),Vector2(42,90),Vector2(37,92),Vector2(30,92),Vector2(24,90),Vector2(21,87),Vector2(21,83),Vector2(24,80)]

static func capture(view: Variant,tier: Variant) -> Dictionary:
	if not view is String or not tier is int or view!="down" or tier!=0:return {}
	return {"id":PROFILE_ID,"revision":REVISION,"view":"down","tier":0}

static func valid_profile(profile: Variant) -> bool:
	if not profile is Dictionary or profile.size()!=4:return false
	return profile.get("id") is String and profile.id==PROFILE_ID and profile.get("revision") is int and profile.revision==REVISION and profile.get("view") is String and profile.view=="down" and profile.get("tier") is int and profile.tier==0

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"hit":false,"reason_code":reason}

static func _domain(value: Vector2) -> bool:
	return value.is_finite() and absf(float(value.x))<=COMPONENT_LIMIT and absf(float(value.y))<=COMPONENT_LIMIT

static func _cross(a: Vector2,b: Vector2,p: Vector2) -> float:
	# F32 carriers first, then scalar64 subtraction/products. No Vector2 cross/dot.
	return (float(b.x)-float(a.x))*(float(p.y)-float(a.y))-(float(b.y)-float(a.y))*(float(p.x)-float(a.x))

static func _segment_distance_squared(a: Vector2,b: Vector2,p: Vector2) -> float:
	var dx: float=float(b.x)-float(a.x)
	var dy: float=float(b.y)-float(a.y)
	var px: float=float(p.x)-float(a.x)
	var py: float=float(p.y)-float(a.y)
	var length_squared: float=dx*dx+dy*dy
	var t: float=clampf((px*dx+py*dy)/length_squared,0.0,1.0)
	var gap_x: float=px-dx*t
	var gap_y: float=py-dy*t
	return gap_x*gap_x+gap_y*gap_y

static func opening(profile: Variant,actor: Variant) -> Dictionary:
	if not valid_profile(profile):return _invalid("unsupported_profile")
	if not actor is Vector2:return _invalid("invalid_actor_type")
	if not actor.is_finite():return _invalid("nonfinite_actor")
	if not _domain(actor):return _invalid("actor_outside_map_domain")
	# All coefficients come from our authored vector recipe/rig, never image coverage.
	# World Vector2/F32 vertices are authoritative before scalar64 geometry.
	var vertices: Array[Vector2]=[]
	for native: Vector2 in NATIVE_POLYGON:vertices.append(actor+(native-NATIVE_PIVOT)*SOURCE_SCALE)
	var center: Vector2=actor+(NATIVE_CENTER-NATIVE_PIVOT)*SOURCE_SCALE
	for index: int in range(vertices.size()):
		if not vertices[index].is_finite() or _cross(vertices[index],vertices[(index+1)%vertices.size()],vertices[(index+2)%vertices.size()])<=0:return _invalid("collapsed_or_nonconvex_world_polygon")
	return {"valid":true,"reason_code":"","profile_id":PROFILE_ID,"revision":REVISION,"actor":Vector2(actor),"center":center,"polygon":vertices,"insect_radius":INSECT_RADIUS,"closed_limit_squared":INSECT_RADIUS_SQUARED}

static func evaluate(profile: Variant,actor: Variant,insect: Variant) -> Dictionary:
	var volume: Dictionary=opening(profile,actor)
	if not volume.valid:return volume
	if not insect is Vector2:return _invalid("invalid_insect_type")
	if not insect.is_finite():return _invalid("nonfinite_insect")
	if not _domain(insect):return _invalid("insect_outside_map_domain")
	var vertices: Array=volume.polygon
	var inside: bool=true
	var edge_distance_squared: float=INF
	for index: int in range(vertices.size()):
		var a: Vector2=vertices[index]
		var b: Vector2=vertices[(index+1)%vertices.size()]
		if _cross(a,b,insect)<0:inside=false
		edge_distance_squared=minf(edge_distance_squared,_segment_distance_squared(a,b,insect))
	var polygon_distance_squared: float=0.0 if inside else edge_distance_squared
	var dx: float=float(insect.x)-float(volume.center.x)
	var dy: float=float(insect.y)-float(volume.center.y)
	var hit: bool=polygon_distance_squared<=INSECT_RADIUS_SQUARED
	volume.insect=Vector2(insect)
	volume.inside_polygon=inside
	volume.boundary_distance_squared=edge_distance_squared
	volume.polygon_distance_squared=polygon_distance_squared
	# Ranking is distance to the authored mouth CENTER, not zero for every interior.
	volume.distance_squared=dx*dx+dy*dy
	volume.hit=hit
	volume.reason_code="intersection" if hit else "outside_opening"
	return volume

static func choose(profile: Variant, actor: Variant, candidates: Variant) -> Dictionary:
	var volume: Dictionary = opening(profile,actor)
	if not volume.valid: return volume
	if not candidates is Array: return _invalid("invalid_candidate_array")
	# Validate the entire value-only snapshot before selecting any candidate.
	# Exact keys reject Object/RefCounted payloads and ambiguous cached metadata.
	var identities: Dictionary = {}
	for index: int in range(candidates.size()):
		var candidate: Variant = candidates[index]
		if not candidate is Dictionary or candidate.size() != 4: return _invalid("invalid_candidate_schema:"+str(index))
		for key: Variant in candidate:
			if not key is String or key not in ["id","position","LOS","removed"]: return _invalid("invalid_candidate_key:"+str(index))
		if not candidate.get("id") is String or candidate.id.is_empty() or candidate.id.length() > 200: return _invalid("invalid_candidate_id:"+str(index))
		if identities.has(candidate.id): return _invalid("duplicate_candidate_id:"+str(index))
		identities[candidate.id] = true
		if not candidate.get("position") is Vector2 or not candidate.position.is_finite(): return _invalid("invalid_candidate_position:"+str(index))
		if not _domain(candidate.position): return _invalid("candidate_outside_map_domain:"+str(index))
		if not candidate.get("LOS") is bool or not candidate.get("removed") is bool: return _invalid("invalid_candidate_flags:"+str(index))
	var best_squared: float = INF
	var selected_index: int = -1
	var selected_id := ""
	var selected_geometry: Dictionary = {}
	for index: int in range(candidates.size()):
		var candidate: Dictionary = candidates[index]
		if candidate.removed or not candidate.LOS: continue
		var tested: Dictionary = evaluate(profile,actor,candidate.position)
		if not tested.valid: return tested
		# A strict improvement preserves declaration order for exact ties.
		if tested.hit and float(tested.distance_squared) < best_squared:
			best_squared = float(tested.distance_squared)
			selected_index = index
			selected_id = str(candidate.id)
			selected_geometry = tested
	# Only freshly produced scalar/vector geometry and identity/index escape.
	# No input Dictionary/Array, source candidate or target reference is returned.
	return {"valid":true,"reason_code":"selected" if selected_index >= 0 else "no_eligible_candidate","found":selected_index >= 0,"index":selected_index,"id":selected_id,"distance_squared":best_squared if selected_index >= 0 else -1.0,"center":Vector2(volume.center),"geometry":selected_geometry}
