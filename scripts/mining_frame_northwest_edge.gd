extends RefCounted
## Northwest impact and recovery at the signed lower-left copper 2×2 edge.
const BODY_SIZE := Vector2(54,54)
const ATLAS := {
	100:"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_100ms.png",
	140:"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_140ms.png",
	180:"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_180ms.png",
}
const AUTHORITY := {
	"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_100ms.png":{"size":[162,54],
		"sha256":"03f9cd7e2ec9bec997672b8f4d314738e0bc3aaa5b6df84de8fd7f3620922ccc",
		"pixel_sha256":"b31698352fb2669ba7627094bbedc9b98723a39f755abb06da7a37649f48d391"},
	"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_140ms.png":{"size":[270,54],
		"sha256":"126d18cf39a665a7830b9179433baf24db641313c9a41062ed5696584e5e7117",
		"pixel_sha256":"9315f6b43aaa2b0eda8451015db3ba161711d6ddcd45581b54c69acc7b3da802"},
	"res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_180ms.png":{"size":[270,54],
		"sha256":"3674294741d6344c3d2f9688a00c19ff3fc580d79cdae53ba720eb1317afcdb3",
		"pixel_sha256":"919b1d393e158d1672e71d132522dc5c4c91610ab1b485186edfae8d093735ee"},
}
const SURFACES := {
	"res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png":
		"23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png":
		"71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
}
# Each row is the pixel-equivalent support interval for a tested arm reach.
const WINDOWS := [
	[4,15.37,16.07,75.02,75.84],
	[3,16.37,17.07,75.02,75.84],
	[1,18.10,18.34,75.60,75.84],
]

static func reach_for(geometry: Dictionary, footprint: Rect2i, cell: Vector2i, feet: Vector2) -> int:
	if not geometry.get("valid",false) or geometry.get("kind") != "copper" or footprint.size != Vector2i(2,2):
		return 0
	if geometry.get("footprint") != footprint or cell != footprint.position + Vector2i(0,1):
		return 0
	var path: String = geometry.get("source","")
	if not SURFACES.has(path) or geometry.get("source_sha256") != SURFACES[path] or geometry.sort_position.y >= feet.y:
		return 0
	var local := feet - Rect2(geometry.draw_rect).position
	for band: Array in WINDOWS:
		if local.x >= band[1] and local.x <= band[2] and local.y >= band[3] and local.y <= band[4]:
			return band[0]
	return 0

static func projection(key: int, age: float, reach: int) -> Vector2i:
	if key == 0:
		return Vector2i(0,-110)
	if key == 100:
		var blend := smoothstep(.112,.140,age)
		var lead := 0 if reach == 1 else (1 if reach == 3 else 2)
		return Vector2i(roundi(lead * blend),-110 - roundi(4.0 * blend))
	if not ATLAS.has(key):
		return Vector2i.ZERO
	var release_end := .188 if reach == 1 else .198
	return Vector2i(roundi(reach * (1.0 - smoothstep(.168,release_end,age))),0)

static func apply(pose: Dictionary, age: float, reach: int, grip: Dictionary) -> void:
	var key: int = pose.start_ms
	var offset := projection(key,age,reach)
	if offset == Vector2i.ZERO:
		return
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += Vector2(offset.x,0)
			command.rotation += deg_to_rad(offset.y)
			pose.working_edge = command.origin + Vector2(grip.edge_native).rotated(command.rotation) * command.factor
		elif offset.x > 0 and command.kind == "body" and command.depth == 0:
			command.path = ATLAS[key]
			command.source = Rect2(Vector2(BODY_SIZE.x * offset.x,0),BODY_SIZE)
			command.destination = Rect2(Rect2(command.destination).position,BODY_SIZE)
	pose["northwest_w03"] = {"reach":reach,"shift_x":offset.x,"twist_deg":offset.y}
