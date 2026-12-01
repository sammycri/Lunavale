extends RefCounted
## The renderer borrows Lunavale's stone materials. Veins, channels and roots
## follow the generated boundaries. Decorations never reserve or open cells.

const Grid := preload("res://scripts/world_grid.gd")
const MineTerrain := preload("res://scripts/vertical_slice_mine_terrain.gd")
const TILE := Grid.SIZE
const PATCH := 8
const STAIR_GOLD := Color("e6c089")
const PROFILES := {
	"fault": {
		"name": "Falhas de Cobre",
		"texture": preload("res://assets/art/e2_route/aurora_slate.png"),
		"void": Color("181918"), "floor_base": Color("695443"), "floor": Color(1.0, 0.89, 0.76, 0.82),
		"wall_base": Color("534235"), "wall": Color(0.77, 0.66, 0.56, 0.65),
		"lip": Color("70584a"), "edge": Color("382e2a"), "accent": Color("b97d59"),
		"shadow": Color("41302a"), "lamp": Color("eab280"),
	},
	"cistern": {
		"name": "Cisternas Silenciosas",
		"texture": preload("res://assets/art/e4_aurora/aurora_masonry.png"),
		"void": Color("132123"), "floor_base": Color("3d5c5a"), "floor": Color(0.77, 0.94, 0.98, 0.79),
		"wall_base": Color("354f4c"), "wall": Color(0.62, 0.8, 0.8, 0.61),
		"lip": Color("647c73"), "edge": Color("2a4647"), "accent": Color("75aa9e"),
		"shadow": Color("1b3338"), "lamp": Color("a8d4b5"),
	},
	"rootvault": {
		"name": "Câmara das Raízes",
		"texture": preload("res://assets/art/e4_aurora/aurora_bedrock.png"),
		"void": Color("191720"), "floor_base": Color("62536d"), "floor": Color(0.96, 0.85, 1.0, 0.56),
		"wall_base": Color("493e54"), "wall": Color(0.85, 0.77, 1.0, 0.56),
		"lip": Color("6b5d75"), "edge": Color("382d42"), "accent": Color("a697ba"),
		"shadow": Color("362b45"), "lamp": Color("c9b1de"),
	},
}

static func biome_name(id: String) -> String:
	return str(PROFILES.get(id, {}).get("name", ""))

static func install(world: Node2D, biome_id: String) -> bool:
	if not PROFILES.has(biome_id):
		return false
	var shape := Vector2i(int(world.data.get("width", 0)), int(world.data.get("height", 0)))
	var tiles: Array = world.data.get("tiles", [])
	var profile: Dictionary = PROFILES[biome_id]
	var texture: Texture2D = profile.texture
	if shape.x <= 0 or shape.y <= 0 or shape.y != tiles.size() or texture.get_size() != Vector2(256, 256):
		return false
	for row: Variant in tiles:
		if not row is Array or row.size() != shape.x:
			return false
	var stairs: Array[Dictionary] = []
	for marker: Dictionary in world.interactions:
		if marker.id in ["ascend", "descend", "abyss_end"]:
			stairs.append({"pos": marker.pos, "ascending": marker.id == "ascend"})
	return world.set_visual_terrain(
		func(canvas: CanvasItem) -> void: _draw_terrain(canvas, tiles, shape, biome_id, profile, stairs),
		func(_point: Vector2) -> bool: return false)

static func _is_floor(tiles: Array, shape: Vector2i, at: Vector2i) -> bool:
	return at.x >= 0 and at.y >= 0 and at.x < shape.x and at.y < shape.y and int(tiles[at.y][at.x]) == 1

static func _draw_terrain(canvas: CanvasItem, tiles: Array, shape: Vector2i, biome: String,
		profile: Dictionary, stairs: Array[Dictionary]) -> void:
	var framing := canvas.get_viewport_rect().size.ceil()
	canvas.draw_rect(Rect2(-framing, Vector2(shape * TILE) + 2.0 * framing), profile.void)
	for y in shape.y:
		for x in shape.x:
			var cell := Vector2i(x, y)
			var rect := Grid.rect(cell)
			var sample := Rect2(Vector2(x % PATCH, y % PATCH) * TILE, Vector2(TILE, TILE))
			var north := _is_floor(tiles, shape, cell + Vector2i.UP)
			var south := _is_floor(tiles, shape, cell + Vector2i.DOWN)
			var west := _is_floor(tiles, shape, cell + Vector2i.LEFT)
			var east := _is_floor(tiles, shape, cell + Vector2i.RIGHT)
			if _is_floor(tiles, shape, cell):
				_draw_ground(canvas, rect, sample, profile, stairs, north, west, east)
				if not north:
					_draw_floor_margin(canvas, rect.position, cell, biome, profile)
			elif south:
				_draw_face(canvas, rect, sample, cell, biome, profile)
			elif north or west or east:
				_draw_edge(canvas, rect, profile, north, west, east)
	for stair: Dictionary in stairs:
		var cell := Grid.cell_at(stair.pos)
		if _is_floor(tiles, shape, cell):
			_draw_landing(canvas, Grid.rect(cell), profile, stair.ascending)

static func _draw_ground(canvas: CanvasItem, rect: Rect2, sample: Rect2, profile: Dictionary,
		stairs: Array[Dictionary], north: bool, west: bool, east: bool) -> void:
	var light := 0.0
	for stair: Dictionary in stairs:
		light = maxf(light, 1.0 - rect.get_center().distance_to(stair.pos) / 110.0)
	var foundation: Color = Color(profile.floor_base).lerp(profile.lamp, light * 0.38)
	var tint: Color = Color(profile.floor).lerp(Color(1, 1, 1, 0.48), light * 0.63)
	canvas.draw_rect(rect, foundation)
	canvas.draw_texture_rect_region(profile.texture, rect, sample, tint)
	if not north:
		canvas.draw_rect(Rect2(rect.position, Vector2(TILE, 3)), Color(0.04, 0.04, 0.05, 0.47))
		canvas.draw_rect(Rect2(rect.position + Vector2(0, 3), Vector2(TILE, 3)), Color(0.04, 0.04, 0.05, 0.19))
	if not west:
		canvas.draw_rect(Rect2(rect.position, Vector2(3, TILE)), Color(0.07, 0.06, 0.07, 0.22))
	if not east:
		canvas.draw_rect(Rect2(rect.position + Vector2(TILE - 3, 0), Vector2(3, TILE)), Color(0.07, 0.06, 0.07, 0.22))

static func _draw_face(canvas: CanvasItem, rect: Rect2, sample: Rect2, cell: Vector2i,
		biome: String, profile: Dictionary) -> void:
	var at := rect.position
	canvas.draw_rect(rect, profile.wall_base)
	canvas.draw_texture_rect_region(profile.texture, rect, sample, profile.wall)
	canvas.draw_rect(Rect2(at + Vector2(0, 2), Vector2(TILE, 2)), profile.lip)
	canvas.draw_rect(Rect2(at + Vector2(0, 4), Vector2(TILE, 2)), profile.edge)
	match biome:
		"fault":
			_draw_fault_seam(canvas, at, cell, profile.accent, profile.shadow)
		"cistern":
			_draw_cistern_channel(canvas, at, cell, profile.accent, profile.shadow)
		"rootvault":
			_draw_root_lattice(canvas, at, cell, profile.accent, profile.shadow)
	canvas.draw_rect(Rect2(at + Vector2(0, TILE - 4), Vector2(TILE, 4)), Color(0.06, 0.05, 0.08, 0.62))

static func _draw_fault_seam(canvas: CanvasItem, at: Vector2, cell: Vector2i, accent: Color, shadow: Color) -> void:
	# A shared boundary height keeps the seam continuous along a room wall.
	var first := 9 + posmod(cell.x * 3 + cell.y * 11, 11)
	var last := 9 + posmod((cell.x + 1) * 3 + cell.y * 11, 11)
	var points := PackedVector2Array([at + Vector2(0, first), at + Vector2(12, first + 2),
		at + Vector2(20, last + 2), at + Vector2(TILE, last)])
	canvas.draw_polyline(points, shadow, 4.0)
	canvas.draw_polyline(points, Color(accent, 0.68), 1.0)
	if posmod(cell.x * 5 + cell.y * 7, 9) < 3:
		canvas.draw_rect(Rect2(at + Vector2(11, first + 1), Vector2(4, 2)), accent.lightened(0.20))
		canvas.draw_rect(Rect2(at + Vector2(21, last + 3), Vector2(3, 1)), accent.darkened(0.2))

static func _draw_cistern_channel(canvas: CanvasItem, at: Vector2, cell: Vector2i,
		accent: Color, shadow: Color) -> void:
	canvas.draw_rect(Rect2(at + Vector2(0, 13), Vector2(TILE, 9)), shadow)
	canvas.draw_rect(Rect2(at + Vector2(0, 14), Vector2(TILE, 1)), Color(accent, 0.66))
	canvas.draw_rect(Rect2(at + Vector2(0, 20), Vector2(TILE, 1)), Color(accent, 0.42))
	if posmod(cell.x + cell.y, 5) == 2:
		canvas.draw_rect(Rect2(at + Vector2(9, 11), Vector2(14, 13)), shadow.lightened(0.20))
		canvas.draw_rect(Rect2(at + Vector2(11, 13), Vector2(10, 7)), shadow.darkened(0.36))
		for x in [13, 16, 19]:
			canvas.draw_rect(Rect2(at + Vector2(x, 13), Vector2(1, 7)), accent.darkened(0.25))

static func _draw_root_lattice(canvas: CanvasItem, at: Vector2, cell: Vector2i,
		accent: Color, shadow: Color) -> void:
	var left := 12 + posmod(cell.x * 5 + cell.y * 3, 8)
	var right := 12 + posmod((cell.x + 1) * 5 + cell.y * 3, 8)
	var bend := 14 + posmod(cell.x * 7 + cell.y, 7)
	var vein := PackedVector2Array([at + Vector2(0, left), at + Vector2(6, left),
		at + Vector2(14, bend), at + Vector2(25, right - 2), at + Vector2(TILE, right)])
	var bark := Color("665563")
	canvas.draw_polyline(vein, shadow, 6.0)
	canvas.draw_polyline(vein, bark, 4.0)
	canvas.draw_polyline(vein, Color(accent, 0.24), 1.0)
	if posmod(cell.x + cell.y * 2, 4) == 0:
		var fork := at + Vector2(14, bend)
		canvas.draw_polyline(PackedVector2Array([fork, fork + Vector2(3, -7), at + Vector2(25, 7)]), bark, 2.0)
		canvas.draw_polyline(PackedVector2Array([fork, fork + Vector2(-4, 5), at + Vector2(17, 25)]), bark, 2.0)
		canvas.draw_rect(Rect2(at + Vector2(25, 6), Vector2(2, 2)), Color(accent, 0.70))

static func _draw_floor_margin(canvas: CanvasItem, at: Vector2, cell: Vector2i, biome: String,
		profile: Dictionary) -> void:
	var motif := posmod(cell.x * 7 + cell.y * 13, 13)
	if motif > 2:
		return
	var origin := at + Vector2(8 + 6 * motif, 1)
	match biome:
		"fault":
			canvas.draw_polyline(PackedVector2Array([origin, origin + Vector2(-3, 5), origin + Vector2(1, 9)]),
				Color(profile.shadow, 0.72), 2.0)
		"cistern":
			canvas.draw_rect(Rect2(origin + Vector2(-1, 2), Vector2(9, 2)), Color(profile.accent, 0.23))
			canvas.draw_rect(Rect2(origin + Vector2(1, 5), Vector2(4, 1)), Color(profile.accent, 0.42))
		"rootvault":
			var root := PackedVector2Array([origin, origin + Vector2(1, 5),
				origin + Vector2(6, 7), origin + Vector2(7, 10)])
			canvas.draw_polyline(root, Color(profile.shadow, 0.75), 3.0)
			canvas.draw_polyline(root, Color(profile.accent, 0.32), 1.0)

static func _draw_edge(canvas: CanvasItem, rect: Rect2, profile: Dictionary, north: bool, west: bool, east: bool) -> void:
	var at := rect.position
	if north:
		canvas.draw_rect(Rect2(at, Vector2(TILE, 7)), profile.edge)
		canvas.draw_rect(Rect2(at, Vector2(TILE, 2)), profile.lip)
	if west:
		canvas.draw_rect(Rect2(at, Vector2(5, TILE)), profile.edge)
		canvas.draw_rect(Rect2(at, Vector2(1, TILE)), profile.lip)
	if east:
		canvas.draw_rect(Rect2(at + Vector2(TILE - 5, 0), Vector2(5, TILE)), profile.edge)
		canvas.draw_rect(Rect2(at + Vector2(TILE - 1, 0), Vector2(1, TILE)), profile.lip)

static func _draw_landing(canvas: CanvasItem, rect: Rect2, profile: Dictionary, ascending: bool) -> void:
	var at := rect.get_center().round() + Vector2(0, 10)
	var metal: Color = STAIR_GOLD if ascending else profile.lamp
	canvas.draw_rect(Rect2(at - Vector2(14, 2), Vector2(28, 5)), Color(profile.shadow, 0.74))
	for x in [-11, 0, 11]:
		canvas.draw_rect(Rect2(at + Vector2(x - 2, -1), Vector2(4, 2)), Color(metal, 0.82))

static func draw_stair(canvas: CanvasItem, position: Vector2, ascending: bool, biome_id: String,
		north_return: bool = false) -> void:
	if north_return and ascending:
		MineTerrain.draw_north_return(canvas, position)
	else:
		MineTerrain.draw_stair(canvas, position, ascending)
	var profile: Dictionary = PROFILES.get(biome_id, {})
	if profile.is_empty():
		return
	var cap := position.round() + Vector2(0, -33 if north_return and ascending else -15)
	var glass: Color = STAIR_GOLD if ascending else profile.lamp
	for x in [-14, 14]:
		var origin := cap + Vector2(x - 2, -3)
		canvas.draw_rect(Rect2(origin, Vector2(5, 6)), profile.shadow)
		canvas.draw_rect(Rect2(origin + Vector2(1, 1), Vector2(3, 3)), glass)

static func draw_final_landmark(canvas: CanvasItem, position: Vector2, biome_id: String,
		recorded: bool = false) -> void:
	var profile: Dictionary = PROFILES.get(biome_id, {})
	if profile.is_empty():
		return
	var at := position.round()
	var metal: Color = STAIR_GOLD if recorded else profile.accent
	var tablet := PackedVector2Array([at + Vector2(-11, -12), at + Vector2(11, -12),
		at + Vector2(15, -8), at + Vector2(15, 7), at + Vector2(11, 11),
		at + Vector2(-11, 11), at + Vector2(-15, 7), at + Vector2(-15, -8)])
	canvas.draw_colored_polygon(tablet, profile.shadow)
	canvas.draw_rect(Rect2(at - Vector2(12, 8), Vector2(24, 14)), profile.wall_base)
	canvas.draw_rect(Rect2(at - Vector2(10, 7), Vector2(20, 12)), profile.edge)
	canvas.draw_rect(Rect2(at + Vector2(-11, 8), Vector2(22, 1)), metal)
	var ring := PackedVector2Array([at + Vector2(0, -6), at + Vector2(6, -3), at + Vector2(6, 1),
		at + Vector2(0, 4), at + Vector2(-6, 1), at + Vector2(-6, -3), at + Vector2(0, -6)])
	canvas.draw_polyline(ring, metal, 1.0)
	canvas.draw_rect(Rect2(at + Vector2(-1, -2), Vector2(2, 3)), metal)
