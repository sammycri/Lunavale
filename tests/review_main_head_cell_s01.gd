extends "res://tests/review_main_head_cell_sw01.gd"
## Reuse the already authored S cycle. Only the operation landmark is new.
const S_BEVEL_X := 6.887180307156217
const S_BEVEL_Y := 11.57143379117046

func _selection_scope(intent: Dictionary) -> bool:
	return super._selection_scope(intent) or (intent.get("family")=="pickaxe" and intent.get("heading")==Vector2.DOWN and intent.get("tier")==0)

func mining_head_cell_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if native.get("heading")!=Vector2.DOWN:
		return super.mining_head_cell_snapshot(native)
	if not _selection_scope(native):
		return {}
	var context: Dictionary=r2_snapshot(native)
	return AuthoredCell.select_cell(native,context.pointer,Vector2.DOWN,S_BEVEL_X,S_BEVEL_Y) if context.get("context_valid",false) else {}

func _south_contact_active() -> bool:
	return _native_starter_hit_domain() and actor_direction(tool_action_facing)=="down"

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if not _south_contact_active():
		return super._fx_at_contact(resource)
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=_sw_surface(geometry)
	var head: Dictionary=s8_material_source.head(0)
	var prepared: Dictionary=s8_material_source.pose(2,hero,0)
	if not geometry.get("valid",false) or not prepared.get("valid",false):
		return {"witness":false,"reason_code":"PresentationRefused:south_profile"}
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var witness: Dictionary=depth_witness.evaluate(prepared.commands,geometry,Callable(self,"_observe_image"),head,surface,prepared.working_edge,10,target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"S5_full_cycle_K2",
		"direction":"down","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),
		"captured_tier":0,"display_tier":0,"material":"starter"},true)
	return witness

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	if not _south_contact_active():
		return super.mining8_pixel_observation(resource)
	var geometry: Dictionary=tile_resource_pose(resource)
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var measure: Dictionary=bevel_optical(resource,target_after)
	return {"observer_context_valid":measure.get("valid",false),"metal":measure,
		"nearest_closed_source_pixel_gap":measure.get("nearest_gap"),"closed_pixel_source_witness":measure.get("witness",{})}

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	if actor_direction(facing)!="down":
		return super.bevel_optical(resource,target_after)
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=_sw_surface(geometry)
	if not geometry.get("valid",false) or geometry.get("source","")!=surface.source:
		return {"valid":false}
	var prepared: Dictionary=s8_material_source.pose(2,hero,0)
	var head: Dictionary=s8_material_source.head(0)
	for command: Dictionary in prepared.commands:
		if command.kind!="equipment" or command.source!=head.command_source:
			continue
		var metal: Image=_observe_image(head.source)
		var stone: Image=_observe_image(surface.source)
		if metal==null or stone==null:
			return {"valid":false}
		var observer: RefCounted=diagnostic8.raster
		return diagnostic8._measure(observer._head_mask(command,head,metal),observer._surface_mask(geometry.draw_rect,surface,stone),
			command,prepared.commands,geometry.draw_rect,prepared.working_edge,target_after)
	return {"valid":false}
