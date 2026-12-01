class_name ActorMotionCatalog
extends RefCounted
## Eight-way motion, with stable full-canvas anchors. No per-frame tight crops.
## Missing clips are explicit in the sample; callers can avoid promising artwork
## that has not been authored yet.
const MANIFEST_PATH := "res://assets/art/motion_v3/catalog.json"
const ACTIONS_PATH := "res://assets/art/motion_v3/actions.json"
const REFINEMENTS_PATH := "res://assets/art/motion_v4/catalog.json"
const PRODUCTION_PATH := "res://assets/art/motion_v5/catalog.json"
const DIRECTIONS: Array[String] = ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]
static var _data: Dictionary = {}

static func _ensure_loaded() -> void:
	if not _data.is_empty(): return
	if not FileAccess.file_exists(MANIFEST_PATH): return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if parsed is Dictionary: _data = parsed.get("actors", {})
	_merge_overlay(ACTIONS_PATH)
	_merge_overlay(REFINEMENTS_PATH)
	_merge_overlay(PRODUCTION_PATH)

static func _merge_overlay(path: String) -> void:
	if not FileAccess.file_exists(path): return
	var actions: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not actions is Dictionary: return
	for actor_id in actions.get("actors", {}):
		var addition: Dictionary = actions.actors[actor_id]
		if not _data.has(actor_id):
			_data[actor_id] = addition.duplicate(true)
			continue
		var actor: Dictionary = _data[actor_id]
		if not actor.has("states"): actor["states"] = {}
		for state in addition.get("states", {}):
			if not actor.states.has(state): actor.states[state] = {}
			for direction in addition.states[state]:
				actor.states[state][direction] = addition.states[state][direction].duplicate(true)

static func reload() -> void:
	_data.clear()
	_ensure_loaded()

static func visual(id: String) -> Dictionary:
	_ensure_loaded()
	return _data.get(id, {})

static func has_clip(id: String, state: String, direction: String) -> bool:
	var data := visual(id)
	return not data.get("states", {}).get(state, {}).get(direction, {}).get("frames", []).is_empty()

static func frame_count(id: String, state: String, direction: String) -> int:
	return visual(id).get("states", {}).get(state, {}).get(direction, {}).get("frames", []).size()

static func sample(id: String, state: String, direction: String, phase: float) -> Dictionary:
	var data := visual(id)
	if data.is_empty(): return {}
	if direction not in DIRECTIONS: direction = "down"
	var actual_state := state
	if not has_clip(id, state, direction): actual_state = "idle"
	var clip: Dictionary = data.get("states", {}).get(actual_state, {}).get(direction, {})
	var frames: Array = clip.get("frames", [])
	if frames.is_empty(): return {}
	var normalized := fposmod(phase, 1.0) if actual_state in ["walk", "run"] else clampf(phase, 0.0, 0.999999)
	if actual_state == "swing" and clip.has("contact_frame"):
		# The authored contact may land on a different source frame in each view.
		# Keep gameplay impact at phase .5 and preserve anticipation/recovery time.
		var contact := clampi(int(clip.contact_frame), 0, frames.size() - 1)
		var contact_phase := (float(contact) + 0.5) / float(frames.size())
		if normalized <= 0.5:
			normalized = lerpf(0.0, contact_phase, normalized * 2.0)
		else:
			normalized = lerpf(contact_phase, 1.0, (normalized - 0.5) * 2.0)
	var index := phase_index(clip,normalized)
	if index<0: return {}
	var frame: Dictionary = frames[index]
	var rect: Array = frame.get("rect", [0, 0, 64, 64])
	var pivot: Array = frame.get("pivot", data.get("pivot", [32, 60]))
	var hand: Array = frame.get("hand", [32, 42])
	var registration: Array = frame.get("registration_offset", [0, 0])
	return {
		"path": frame.get("path", clip.get("path", "")),
		"rect": Rect2(rect[0], rect[1], rect[2], rect[3]),
		"pivot": Vector2(pivot[0], pivot[1]),
		"scale_height": float(data.get("scale_height", 56.0)),
		"hand": Vector2(hand[0], hand[1]),
		"hand_angle": float(frame.get("hand_angle", 0.0)),
		"hand_authored": bool(frame.get("hand_authored", false)),
		"registration_offset": Vector2(registration[0], registration[1]),
		"equipment_behind": bool(frame.get("equipment_behind", false)),
		"state": actual_state,
		"requested_state": state,
		"direction": direction,
		"frame": index,
		"frame_count": frames.size(),
		"contact_frame": int(clip.get("contact_frame", -1)),
		"fps": float(clip.get("fps", 8.0)),
	}

static func phase_index(clip: Dictionary, phase: float) -> int:
	var frames: Array=clip.get("frames",[])
	if frames.is_empty() or not is_finite(phase): return -1
	if not clip.has("phase_starts"): return mini(int(clampf(phase,0,0.999999)*frames.size()),frames.size()-1)
	var starts: Variant=clip.phase_starts
	if not starts is Array or starts.size()!=frames.size() or starts.is_empty(): return -1
	var previous: float=-1
	var selected:=0
	for index: int in starts.size():
		if typeof(starts[index]) not in [TYPE_INT,TYPE_FLOAT]: return -1
		var value:=float(starts[index])
		if not is_finite(value) or value<0 or value>=1 or value<=previous or (index==0 and value!=0): return -1
		if phase>=value: selected=index
		previous=value
	return selected
