extends RefCounted
## Private north crystal pose. Textures are decoded and verified once during assembly.
const CONTACT_MS := 140
const BODY := "res://assets/art/action_v6/mining_north_lean01/transition01/body_K2.png"
const Base := preload("res://scripts/review/mining_family.gd")
const PLAN := [
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_near_k2.png","sha256":"dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28","pixel_sha256":"c010aa977315d4266e108362fe1e9919dd82d2b26c91f11602d876451f8602c5","shift":Vector2(0,2),"degrees":8,"hands":[Vector2(31,24),Vector2(34,18)]},
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_middle_k2.png","sha256":"3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2","pixel_sha256":"ef9a3e4ae0e3760501097b9205391d5ecb5d453f126a52752339c5b23e08822d","shift":Vector2(0,4),"degrees":16,"hands":[Vector2(31,26),Vector2(34,21)]},
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_deep_k2.png","sha256":"74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7","pixel_sha256":"3cb4aacd32f1638ad3dcb99076556ea4cd53963461156f9075e981b7764dd411","shift":Vector2(1,5),"degrees":24,"hands":[Vector2(32,27),Vector2(36,22)]}
]

static func load_textures(resolver: Callable) -> Dictionary:
	var textures := {}
	for recipe: Dictionary in PLAN:
		var path: String = recipe.path
		var texture: Variant = resolver.call(path)
		var check := Base.canonical_texture_hash(texture)
		if not check.get("valid",false) or check.get("sha256") != recipe.pixel_sha256 			or FileAccess.get_sha256(path) != recipe.sha256 or texture.get_size() != Vector2(64,64):
			return {}
		textures[path] = texture
	return textures


static func applicable(pose: Dictionary) -> bool:
	return pose.get("start_ms") == CONTACT_MS and pose.commands.size() == 2 		and pose.commands[0].kind == "equipment" and pose.commands[0].depth == -10 		and pose.commands[0].rotation == 0.0 and pose.commands[0].source == Rect2(96,0,48,64) 		and pose.commands[0].destination == Rect2(-23,-58,48,64) 		and is_equal_approx(pose.commands[0].factor,47.0/56.0) 		and pose.commands[1].path == BODY and pose.commands[1].destination.size == Vector2(54,54)

static func registered(pose: Dictionary, key: int) -> bool:
	var recipe: Dictionary = PLAN[key]
	var primary: Vector2 = pose.commands[0].origin + recipe.shift - pose.commands[1].destination.position
	var secondary := primary + (Vector2(2,-6) * (47.0/56.0)).rotated(deg_to_rad(recipe.degrees))
	return primary.distance_to(recipe.hands[0] * (54.0/64.0)) <= 1.25 \
		and secondary.distance_to(recipe.hands[1] * (54.0/64.0)) <= 1.25

static func apply(pose: Dictionary, key: int, bounds: Rect2, head: Dictionary) -> void:
	if pose.start_ms != CONTACT_MS:
		return
	var recipe: Dictionary = PLAN[key]
	var tool: Dictionary = pose.commands[0]
	var old_origin: Vector2 = tool.origin
	var rotation := deg_to_rad(recipe.degrees)
	tool.origin += recipe.shift
	tool.rotation = rotation
	pose.commands[1].path = recipe.path
	pose.working_edge = tool.origin + (pose.working_edge - old_origin).rotated(rotation)
	pose["contact_bounds"] = bounds
	var adjusted := head.duplicate(true)
	adjusted.definition.rotation = rotation
	pose["contact_head"] = adjusted
