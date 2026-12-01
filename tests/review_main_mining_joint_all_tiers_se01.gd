extends "res://tests/review_main_mining_joint_all_tiers_sw01.gd"

func _selection_scope(intent: Dictionary) -> bool:
	return _se_intent_scope(intent) or super._selection_scope(intent)

func _se_intent_scope(intent: Dictionary) -> bool:
	var tier: Variant = intent.get("tier")
	return intent.get("family") == "pickaxe" and intent.get("heading") == WorkIntentScript.DIRECTIONS[1] and tier is int and tier in [0, 1, 2, 3]

func _se_tier() -> int:
	return int(active_work_intent.get("tier", Game.equipment))

func _contact06_active() -> bool:
	return contact_source06 != null and _se_cycle_active("hero", tool_action_facing, "pickaxe", 47.0, action_equipment_tier) \
		and SECache.Authored.key_for_elapsed(tool_timeline_elapsed()) == 2

func _native_starter_hit_domain() -> bool:
	return _contact06_active() or super._native_starter_hit_domain()

func _se_contact_for_tier(at: Vector2, tier: int) -> Dictionary:
	var pose: Dictionary = contact_source06.pose(at)
	if not pose.get("valid", false) or tier == 0:
		return pose
	var path: String = material_source.equipment[tier][2].path
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.path = path
	return pose

func _se_head_for_tier(tier: int) -> Dictionary:
	if tier == 0:
		return contact_source06.head()
	var head: Dictionary = material_source.head(tier)
	head.rotation = contact_source06.rotation
	return head

func _se_cycle_pose(at: Vector2, key: int = -1) -> Dictionary:
	var index: int = SECache.Authored.key_for_elapsed(tool_timeline_elapsed()) if key < 0 else key
	if index != 2 or not _se_cycle_active("hero", tool_action_facing, "pickaxe", 47.0, action_equipment_tier):
		return super._se_cycle_pose(at, key)
	var pose := _se_contact_for_tier(at, _se_tier())
	return _free_pose(pose) if _uses_free_pose() else pose

func draw_semantic_action(id: String, at: Vector2, view: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if not _contact06_active() or not _se_cycle_active(id, view, family, height, tier):
		return super.draw_semantic_action(id, at, view, family, phase, height, tint, tier, allow_pending)
	var pose := _se_cycle_pose(at)
	if not pose.get("valid", false):
		return false
	var commands := SERender.resolve_commands(pose.commands, Callable(self, "_contact06_texture"))
	return commands.size() == pose.commands.size() and SERender.draw_commands(self, commands, tint)

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface := _common_se_surface(geometry)
	if surface.is_empty() or not _se_intent_scope(work_intent("pickaxe")):
		return super.bevel_optical(resource, target_after)
	var tier := _se_tier()
	var pose := _se_contact_for_tier(hero, tier)
	var free := _uses_free_pose()
	if free:
		pose = _free_pose(pose)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"valid": false}
	var head := _se_head_for_tier(tier)
	var metal := _observe_image(head.source)
	var rock := _observe_image(surface.source)
	if metal == null or rock == null:
		return {"valid": false}
	var raster: RefCounted = free_raster if free else diagnostic8.raster
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and command.path == head.source and command.source == head.command_source:
			return diagnostic8._measure(raster._head_mask(command, head, metal),
				raster._surface_mask(geometry.draw_rect, surface, rock), command, pose.commands,
				geometry.draw_rect, pose.working_edge, target_after)
	return {"valid": false}

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface := _common_se_surface(geometry)
	if not _contact06_active() or surface.is_empty():
		return super._fx_at_contact(resource)
	var tier := _se_tier()
	var pose := _se_cycle_pose(hero, 2)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"valid": false, "witness": false, "reason_code": "PresentationRefused:SE_shared_geometry"}
	var head := _se_head_for_tier(tier)
	var witness: Dictionary
	if surface.native_canvas == Vector2(40, 40):
		var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
		witness = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
			head, surface, pose.working_edge, 10, target_after)
	else:
		var commands := SERender.resolve_commands(pose.commands, Callable(self, "_contact06_texture"))
		if commands.size() != pose.commands.size() or not SERender.world_partition(commands, hero.y, geometry.sort_position.y).split:
			return {"valid": false, "witness": false, "reason_code": "PresentationRefused:SE_shared_sort_plane"}
		witness = _pixel_observer.evaluate(commands, geometry, Callable(self, "_observe_image"), head, surface, pose.working_edge)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "SE_source06_contact_only",
		"direction": "down_right", "elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true),
		"captured_tier": tier, "display_tier": tier, "material": Materials.MATERIALS[tier], "common_art": surface.source}, true)
	return witness

func se_tier_readback() -> Dictionary:
	if not _se_cycle_active("hero", tool_action_facing, "pickaxe", 47.0, action_equipment_tier):
		return {}
	var key: int = SECache.Authored.key_for_elapsed(tool_timeline_elapsed())
	var pose := _se_cycle_pose(hero, key)
	var paths: Array[String] = []
	for command: Dictionary in pose.get("commands", []):
		if command.kind == "equipment" and command.path not in paths:
			paths.append(command.path)
	return {"valid": pose.get("valid", false), "key": key, "feet": pose.get("feet", hero),
		"paths": paths, "expected": material_source.equipment[_se_tier()][key].path}
