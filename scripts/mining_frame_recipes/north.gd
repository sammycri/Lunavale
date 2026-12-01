extends RefCounted
## Captured north reach for the signed copper contours.
const BODY_SIZE := Vector2(64,64)
const BODY_SOURCES := {
	0:"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_0ms.png",
	100:"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_100ms.png",
	140:"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_140ms.png",
}
const BODY_AUTHORITY := {
	"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_0ms.png":{"size":[64,64],
		"sha256":"a57ec365844d6f0d8a8bcf9fc9d242f63e60d3a1bc368b93196d45b4cf5867f4",
		"pixel_sha256":"ab8d2313f9b3b1f3b0cadc30e1667d5842da0d8617c1839fcb4d3cd93154885a"},
	"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_100ms.png":{"size":[64,64],
		"sha256":"b603aec853a1f36187ce72a3038fa300d4f13c7600acb205d38802a2f4974cb2",
		"pixel_sha256":"e54dce033d415ea18815213cbd400f729aad0d52c9372c7af4691b24ac44cb9b"},
	"res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_140ms.png":{"size":[64,64],
		"sha256":"4c4e9f3d34b2a3ddb0bcff2bbbbc142ca0ca2901eb5c96473e696488b67f96e0",
		"pixel_sha256":"3a9b5eeaa54b7fc2ce842bbeaee74e9a3763c12d85976371302ccf0a3658eccd"},
}
const BASE_BODIES := {
	0:"res://assets/art/action_v6/mining_frame_family_candidate01/north/body_K0.png",
	100:"res://assets/art/action_v6/mining_frame_family_candidate01/north/body_K1.png",
	140:"res://assets/art/action_v6/mining_north_lean01/transition01/body_K2.png",
}
const SURFACES := {
	"copper_1x1_east_contact_fixture01":["res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png",
		"52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21"],
	"copper_2x2_east_contact_fixture01":["res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png",
		"71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303"],
	"copper_1x1_small02_take01":["res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png",
		"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2"],
	"copper_2x2_large01_take02":["res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png",
		"23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"],
}
const LARGE_SHIFTS := {0:Vector2(-1,3), 100:Vector2(-2,2), 140:Vector2(2,-2)}

static func signed_surface(geometry: Dictionary) -> bool:
	if not geometry.get("valid",false) or geometry.get("kind") != "copper":
		return false
	var entry: Array = SURFACES.get(geometry.get("variant_id"),[])
	return not entry.is_empty() and geometry.get("source") == entry[0] and geometry.get("source_sha256") == entry[1]

static func body_matches(command: Dictionary, key: int) -> bool:
	return command.kind == "body" and command.depth == 0 and command.path == BASE_BODIES[key] \
		and command.source == Rect2(Vector2.ZERO,BODY_SIZE)

static func apply(pose: Dictionary, size: Vector2i) -> void:
	var key: int = pose.start_ms
	var large := size == Vector2i(2,2)
	var shift: Vector2 = LARGE_SHIFTS.get(key,Vector2.ZERO) if large else (Vector2.DOWN if key == 140 else Vector2.ZERO)
	if shift == Vector2.ZERO:
		return
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += shift
		elif large and body_matches(command,key):
			command.path = BODY_SOURCES[key]
	pose.working_edge += shift

## Signed 1×1 crystal only. The two authored grip points stay behind the K2 body.
const CRYSTAL_SOURCE := "res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png"
const CRYSTAL_SHA := "63073664953e32e5cb47bbd6355f7a1929c071ae293d2bd944ba0ab325b8025e"
const CRYSTAL_SHIFTS := [Vector2.DOWN, Vector2.ONE, Vector2(0,2), Vector2(1,2)]

static func signed_crystal(geometry: Dictionary) -> bool:
	return geometry.get("valid",false) and geometry.get("kind") == "crystal" \
		and geometry.get("tile_size") == Vector2i.ONE and geometry.get("variant_id") == "crystal_1x1_small02_take02" \
		and geometry.get("source") == CRYSTAL_SOURCE and geometry.get("source_sha256") == CRYSTAL_SHA

static func crystal_grip_covered(pose: Dictionary, shift: Vector2) -> bool:
	if pose.start_ms != 140 or pose.commands.size() != 2:
		return false
	var tool: Dictionary = pose.commands[0]
	var body: Dictionary = pose.commands[1]
	if not body_matches(body,140) or body.destination.size != Vector2(54,54):
		return false
	if tool.kind != "equipment" or tool.depth != -10 or tool.rotation != 0.0 \
		or not is_equal_approx(tool.factor,47.0/56.0) \
		or tool.source != Rect2(96,0,48,64) or tool.destination != Rect2(-23,-58,48,64):
		return false
	var primary: Vector2 = tool.origin + shift - body.destination.position
	# Both signed palm anchors retain a fully opaque 3×3 neighborhood at these offsets.
	return primary in [Vector2(26,19), Vector2(26,20), Vector2(26,21), Vector2(27,20), Vector2(27,21)]

static func apply_crystal(pose: Dictionary, shift: Vector2, bounds: Rect2) -> void:
	if pose.start_ms == 140:
		pose.commands[0].origin += shift
		pose.working_edge += shift
		pose["contact_bounds"] = bounds

const SMALL_MATERIALS := {
	"stone_1x1_tile01":["stone","res://assets/art/tile_resources_v1/pilot_stone01/source.png",
		"293cdd956925e1c817d73275271c39cbe2c0ecf02ca01a5a78bd7dae336df300"],
	"copper_1x1_small02_take01":["copper","res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png",
		"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2"],
	"iron_1x1_small02_take01":["iron","res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png",
		"7bf7aa027f8b394009d13d55917ca784e0e9d48701246c9da105f552bc52975b"],
}

static func signed_small_material(geometry: Dictionary) -> bool:
	if not geometry.get("valid",false) or geometry.get("tile_size") != Vector2i.ONE:
		return false
	var row: Array = SMALL_MATERIALS.get(geometry.get("variant_id"),[])
	return not row.is_empty() and geometry.get("kind") == row[0] 		and geometry.get("source") == row[1] and geometry.get("source_sha256") == row[2]
