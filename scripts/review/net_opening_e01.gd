extends RefCounted
## Private authored E/starter opening contract. No Game, image, timing or target state.
## The opening is a logical disk, independent of mesh/alpha and wing animation.
const PROFILE_ID := "net.E.starter.opening01"
const REVISION := 1
const CENTER_OFFSET := Vector2(58.75, -94.0 / 7.0)
const OPENING_RADIUS := 10.0
const INSECT_RADIUS := 3.0
const CLOSED_LIMIT_SQUARED := 169.0

static func capture(view: Variant, tier: Variant) -> Dictionary:
	if not view is String or not tier is int or view != "right" or tier != 0: return {}
	return {"id":PROFILE_ID,"revision":REVISION,"view":"right","tier":0}

static func valid_profile(profile: Variant) -> bool:
	if not profile is Dictionary or profile.size() != 4: return false
	return profile.get("id") is String and profile.id == PROFILE_ID and profile.get("revision") is int and profile.revision == REVISION and profile.get("view") is String and profile.view == "right" and profile.get("tier") is int and profile.tier == 0

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"hit":false,"reason_code":reason}

static func opening(profile: Variant, actor: Variant) -> Dictionary:
	if not valid_profile(profile): return _invalid("unsupported_profile")
	if not actor is Vector2: return _invalid("invalid_actor_type")
	if not actor.is_finite(): return _invalid("nonfinite_actor")
	# Vector2 is the engine's F32 world carrier. This one addition is authoritative;
	# renderer rounding and texture alpha never move or enlarge this volume.
	var center: Vector2 = actor + CENTER_OFFSET
	if not center.is_finite(): return _invalid("nonfinite_opening")
	return {"valid":true,"reason_code":"","profile_id":PROFILE_ID,"revision":REVISION,"actor":Vector2(actor),"center":center,"opening_radius":OPENING_RADIUS,"insect_radius":INSECT_RADIUS,"closed_limit_squared":CLOSED_LIMIT_SQUARED}

static func evaluate(profile: Variant, actor: Variant, insect: Variant) -> Dictionary:
	var volume: Dictionary = opening(profile,actor)
	if not volume.valid: return volume
	if not insect is Vector2: return _invalid("invalid_insect_type")
	if not insect.is_finite(): return _invalid("nonfinite_insect")
	# Subtract F32 world components as scalar doubles, without a rounded Vector2
	# difference/dot/length or permissive epsilon at the closed boundary.
	var center: Vector2 = volume.center
	var dx: float = float(insect.x) - float(center.x)
	var dy: float = float(insect.y) - float(center.y)
	var squared: float = dx * dx + dy * dy
	var hit: bool = squared <= CLOSED_LIMIT_SQUARED
	volume.insect = Vector2(insect)
	volume.distance_squared = squared
	volume.hit = hit
	volume.reason_code = "intersection" if hit else "outside_opening"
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
