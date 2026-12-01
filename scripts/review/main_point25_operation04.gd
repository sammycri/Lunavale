extends "res://scripts/main.gd"
## PRIVATE logic/preview consumer. Inherited artwork is NOT contact-approved.
## The experimental schema never passes through WorkIntent3 or old captures.
const Point25=preload("res://scripts/review/point25_operation_plan02.gd")
const Cadence=preload("res://scripts/review/mining_family.gd")
var point25_enabled := false
var point25_request: Dictionary={}
var point25_plan: Dictionary={}
var point25_pending := false
var point25_strength := 0
var point25_timing: Dictionary={}
var point25_last_result: Dictionary={}

func point25_preview() -> Dictionary:
	if not point25_enabled:return {}
	var request: Dictionary={"input_schema":Point25.INPUT_SCHEMA,"origin":hero,"view":actor_direction(facing),"region":str(world.region),"family":"pickaxe","tier":Game.equipment,"sequence":work_sequence+1}
	if pointer_work_point.is_finite():request["pointer_world"]=pointer_work_point
	return Point25.capture(request)

func _point25_current() -> bool:
	return point25_enabled and tool_action=="hero_pickaxe" and not point25_plan.is_empty() and tool_action_timer>0

func begin_free_tool_action(slot: int) -> bool:
	if not point25_enabled or slot!=3:return super.begin_free_tool_action(slot)
	if not started or ui.modal or tool_action_timer>0 or attack_timer>0 or fishing!=null or dash_visual_timer>0 or net_timer>0:return false
	var plan: Dictionary=point25_preview()
	if not plan.get("valid",false):return false
	point25_request=plan.captured_input.duplicate(true)
	point25_plan=Point25.snapshot(plan,point25_request)
	if not point25_plan.get("valid",false):return false
	point25_timing=Cadence.timing(str(plan.visual_plan.view))
	point25_strength=1+int(point25_request.tier)+int(Game.level("mining")/3.0)
	point25_pending=true
	point25_last_result={}
	work_sequence=int(point25_request.sequence)
	action_equipment_tier=int(point25_request.tier)
	tool_action="hero_pickaxe"
	tool_action_timer=float(point25_timing.duration_seconds)
	attack_timer=tool_action_timer
	tool_action_facing=WorkIntentScript.DIRECTIONS[Point25.VIEWS.find(plan.visual_plan.view)]
	tool_action_target=Vector2(plan.visual_plan.focus_projected)-Vector2(0,12)
	facing=tool_action_facing
	pending_tool_action={"point25":true,"region":str(world.region)}
	active_work_intent.clear()
	active_mining_stroke.clear()
	active_mining_visual=null
	active_mining_east_pilot=null
	active_mining_family=null
	active_mining_contact={}
	return true

func tool_timeline_duration() -> float:
	return float(point25_timing.duration_seconds) if _point25_current() else super.tool_timeline_duration()

func tool_timeline_contact() -> float:
	return float(point25_timing.contact_seconds) if _point25_current() else super.tool_timeline_contact()

func tool_timeline_elapsed() -> float:
	if _point25_current():return float(point25_timing.duration_seconds)-tool_action_timer
	return super.tool_timeline_elapsed()

func _point25_valid_context() -> bool:
	return Point25.validate(point25_plan,point25_request) and started and not ui.modal and fishing==null and str(world.region)==str(point25_request.region) and hero==point25_request.origin and work_sequence==point25_request.sequence and action_equipment_tier==point25_request.tier and tool_action=="hero_pickaxe"

func _point25_geometry(plan: Dictionary) -> Dictionary:
	if not plan.get("valid",false) or not plan.effect_selection.accepted:return {}
	var cell: Vector2i=plan.effect_selection.cell # Scalar-authoritative; never floor projected P.
	var occupancy: Dictionary=WorldGridScript.resource_at(world.resources,cell,Game.removed)
	if not occupancy.valid or occupancy.status!="found":return {}
	var resource: Dictionary=occupancy.resource
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite():return {}
	if not ToolRules.resource_request(resource,3,false).allowed:return {}
	var origin: Vector2=plan.captured_input.origin
	var endpoint: Vector2=WorldGridScript.center(cell)
	if not world.has_line_of_sight(origin,endpoint,str(resource.id)):return {}
	# Feedback remains explicitly provisional. Neither face nor alpha selects a hit.
	var impact: Vector2=endpoint-Vector2(0,ResourceGeometry.FACE_HEIGHT)
	var registered: Dictionary=tile_resource_pose(resource)
	if registered.get("enabled",false):
		if not registered.get("valid",false):impact=Vector2.INF
		elif occupancy.footprint.size==Vector2i.ONE:impact=registered.impact_point
		else:
			var shown: Dictionary=ResourceCellFeedbackScript.at_cell(registered,cell)
			impact=shown.point if shown.valid else Vector2.INF
	return {"allowed":true,"resource_id":str(resource.id),"resource_position":Vector2(resource.pos),"cell":cell,"impact_point":impact,"origin":origin,"LOS_endpoint":endpoint,"point25_schema":Point25.SCHEMA,"presentation_accepted":false}

func mining_preview(intent: Dictionary={}) -> Dictionary:
	if not point25_enabled:return super.mining_preview(intent)
	var plan: Dictionary=point25_plan if _point25_current() else point25_preview()
	return _point25_geometry(plan)

func mining_target_cell_snapshot() -> Dictionary:
	if not point25_enabled:return super.mining_target_cell_snapshot()
	if not started or ui.modal or (not _point25_current() and tool!=3):return {}
	var plan: Dictionary=point25_plan if _point25_current() else point25_preview()
	if not plan.get("valid",false):return {}
	var accepted: bool=plan.effect_selection.accepted
	var cell: Vector2i=plan.effect_selection.cell if accepted else plan.pointer_request.requested_cell
	return {"cell":cell,"rect":WorldGridScript.rect(cell).grow(-1),"tint":Color("b9d990") if accepted else Color("e89580"),"effect_accepted":accepted,"schema":Point25.SCHEMA}

func resolve_tool_contact() -> void:
	if not pending_tool_action.has("point25"):super.resolve_tool_contact();return
	pending_tool_action={} # Consume before callbacks, including invalid/empty cases.
	if not point25_pending:return
	point25_pending=false
	point25_last_result={"attempted":true,"effect":false,"reason":"invalid_context"}
	if not _point25_valid_context():return
	if not point25_plan.effect_selection.accepted:
		point25_last_result.reason="pointer_cell_unreachable";return
	var geometry: Dictionary=_point25_geometry(point25_plan)
	active_mining_contact=geometry
	if geometry.is_empty():point25_last_result.reason="no_eligible_current_occupant";return
	for resource: Dictionary in world.resources:
		if str(resource.id)!=geometry.resource_id:continue
		var request: Dictionary=ToolRules.resource_request(resource,3,false)
		if request.allowed:
			var applied: bool=resolve_resource_hit(resource,point25_strength,float(request.energy_cost),geometry.impact_point)
			point25_last_result={"attempted":true,"effect":applied,"reason":"native_transaction","cell":geometry.cell,"id":geometry.resource_id,"tier":action_equipment_tier,"strength":point25_strength}
		return

func cancel_tool_action() -> void:
	point25_pending=false
	point25_request.clear()
	point25_plan.clear()
	point25_timing.clear()
	super.cancel_tool_action()
