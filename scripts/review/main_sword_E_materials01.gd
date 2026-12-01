extends "res://scripts/main.gd"
## Presentation only. attack/resolve/_process/Game/AI and normal catalogs inherited.
const SwordCycleSource = preload("res://scripts/review/sword_e_material_source02.gd")
var sword_review_enabled := false
var sword_review_source: RefCounted
var sword_review_errors: Array[String] = []
var sword_review_draws := 0

func _ready() -> void:
	super._ready()
	if sword_review_enabled:
		sword_review_source = SwordCycleSource.new()
		if not sword_review_source.valid: sword_review_errors.append("sword_source:"+str(sword_review_source.error))

func sword_review_snapshot(at: Vector2=Vector2.INF,height: float=47.0) -> Dictionary:
	var enabled: bool = sword_review_enabled and started and sword_active and actor_direction(sword_facing)=="right" and action_equipment_tier>=0 and action_equipment_tier<=3 and height==47.0
	var elapsed_seconds: float = Actions.duration("sword")-attack_timer
	var result: Dictionary = {"enabled":enabled,"valid":false,"elapsed":elapsed_seconds,"native_timer":attack_timer,"native_pending":sword_pending,"direction":actor_direction(sword_facing),"captured_tier":action_equipment_tier,"captured_damage":action_damage,"frame":-1,"phase":Actions.body_phase("sword",elapsed_seconds),"source_loads":0,"cached_sources":0,"pose":{},"error":""}
	if not enabled: return result
	if sword_review_source==null or not sword_review_source.valid:
		result.error = "selected_sword_source_unavailable"
		return result
	result.source_loads = sword_review_source.loads
	result.cached_sources = sword_review_source.textures.size()
	var feet: Vector2 = hero if not at.is_finite() else at
	var pose: Dictionary = sword_review_source.prepare_tier(elapsed_seconds,feet,action_equipment_tier,height)
	result.pose = pose
	result.valid = bool(pose.get("valid",false))
	result.frame = int(pose.get("frame",-1))
	result.error = str(pose.get("reason_code",""))
	return result

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if sword_review_enabled and id=="hero" and equipment_kind=="sword" and actor_direction(direction)=="right" and tier>=0 and tier<=3 and height==47.0 and sword_active:
		var shown: Dictionary = sword_review_snapshot(at,height)
		if not shown.get("valid",false) or sword_review_source==null or not sword_review_source.draw_pose(self,shown.pose,tint):
			var reason: String = str(shown.get("error","sword_draw_failed"))
			if reason.is_empty(): reason="sword_draw_failed"
			if not sword_review_errors.has(reason): sword_review_errors.append(reason)
			draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
		else: sword_review_draws+=1
		return # Exactly one body/weapon. Selected failure cannot restore legacy gear.
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)
