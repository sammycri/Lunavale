extends RefCounted
## Body samples and defeat poses use the same ground anchor and orientation.
const ROOT := "res://assets/art/e4_aurora_foes/"
const ABYSS_POSES := {
	"quartz_borer": "res://assets/art/e7_abyss_foes/quartz_borer_poses.png",
	"spore_moth": "res://assets/art/e7_abyss_foes/spore_moth_poses.png",
}
const AURORA_POSES := {
	"seam_digger": "res://assets/art/e7_aurora_foes/seam_digger_poses.png",
	"shard_spitter": "res://assets/art/e7_aurora_foes/shard_spitter_poses.png",
	"slate_warden": "res://assets/art/e7_aurora_foes/slate_warden_poses.png",
}
const DIRECTION_CELL := Vector2(64, 64)
const DIRECTION_FOOT := Vector2(32, 45)
const DIRECTION_STRIDE := [1, 12, 2, 13]
const CELL := Vector2(80, 80)
const FOOT := Vector2(40, 62)
const GUARDIAN_CELL := Vector2(112, 112)
const GUARDIAN_FOOT := Vector2(56, 89)
const FLAP := [0, 1, 0, 2]
const STRIDE := [0, 1, 0, 2]
const WINDUP_KEYS := [3, 4]

static func path(kind: String) -> String:
	if AURORA_POSES.has(kind):
		return AURORA_POSES[kind]
	return ABYSS_POSES.get(kind, ROOT + kind + "_poses.png")

static func sample(enemy: Dictionary, elapsed: float, variant: String) -> Dictionary:
	var kind: String = enemy.kind
	var at: Vector2 = enemy.pos
	var action: Dictionary = enemy.get("aurora_attack", {})
	var profile: Dictionary = action.get("profile", {})
	var phase: String = action.get("phase", "")
	var directional := AURORA_POSES.has(variant)
	var index := 0
	match phase:
		"windup":
			index = WINDUP_KEYS[int(float(action.left) <= float(profile.windup) * 0.49)]
		"attack":
			index = 11 if (directional or ABYSS_POSES.has(variant)) and float(action.left) < float(profile.active) * 0.5 else 5
		"recover":
			index = 7 if kind == "guardian" and enemy.hurt > 0.0 else 6
			if directional and float(action.left) < float(profile.recover) * 0.44:
				index = 15
		"hurt":
			index = 7
		_:
			if directional:
				if enemy.get("moving", false):
					index = DIRECTION_STRIDE[posmod(int(float(enemy.get("anim_time", elapsed)) * 9.0), 4)]
				else:
					index = 14 if sin(elapsed * 4.1 + float(posmod(str(enemy.id).hash(), 23))) > 0.35 else 0
			elif kind == "bat":
				var clock := elapsed + float(posmod(str(enemy.id).hash(), 11)) * 0.13
				index = FLAP[posmod(int(clock * 10.0), FLAP.size())]
			elif enemy.get("moving", false):
				index = STRIDE[posmod(int(float(enemy.anim_time) * 8.0), STRIDE.size())]
	if directional:
		return _frame(variant, at, index, false, direction_row(enemy))
	if kind == "bat":
		at.y -= _flight_height(action, profile, elapsed)
	return _frame(variant, at, index, looks_left(enemy))

static func direction_row(enemy: Dictionary) -> int:
	var heading: Vector2 = enemy.get("aurora_attack", {}).get("heading", enemy.get("motion_facing", Vector2.DOWN))
	if enemy.get("aurora_species") == "slate_warden":
		heading = preload("res://scripts/aurora_foe_attack.gd").guard_heading(enemy)
	return posmod(roundi(heading.angle() / (PI / 4.0)), 8)

static func looks_left(enemy: Dictionary) -> bool:
	var facing: Vector2 = enemy.get("aurora_attack", {}).get("heading", enemy.get("motion_facing", Vector2.DOWN))
	return facing.x < -0.25

static func _flight_height(action: Dictionary, profile: Dictionary, elapsed: float) -> float:
	var left := float(action.get("left", 0.0))
	match action.get("phase", ""):
		"windup": return lerpf(9.0, 15.0, smoothstep(0.0, 1.0, 1.0 - left / float(profile.windup)))
		"attack": return lerpf(3.0, 15.0, left / float(profile.active))
		"recover": return lerpf(9.0, 3.0, left / float(profile.recover))
		"hurt": return 6.0
	return 9.0 + roundf(sin(elapsed * 8.0) * 1.5)

static func _frame(kind: String, at: Vector2, index: int, flipped: bool, row: int = 0) -> Dictionary:
	if AURORA_POSES.has(kind):
		return {"path": path(kind), "source": Rect2(Vector2(index, row) * DIRECTION_CELL, DIRECTION_CELL),
			"frame": index, "destination": Rect2((at - DIRECTION_FOOT).round(), DIRECTION_CELL), "flipped": false}
	var guardian := kind in ["beams", "sentinel", "root"]
	var size := GUARDIAN_CELL if guardian else CELL
	var foot := GUARDIAN_FOOT if guardian else FOOT
	var cell := Vector2(index % 3, floori(float(index) / 3.0))
	return {"path": path(kind), "source": Rect2(cell * size, size), "frame": index,
		"destination": Rect2((at - foot).round(), size), "flipped": flipped}

static func draw(owner: CanvasItem, texture: Texture2D, pose: Dictionary, tint: Color = Color.WHITE) -> void:
	var destination: Rect2 = pose.destination
	if pose.flipped:
		owner.draw_set_transform(Vector2(destination.get_center().x, 0), 0.0, Vector2(-1, 1))
		destination.position.x = -destination.size.x * 0.5
	owner.draw_texture_rect_region(texture, destination, pose.source, tint)
	if pose.flipped:
		owner.draw_set_transform(Vector2.ZERO)

static func draw_shadow(owner: CanvasItem, at: Vector2) -> void:
	var shade := Color(0.02, 0.03, 0.06, 0.37)
	owner.draw_set_transform(at.round(), 0.0, Vector2(1, 0.37))
	owner.draw_circle(Vector2.ZERO, 15.0, shade)
	owner.draw_set_transform(Vector2.ZERO)

static func draw_death(owner: CanvasItem, texture: Texture2D, kind: String, at: Vector2, progress: float,
		flipped: bool = false, row: int = 0) -> void:
	var animated := AURORA_POSES.has(kind) or ABYSS_POSES.has(kind)
	var index := 8 + mini(2, floori(progress * 3.0)) if animated else 8
	draw(owner, texture, _frame(kind, at, index, flipped, row), Color(1, 1, 1, 1.0 - smoothstep(0.56, 1.0, progress)))
