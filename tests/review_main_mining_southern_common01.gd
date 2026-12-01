extends "res://tests/review_main_mining_s_forward_tiers01.gd"

func _common_se_surface(geometry: Dictionary) -> Dictionary:
	return common_surfaces.get(geometry.get("source", ""), {})

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface := _common_se_surface(geometry)
	if not _contact06_active() or surface.is_empty():
		return super._fx_at_contact(resource)
	var prepared: Dictionary = _se_cycle_pose(hero, 2)
	if not prepared.get("valid", false) or not geometry.get("valid", false):
		return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SE_shared_geometry"}
	var head: Dictionary = contact_source06.head()
	var witness: Dictionary
	if surface.native_canvas == Vector2(40, 40):
		var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
		witness = depth_witness.evaluate(prepared.commands, geometry, Callable(self,"_observe_image"),
			head, surface, prepared.working_edge, 10, target_after)
	else:
		var commands: Array[Dictionary] = SERender.resolve_commands(prepared.commands, Callable(self,"_contact06_texture"))
		if commands.size() != prepared.commands.size():
			return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SE_shared_source"}
		var partition: Dictionary = SERender.world_partition(commands, hero.y, float(geometry.sort_position.y))
		if not partition.split:
			return {"valid":false,"witness":false,"reason_code":"PresentationRefused:SE_shared_sort_plane"}
		witness = _pixel_observer.evaluate(commands, geometry, Callable(self,"_observe_image"), head, surface, prepared.working_edge)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"SE_source06_contact_only",
		"direction":"down_right","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),
		"captured_tier":0,"display_tier":0,"material":"starter","common_art":surface.source},true)
	return witness

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	if not _contact06_active() or _common_se_surface(geometry).is_empty():
		return super.mining8_pixel_observation(resource)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var measure := bevel_optical(resource,target_after)
	return {"observer_context_valid":measure.get("valid",false),"metal":measure,
		"nearest_closed_source_pixel_gap":measure.get("nearest_gap"),"closed_pixel_source_witness":measure.get("witness",{})}

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	if actor_direction(facing) != "down_right":
		return super.bevel_optical(resource, target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface := _common_se_surface(geometry)
	if surface.is_empty():
		return super.bevel_optical(resource,target_after)
	var prepared: Dictionary = contact_source06.pose(hero)
	if not prepared.get("valid",false) or not geometry.get("valid",false):
		return {"valid":false}
	var head: Dictionary = contact_source06.head()
	var metal: Image = diagnostic8.source_image(head.source)
	var stone: Image = diagnostic8.source_image(surface.source)
	if metal == null or stone == null:
		return {"valid":false}
	for command: Dictionary in prepared.commands:
		if command.kind == "equipment" and command.source == head.command_source:
			var observer: RefCounted = diagnostic8.raster
			return diagnostic8._measure(observer._head_mask(command,head,metal),
				observer._surface_mask(geometry.draw_rect,surface,stone),command,prepared.commands,
				geometry.draw_rect,prepared.working_edge,target_after)
	return {"valid":false}
