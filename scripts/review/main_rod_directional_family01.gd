extends "res://scripts/review/main_rod_east_exit01.gd"
## Eight-view private presentation. Native fishing still owns input, cost, timing
## and terminal results. Global equipment levels share the existing visual rod.

const Family = preload("res://scripts/review/rod_family_router01.gd")
var rod_family: RefCounted

func _ready() -> void:
	var enabled: bool = rod_review_enabled
	rod_review_enabled = false
	super._ready()
	rod_review_enabled = enabled
	if not enabled:
		return
	rod_family = Family.new()
	if not rod_family.configure():
		_rod_error("rod_family:" + str(rod_family.error))
		return

func _rod_scope(aim: Vector2) -> bool:
	if not rod_review_enabled or rod_family == null or not rod_family.valid:
		return false
	var tier: int = action_equipment_tier if fishing != null else Game.equipment
	if tier < 0 or tier > 3:
		return false
	var view := actor_direction(aim)
	var cast: RefCounted = rod_family.cast_for(view)
	if cast == null:
		return false
	if fishing != null:
		# The native target chooses facing. Camera queries may preview a prospective
		# pose, but cannot switch an existing session or its withdrawal to another view.
		if view != actor_direction(facing):
			return false
		if not rod_review_capture.is_empty() and view != actor_direction(rod_review_capture.facing):
			return false
		rod_exit_source = rod_family.exit_for(view)
	rod_review_source = cast
	return true

func _dry_rod_view() -> String:
	if not rod_review_enabled or rod_family == null or not rod_family.valid:
		return ""
	if not started or world == null or fishing != null or tool_action != "hero_rod" or tool_action_timer <= 0:
		return ""
	if action_equipment_tier < 0 or action_equipment_tier > 3:
		return ""
	return actor_direction(tool_action_facing)

func rod_dry_snapshot() -> Dictionary:
	var view := _dry_rod_view()
	if view.is_empty():
		return {"enabled": false, "valid": false}
	var source: RefCounted = rod_family.cast_for(view)
	var pose: Dictionary = source.prepare(tool_timeline_elapsed(), hero, 47.0)
	return {"enabled": true, "valid": pose.get("valid", false), "view": view, "tier": action_equipment_tier, "pose": pose}

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id == "hero" and at == hero and height == 47.0 and not _dry_rod_view().is_empty():
		var shown := rod_dry_snapshot()
		var source: RefCounted = rod_family.cast_for(shown.view)
		if not shown.valid or not source.draw_pose(self, shown.pose, tint):
			_rod_error("rod_dry_family_source_invalid")
			return
		rod_review_draws += 1
		rod_review_last_tint = tint
		return
	super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)

func draw_fishing() -> void:
	if not _dry_rod_view().is_empty():
		rod_review_legacy_suppressed += 1
		return
	super.draw_fishing()

