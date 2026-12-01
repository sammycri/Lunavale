extends RefCounted
## Private north crystal pose. Textures are decoded and verified once during assembly.
const CONTACT_MS := 140
const BODY := "res://assets/art/action_v6/mining_north_lean01/transition01/body_K2.png"
const Base := preload("res://scripts/review/mining_family.gd")
const FAR_INDEX := 3
const PREP_BODY := {
	0:{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K0.png","sha256":"acd488e0f9ef98697435c32acb4fc57d2638a156d306e45e70deebaf1ae9577b","pixel_sha256":"d704ddfb51cedc995de0f4abb166befc848b85fc877a6c869770fe00b0a0b4cf"},
	100:{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K1.png","sha256":"fd4f9d9cabb6ceec6297e5534877e783e9b0beeba7153c6dc3f335c9bdca1ca6","pixel_sha256":"2043874b2fc48f267877811bc5670bf358777c43fdb37065aee6b6d273a88c7b"}
}
const PLAN := [
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_near_k2.png","sha256":"dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28","pixel_sha256":"c010aa977315d4266e108362fe1e9919dd82d2b26c91f11602d876451f8602c5","shift":Vector2(0,2),"degrees":8,"hands":[Vector2(31,24),Vector2(34,18)]},
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_middle_k2.png","sha256":"3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2","pixel_sha256":"ef9a3e4ae0e3760501097b9205391d5ecb5d453f126a52752339c5b23e08822d","shift":Vector2(0,4),"degrees":16,"hands":[Vector2(31,26),Vector2(34,21)]},
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_deep_k2.png","sha256":"74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7","pixel_sha256":"3cb4aacd32f1638ad3dcb99076556ea4cd53963461156f9075e981b7764dd411","shift":Vector2(1,5),"degrees":24,"hands":[Vector2(32,27),Vector2(36,22)]},
	{"path":"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_material_far_k2.png","sha256":"27716846e101628cfb230e5bfbb2cf9f659d12eb1963aef573b63f6edea5e204","pixel_sha256":"49b9a3502df78ef32a173669ae18922c628830b73795d1ef9a8b8763ac5bc7df","shift":Vector2.ZERO,"degrees":20,"hands":[Vector2(31,22),Vector2(35,17)]}
]

static func load_textures(resolver: Callable) -> Dictionary:
	var textures := {}
	for recipe: Dictionary in PLAN + PREP_BODY.values():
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

static func apply_preparation_nudge(pose: Dictionary) -> void:
	var recipe: Dictionary = PREP_BODY.get(pose.start_ms,{})
	if recipe.is_empty():
		return
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += Vector2.DOWN
		elif command.kind == "body":
			command.path = recipe.path
	pose.working_edge += Vector2.DOWN
