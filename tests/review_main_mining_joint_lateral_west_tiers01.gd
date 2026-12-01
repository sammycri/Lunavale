extends "res://tests/review_main_mining_joint_lateral_west_planted01.gd"
## The planted pose owns geometry. A tier only supplies its signed texture and metal palette.
const WEST_TIER_AUDIT := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/tier_source_compatibility01.json"
const WEST_TIER_AUDIT_SHA := "9362bd44fa527dd2403faf4b6de0a18aa767a84881efb31cae3a8e64066f0af3"
const WEST_MATERIALS := ["starter", "copper", "iron", "lunar"]
const WEST_TIER_FIELDS := ["rect", "grip_primary", "grip_secondary", "working_edge", "working_polygon", "scale_height", "segments"]

var west_tier_paths: Dictionary = {}
var west_tier_heads: Dictionary = {}
var west_tiers_ready := false

func _ready() -> void:
	super._ready()
	west_tiers_ready = _load_west_tier_sources()
	if not west_tiers_ready:
		push_error("Signed West tier geometry, palette or imported texture unavailable")

func _load_west_tier_sources() -> bool:
	if not west_grounded_valid or FileAccess.get_sha256(WEST_TIER_AUDIT) != WEST_TIER_AUDIT_SHA:
		return false
	var audit: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEST_TIER_AUDIT))
	var profile: Dictionary = _mining_family_production.family_snapshot()
	if not audit is Dictionary or audit.profile_sha256 != mining_family_production_snapshot().get("profile_sha256") or audit.rows.size() != 4:
		return false
	var view_id: String = profile.directions.left.clip.frames[2].tool.view_id
	if view_id != audit.view or int(audit.source_steel_pixels) != 74:
		return false
	for tier: int in range(WEST_MATERIALS.size()):
		var material: String = WEST_MATERIALS[tier]
		var proof: Dictionary = audit.rows[tier]
		var gear: Dictionary = profile.equipment[material][view_id]
		var path: String = gear.path
		var pin: String = profile.source_hashes.get(path, "")
		if proof.tier != material or proof.source != path or proof.sha256 != pin or not proof.same_steel_mask or FileAccess.get_sha256(path) != pin:
			return false
		for field: String in WEST_TIER_FIELDS:
			if gear[field] != audit.geometry[field]:
				return false
		if not ResourceLoader.exists(path) or art.motion_texture(path) == null:
			return false
		diagnostic8.pins[path] = pin
		var raster: Image = diagnostic8.source_image(path)
		if raster == null:
			return false
		var head: Dictionary = diagnostic8.heads.left.duplicate(true)
		var palette: Array[int] = []
		for color: Variant in proof.metal_rgba32:
			palette.append(int(color))
		if int(raster.get_pixelv(Vector2i(WEST_GROUNDED_STEEL)).to_rgba32()) not in palette:
			return false
		head.source = path
		head.source_sha256 = pin
		head.metal_rgba32 = palette
		west_tier_paths[tier] = path
		west_tier_heads[tier] = head
	return true

func _west_tier_for_intent(intent: Dictionary) -> int:
	var tier: Variant = intent.get("tier", -1)
	if not west_tiers_ready or intent.get("family") != "pickaxe" or intent.get("heading") != Vector2.LEFT or not tier is int or not west_tier_paths.has(tier):
		return -1
	return tier

func _selection_scope(intent: Dictionary) -> bool:
	return _west_tier_for_intent(intent) >= 0 or super._selection_scope(intent)

func _west_grounded_scope(intent: Dictionary) -> bool:
	return _west_tier_for_intent(intent) >= 0 or super._west_grounded_scope(intent)

func _west_current_intent() -> Dictionary:
	return active_work_intent if active_mining_family != null else work_intent("pickaxe")

func _west_upgrade_contact() -> bool:
	var tier := _west_tier_for_intent(active_work_intent)
	return tier > 0 and tier == action_equipment_tier and active_mining_family != null and tool_action_timer > 0.0 \
		and actor_direction(tool_action_facing) == "left" and active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2

func _native_starter_hit_domain() -> bool:
	return _west_upgrade_contact() or super._native_starter_hit_domain()

func _west_set_tier_texture(pose: Dictionary, tier: int) -> Dictionary:
	if not pose.get("valid", false) or tier < 0 or not west_tier_paths.has(tier):
		return pose
	var result: Dictionary = pose.duplicate(true)
	for command: Dictionary in result.commands:
		if command.kind == "equipment":
			if command.path != west_tier_paths[0]:
				return {"valid":false, "reason_code":"unexpected_west_tier_equipment"}
			command.path = west_tier_paths[tier]
	result["west_display_tier"] = tier
	result["west_gear_source"] = west_tier_paths[tier]
	return result

func _west_grounded_pose(at: Vector2) -> Dictionary:
	var pose := super._west_grounded_pose(at)
	return _west_set_tier_texture(pose, _west_tier_for_intent(_west_current_intent()))

func west_tier_unshifted_pose(at: Vector2, tier: int) -> Dictionary:
	return _west_set_tier_texture(SERender.prepare(west_grounded_sample, west_grounded_gear, at, 47.0), tier)

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and direction == Vector2.LEFT and family == "pickaxe" and height == 47.0 \
		and _west_upgrade_contact() and tier == _west_tier_for_intent(active_work_intent):
		var commands: Array[Dictionary] = _west_grounded_commands(at)
		return not commands.is_empty() and SERender.draw_commands(self, commands, tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _west_upgrade_contact():
		return super._fresh_other_fx(resource)
	var tier := _west_tier_for_intent(active_work_intent)
	var pose := _west_grounded_pose(hero)
	var geometry: Dictionary = tile_resource_pose(resource)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"witness":false, "reason_code":"PresentationRefused:west_tier_geometry"}
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		west_tier_heads[tier], _sw_surface(geometry), pose.working_edge, HEAD_DEPTHS.left, target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true, "body_source_mode":"west_grounded_review", "direction":"left",
		"elapsed":tool_timeline_elapsed(), "intent":active_work_intent.duplicate(true), "captured_tier":tier,
		"display_tier":tier, "material":WEST_MATERIALS[tier], "gear_source":pose.west_gear_source}, true)
	return witness

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	var tier := _west_tier_for_intent(_west_current_intent())
	if tier <= 0:
		return super.bevel_optical(resource, target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface: Dictionary = _sw_surface(geometry)
	var pose := _west_grounded_pose(hero)
	if not pose.get("valid", false) or not geometry.get("valid", false) or geometry.get("source", "") != surface.source:
		return {"valid":false}
	var head: Dictionary = west_tier_heads[tier]
	var metal: Image = _observe_image(head.source)
	var stone: Image = _observe_image(surface.source)
	if metal == null or stone == null:
		return {"valid":false}
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and command.path == head.source and command.source == head.command_source:
			var observer: RefCounted = diagnostic8.raster
			return diagnostic8._measure(observer._head_mask(command, head, metal), observer._surface_mask(geometry.draw_rect, surface, stone),
				command, pose.commands, geometry.draw_rect, pose.working_edge, target_after)
	return {"valid":false}
