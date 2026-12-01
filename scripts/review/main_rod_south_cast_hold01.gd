extends "res://scripts/review/main_rod_east_cast_hold01.gd"
## Private S source with native fishing. No terminal withdrawal accepted here.
const SouthSource = preload("res://scripts/review/rod_south_cast_hold01.gd")

func _ready() -> void:
	# Initialize Main normally without allocating the unused east source cache.
	var selected: bool=rod_review_enabled
	rod_review_enabled=false
	super._ready()
	rod_review_enabled=selected
	if not selected:return
	rod_review_source=SouthSource.new()
	if not rod_review_source.configure():_rod_error("south_source_configuration:"+str(rod_review_source.error))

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
