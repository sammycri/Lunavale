extends "res://tests/review_main_mining_joint_lateral_east_ramp01.gd"
## Review scene only. The authored East body, ramp and existing cell do not depend on material.
const EAST_TIER_GEOMETRY := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_tiers01/east_tier_geometry01.json"
const EAST_TIER_GEOMETRY_SHA := "5b256cbde695c2c410de338559a3402e0f986542c2eecbe46cab1a9c1e2c30df"
const EAST_MATERIALS := ["starter", "copper", "iron", "lunar"]
const EAST_GEAR_FIELDS := ["rect", "scale_height", "grip_primary", "grip_secondary", "working_edge", "segments"]
var east_tiers_ready := false
var east_tier_tools: Dictionary = {}
var east_tier_heads: Dictionary = {}
var east_tier_paths: Dictionary = {}

func _ready() -> void:
	super._ready()
	east_tiers_ready = _load_east_tier_sources()
	if not east_tiers_ready:
		push_error("East tier review cannot load its signed atlas geometry")

func _load_east_tier_sources() -> bool:
	if not east_source_valid or FileAccess.get_sha256(EAST_TIER_GEOMETRY) != EAST_TIER_GEOMETRY_SHA:
		return false
	var audit: Variant = JSON.parse_string(FileAccess.get_file_as_string(EAST_TIER_GEOMETRY))
	var profile: Dictionary = _mining_family_production.family_snapshot()
	if not audit is Dictionary or audit.get("profile_sha256") != mining_family_production_snapshot().get("profile_sha256") \
		or not audit.get("all_alpha_equal", false) or audit.rows.size() != 4:
		return false
	var clip: Dictionary = profile.directions.right.clip
	for tier: int in range(EAST_MATERIALS.size()):
		var material: String = EAST_MATERIALS[tier]
		var row: Dictionary = audit.rows[tier]
		var path: String = row.source
		if int(row.tier) != tier or row.material != material or not row.same_K2_contact_mask \
			or profile.source_hashes.get(path) != row.sha256 or FileAccess.get_sha256(path) != row.sha256:
			return false
		var texture := Image.new()
		if texture.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or texture.get_size() != Vector2i(200, 56):
			return false
		texture.convert(Image.FORMAT_RGBA8)
		east_images[path] = texture
		east_textures[path] = ImageTexture.create_from_image(texture)
		diagnostic8.pins[path] = row.sha256
		diagnostic8.images[path] = texture
		var sources: Array[Dictionary] = []
		for key: int in range(5):
			var view: String = clip.frames[key].tool.view_id
			var raw: Dictionary = profile.equipment[material][view]
			var base: Dictionary = profile.equipment.starter[view]
			if raw.path != path or view != row.view_ids[key]:
				return false
			for field: String in EAST_GEAR_FIELDS:
				if raw[field] != base[field]:
					return false
			sources.append(raw)
		var gear: Dictionary = SemanticMotionScript.decode_equipment(sources[2])
		if not gear.get("valid", false):
			return false
		var head := east_head.duplicate(true)
		var colors: Array[int] = []
		for value: Variant in row.metal_rgba32:
			colors.append(int(value))
		if not head.head_region.has_point(EAST_STEEL) or int(texture.get_pixelv(Vector2i(EAST_STEEL)).to_rgba32()) not in colors:
			return false
		head.source = path
		head.source_sha256 = row.sha256
		head.metal_rgba32 = colors
		gear.working_edge = EAST_STEEL - gear.rect.position
		east_tier_heads[tier] = head
		east_tier_tools[tier] = gear
		east_tier_paths[tier] = path
	return true

func _east_scope(intent: Dictionary) -> bool:
	return east_tiers_ready and intent.get("family") == "pickaxe" and intent.get("heading") == Vector2.RIGHT \
		and intent.get("tier") is int and east_tier_tools.has(intent.tier)

func _selection_scope(intent: Dictionary) -> bool:
	return _east_scope(intent) or super._selection_scope(intent)

func _east_ramp_active() -> bool:
	return super._east_ramp_active() and active_work_intent.tier == action_equipment_tier

func _native_starter_hit_domain() -> bool:
	return (_east_ramp_active() and active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2) or super._native_starter_hit_domain()

func _east_pose(at: Vector2, native: Dictionary) -> Dictionary:
	if not _east_scope(native):
		return super._east_pose(at, native)
	var tier: int = native.tier
	var band := east_band(native.origin)
	var gear: Dictionary = east_tier_tools[tier]
	var sample: Dictionary = east_poses[band].sample.duplicate(true)
	sample.dataset_id = gear.dataset_id
	var pose: Dictionary = SERender.prepare(sample, gear, at, 47.0)
	if not pose.get("valid", false):
		return pose
	pose["east_band"] = band
	diagnostic8.heads["right"] = east_tier_heads[tier].duplicate(true)
	diagnostic8.heads.right.rotation = sample.tool.rotation
	var current := mining_head_cell_snapshot(native)
	if not current.get("head") is Vector2:
		return {"valid": false, "reason_code": "east_tier_no_immutable_work_head"}
	return EastGrip.prepare_east_k2(pose, current.head)

func _east_ramp_pose(at: Vector2) -> Dictionary:
	if not _east_ramp_active():
		return {}
	var elapsed := tool_timeline_elapsed()
	var key := active_mining_family.key_for_elapsed(elapsed)
	if key == 2:
		return _east_pose(at, active_work_intent)
	var current := mining_head_cell_snapshot(active_work_intent)
	if not current.get("head") is Vector2:
		return {}
	var phase := active_mining_family.phase_for_elapsed(elapsed)
	var captured: Dictionary = active_mining_family.resolve(phase, at, 47.0, "right", int(active_work_intent.tier), world.region)
	return EastRamp.prepare(captured.get("prepared", {}), current.head, elapsed, key)

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and direction == Vector2.RIGHT and family == "pickaxe" and height == 47.0 \
		and _east_ramp_active() and tier == int(active_work_intent.tier):
		var commands := _east_ramp_commands(at)
		if not commands.is_empty():
			return SERender.draw_commands(self, commands, tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	var witness := super._fresh_other_fx(resource)
	if _east_ramp_active() and active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2:
		var tier: int = active_work_intent.tier
		witness.merge({"captured_tier":tier, "display_tier":tier, "gear_source":east_tier_paths[tier]}, true)
	return witness

func east_tier_visual_readback() -> Dictionary:
	var state := east_grip_ramp_snapshot()
	if not state.get("active", false):
		return state
	var pose := _east_ramp_pose(hero)
	var sources: Array[String] = []
	for command: Dictionary in pose.get("commands", []):
		if command.kind == "equipment" and not sources.has(command.path):
			sources.append(command.path)
	state["gear_sources"] = sources
	state["tier"] = active_work_intent.tier
	return state
