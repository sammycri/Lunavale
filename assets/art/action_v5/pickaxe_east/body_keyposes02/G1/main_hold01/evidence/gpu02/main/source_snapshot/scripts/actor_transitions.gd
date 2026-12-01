class_name ActorTransitions
extends RefCounted
const Motion=preload("res://scripts/actor_motion_catalog.gd")
## Optional authored transitions, selected by the exact outgoing source frame.
## Missing coverage never borrows a different foot/pose or delays player input.
static func choose(actor: Dictionary, from_state: String, direction: String, source_frame: int, allow_pending: bool=false) -> Dictionary:
	var states: Dictionary=actor.get("states",{})
	var outgoing: Dictionary=states.get(from_state,{}).get(direction,{})
	var source_frames: Array=outgoing.get("frames",[])
	if source_frame<0 or source_frame>=source_frames.size(): return _absent("invalid_source_frame")
	var matches: Array[Dictionary]=[]
	for state: String in states:
		var clip: Dictionary=states[state].get(direction,{})
		var raw: Variant=clip.get("transition_from",{})
		if not raw is Dictionary: return _absent("invalid_transition_entry")
		var entry: Dictionary=raw
		if entry.get("state","")!=from_state: continue
		var coverage: Variant=entry.get("frames",[])
		if not coverage is Array: return _absent("invalid_source_coverage")
		var seen: Dictionary={}
		for index: Variant in coverage:
			# JSON numbers may arrive as floats; accept only finite whole indices.
			if typeof(index) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(index)) or float(index)!=floorf(float(index)) or float(index)<0 or float(index)>=source_frames.size(): return _absent("invalid_source_coverage")
			if seen.has(int(index)): return _absent("invalid_source_coverage")
			seen[int(index)]=true
		if not seen.has(source_frame): continue
		if not allow_pending and clip.get("review_status","")!="approved": return _absent("unapproved_transition")
		var duration: Variant=clip.get("duration_seconds",0)
		if typeof(duration) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(duration)) or float(duration)<=0: return _absent("invalid_duration")
		var frames: Array=clip.get("frames",[])
		if frames.is_empty(): return _absent("missing_transition_frames")
		if not frames[0] is Dictionary or not source_frames[source_frame] is Dictionary: return _absent("invalid_entry_frame")
		if Motion.phase_index(clip,0.5)<0: return _absent("invalid_transition_timing")
		# Preserve the outgoing bitmap AND its declared coordinate transform. A
		# stationary integer-pixel bench can hide a one-pixel registration error.
		for key: String in ["path","rect","pivot","registration_offset"]:
			var fallback: Variant=actor.get("pivot",[32,60]) if key=="pivot" else [0,0] if key=="registration_offset" else null
			if frames[0].get(key,fallback)!=source_frames[source_frame].get(key,fallback): return _absent("entry_pose_mismatch")
		matches.append({"available":true,"reason_code":"","state":state,"duration_seconds":float(duration),"source_state":from_state,"source_frame":source_frame,"direction":direction})
	if matches.size()>1: return _absent("ambiguous_transition")
	return matches[0] if matches.size()==1 else _absent("not_authored")

static func _absent(reason: String) -> Dictionary:
	return {"available":false,"reason_code":reason}
