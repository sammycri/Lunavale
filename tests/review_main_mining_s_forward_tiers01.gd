extends "res://tests/review_main_mining_s_forward02.gd"

const SOUTH_MATERIALS := ["starter", "copper", "iron", "lunar"]

func _selection_scope(intent: Dictionary) -> bool:
	var tier: Variant = intent.get("tier")
	return super._selection_scope(intent) or (intent.get("family") == "pickaxe" and
		intent.get("heading") == Vector2.DOWN and tier is int and tier >= 0 and tier < SOUTH_MATERIALS.size())

func _south_contact_active() -> bool:
	return _s8_active("hero", tool_action_facing, "pickaxe", 47, action_equipment_tier) and \
		active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2

func _south_tier() -> int:
	return int(active_work_intent.get("tier", Game.equipment))

func south_cycle_snapshot() -> Dictionary:
	if not _s8_active("hero", tool_action_facing, "pickaxe", 47, action_equipment_tier):
		return {}
	var pose := _s8_pose(hero)
	var paths: Array[String] = []
	for command: Dictionary in pose.get("commands", []):
		if command.kind == "equipment":
			paths.append(command.path)
	return {"valid": pose.get("valid", false), "feet": pose.get("feet"),
		"key": pose.get("key_index", -1), "paths": paths, "tier": action_equipment_tier}

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	if actor_direction(facing) != "down":
		return super.bevel_optical(resource, target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var tier := _south_tier()
	var pose := _south_pose(hero, 2, tier)
	var head := _south_head(tier)
	var surface: Dictionary = _sw_surface(geometry)
	if not geometry.get("valid", false) or not pose.get("valid", false) or surface.get("source") != geometry.get("source"):
		return {"valid": false, "reason_code": "south_registered_surface"}
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.source != head.command_source:
			continue
		var metal: Image = _observe_image(head.source)
		var rock: Image = _observe_image(surface.source)
		if metal == null or rock == null:
			return {"valid": false, "reason_code": "south_missing_source"}
		var raster: RefCounted = diagnostic8.raster
		return diagnostic8._measure(raster._head_mask(command, head, metal),
			raster._surface_mask(geometry.draw_rect, surface, rock), command, pose.commands,
			geometry.draw_rect, pose.working_edge, target_after)
	return {"valid": false, "reason_code": "south_head_missing"}

func south_visible_contact(resource: Dictionary, target_after: bool) -> Dictionary:
	var tier := _south_tier()
	var pose := _south_pose(hero, 2, tier)
	var geometry: Dictionary = tile_resource_pose(resource)
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		_south_head(tier), _sw_surface(geometry), pose.working_edge, 10, target_after)
	return {"contact": witness.witness, "reason": witness.reason_code,
		"source": geometry.get("source", ""), "visible_pixels": witness.get("visible_head_pixels", 0)}

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if not _south_contact_active():
		return super._fx_at_contact(resource)
	var tier := _south_tier()
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _south_pose(hero, 2, tier)
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		_south_head(tier), _sw_surface(geometry), pose.working_edge, 10, target_after)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "S_shared_grounded_forward",
		"direction": "down", "elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true),
		"captured_tier": tier, "display_tier": tier, "material": SOUTH_MATERIALS[tier]}, true)
	return witness

func south_tier_events() -> Array[Dictionary]:
	# The inherited native callback records a fresh event for every material.
	# Only the older all-view visual annotation was starter-limited.
	return fx_events.duplicate(true)
