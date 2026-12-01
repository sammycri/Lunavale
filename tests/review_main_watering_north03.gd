extends "res://scripts/main.gd"
## Opt-in N four-material presentation only. Normal Main owns intent, clocks, energy,
## farm transactions, pause, cancellation and captured tier. No gameplay override.
var watering_review_draws:=0
var watering_review_flow_draws:=0
var watering_review_last_error:=""

func _watering_review_pose(at: Vector2,view: Vector2,phase: float,height: float,tier: int) -> Dictionary:
	var eligible: bool=semantic_motion_preview and tool_action_timer>0 and tool_action=="hero_watering" and actor_direction(view)=="up" and tier in [0,1,2,3] and height==47.0 and active_work_intent.get("family","")=="watering" and int(active_work_intent.get("tier",-1))==tier
	if not eligible:return {"enabled":false,"flow":false}
	var authored: Dictionary=semantic_action_pose("hero",at,view,"watering",phase,height,tier,true)
	if authored.is_empty():return {"enabled":true,"valid":false,"flow":false,"error":"missing_authored_watering"}
	var prepared: Dictionary=SemanticRendererScript.prepare(authored.sample,authored.equipment,at,height)
	if not prepared.get("valid",false):return {"enabled":true,"valid":false,"flow":false,"error":prepared.get("reason_code","")}
	var key: int=int(authored.sample.frame)
	var flow: bool=key==7 or key==8
	var segments: Array[Dictionary]=[]
	if flow:
		# A moving droplet pattern follows the frozen action clock. Pause freezes
		# this visual phase too; neither wall time nor current slot/tier drives it.
		var offset: float=fposmod(tool_timeline_elapsed()*30.0,1.0)
		for index: int in range(6):
			var t: float=(float(index)+offset)/6.0
			var point: Vector2=Vector2(prepared.working_edge).lerp(Vector2(prepared.contact_expected),t)
			segments.append({"from":point,"to":point+Vector2(0,1)})
		segments.append({"from":Vector2(prepared.contact_expected)-Vector2(2,0),"to":Vector2(prepared.contact_expected)+Vector2(2,0)})
	return {"enabled":true,"valid":true,"flow":flow,"key":key,"phase":phase,"elapsed":tool_timeline_elapsed(),"sample":authored.sample,"equipment":authored.equipment,"prepared":prepared,"spout":prepared.working_edge,"landing":prepared.contact_expected,"segments":segments,"captured_tier":tier,"selected_tier":Game.equipment,"selected_slot":tool,"intent":active_work_intent.duplicate(true),"presentation_only":true,"hit_authority":false}

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if id!="hero" or family!="watering" or actor_direction(view)!="up":return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	var shown: Dictionary=_watering_review_pose(at,view,phase,height,tier)
	if shown.get("enabled",false) and not shown.get("valid",false):watering_review_last_error=str(shown.get("error","invalid"));return false
	# NORTH stream is on the far plane, BEFORE the unchanged normal compositor.
	# Full occlusion is correct: do not move spout or overlay water on the head.
	if shown.get("enabled",false) and shown.flow:
		for segment: Dictionary in shown.segments:draw_line(segment["from"],segment["to"],Color("89c6cf")*tint,1)
		watering_review_flow_draws+=1
	var okay: bool=super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)
	if not okay:return false
	if shown.get("enabled",false):watering_review_draws+=1
	return true

func watering_review_snapshot() -> Dictionary:
	var motion: Dictionary=motion_snapshot()
	var shown: Dictionary=_watering_review_pose(hero,motion.vector,float(motion.phase),47,int(motion.equipment_tier))
	shown["draws"]=watering_review_draws;shown["flow_draws"]=watering_review_flow_draws;shown["last_error"]=watering_review_last_error
	shown["scope"]="N four-material opt-in accepted16key source cycle only. Normal Main farm event/cost unchanged. Flow is presentation on FAR plane before tool/body/head; draw count never proves visible water. Real wetsoil pixels and optical review required. Captured tier/slot/origin remain fixed. Other actions delegate unchanged."
	return shown

# Water feedback is ground feedback. The neutral normal hook owns the one draw
# loop, mark geometry/color/lifetime; this classifier only selects its plane.
func contact_mark_plane(mark: Dictionary) -> String:
	if str(mark.get("kind",""))=="water":return "ground"
	return super.contact_mark_plane(mark)
