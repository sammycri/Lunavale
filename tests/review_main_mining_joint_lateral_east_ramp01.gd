extends "res://tests/review_main_mining_joint_lateral_east_grip01.gd"
## Separate GPU-only preview of the East grip ramp. The K2 scan remains unchanged.
const EastRamp = preload("res://tests/east_grip_ramp01.gd")
var east_ramp_bridge_texture: ImageTexture

func configure_east_grip_ramp() -> bool:
	if not EastRamp.bridge_ready():
		return false
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(EastRamp.BRIDGE_SOURCE)) != OK or image.get_size() != Vector2i(64, 64):
		return false
	east_ramp_bridge_texture = ImageTexture.create_from_image(image)
	return east_ramp_bridge_texture != null

func _east_ramp_active() -> bool:
	return east_ramp_bridge_texture != null and active_mining_family != null and tool_action_timer > 0.0 and _east_scope(active_work_intent)

func _east_ramp_pose(at: Vector2) -> Dictionary:
	if not _east_ramp_active():
		return {}
	var elapsed := tool_timeline_elapsed()
	var key := active_mining_family.key_for_elapsed(elapsed)
	if key == 2:
		return _east_pose(at, active_work_intent)
	var selection := mining_head_cell_snapshot(active_work_intent)
	if not selection.get("head") is Vector2:
		return {}
	var phase := active_mining_family.phase_for_elapsed(elapsed)
	var captured: Dictionary = active_mining_family.resolve(phase, at, 47.0, "right", 0, world.region)
	return EastRamp.prepare(captured.get("prepared", {}), selection.head, elapsed, key)

func _east_ramp_texture(path: String) -> Texture2D:
	if path == EastRamp.BRIDGE_SOURCE:
		return east_ramp_bridge_texture
	if active_mining_family != null:
		var captured := active_mining_family.texture(path)
		if captured != null:
			return captured
	return _east_texture(path)

func _east_ramp_commands(at: Vector2) -> Array[Dictionary]:
	var pose := _east_ramp_pose(at)
	if not pose.get("valid", false):
		return []
	return SERender.resolve_commands(pose.commands, Callable(self, "_east_ramp_texture"))

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and direction == Vector2.RIGHT and family == "pickaxe" and tier == 0 and height == 47.0 and _east_ramp_active():
		var commands := _east_ramp_commands(at)
		if not commands.is_empty():
			return SERender.draw_commands(self, commands, tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _east_ramp_active():
		return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed", false):
		return {}
	for resource: Dictionary in world.resources:
		if resource.id != active_mining_contact.resource_id or Game.removed.has(resource.id) or resource.pos != active_mining_contact.resource_position:
			continue
		var partition := SERender.world_partition(_east_ramp_commands(hero), hero.y, mineral_sort_position(resource).y)
		return partition if partition.get("split", false) else {}
	return {}

func east_grip_ramp_snapshot() -> Dictionary:
	if not _east_ramp_active():
		return {"active": false, "valid": true, "shift": Vector2.ZERO, "bridge": false, "key": -1}
	var pose := _east_ramp_pose(hero)
	var elapsed := tool_timeline_elapsed()
	var commands := _east_ramp_commands(hero)
	var bridge := false
	for command: Dictionary in pose.get("commands", []):
		bridge = bridge or command.path == EastRamp.BRIDGE_SOURCE
	return {"active": true, "valid": pose.get("valid", false) and not commands.is_empty(),
		"key": active_mining_family.key_for_elapsed(elapsed), "elapsed": elapsed,
		"shift": pose.get("east_grip_shift", Vector2.ZERO), "bridge": bridge,
		"primary_error": pose.get("primary_error"), "secondary_error": pose.get("secondary_error")}
