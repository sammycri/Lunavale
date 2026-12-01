extends RefCounted
## Authored groups leave connected clearings and intact approaches.

const Grid := preload("res://scripts/world_grid.gd")
const OAK := "res://assets/art/e7_woodland/canopy_oak.geometry.json"
const SPRUCE := "res://assets/art/e7_woodland/spruce.geometry.json"
const UNDERSTORY := "res://assets/art/e7_woodland/understory.geometry.json"
const WOODS := [
	# Northern stands on both sides of the road from Lunavale.
	[2, 4], [5, 3], [8, 4], [11, 3], [14, 4], [17, 5], [19, 6], [21, 7],
	[4, 9], [7, 8], [10, 9], [12, 7], [15, 9], [17, 8], [19, 10], [21, 10],
	[27, 5], [29, 4], [32, 4], [35, 3], [38, 5], [41, 4], [44, 5], [47, 4],
	[28, 9], [30, 11], [33, 8], [36, 9], [39, 8], [41, 10], [44, 9], [47, 10],
	# The low hollow south of the east-west trail.
	[2, 23], [4, 25], [7, 26], [9, 24], [12, 25], [14, 28], [16, 27], [18, 26],
	[20, 28], [22, 28], [25, 30], [27, 31], [31, 29], [33, 31], [36, 28], [38, 29],
	[41, 28], [44, 31], [47, 29], [45, 27], [46, 23], [42, 23], [40, 22], [38, 20],
	# Shelves bordering the clearing east of the landmark fig.
	[31, 13], [33, 13], [35, 13], [38, 13], [42, 14], [46, 14], [5, 12], [9, 13], [12, 12],
]
const GROVE := [
	[3, 5], [6, 5], [9, 4], [13, 5], [17, 5], [21, 4], [25, 6],
	[28, 4], [31, 5], [35, 4], [39, 4], [43, 5], [46, 6],
	[5, 7], [8, 6], [11, 5], [15, 7], [19, 6], [23, 5], [27, 6], [30, 7],
	[33, 6], [37, 6], [41, 7], [44, 7], [47, 8],
	[4, 11], [6, 13], [9, 11], [12, 11], [34, 12], [39, 12], [42, 12], [46, 12],
	[4, 25], [8, 27], [11, 29], [14, 28], [18, 29], [23, 30],
	[27, 27], [31, 29], [34, 27], [38, 30], [42, 28], [45, 30], [47, 28],
	[6, 26], [9, 29], [13, 31], [16, 27], [20, 30], [24, 28], [28, 30],
	[33, 29], [37, 27], [40, 29], [44, 27], [47, 31],
]
const UNDERGROWTH := {
	"forest": [Vector2(160, 315), Vector2(421, 344), Vector2(574, 365), Vector2(973, 398),
		Vector2(1168, 386), Vector2(1385, 462), Vector2(137, 654), Vector2(610, 668),
		Vector2(938, 677), Vector2(1239, 750), Vector2(835, 848), Vector2(444, 898)],
	"grove": [Vector2(214, 355), Vector2(378, 403), Vector2(536, 492), Vector2(936, 354),
		Vector2(1287, 447), Vector2(1419, 473), Vector2(997, 804), Vector2(741, 879),
		Vector2(360, 908), Vector2(1382, 861)],
	"lake": [Vector2(184, 416), Vector2(581, 713), Vector2(1017, 801), Vector2(1070, 982)],
	"marsh": [Vector2(151, 370), Vector2(351, 667), Vector2(524, 719), Vector2(1080, 870)],
	"farm": [Vector2(240, 373), Vector2(414, 744), Vector2(1435, 809), Vector2(1158, 906)],
}
const CANOPY_TONES := [Color("dbdbcf"), Color("ebeed7"), Color("eef1e6"), Color("f3eddb")]
const SHADE_PIXEL := 8
static var _geometry: Dictionary = {}
static var _ground_shades: Dictionary = {}

static func install(world: Node) -> void:
	var region: String = world.region
	if not UNDERGROWTH.has(region):
		return
	var oak := _entry(OAK)
	var spruce := _entry(SPRUCE)
	var brush := _entry(UNDERSTORY)
	if oak.is_empty() or spruce.is_empty() or brush.is_empty():
		return
	for tree: Dictionary in world.props:
		if tree.get("visual_id", "") != "forest_tree" or tree.footprints.is_empty():
			continue
		var tag: int = posmod(hash(Vector2i(tree.pos)), 11)
		tree["canopy_tint"] = CANOPY_TONES[tag % CANOPY_TONES.size()]
		if tag > (7 if region == "forest" or region == "grove" else 4):
			continue
		tree.native_visual = oak if tag % 3 != 0 else spruce
	var additions: Array = WOODS if region == "forest" else GROVE if region == "grove" else []
	for pair: Array in additions:
		var cell := Vector2i(pair[0], pair[1])
		var at := Grid.center(cell)
		if not _clear_for_tree(world, at):
			continue
		var tag := posmod(cell.x * 13 + cell.y * 17, 19)
		var geometry := spruce if tag < 10 else oak
		if world.add_visual_prop("forest_tree", geometry, at).success:
			world.props.back()["canopy_tint"] = CANOPY_TONES[tag % CANOPY_TONES.size()]
	if world.navigation_only:
		return
	for at: Vector2 in UNDERGROWTH[region]:
		if world.distance_to_path(at) < 18.0 or world.touches_water(at):
			continue
		if world.add_visual_prop("forest_understory", brush, at, false).success:
			world.props.back()["canopy_tint"] = Color("dbe5ce") if at.y < 600.0 else Color("ebecd4")

static func floor_shade(world: Node) -> Texture2D:
	if world.region not in ["forest", "grove"]:
		return null
	var trees: Array[Dictionary] = []
	var feet := PackedVector2Array()
	for tree: Dictionary in world.props:
		if tree.get("visual_id", "") in ["forest_tree", "ornamental_tree", "whispering_fig"] and not tree.footprints.is_empty():
			trees.append(tree)
			feet.append(tree.pos)
	var cached: Dictionary = _ground_shades.get(world.region, {})
	if not cached.is_empty() and cached.bounds == world.bounds and cached.feet == feet:
		return cached.texture
	var size := Vector2i(world.bounds / SHADE_PIXEL)
	var shade := PackedByteArray()
	shade.resize(size.x * size.y)
	for tree: Dictionary in trees:
		var center := Vector2(tree.pos) / SHADE_PIXEL + Vector2(-1, -1)
		var crown: Array = tree.native_visual.alpha_bbox
		var extent := Vector2(float(crown[2]) * 0.49, float(crown[3]) * 0.26) / SHADE_PIXEL
		var start := Vector2i((center - extent).floor()).max(Vector2i.ZERO)
		var finish := Vector2i((center + extent).ceil()).min(size)
		for y in range(start.y, finish.y):
			for x in range(start.x, finish.x):
				var radial := ((Vector2(x, y) - center) / extent).length()
				var dither := float(posmod(x * 37 ^ y * 71, 17)) / 100.0
				var alpha := roundi(73.0 * clampf((1.0 - radial - dither) * 1.7, 0.0, 1.0))
				var index := y * size.x + x
				shade[index] = mini(107, maxi(shade[index], alpha) + mini(shade[index], alpha) / 4)
	var image := Image.create_empty(size.x * 4, size.y * 4, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var opacity := shade[y * size.x + x]
			if opacity == 0:
				continue
			var at := Vector2i(x, y) * 4
			image.fill_rect(Rect2i(at, Vector2i(4, 4)), Color(0.05, 0.19, 0.16, float(opacity) / 255.0))
			var seed := posmod(x * 43 ^ y * 59, 47)
			if opacity > 35 and seed < 6:
				# The small warm clusters separate litter from the grass pattern.
				image.set_pixelv(at + Vector2i(seed % 4, seed % 3), Color("bfaa5f59"))
	var texture := ImageTexture.create_from_image(image)
	_ground_shades[world.region] = {"bounds":world.bounds, "feet":feet, "texture":texture}
	return texture

static func _clear_for_tree(world: Node, at: Vector2) -> bool:
	if world.distance_to_path(at) < 27.0 or world.touches_water(at):
		return false
	for area: Rect2 in world.layout.forage:
		if area.grow(19.0).has_point(at):
			return false
	for zone: Dictionary in world.layout.zones:
		if Geometry2D.is_point_in_polygon(at, zone.points):
			return false
	for obstacle: Rect2 in world.obstacles:
		if obstacle.grow(24.0).has_point(at):
			return false
	for marker: Dictionary in world.interactions:
		if at.distance_to(marker.pos) < 43.0:
			return false
	for portal: Dictionary in world.portals:
		if portal.trigger.grow(44.0).has_point(at):
			return false
	return true

static func _entry(path: String) -> Dictionary:
	if not _geometry.has(path):
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		_geometry[path] = raw if raw is Dictionary else {}
	return _geometry[path]
