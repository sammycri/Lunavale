extends "res://scripts/review/main_rod_east_exit01.gd"
## Private south exit pilot. Reuses the native-session exit protocol from east.
const SouthExit = preload("res://scripts/review/rod_south_exit_source01.gd")

func _ready() -> void:
	var enabled: bool = rod_review_enabled
	rod_review_enabled = false
	super._ready()
	rod_review_enabled = enabled
	if not enabled:
		return
	rod_exit_source = SouthExit.new()
	if not rod_exit_source.valid:
		_rod_error("south_exit_source:" + str(rod_exit_source.error))
		return
	rod_review_source = rod_exit_source.cast

func _rod_scope(aim: Vector2) -> bool:
	# Rod has one visual tier. Global equipment levels0..3 are still captured
	# by the native session, but do not select invented rod materials or legacy art.
	var captured_tier: int=action_equipment_tier if fishing!=null else Game.equipment
	return rod_review_enabled and captured_tier>=0 and captured_tier<=3 and actor_direction(aim)=="down"

func _south_dry_selected() -> bool:
	return rod_review_enabled and started and world!=null and fishing==null and tool_action=="hero_rod" and tool_action_timer>0 and action_equipment_tier>=0 and action_equipment_tier<=3 and actor_direction(tool_action_facing)=="down"

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if _south_dry_selected() and id=="hero" and at==hero and height==47.0:
		var pose: Dictionary=rod_review_source.prepare(tool_timeline_elapsed(),hero,height)
		if not pose.get("valid",false) or not rod_review_source.draw_pose(self,pose,tint):
			_rod_error("south_dry_source_invalid")
			return
		rod_review_draws+=1
		rod_review_last_tint=tint
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func draw_fishing() -> void:
	if _south_dry_selected():
		rod_review_legacy_suppressed+=1
		return # Same rigid source rod, with no fake line, water, bobber or Session.
	super.draw_fishing()
