extends RefCounted
## Render-only rod state. Main owns the session, inputs, cooldown, save and awards.

const Motion = preload("res://scripts/rod_motion_family.gd")
const RELEASE_TIME := 0.27
const LAND_TIME := 0.48

var _motion: RefCounted
var _cast: Dictionary = {}
var _withdrawal: Dictionary = {}

func _init(family: RefCounted) -> void:
	_motion = family

func clear() -> void:
	_cast.clear()
	_withdrawal.clear()

func clear_withdrawal() -> void:
	_withdrawal.clear()

func capture_cast(view: String, id: String, origin: Vector2, target: Vector2, facing: Vector2, tier: int, region: String) -> bool:
	if id.is_empty() or region.is_empty() or not target.is_finite() or not facing.is_finite() or tier < 0 or tier > 3:
		return false
	var pose: Dictionary = _motion.cast_pose(view, RELEASE_TIME, origin)
	if not pose.get("valid", false):
		return false
	clear()
	_cast = {
		"id": id, "view": view, "origin": origin, "target": target,
		"facing": facing, "tier": tier, "region": region, "release": pose.line_tip,
	}
	return true

func cast_visual(id: String, seconds: float, feet: Vector2, facing: Vector2, region: String) -> Dictionary:
	if _cast.is_empty() or _cast.id != id or not _same_context(_cast, feet, facing, region):
		return {"valid": false}
	var pose: Dictionary = _motion.cast_pose(_cast.view, seconds, feet)
	if not pose.get("valid", false):
		return {"valid": false}
	var float_at: Vector2 = _cast.target
	if seconds < RELEASE_TIME:
		float_at = pose.line_tip
	elif seconds < LAND_TIME:
		var progress := (seconds - RELEASE_TIME) / (LAND_TIME - RELEASE_TIME)
		float_at = Vector2(_cast.release).lerp(float_at, progress) + Vector2(0, -sin(progress * PI) * 52.0)
	return {"valid": true, "pose": pose, "tip": pose.line_tip, "float": float_at}

func dry_visual(view: String, seconds: float, feet: Vector2, tier: int) -> Dictionary:
	if tier < 0 or tier > 3 or seconds >= LAND_TIME:
		return {"valid": false}
	return _motion.cast_pose(view, seconds, feet)

func finish_cast(id: String, seconds: float, caught: bool, visual_clock: float) -> bool:
	if _cast.is_empty() or _cast.id != id:
		return false
	var view: String = _cast.view
	var key: String = _motion.cast_key(view, seconds)
	var route := Motion.withdrawal_id(key, caught)
	var duration: float = _motion.withdrawal_duration(view, route)
	var values := _cast
	_cast = {}
	if duration <= 0.0 or not is_finite(visual_clock):
		return false
	_withdrawal = {
		"view": view, "path": route, "origin": values.origin, "facing": values.facing,
		"tier": values.tier, "region": values.region, "started": visual_clock, "duration": duration,
	}
	return true

func maintain_withdrawal(visual_clock: float, feet: Vector2, facing: Vector2, region: String, blocked: bool) -> bool:
	if _withdrawal.is_empty():
		return false
	var age: float = visual_clock - float(_withdrawal.started)
	if blocked or not is_finite(age) or age < 0.0 or age >= float(_withdrawal.duration) or not _same_context(_withdrawal, feet, facing, region):
		clear_withdrawal()
		return false
	return true

func withdrawal_visual(visual_clock: float, feet: Vector2, facing: Vector2, region: String, blocked: bool) -> Dictionary:
	if not maintain_withdrawal(visual_clock, feet, facing, region, blocked):
		return {"valid": false}
	return _motion.withdrawal_pose(_withdrawal.view, _withdrawal.path, visual_clock - float(_withdrawal.started), feet)

func _same_context(values: Dictionary, feet: Vector2, facing: Vector2, region: String) -> bool:
	return values.origin == feet and values.facing == facing and values.region == region

func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color) -> bool:
	return _motion.draw_pose(canvas, pose, tint)

func scene_bounds(view: String, feet: Vector2, target: Vector2) -> Rect2:
	return _motion.scene_bounds(view, feet, target)

func has_withdrawal() -> bool:
	return not _withdrawal.is_empty()

static func interrupts_withdrawal(event: InputEvent, legacy_hotbar_keys: bool = true) -> bool:
	if event is InputEventKey:
		if event.echo:
			return false
		if legacy_hotbar_keys and event.pressed and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_7:
			return true
	if event is InputEventMouseButton and event.pressed:
		return true
	for action: String in ["move_left", "move_right", "move_up", "move_down", "dash", "use_tool", "interact", "next_tool"]:
		if event.is_action_pressed(action):
			return true
	return false

