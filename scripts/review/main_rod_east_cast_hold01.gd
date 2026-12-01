extends "res://scripts/main.gd"
## PRIVATE presentation pilot. FishingSession owns all time/input/cost/rewards.
const RodSource = preload("res://scripts/review/rod_east_cast_hold01.gd")
var rod_review_enabled := false
var rod_review_source: RefCounted
var rod_review_errors: Array[String] = []
var rod_review_capture: Dictionary = {}
var rod_review_session: WeakRef
var rod_review_draws := 0
var rod_review_legacy_suppressed := 0
var rod_review_last_tint := Color.WHITE

func _ready() -> void:
	super._ready()
	if not rod_review_enabled:return
	rod_review_source=RodSource.new()
	if not rod_review_source.configure():_rod_error("source_configuration:"+str(rod_review_source.error))

func _rod_error(reason: String) -> void:
	if not rod_review_errors.has(reason):rod_review_errors.append(reason);push_error(reason)

func _rod_scope(aim: Vector2) -> bool:
	var captured_tier: int=action_equipment_tier if fishing!=null else Game.equipment
	return rod_review_enabled and captured_tier==0 and actor_direction(aim)=="right"

func _rod_owned() -> bool:
	return rod_review_enabled and fishing!=null and rod_review_session!=null and rod_review_session.get_ref()==fishing and not rod_review_capture.is_empty()

func start_fishing() -> void:
	var previous: RefCounted=fishing
	super.start_fishing() # Includes actual shoreline, pool, status, cost, seed, latch.
	if fishing==null or fishing==previous or not _rod_scope(facing):return
	rod_review_session=weakref(fishing)
	rod_review_capture={"session_id":fishing_session_id,"origin":hero,"target":bobber,"facing":facing,"tier":action_equipment_tier,"region":str(world.region),"species_id":str(fishing_species.id),"release_seconds":0.27,"landing_seconds":0.48}
	var release: Dictionary=rod_review_source.prepare(0.27,hero,47.0) if rod_review_source!=null else {}
	if not release.get("valid",false):_rod_error("release_source_invalid");return
	rod_review_capture.release_world=Vector2(release.line_tip)

func rod_review_snapshot() -> Dictionary:
	var enabled: bool=_rod_owned()
	var pose: Dictionary={}
	if enabled and rod_review_source!=null:pose=rod_review_source.prepare(float(fishing.elapsed),hero,47.0)
	var valid: bool=enabled and bool(pose.get("valid",false)) and rod_review_capture.has("release_world")
	var result: Dictionary={"enabled":enabled,"valid":valid,"pose":pose,"capture":rod_review_capture.duplicate(true),"source_loads":rod_review_source.textures.size() if rod_review_source!=null else 0,"session_state":str(fishing.state) if fishing!=null else "none","session_elapsed":float(fishing.elapsed) if fishing!=null else -1.0,"visual_phase":"none","float_world":Vector2.INF,"line_tip":Vector2.INF}
	if not valid:return result
	var elapsed_seconds: float=fishing.elapsed
	var tip: Vector2=pose.line_tip
	var float_world: Vector2=bobber
	if elapsed_seconds<0.27:
		float_world=tip;result.visual_phase="attached_preparation"
	elif elapsed_seconds<0.48:
		var progress: float=clampf((elapsed_seconds-0.27)/0.21,0.0,1.0)
		float_world=Vector2(rod_review_capture.release_world).lerp(bobber,progress)+Vector2(0,-sin(progress*PI)*52)
		result.visual_phase="released_flight"
	else:result.visual_phase="native_target_hold"
	result.float_world=float_world;result.line_tip=tip
	return result

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float=47.0, tint: Color=Color.WHITE, equipment_kind: String="", tier: int=0, action_target: Vector2=Vector2.INF) -> void:
	if _rod_owned() and id=="hero" and at==hero and state=="pour" and height==47.0:
		var shown: Dictionary=rod_review_snapshot()
		if not shown.valid:_rod_error("selected_pose_invalid");return
		if not rod_review_source.draw_pose(self,shown.pose,tint):_rod_error("selected_draw_failed");return
		rod_review_draws+=1;rod_review_last_tint=tint
		return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func fishing_scene_bounds(target: Vector2, aim: Vector2) -> Rect2:
	if not _rod_scope(aim) or rod_review_source==null or not str(rod_review_source.error).is_empty():return super.fishing_scene_bounds(target,aim)
	var bounds: Rect2=VisualGeometry.actor_rect(hero,47.0,26.0).merge(Rect2(target-Vector2(20,20),Vector2(40,40)))
	var release_world:=Vector2.INF
	for milliseconds: int in RodSource.START_MS:
		var pose: Dictionary=rod_review_source.prepare(float(milliseconds)/1000.0,hero,47.0)
		if not pose.get("valid",false):_rod_error("camera_source_invalid");return super.fishing_scene_bounds(target,aim)
		bounds=bounds.merge(pose.body_rect)
		for point: Vector2 in pose.anchors_world.values():bounds=bounds.merge(Rect2(point-Vector2(4,4),Vector2(8,8)))
		if milliseconds==270:release_world=pose.line_tip
	for index: int in range(33):
		var progress: float=index/32.0
		bounds=bounds.expand(release_world.lerp(target,progress)+Vector2(0,-sin(progress*PI)*52))
	return bounds.grow(2)

func draw_fishing() -> void:
	if not _rod_owned():super.draw_fishing();return
	var shown: Dictionary=rod_review_snapshot()
	if not shown.valid:_rod_error("selected_line_invalid");return
	rod_review_legacy_suppressed+=1 # Old two procedural rod strokes only; new rigid gear is in source.
	var tip: Vector2=shown.line_tip
	var float_pos: Vector2=shown.float_world
	var line:=PackedVector2Array()
	for i: int in range(17):
		var t: float=i/16.0
		line.append(tip.lerp(float_pos,t)+Vector2(0,sin(t*PI)*10))
	draw_polyline(line,Color(0.87,0.94,0.87,0.85),1)
	if fishing.state!="casting":
		for i: int in range(2):
			var phase: float=fposmod(elapsed*1.2+i*0.5,1.0)
			draw_set_transform(float_pos,0,Vector2(1,0.4))
			draw_arc(Vector2.ZERO,4+phase*18,0,TAU,24,Color(0.7,0.93,1,(1-phase)*(0.25+fishing.ripple_strength*0.5)),1)
			draw_set_transform(Vector2.ZERO)
	if fishing.bobber_depth<0.9:
		var p: Vector2=float_pos+Vector2(0,fishing.bobber_depth*9)
		draw_line(p-Vector2(0,10),p,Color("fff2ca"),3)
		draw_circle(p-Vector2(0,3),3,Color("ee7567"))
	else:draw_string(ThemeDB.fallback_font,float_pos+Vector2(-42,-22),"AFUNDOU!",HORIZONTAL_ALIGNMENT_CENTER,90,16,Color("fff4bd"))
