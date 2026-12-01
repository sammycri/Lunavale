extends RefCounted
## Outdoor ground layers for the E2 route. One source tile maps to
## one world cell; the corner field is shared across adjacent tiles.

const Grid := preload("res://scripts/world_grid.gd")
const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
const Wang := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const PATH_ATLAS := "path_tiles"
const Layouts := preload("res://scripts/outdoor_layouts.gd")
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const FarmRaster := preload("res://scripts/e7_farm_raster.gd")
const FARM_RASTERS := ["primavera", "verao", "outono", "inverno"]
const FARM_RASTER_PATH := "res://assets/art/e7_meadow/"
const BORDER_DEPTH := 544.0
const REGIONS := ["farm", "town", "forest", "marsh", "stone"]
const EXPANSION_REGIONS := ["grove", "lake"]
const FARM_PLOTS := Rect2i(16, 18, 8, 6)
const FARM_CROP_APPROACH := [Vector2(648, 545), Vector2(656, 586)]
const FARM_HOUSE_YARD := [
	Vector2(680, 425), Vector2(899, 425), Vector2(928, 458),
	Vector2(916, 486), Vector2(855, 505), Vector2(701, 493),
	Vector2(671, 465),
]
const PLAZA_DOOR_APPROACH := [
	Vector2(800, 352), Vector2(800, 391), Vector2(830, 416), Vector2(876, 430),
]
const CELIA_KITCHEN_YARD := [
	Vector2(691, 337), Vector2(915, 337), Vector2(923, 380),
	Vector2(893, 416), Vector2(750, 419), Vector2(730, 445),
	Vector2(677, 447), Vector2(655, 420), Vector2(664, 377),
]
const QUARRY_SHED_APPROACH := [Vector2(960, 368), Vector2(960, 407), Vector2(1020, 436)]
const ATLAS_EARTH := Color("9d7346")
const STONE_MORTAR := Color("716b56")
const PLAZA_FACE := [Color("a49a7d"), Color("aca284"), Color("a0967c"), Color("b0a486")]
const QUARRY_FACE := [Color("8d9281"), Color("969a86"), Color("879080"), Color("9da18f")]
const PLANK_FACE := [Color("987b57"), Color("a1855f"), Color("91744e"), Color("9d805c")]

# Palettes preserve the tile's clusters and regional contrast. The original
# earth pixel marks paths, masonry and deck bases and stays outside this pass.
const SEASONAL_GRASS_SHIFTS := [
	Vector3(0, 0, 0), Vector3(24, 13, -1), Vector3(30, -16, 10), Vector3(45, 56, 70),
]
static var _seasonal_atlases: Dictionary = {}

static var _atlas: Image
static var _region_atlases: Dictionary = {}
static var _plot_tile: Image
static var _farm_ground: Dictionary = {}

static func install(world: Node2D, expansion: bool = false, season: int = 0) -> bool:
	var masks := map_tiles(world, expansion)
	var shore: PackedVector2Array = world.water_polygon
	var region: String = world.region
	var meadow := expansion and region == "farm"
	var farm_key := [world.bounds, season, masks] if meadow else []
	var texture: Texture2D
	var strips: Array[Dictionary]
	if meadow and _farm_ground.get("key") == farm_key:
		texture = _farm_ground.texture
		strips = _farm_ground.strips
	else:
		var raster := _farm_raster(world.bounds, masks, season) if meadow else null
		if raster != null:
			texture = raster.ground
			strips = _bake_border_strips(world, season, masks, raster.border_tiles)
			_farm_ground = {"key":farm_key, "texture":texture, "strips":strips}
		else:
			var ground := _bake_tiles(world, expansion, season, masks)
			if ground == null:
				push_error("Fatia E2: não foi possível montar o terreno de %s com o atlas Wang." % region)
				return false
			texture = ImageTexture.create_from_image(ground)
			strips = _bake_border_strips(world, season, masks)
	var boardwalk: Array[PackedVector2Array] = []
	var boards: Array[Dictionary] = []
	if region == "marsh":
		for surface: Dictionary in world.surface_meshes:
			if surface.material == "boardwalk":
				boardwalk.append(surface.points)
		for path: Dictionary in world.layout.paths:
			if path.material == "boardwalk":
				boards.append_array(_boardwalk_planks(path))
		if expansion:
			var entrance: Dictionary = world.layout.paths[0]
			var start: Vector2 = entrance.points[0]
			var rim := Vector2(0, entrance.width * 0.5)
			var outer := start - Vector2(BORDER_DEPTH, 0)
			boardwalk.append(PackedVector2Array([outer - rim, start - rim, start + rim, outer + rim]))
			boards.append_array(_boardwalk_planks(Layouts.route([outer, start + Vector2.RIGHT],
				entrance.width, "boardwalk")))
	return world.set_visual_terrain(
		func(canvas: Node2D) -> void:
			_draw_visual_border(canvas, strips, Vector2(texture.get_size()))
			canvas.draw_texture(texture, Vector2.ZERO)
			for deck: PackedVector2Array in boardwalk:
				canvas.draw_colored_polygon(deck, Color("735c43"))
			for board: Dictionary in boards:
				canvas.draw_colored_polygon(board.face, board.shade)
				canvas.draw_line(board.rim[0], board.rim[1], Color("b49a70"), 1)
			if not shore.is_empty():
				canvas._draw_water(),
		func(point: Vector2) -> bool:
			return not shore.is_empty() and Geometry2D.is_point_in_polygon(point, shore)
	)

static func _farm_raster(size: Vector2, masks: PackedByteArray, season: int) -> FarmRaster:
	var name: String = FARM_RASTERS[clampi(season, 0, FARM_RASTERS.size() - 1)]
	var path := FARM_RASTER_PATH + name + ".res"
	var raster := ResourceLoader.load(path, "Resource", ResourceLoader.CACHE_MODE_IGNORE) as FarmRaster
	if raster == null or raster.ground == null or raster.ground.get_size() != size \
			or raster.border_tiles == null or raster.border_tiles.get_size() != Vector2i(128, 128) \
			or raster.corners != masks:
		push_warning("Terreno de fazenda fora de sincronia. Refaça o raster com tools/bake_farm_meadow.gd.")
		return null
	return raster

static func _bake_border_strips(world: Node2D, season: int, masks: PackedByteArray,
		painted_border: Image = null) -> Array[Dictionary]:
	var dimensions := Vector2i(world.bounds) / Grid.SIZE
	var rectangles := Wang.tile_rects(PATH_ATLAS)
	var variants: Array[Image] = []
	if painted_border == null:
		variants = _seasonal_atlases_for(world.region, season)
	else:
		variants.append(painted_border)
	var strips: Array[Dictionary] = []
	for x: int in [-1, 0, 1]:
		for y: int in [-1, 0, 1]:
			if x == 0 and y == 0:
				continue
			var origin := Vector2i(-2 if x < 0 else dimensions.x if x > 0 else 0,
				-2 if y < 0 else dimensions.y if y > 0 else 0)
			var extent := Vector2i(dimensions.x if x == 0 else 2, dimensions.y if y == 0 else 2)
			var pixels := extent * Grid.SIZE
			var image := Image.create_empty(pixels.x, pixels.y, false, Image.FORMAT_RGBA8)
			for row in extent.y:
				for column in extent.x:
					var tile := origin + Vector2i(column, row)
					var nearest := tile.clamp(Vector2i.ZERO, dimensions - Vector2i.ONE)
					var mask := int(masks[nearest.y * dimensions.x + nearest.x])
					# Project only the boundary's Wang corners outwards. Trails
					# continue their width without reflecting any inland feature.
					if x != 0:
						mask = ((mask >> int(x > 0)) & 5) * 3
					if y != 0:
						mask = ((mask >> (2 * int(y > 0))) & 3) * 5
					var phase := (posmod(tile.x, 2) + posmod(tile.y, 2) * 2) % variants.size()
					image.blit_rect(variants[phase], Rect2i(rectangles[mask]), Vector2i(column, row) * Grid.SIZE)
			strips.append({"side": Vector2i(x, y), "texture": ImageTexture.create_from_image(image)})
	return strips

static func _draw_visual_border(canvas: Node2D, strips: Array[Dictionary], size: Vector2) -> void:
	var period := float(Grid.SIZE * 2)
	var margin := (canvas.get_viewport_rect().size / period).ceil() * period
	for strip: Dictionary in strips:
		var side: Vector2i = strip.side
		var origin := Vector2(-margin.x if side.x < 0 else size.x if side.x > 0 else 0.0,
			-margin.y if side.y < 0 else size.y if side.y > 0 else 0.0)
		var extent := Vector2(size.x if side.x == 0 else margin.x,
			size.y if side.y == 0 else margin.y)
		canvas.draw_texture_rect(strip.texture, Rect2(origin, extent), true)

static func bake(world: Node2D, expansion: bool = false, season: int = 0) -> Image:
	var masks := map_tiles(world, expansion)
	if expansion and world.region == "farm":
		var raster := _farm_raster(world.bounds, masks, season)
		if raster != null:
			return raster.ground.get_image()
	return _bake_tiles(world, expansion, season, masks)

static func _bake_tiles(world: Node2D, expansion: bool, season: int, tiles: PackedByteArray) -> Image:
	if world.region not in REGIONS and not (expansion and world.region in EXPANSION_REGIONS):
		return null
	var size := Vector2i(world.bounds)
	var rectangles := Wang.tile_rects(PATH_ATLAS)
	if tiles.is_empty() or rectangles.size() != 16:
		return null
	if _atlas == null:
		var source := Catalog.texture(PATH_ATLAS)
		if source == null:
			return null
		_atlas = source.get_image()
		_atlas.convert(Image.FORMAT_RGBA8)
	var columns := size.x / Grid.SIZE
	var rows := size.y / Grid.SIZE
	var region: String = world.region
	var variants := _seasonal_atlases_for(region, season)
	var show_legacy_plots := region == "farm" and not expansion
	if show_legacy_plots and _plot_tile == null:
		_plot_tile = _farm_plot_tile()

	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in rows:
		for x in columns:
			var cell := Vector2i(x, y)
			var origin := cell * Grid.SIZE
			if show_legacy_plots and FARM_PLOTS.has_point(cell):
				image.blit_rect(_plot_tile, Rect2i(Vector2i.ZERO, Vector2i(Grid.SIZE, Grid.SIZE)), origin)
				continue
			var phase := ((x % 2) + (y % 2) * 2) % variants.size()
			var atlas: Image = variants[phase]
			var rect: Rect2 = rectangles[tiles[y * columns + x]]
			image.blit_rect(atlas, Rect2i(rect), origin)
	if expansion and region == "forest":
		Woods.apply_fork_floor(image, season)
	return image

static func map_tiles(world: Node2D, expansion: bool = false) -> PackedByteArray:
	var extent := Vector2i(world.bounds)
	if Vector2(extent) != world.bounds or extent.x <= 0 or extent.y <= 0 \
		or extent.x % Grid.SIZE != 0 or extent.y % Grid.SIZE != 0:
		return PackedByteArray()
	var columns := extent.x / Grid.SIZE
	var rows := extent.y / Grid.SIZE
	var stride := columns + 1
	var surfaces: Array[PackedVector2Array] = []
	for surface: Dictionary in world.surface_meshes:
		if world.region not in ["forest", "marsh", "grove"] or surface.material != "clearing":
			surfaces.append(surface.points)
	var approach: Array = []
	match world.region:
		"farm":
			if not expansion:
				approach = FARM_CROP_APPROACH
			surfaces.append(PackedVector2Array(FARM_HOUSE_YARD))
		"town":
			approach = PLAZA_DOOR_APPROACH
			surfaces.append(PackedVector2Array(CELIA_KITCHEN_YARD))
		"stone": approach = QUARRY_SHED_APPROACH
	if not approach.is_empty():
		surfaces.append_array(Geometry2D.offset_polyline(
			PackedVector2Array(approach), 26.0, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND
		))

	var corners := PackedByteArray()
	corners.resize(stride * (rows + 1))
	for y in rows + 1:
		for x in columns + 1:
			var point := Vector2(x, y) * Grid.SIZE
			var grass := true
			for polygon: PackedVector2Array in surfaces:
				if Geometry2D.is_point_in_polygon(point, polygon):
					grass = false
					break
			corners[y * stride + x] = int(grass)

	var tiles := PackedByteArray()
	tiles.resize(columns * rows)
	for y in rows:
		for x in columns:
			var index := y * stride + x
			tiles[y * columns + x] = corners[index] | (corners[index + 1] << 1) | (corners[index + stride] << 2) | (corners[index + stride + 1] << 3)
	return tiles

static func _atlases_for(region: String) -> Array[Image]:
	if _region_atlases.has(region):
		return _region_atlases[region]
	var result: Array[Image] = []
	match region:
		"town":
			result = _paving_variants(_atlas, STONE_MORTAR, PLAZA_FACE)
		"stone":
			result = _paving_variants(_local_palette(_atlas, Color("939588"), 0.50), Color("646b60"), QUARRY_FACE)
		"forest":
			result = [_local_palette(_atlas, Color("3a5f42"), 0.32)]
		"marsh":
			result = [_local_palette(_atlas, Color("50745c"), 0.30)]
		"grove":
			result = [_local_palette(_atlas, Color("80905a"), 0.35)]
		"lake":
			result = [_local_palette(_atlas, Color("7d935f"), 0.43)]
		_:
			result = [_atlas]
	_region_atlases[region] = result
	return result

static func _seasonal_atlases_for(region: String, season: int) -> Array[Image]:
	var base := _atlases_for(region)
	if season <= 0 or season >= SEASONAL_GRASS_SHIFTS.size():
		return base
	var key := "%s:%d" % [region, season]
	if _seasonal_atlases.has(key):
		return _seasonal_atlases[key]
	var shift: Vector3 = SEASONAL_GRASS_SHIFTS[season] / 255.0
	var result: Array[Image] = []
	for variant: Image in base:
		var image: Image = variant.duplicate()
		for y in image.get_height():
			for x in image.get_width():
				if _atlas.get_pixel(x, y) == ATLAS_EARTH:
					continue
				var shade := variant.get_pixel(x, y)
				image.set_pixel(x, y, Color(
					clampf(shade.r + shift.x, 0.0, 1.0),
					clampf(shade.g + shift.y, 0.0, 1.0),
					clampf(shade.b + shift.z, 0.0, 1.0), shade.a))
		result.append(image)
	_seasonal_atlases[key] = result
	return result

static func _local_palette(source: Image, foliage: Color, weight: float) -> Image:
	var atlas: Image = source.duplicate()
	for y in source.get_height():
		for x in source.get_width():
			var shade := source.get_pixel(x, y)
			if shade != ATLAS_EARTH and shade.g > shade.r * 0.90:
				atlas.set_pixel(x, y, shade.lerp(foliage, weight))
	return atlas

static func _paving_variants(source: Image, mortar: Color, faces: Array) -> Array[Image]:
	# Staggered pavers repeat across world cell edges. Only the signed atlas's
	# earth pixels take the stone pattern, preserving its grass edges exactly.
	var paving := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	paving.fill(mortar)
	for row in 8:
		for column in 4:
			var face: Color = faces[(row * 3 + column + row * column) % faces.size()]
			var left := column * 16 - (row % 2) * 8
			for y in range(1, 8):
				for x in range(1, 16):
					if (y == 1 and x == 1) or (y == 7 and x == 15):
						continue
					var color := face
					if x == 1 or y == 1:
						color = face.lightened(0.06)
					elif y == 7:
						color = face.darkened(0.08)
					paving.set_pixel(posmod(left + x, 64), row * 8 + y, color)

	var images: Array[Image] = []
	for phase in 4:
		var image: Image = source.duplicate()
		for y in source.get_height():
			for x in source.get_width():
				if source.get_pixel(x, y) == ATLAS_EARTH:
					var px := x % Grid.SIZE + (phase % 2) * Grid.SIZE
					var py := y % Grid.SIZE + (phase >> 1) * Grid.SIZE
					image.set_pixel(x, y, paving.get_pixel(px, py))
		images.append(image)
	return images

static func _boardwalk_planks(path: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var points: PackedVector2Array = path.points
	for segment in range(1, points.size()):
		var start := points[segment - 1]
		var end := points[segment]
		var heading := start.direction_to(end)
		var span := heading.orthogonal() * (float(path.width) / 2.0 - 3.0)
		var edge := heading * 3.5
		for step in range(5, floori(start.distance_to(end)) - 3, 8):
			var center := start + heading * step
			var corners := PackedVector2Array([
				(center - edge - span).round(), (center - edge + span).round(),
				(center + edge + span).round(), (center + edge - span).round(),
			])
			result.append({
				"face": corners, "shade": PLANK_FACE[(step / 8 + segment) % PLANK_FACE.size()],
				"rim": PackedVector2Array([corners[0], corners[1]]),
			})
	return result

static func _farm_plot_tile() -> Image:
	# These are the 48 plantable cells. Live tilled and watered states remain
	# Main's existing gameplay overlay on the same grid.
	var tile := Image.create_empty(Grid.SIZE, Grid.SIZE, false, Image.FORMAT_RGBA8)
	tile.fill(Color("876a48"))
	tile.fill_rect(Rect2i(1, 1, 30, 30), Color("9c7b51"))
	for patch: Rect2i in [Rect2i(5, 8, 5, 1), Rect2i(16, 6, 7, 1),
		Rect2i(20, 18, 7, 1), Rect2i(4, 24, 8, 1), Rect2i(17, 26, 3, 1)]:
		tile.fill_rect(patch, Color("94734c"))
	return tile
