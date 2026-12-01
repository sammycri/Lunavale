extends "res://scripts/main.gd"
## Private opt-in presentation ONLY. Native Main owns captured intent/tier,
## 420/210 clocks, input/soil/energy/cancel/save. Source02 and93PNG unchanged.
const WaterSource=preload("res://scripts/review/watering_family8x4_source02.gd")
const FlowBinding=preload("res://scripts/review/watering_flow_binding01.gd")
var watering_source: RefCounted
var watering_review_draws: int=0
var watering_review_flow_draws: int=0
var watering_review_impact_draws: int=0
var watering_review_last_error: String=""

func _ready() -> void:
	super._ready()
	if semantic_motion_preview:
		watering_source=WaterSource.new()
		if not watering_source.configure(Callable(art,"motion_texture")):watering_review_last_error="source_unavailable:"+str(watering_source.error)

func _flow_segments(pose: Dictionary,direction: String) -> Array[Dictionary]:
	# Same count/phase/interpolation as accepted Source02.flow; only its copied
	# endpoint has the explicit Root-authorized clamp. Never translate the spout.
	var result: Array[Dictionary]=[]
	var count: int=6 if direction in["right","up"] else 8
	var offset: float=.5 if int(pose.frame)==(8 if direction=="up" else 7) else 0.0
	for index: int in range(count):
		var t: float=(float(index)+offset)/float(count) if direction in["right","up","down","left"] else float(index)/7.0
		var at: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),t)
		result.append({"from":at,"to":at+Vector2(0,1)})
	return result

func _watering_review_pose(at: Vector2,view: Vector2,phase: float,height: float,tier: int) -> Dictionary:
	var active: bool=semantic_motion_preview and tool_action_timer>0 and tool_action=="hero_watering" and active_work_intent.get("family","")=="watering"
	if not active:return {"enabled":false,"flow":false,"segments":[],"impact_active":false,"last_error":watering_review_last_error}
	var direction: String=actor_direction(view)
	if watering_source==null or height!=47 or tier not in[0,1,2,3] or direction not in WaterSource.DIRS or int(active_work_intent.get("tier",-1))!=tier:return {"enabled":true,"valid":false,"flow":false,"error":"invalid_captured_source_request","last_error":watering_review_last_error}
	var prepared: Dictionary=watering_source.prepare(direction,phase,at,height,tier)
	if not prepared.get("valid",false):return {"enabled":true,"valid":false,"flow":false,"error":str(prepared.get("reason_code","invalid_source_pose")),"last_error":watering_review_last_error}
	var bound: Dictionary=FlowBinding.bind(active_work_intent,prepared)
	if not bound.get("valid",false):return {"enabled":true,"valid":false,"flow":false,"error":str(bound.get("reason_code","invalid_flow_binding")),"last_error":watering_review_last_error}
	var sample: Dictionary=watering_source.samples[direction][int(prepared.frame)].duplicate(true);sample["phase"]=phase
	var equipment: Dictionary=watering_source.gears[WaterSource.TIERS[tier]][str(sample.tool.view_id)].duplicate(true)
	var flowing: bool=bool(prepared.flow_visible)
	var segments: Array[Dictionary]=[]
	if flowing:segments=_flow_segments(bound.flow_pose,direction)
	var transform: Transform2D=get_global_transform_with_canvas()
	# Do not classify prepared/contact/render coordinates as WORLD tiles. World
	# cells come only from immutable native intent; screen points use the canvas.
	return {"enabled":true,"valid":true,"flow":flowing,"key":prepared.frame,"phase":phase,"elapsed":tool_timeline_elapsed(),"direction":direction,"sample":sample,"equipment":equipment,"prepared":prepared,"flow_pose":bound.flow_pose,"spout":prepared.working_edge,"landing":bound.flow_landing_projected,"segments":segments,"flow_order":prepared.flow_order,"captured_tier":tier,"selected_tier":Game.equipment,"selected_slot":tool,"intent":active_work_intent.duplicate(true),"captured_target_cell":active_work_intent.cell,"canonical_world_point":active_work_intent.work_point,"canonical_world_cell":WorldGridScript.cell_at(active_work_intent.work_point),"source_contact_expected_draw_frame":prepared.contact_expected,"flow_landing_world":bound.flow_landing_world,"flow_landing_cell":bound.flow_landing_cell,"flow_visual_delta":bound.flow_visual_delta,"zero_delta":bound.zero_delta,"flow_landing_draw_frame":bound.flow_landing_projected,"flow_landing_screen":transform*Vector2(bound.flow_landing_projected),"impact_draw_origin":Vector2(bound.flow_landing_projected).floor(),"impact_screen_origin":transform*Vector2(bound.flow_landing_projected).floor(),"impact_size":Vector2.ONE,"impact_active":flowing,"presentation_only":true,"hit_authority":false,"last_error":watering_review_last_error}

func _draw_flow(shown: Dictionary,tint: Color) -> void:
	if tint==Color.WHITE:
		# Literal accepted pattern, with only the copied safe landing endpoint.
		watering_source.flow(self,shown.flow_pose,str(shown.direction))
	else:
		for segment: Dictionary in shown.segments:draw_line(segment["from"],segment["to"],Color("89c6cf")*tint,1)
	# Explicit visual water arrival, including free/invalid gestures. This is NOT
	# a success mark and never changes soil/cost or calls a native action event.
	draw_rect(Rect2(shown.impact_draw_origin,Vector2.ONE),Color("89c6cf")*tint,true)
	watering_review_flow_draws+=1;watering_review_impact_draws+=1

func draw_character(id: String,at: Vector2,view: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if id!="hero" or equipment_kind!="watering" or not semantic_motion_preview:
		super.draw_character(id,at,view,state,phase,height,tint,equipment_kind,tier,action_target);return
	var shown: Dictionary=_watering_review_pose(at,view,phase,height,tier)
	if not shown.get("enabled",false):
		super.draw_character(id,at,view,state,phase,height,tint,equipment_kind,tier,action_target);return
	if not shown.get("valid",false):watering_review_last_error=str(shown.get("error","selected_source_unavailable"));return
	var commands: Array[Dictionary]=SemanticRendererScript.resolve_commands(shown.prepared.commands,Callable(watering_source,"texture"))
	if commands.size()!=shown.prepared.commands.size():watering_review_last_error="partial_source_resolution";return
	if shown.flow and str(shown.flow_order).begins_with("behind_"):_draw_flow(shown,tint)
	if not SemanticRendererScript.draw_commands(self,commands,tint):watering_review_last_error="source_body_draw_failed";return
	if shown.flow and str(shown.flow_order)=="front_after_actor_tool":_draw_flow(shown,tint)
	watering_review_draws+=1

func semantic_action_pose(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tier: int=0,allow_pending: bool=false) -> Dictionary:
	if id!="hero" or family!="watering" or not semantic_motion_preview:return super.semantic_action_pose(id,at,view,family,phase,height,tier,allow_pending)
	var shown: Dictionary=_watering_review_pose(at,view,phase,height,tier)
	return {"sample":shown.sample,"equipment":shown.equipment} if shown.get("valid",false) else {}

func watering_review_snapshot() -> Dictionary:
	var motion: Dictionary=motion_snapshot()
	var shown: Dictionary=_watering_review_pose(hero,motion.vector,float(motion.phase),47,int(motion.equipment_tier))
	shown["draws"]=watering_review_draws;shown["flow_draws"]=watering_review_flow_draws;shown["impact_draws"]=watering_review_impact_draws;shown["last_error"]=watering_review_last_error
	shown["scope"]="Private Main32 presentation only. Accepted Source body/gear/Q25 unchanged. Only copied flow landing clamped to captured tile interior plus one visual1px arrival during210..290; never success/damage/soil authority. Canvas-frame values are not world cells."
	return shown

func contact_mark_plane(mark: Dictionary) -> String:
	if str(mark.get("kind",""))=="water":return "ground"
	return super.contact_mark_plane(mark)
