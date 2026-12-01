extends "res://tests/review_main_mining_joint_north_free01.gd"

const WINDUP_DIR := "res://docs/evidence/e1_mining_N_lean_20261111/shared01/free_pose01/windup01/"
const WINDUP_SHIFT := [Vector2(0, 2), Vector2(2, 7)]
const WINDUP_ANGLE := [0.80, 0.25]
var north_windup_ready := false
var windup_rasters := [FreeObserver.new(), FreeObserver.new()]

func _ready() -> void:
	super._ready()
	for key: int in [0, 1]:
		var path := _windup_body(key)
		var body := Image.new()
		if body.load_png_from_buffer(FileAccess.get_file_as_bytes(path)) != OK or body.get_size() != Vector2i(64, 64):
			return
		body.convert(Image.FORMAT_RGBA8)
		north_images[path] = body
		north_textures[path] = ImageTexture.create_from_image(body)
		diagnostic8.pins[path] = FileAccess.get_sha256(path)
		diagnostic8.images[path] = body
	north_windup_ready = true

func _windup_body(key: int) -> String:
	return WINDUP_DIR + "body_K%d.png" % key

func north_windup_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	if not north_windup_ready or key not in [0, 1]:
		return {"valid": false}
	var frame: Dictionary = north_frames[key]
	var gear: Dictionary = north_frames[2].gear if tier == 0 else north_tier_gear[tier][2]
	var angle: float = WINDUP_ANGLE[key]
	var primary := _north_vec(frame.primary_hand) + Vector2(WINDUP_SHIFT[key])
	var secondary := _north_vec(frame.secondary_hand) + Vector2(WINDUP_SHIFT[key])
	var equipment := {"valid": true, "dataset_id": str(gear.dataset_id), "path": str(gear.path),
		"rect": _north_rect(gear.rect), "scale_height": 56.0, "grip_primary": _north_vec(gear.grip_primary),
		"grip_secondary": _north_vec(gear.grip_secondary), "working_edge": _north_vec(gear.working_edge)}
	var path := _windup_body(key)
	var sample := {"valid": true, "dataset_id": str(gear.dataset_id), "family": "north_windup_review",
		"direction": "up", "canvas": Vector2(64, 64), "pivot": NORTH_PIVOT, "scale_height": 56.0,
		"contact_native": primary + (equipment.working_edge - equipment.grip_primary).rotated(angle),
		"layers": [{"path": path, "rect": Rect2(0, 0, 64, 64), "depth": 0}],
		"sockets": {"primary_hand": primary, "secondary_hand": secondary, "secondary_active": key == 1},
		"tool": {"visible": true, "origin": primary, "depth": -10, "rotation": angle}}
	var result: Dictionary = SERender.prepare(sample, equipment, feet, 47.0)
	result.merge({"north_key": key, "body_source": path, "display_tier": tier,
		"gear_source": str(gear.path), "windup": true}, true)
	return result

func north_shoulder_pose(key: int, feet: Vector2) -> Dictionary:
	if key == 1 and _north_uses_free_pose():
		return north_windup_pose(key, feet, 0)
	return super.north_shoulder_pose(key, feet)

func north_tier_pose(key: int, feet: Vector2, tier: int) -> Dictionary:
	if key == 1 and _north_uses_free_pose():
		return north_windup_pose(key, feet, tier)
	return super.north_tier_pose(key, feet, tier)

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if (id == "hero" and direction == Vector2.UP and family == "pickaxe" and height == 47.0
		and active_mining_family != null and active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 0
		and _north_uses_free_pose() and int(active_work_intent.tier) == tier):
		var pose := north_windup_pose(0, at, tier)
		return pose.get("valid", false) and SERender.draw_commands(self,
			SERender.resolve_commands(pose.commands, Callable(self, "_north_texture")), tint)
	return super.draw_semantic_action(id, at, direction, family, phase, height, tint, tier, allow_pending)

func north_windup_optical(resource: Dictionary, key: int, tier: int) -> Dictionary:
	var pose := north_windup_pose(key, hero, tier)
	var geometry: Dictionary = tile_resource_pose(resource)
	if not pose.get("valid", false) or not geometry.get("valid", false):
		return {"valid": false, "reason": pose.get("reason_code", "resource_geometry")}
	var surface: Dictionary = _sw_surface(geometry)
	var head: Dictionary = (diagnostic8.heads.up if tier == 0 else north_tier_heads[tier]).duplicate()
	var command: Dictionary = pose.commands[0]
	head.head_region = command.source
	var steel := diagnostic8.source_image(head.source)
	var stone := diagnostic8.source_image(surface.source)
	if steel == null or stone == null or command.path != head.source or geometry.source != surface.source:
		return {"valid": false, "reason": "sources"}
	var raster: RefCounted = windup_rasters[key]
	return diagnostic8._measure(raster._head_mask(command, head, steel),
		raster._surface_mask(geometry.draw_rect, surface, stone), command, pose.commands,
		geometry.draw_rect, pose.working_edge, geometry.sort_position.y > hero.y)
