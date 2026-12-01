extends "res://scripts/review/main_net_east_opening02.gd"
## PRIVATE E+S/starter. E delegates to accepted parent; S has its own mouth/source.
const SouthOpening = preload("res://scripts/review/net_opening_s01.gd")
const SouthSource = preload("res://scripts/review/net_south_cycle_source01.gd")
var net_south_source: RefCounted
var net_south_action_selected: bool=false
var net_south_draws: int=0

func _ready() -> void:
	super._ready()
	if net_review_enabled:
		net_south_source=SouthSource.new()
		if not net_south_source.valid:net_review_errors.append("south_net_source:"+str(net_south_source.error))

func swing_net() -> bool:
	var selected: Dictionary=SouthOpening.capture(actor_direction(facing),Game.equipment) if net_review_enabled else {}
	var began: bool=super.swing_net() # Literal native begin/E capture, once.
	if began:
		# Instrumentation is bounded to one action, not a history of all catches.
		net_opening_records.clear();net_opening_errors.clear()
		net_south_action_selected=not selected.is_empty()
		if net_south_action_selected:net_opening_profile=selected.duplicate(true)
	# Failed/repeated input preserves the active values and its one contact record.
	return began

func _south_active(height: float=47.0) -> bool:
	return net_review_enabled and started and net_timer>0 and net_south_action_selected and height==47.0

func net_review_selected(height: float=47.0) -> bool:
	return _south_active(height) or super.net_review_selected(height)

func net_review_snapshot(at: Vector2=Vector2.INF,height: float=47.0) -> Dictionary:
	if not _south_active(height):return super.net_review_snapshot(at,height)
	var seconds: float=Actions.duration("net")-net_timer
	var result: Dictionary={"enabled":true,"valid":false,"elapsed":seconds,"native_timer":net_timer,"native_pending":net_pending,"reuse_remaining":attack_timer,"direction":actor_direction(net_facing),"captured_tier":action_equipment_tier,"frame":-1,"phase":Actions.body_phase("net",seconds),"source_loads":0,"cached_sources":0,"pose":{},"error":""}
	if actor_direction(net_facing)!="down" or action_equipment_tier!=0:
		result.error="selected_south_context_invalid";return result
	if net_south_source==null or not net_south_source.valid:
		result.error="selected_south_source_unavailable";return result
	result.source_loads=net_south_source.loads;result.cached_sources=net_south_source.textures.size()
	var feet: Vector2=hero if not at.is_finite() else at
	var pose: Dictionary=net_south_source.prepare(seconds,feet,height)
	result.pose=pose;result.valid=bool(pose.get("valid",false));result.frame=int(pose.get("frame",-1));result.error=str(pose.get("reason_code",""))
	return result

func draw_character(id: String,at: Vector2,direction: Vector2,state: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,equipment_kind: String="",tier: int=0,action_target: Vector2=Vector2.INF) -> void:
	if id=="hero" and _south_active(height) and state=="swing":
		var shown: Dictionary=net_review_snapshot(at,height)
		net_review_last_tint=tint
		if not shown.get("valid",false) or net_south_source==null or not net_south_source.draw_pose(self,shown.pose,tint):
			var reason: String=str(shown.get("error","south_net_draw_failed"))
			if reason.is_empty():reason="south_net_draw_failed"
			if not net_review_errors.has(reason):net_review_errors.append(reason)
			draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
		else:net_review_draws+=1;net_south_draws+=1
		return # Selected S failure never resumes a legacy or E body/net.
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func resolve_net_contact() -> bool:
	if not net_south_action_selected:
		var delegated: bool=super.resolve_net_contact() # E eligibility/transaction remain parent-literal.
		if net_opening_records.size()>1:net_opening_records.assign([net_opening_records.back()])
		return delegated
	if not started or ui.modal or fishing!=null or world.region!=net_region:return false
	if not SouthOpening.valid_profile(net_opening_profile) or net_opening_context.get("sequence")!=net_opening_sequence or net_opening_context.get("facing")!=net_facing or net_opening_context.get("tier")!=action_equipment_tier or net_opening_context.get("region")!=net_region:
		if not net_opening_errors.has("selected_south_context_invalid"):net_opening_errors.append("selected_south_context_invalid")
		return false
	var candidates: Array[Dictionary]=[]
	for bug: Dictionary in world.bugs:
		var position: Vector2=bug_position(bug)
		candidates.append({"id":str(bug.id),"position":position,"LOS":world.has_line_of_sight(hero,position),"removed":Game.removed.has(bug.id)})
	var chosen: Dictionary=SouthOpening.choose(net_opening_profile,hero,candidates)
	net_opening_records.assign([{"sequence":net_opening_sequence,"profile":net_opening_profile.duplicate(true),"context":net_opening_context.duplicate(true),"origin":hero,"elapsed":elapsed,"native_contact_elapsed":Actions.duration("net")-net_timer,"candidates":candidates.duplicate(true),"choice":chosen.duplicate(true)}])
	if not bool(chosen.get("valid",false)):
		var reason: String="selected_south_values_invalid:"+str(chosen.get("reason_code"))
		if not net_opening_errors.has(reason):net_opening_errors.append(reason)
		return false
	if not bool(chosen.found):return false
	var closest: Dictionary=world.bugs[int(chosen.index)]
	if str(closest.id)!=str(chosen.id):
		if not net_opening_errors.has("selected_south_identity_changed"):net_opening_errors.append("selected_south_identity_changed")
		return false
	# Native Main0355 reward/fee/species/removed/feedback tail is literal below.
	var species := bug_species(closest)
	var result: Dictionary=Game.catch_insect_result(str(closest.id),str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	float_text(bug_position(closest),str(species.name),Color("e3d3fa"))
	ui.toast(str(species.name)+" registrado no caderno de campo.")
	sfx("fish")
	return true

func _clear_net_values() -> void:
	net_south_action_selected=false
	net_opening_profile.clear();net_opening_context.clear();net_opening_records.clear();net_opening_errors.clear()

func set_region(region: String,arrival: Vector2,save: bool=true,floor_index: int=1,endless: bool=false) -> void:
	super.set_region(region,arrival,save,floor_index,endless)
	_clear_net_values()

func show_title() -> void:
	super.show_title()
	_clear_net_values()
