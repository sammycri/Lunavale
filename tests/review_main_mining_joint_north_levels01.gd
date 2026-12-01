extends "res://tests/review_main_mining_joint_north_lean01.gd"
## Private tier extension. Native Main still captures material and owns gameplay.
const TIER_AUDIT := "res://docs/evidence/e1_mining_N_lean_20261111/north_tier_source_audit01.json"
const TIER_AUDIT_SHA := "7f539769597f0c87a59b50cb76dc242fc2235aa6477befb4193aa664d8ce8dbd"
const NORTH_MATERIALS := ["starter", "copper", "iron", "lunar"]

var north_tiers_valid := false
var north_tier_gear: Dictionary = {}
var north_tier_heads: Dictionary = {}

func _ready() -> void:
	super._ready()
	north_tiers_valid = _load_north_tiers()
	if not north_tiers_valid:
		push_error("North tier source refused: " + north_error)

func _load_north_tiers() -> bool:
	if not north_source_valid or FileAccess.get_sha256(TIER_AUDIT) != TIER_AUDIT_SHA:
		return _north_fail("tier_audit_pin")
	var audit: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIER_AUDIT))
	var profile: Dictionary = _mining_family_production.family_snapshot()
	var clip: Dictionary = profile.directions.up.clip
	if not audit is Dictionary or audit.profile_sha256 != mining_family_production_snapshot().get("profile_sha256") or audit.rows.size() != 12:
		return _north_fail("tier_audit_schema")
	if not audit.all_same_rigid_geometry or not audit.all_same_alpha or not audit.all_same_contact_mask:
		return _north_fail("tier_audit_geometry")
	for tier: int in range(1, NORTH_MATERIALS.size()):
		var material: String = NORTH_MATERIALS[tier]
		var rows: Dictionary = {}
		for key: int in [1, 2, 3]:
			var source: Dictionary = profile.equipment[material][clip.frames[key].tool.view_id]
			var base: Dictionary = north_frames[key].gear
			for field: String in ["rect", "scale_height", "grip_primary", "grip_secondary", "working_edge"]:
				if source[field] != base[field]:
					return _north_fail("tier_geometry:" + material + ":" + field)
			var path: String = source.path
			var pin: String = profile.source_hashes.get(path, "")
			if pin.is_empty() or FileAccess.get_sha256(path) != pin:
				return _north_fail("tier_png_pin:" + path)
			if not north_images.has(path):
				var raster := Image.new()
				if raster.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
					return _north_fail("tier_png_decode:" + path)
				raster.convert(Image.FORMAT_RGBA8)
				north_images[path] = raster
				north_textures[path] = ImageTexture.create_from_image(raster)
				if diagnostic8.pins.has(path) and diagnostic8.pins[path] != pin:
					return _north_fail("tier_optical_pin:" + path)
				diagnostic8.pins[path] = pin
				diagnostic8.images[path] = raster
			rows[key] = source
			if key != 2:
				continue
			var proof: Dictionary = {}
			for row: Dictionary in audit.rows:
				if row.tier == material and int(row.key) == key:
					proof = row
					break
			if proof.is_empty() or proof.source != path or not proof.same_steel_mask:
				return _north_fail("tier_steel_proof:" + material)
			var head: Dictionary = diagnostic8.heads.up.duplicate(true)
			head.source = path
			head.source_sha256 = pin
			var colors: Array[int] = []
			for color: Variant in proof.metal_rgba32:
				colors.append(int(color))
			head.metal_rgba32 = colors
			var tool_image: Image = north_images[path]
			if not head.head_region.has_point(NORTH_STEEL) or int(tool_image.get_pixelv(Vector2i(NORTH_STEEL)).to_rgba32()) not in colors:
				return _north_fail("tier_steel_anchor:" + material)
			north_tier_heads[tier] = head
		north_tier_gear[tier] = rows
	return true

func _north_tier_intent(intent: Dictionary) -> bool:
	return north_tiers_valid and intent.get("family") == "pickaxe" and intent.get("heading") == Vector2.UP \
		and intent.get("tier") is int and north_tier_gear.has(intent.tier)

func _selection_scope(intent: Dictionary) -> bool:
	return _north_tier_intent(intent) or super._selection_scope(intent)

func _north_captured_tier() -> int:
	if not _north_tier_intent(active_work_intent) or active_mining_family == null or tool_action_timer <= 0.0:
		return -1
	var tier: int = active_work_intent.tier
	return tier if tier == action_equipment_tier and actor_direction(tool_action_facing) == "up" else -1

func _north_tier_key() -> int:
	return active_mining_family.key_for_elapsed(tool_timeline_elapsed()) if _north_captured_tier() > 0 else -1

func _native_starter_hit_domain() -> bool:
	# Reuse the inherited once-only native callback and fresh optical accounting for this test direction.
	return _north_tier_key() == 2 or super._native_starter_hit_domain()

func north_tier_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	if not north_tiers_valid or not north_tier_gear.has(tier) or key not in [1, 2, 3]:
		return {"valid": false, "reason_code": "north_tier_review_scope"}
	var frame: Dictionary = north_frames[key]
	var data: Dictionary = north_tier_gear[tier][key]
	var primary := _north_vec(frame.primary_hand)
	var secondary := _north_vec(frame.secondary_hand)
	var equipment := {"valid": true, "dataset_id": str(data.dataset_id), "path": str(data.path),
		"rect": _north_rect(data.rect), "scale_height": 56.0, "grip_primary": _north_vec(data.grip_primary),
		"grip_secondary": _north_vec(data.grip_secondary), "working_edge": _north_vec(data.working_edge)}
	var sample := {"valid": true, "dataset_id": str(data.dataset_id), "family": "north_lean_tier_review",
		"direction": "up", "canvas": Vector2(64, 64), "pivot": NORTH_PIVOT, "scale_height": 56.0,
		"contact_native": primary + equipment.working_edge - equipment.grip_primary,
		"layers": [{"path": str(frame.body), "rect": Rect2(0, 0, 64, 64), "depth": 0}],
		"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": true},
		"tool": {"visible": true, "origin": primary, "depth": -10, "rotation": 0.0}}
	var result: Dictionary = SERender.prepare(sample, equipment, feet, 47.0)
	result.merge({"north_key": key, "body_source": str(frame.body), "display_tier": tier,
		"material": NORTH_MATERIALS[tier], "gear_source": str(data.path)}, true)
	return result

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	var key := _north_tier_key()
	if key not in [1, 2, 3] or id != "hero" or direction != Vector2.UP or family != "pickaxe" or tier != _north_captured_tier() or height != 47.0:
		return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)
	var pose := north_tier_pose(key, at, tier)
	if not pose.get("valid", false):
		return _north_fail(str(pose.get("reason_code", "tier_pose")))
	var commands: Array[Dictionary] = SERender.resolve_commands(pose.commands, Callable(self, "_north_texture"))
	return commands.size() == pose.commands.size() and SERender.draw_commands(self, commands, tint)

func mining8_pose_snapshot() -> Dictionary:
	var result := super.mining8_pose_snapshot()
	var key := _north_tier_key()
	if key in [1, 2, 3]:
		result["pose"] = north_tier_pose(key, hero, _north_captured_tier())
		result["mode"] = "north_lean_tier_review"
	return result

func _published_contact_pose() -> Dictionary:
	var intent: Dictionary = active_work_intent if active_mining_family != null else work_intent("pickaxe")
	if _north_tier_intent(intent):
		return north_tier_pose(2, hero, int(intent.tier))
	return super._published_contact_pose()

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if _north_tier_key() != 2:
		return super._fresh_other_fx(resource)
	var tier := _north_captured_tier()
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := north_tier_pose(2, hero, tier)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"witness": false, "reason_code": "PresentationRefused:north_tier_geometry"}
	var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
	var head: Dictionary = north_tier_heads[tier]
	var witness: Dictionary = depth_witness.evaluate(pose.commands, geometry, Callable(self, "_observe_image"),
		head, _sw_surface(geometry), pose.working_edge, HEAD_DEPTHS.up, target_after)
	witness.merge({"pose_freshly_prepared_at_hit": true, "body_source_mode": "north_lean_tier_review", "direction": "up",
		"elapsed": tool_timeline_elapsed(), "intent": active_work_intent.duplicate(true), "captured_tier": tier,
		"display_tier": tier, "material": NORTH_MATERIALS[tier]}, true)
	return witness

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	var intent: Dictionary = active_work_intent if active_mining_family != null else work_intent("pickaxe")
	if not _north_tier_intent(intent):
		return super.bevel_optical(resource, target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface: Dictionary = _sw_surface(geometry)
	var pose := north_tier_pose(2, hero, int(intent.tier))
	if not pose.get("valid", false) or not geometry.get("valid", false) or geometry.get("source", "") != surface.source:
		return {"valid": false}
	var head: Dictionary = north_tier_heads[int(intent.tier)]
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.path != head.source or command.source != head.command_source:
			continue
		var metal: Image = _observe_image(head.source)
		var stone: Image = _observe_image(surface.source)
		if metal == null or stone == null:
			return {"valid": false}
		var observer: RefCounted = diagnostic8.raster
		return diagnostic8._measure(observer._head_mask(command, head, metal), observer._surface_mask(geometry.draw_rect, surface, stone),
			command, pose.commands, geometry.draw_rect, pose.working_edge, target_after)
	return {"valid": false}
