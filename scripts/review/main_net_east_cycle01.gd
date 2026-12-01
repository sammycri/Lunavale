extends "res://scripts/main.gd"
## Private E/starter presentation only. Native sweep/fee/target/time/AI inherited.
const NetCycleSource = preload("res://scripts/review/net_east_cycle_source02.gd")
var net_review_enabled := false
var net_review_source: RefCounted
var net_review_errors: Array[String]=[]
var net_review_draws := 0
var net_review_legacy_suppressed := 0
var net_review_last_tint := Color.WHITE

func _ready() -> void:
	super._ready()
	if net_review_enabled:
		net_review_source=NetCycleSource.new()
		if not net_review_source.valid: net_review_errors.append("net_source:"+str(net_review_source.error))

func net_review_selected(height: float=47.0) -> bool:
	return net_review_enabled and started and net_timer>0 and actor_direction(net_facing)=="right" and action_equipment_tier==0 and height==47.0

func net_review_snapshot(at: Vector2=Vector2.INF,height: float=47.0) -> Dictionary:
	var enabled: bool=net_review_selected(height)
	var elapsed_seconds: float=Actions.duration("net")-net_timer
	var result: Dictionary={"enabled":enabled,"valid":false,"elapsed":elapsed_seconds,"native_timer":net_timer,"native_pending":net_pending,"reuse_remaining":attack_timer,"direction":actor_direction(net_facing),"captured_tier":action_equipment_tier,"frame":-1,"phase":Actions.body_phase("net",elapsed_seconds),"source_loads":0,"cached_sources":0,"pose":{},"error":""}
	if not enabled:return result
	if net_review_source==null or not net_review_source.valid:
		result.error="selected_net_source_unavailable"
		return result
	result.source_loads=net_review_source.loads
	result.cached_sources=net_review_source.textures.size()
	var feet: Vector2=hero if not at.is_finite() else at
	var pose: Dictionary=net_review_source.prepare(elapsed_seconds,feet,height)
	result.pose=pose;result.valid=bool(pose.get("valid",false));result.frame=int(pose.get("frame",-1));result.error=str(pose.get("reason_code",""))
	return result

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if id=="hero" and net_review_selected(height) and state=="swing" and actor_direction(direction)=="right" and tier==0:
		var shown: Dictionary=net_review_snapshot(at,height)
		net_review_last_tint=tint
		if not shown.get("valid",false) or net_review_source==null or not net_review_source.draw_pose(self,shown.pose,tint):
			var reason: String=str(shown.get("error","net_draw_failed"))
			if reason.is_empty():reason="net_draw_failed"
			if not net_review_errors.has(reason):net_review_errors.append(reason)
			draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
		else:net_review_draws+=1
		return # One authored body/net. A selected error cannot resurrect legacy gear.
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func draw_net(at: Vector2) -> void:
	if net_review_selected():
		net_review_legacy_suppressed+=1
		return
	super.draw_net(at)
