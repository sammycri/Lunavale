extends "res://tests/review_main_mining_joint_north_levels01.gd"
## Private K2 presentation for an up swing whose captured cell has no target.
const FREE_BODY := "res://docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/body_K2_free01.png"
const NORTH_FREE_SHIFT := Vector2(-1, 6)
const FREE_ANGLE := 0.07
const FreeObserver := preload("res://scripts/review/contact_fx_witness.gd")

var north_free_body_ready := false
var north_free_sequence := -1
var north_free_observer := FreeObserver.new()

func _ready() -> void:
	super._ready()
	var digest := FileAccess.get_sha256(FREE_BODY)
	var body := Image.new()
	if digest.is_empty() or body.load_png_from_buffer(FileAccess.get_file_as_bytes(FREE_BODY)) != OK:
		return
	if body.get_size() != Vector2i(64, 64):
		return
	body.convert(Image.FORMAT_RGBA8)
	north_images[FREE_BODY] = body
	north_textures[FREE_BODY] = ImageTexture.create_from_image(body)
	diagnostic8.pins[FREE_BODY] = digest
	diagnostic8.images[FREE_BODY] = body
	north_free_body_ready = true

func begin_free_tool_action(slot: int) -> bool:
	var began := super.begin_free_tool_action(slot)
	if began:
		# Presentation only. Main already owns capture, tool clock and transaction.
		north_free_sequence = int(active_work_intent.sequence) if _north_air_intent(active_work_intent) 			and mining_preview(active_work_intent).is_empty() else -1
	return began

func _north_air_intent(intent: Dictionary) -> bool:
	return north_free_body_ready and intent.get("heading") == Vector2.UP and _selection_scope(intent)

func _north_uses_free_pose() -> bool:
	if active_mining_family != null and tool_action_timer > 0.0 and not active_work_intent.is_empty():
		return _north_air_intent(active_work_intent) and int(active_work_intent.sequence) == north_free_sequence
	return _north_air_intent(work_intent("pickaxe")) and mining_preview().is_empty()

func _north_free_pose(feet: Vector2, tier: int) -> Dictionary:
	var frame: Dictionary = north_frames[2]
	var gear: Dictionary = frame.gear if tier == 0 else north_tier_gear[tier][2]
	var primary := _north_vec(frame.primary_hand) + NORTH_FREE_SHIFT
	var secondary := _north_vec(frame.secondary_hand) + NORTH_FREE_SHIFT
	var equipment := {"valid": true, "dataset_id": str(gear.dataset_id), "path": str(gear.path),
		"rect": _north_rect(gear.rect), "scale_height": 56.0, "grip_primary": _north_vec(gear.grip_primary),
		"grip_secondary": _north_vec(gear.grip_secondary), "working_edge": _north_vec(gear.working_edge)}
	var mode := "north_lean_review" if tier == 0 else "north_lean_tier_review"
	var sample := {"valid": true, "dataset_id": str(gear.dataset_id), "family": mode, "direction": "up",
		"canvas": Vector2(64, 64), "pivot": NORTH_PIVOT, "scale_height": 56.0,
		"contact_native": primary + (equipment.working_edge - equipment.grip_primary).rotated(FREE_ANGLE),
		"layers": [{"path": FREE_BODY, "rect": Rect2(0, 0, 64, 64), "depth": 0}],
		"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": true},
		"tool": {"visible": true, "origin": primary, "depth": -10, "rotation": FREE_ANGLE}}
	var result: Dictionary = SERender.prepare(sample, equipment, feet, 47.0)
	result.merge({"north_key": 2, "body_source": FREE_BODY, "display_tier": tier, "gear_source": str(gear.path),
		"material": NORTH_MATERIALS[tier], "free_pose": true}, true)
	return result

func north_shoulder_pose(key: int, feet: Vector2) -> Dictionary:
	return _north_free_pose(feet, 0) if key == 2 and _north_uses_free_pose() else super.north_shoulder_pose(key, feet)

func north_tier_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	return _north_free_pose(feet, tier) if key == 2 and _north_uses_free_pose() else super.north_tier_pose(key, feet, tier)

func north_free_continuity(tier: int) -> Dictionary:
	var before: Dictionary = super.north_shoulder_pose(1, hero) if tier == 0 else super.north_tier_pose(1, hero, tier)
	var original: Dictionary = super.north_shoulder_pose(2, hero) if tier == 0 else super.north_tier_pose(2, hero, tier)
	var after: Dictionary = super.north_shoulder_pose(3, hero) if tier == 0 else super.north_tier_pose(3, hero, tier)
	var free := _north_free_pose(hero, tier)
	if not before.get("valid", false) or not after.get("valid", false) or not original.get("valid", false) or not free.get("valid", false):
		return {"valid": false}
	var load_edge: Vector2 = before.working_edge
	var hit_edge: Vector2 = original.working_edge
	var free_edge: Vector2 = free.working_edge
	var recover_edge: Vector2 = after.working_edge
	var same_registration: bool = free.commands[1].destination == original.commands[1].destination
	return {"valid": same_registration and (hit_edge - load_edge).dot(free_edge - load_edge) > 0.0 		and (recover_edge - hit_edge).dot(recover_edge - free_edge) > 0.0,
		"same_body_registration": same_registration, "tip_delta": free_edge - hit_edge,
		"load_to_K2": free_edge - load_edge, "K2_to_recover": recover_edge - free_edge,
		"baseline_load_to_K2": hit_edge - load_edge, "baseline_K2_to_recover": recover_edge - hit_edge}

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	if not _north_uses_free_pose():
		return super.bevel_optical(resource, target_after)
	var intent: Dictionary = active_work_intent if active_mining_family != null and tool_action_timer > 0.0 else work_intent("pickaxe")
	var tier := int(intent.tier)
	var pose := _north_free_pose(hero, tier)
	var geometry: Dictionary = tile_resource_pose(resource)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"valid": false}
	var surface: Dictionary = _sw_surface(geometry)
	var head: Dictionary = diagnostic8.heads.up if tier == 0 else north_tier_heads[tier]
	var metal := diagnostic8.source_image(head.source)
	var stone := diagnostic8.source_image(surface.source)
	if metal == null or stone == null or geometry.source != surface.source:
		return {"valid": false}
	var command: Dictionary = pose.commands[0]
	if command.kind != "equipment" or command.path != head.source or command.source != head.command_source:
		return {"valid": false}
	# The historic raster cache keys by source/definition, so each transform has
	# its own observer. Admitted impact and FX still use the inherited witness.
	return diagnostic8._measure(north_free_observer._head_mask(command, head, metal),
		north_free_observer._surface_mask(geometry.draw_rect, surface, stone),
		command, pose.commands, geometry.draw_rect, pose.working_edge, target_after)
