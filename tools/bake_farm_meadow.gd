extends SceneTree
## Rebuilds the expanded farm's static terrain resources. Run from the project
## with --headless --script res://tools/bake_farm_meadow.gd in a private profile.

const Terrain := preload("res://scripts/vertical_slice_terrain.gd")
const Pack := preload("res://scripts/e7_farm_raster.gd")
const Output := "res://assets/art/e7_meadow"
const SEASONS := ["primavera", "verao", "outono", "inverno"]
const Grid := preload("res://scripts/world_grid.gd")
const SOURCE_EARTH := Color("9d7346")
const TRACK_RIM := Color("887a53")
const TRACK_FEATHER := 5
const CARDINAL := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const GRASS := [Color("73804f"), Color("69794d"), Color("6e7d4e"),
	Color("78834f"), Color("7d8651"), Color("828850")]
const SOIL := [Color("9b7951"), Color("93724d"), Color("a58458"), Color("aa895d")]
const SEASON_SHIFT := [Vector3.ZERO, Vector3(12, 8, -3), Vector3(23, -10, 5), Vector3(43, 52, 62)]
const TUFTS := [
	[".....+...", "..+..*...", "...*.*.+.", "....**.*.", "...**+**.", "..--**--."],
	["......+..", ".+...+*..", "..*...*..", "...*.*...", "..*+**..+", "....**.*.", "..--**--."],
	["....+....", "....*..+.", "..+.*..*.", "...***+..", "..--**--."],
	[".....o...", "....+o...", "..+..*...", "..**.*.+.", "....**.*.", "...--**-."],
]

static var _path_inks: Dictionary = {}

func _initialize() -> void:
	_generate.call_deferred()

func _generate() -> void:
	var dir := OS.get_environment("LUNAVALE_FARM_BAKE_DEST")
	if dir.is_empty():
		dir = Output
	if DirAccess.make_dir_recursive_absolute(dir) != OK:
		push_error("Não foi possível criar a pasta de terreno " + dir)
		quit(1)
		return
	var world: Node = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	root.add_child(world)
	world.configure("farm")
	var masks := Terrain.map_tiles(world, true)
	var size := Vector2i(world.bounds)
	var atlas := (Terrain.Catalog.texture(Terrain.PATH_ATLAS) as Texture2D).get_image()
	atlas.convert(Image.FORMAT_RGBA8)
	var rectangles := Terrain.Wang.tile_rects(Terrain.PATH_ATLAS)
	world.free()
	for season: int in SEASONS.size():
		var pixels := bake(size, season, masks, atlas, rectangles)
		var texture := PortableCompressedTexture2D.new()
		texture.set_keep_compressed_buffer(true)
		texture.create_from_image(pixels, PortableCompressedTexture2D.COMPRESSION_MODE_LOSSLESS)
		var data := Pack.new()
		data.corners = masks
		data.ground = texture
		data.border_tiles = border_tiles(atlas, rectangles, season)
		var path := dir.path_join(SEASONS[season] + ".res")
		if ResourceSaver.save(data, path, ResourceSaver.FLAG_COMPRESS) != OK:
			push_error("Não foi possível salvar " + path)
			quit(1)
			return
		print(JSON.stringify({"season":SEASONS[season], "ground_sha256":_sha256(pixels.get_data()),
			"border_sha256":_sha256(data.border_tiles.get_data()), "dimensions":[size.x,size.y],
			"stored_bytes":FileAccess.get_file_as_bytes(path).size()}))
	quit()

static func _sha256(bytes: PackedByteArray) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return hash.finish().hex_encode()

static func bake(size: Vector2i, season: int, masks: PackedByteArray, source: Image, rectangles: Dictionary) -> Image:
	var color: Array[Color] = []
	for shade: Color in GRASS:
		color.append(_season_tint(shade, season))
	var fields := FastNoiseLite.new()
	fields.seed = 2917
	fields.frequency = 0.010
	fields.fractal_octaves = 3
	var bitmap := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	# Two scales break up the pasture into close grass and exposed dry knolls.
	# The pigment eases to the border's grass colour along the playable rim.
	for y: int in range(0, size.y, 4):
		for x: int in range(0, size.x, 4):
			var value := _density(fields, Vector2(x, y))
			var band := clampi(floori((value + 0.57) * 5.0) + 1, 1, color.size() - 1)
			var edge := mini(mini(x, size.x - x - 4), mini(y, size.y - y - 4))
			var coverage := clampf(float(edge) / 72.0, 0.0, 1.0)
			bitmap.fill_rect(Rect2i(x, y, 4, 4), color[0].lerp(color[band], coverage))
	var paths := _path_ink(source, rectangles, season)
	var columns := size.x / Grid.SIZE
	for index: int in masks.size():
		if masks[index] != 15:
			var at := Vector2i(index % columns, index / columns) * Grid.SIZE
			bitmap.blend_rect(paths, Rect2i(rectangles[masks[index]]), at)
	_paint_tufts(bitmap, fields, masks, columns, season)
	return bitmap

static func border_tiles(source: Image, rectangles: Dictionary, season: int) -> Image:
	var ground := Image.create_empty(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
	ground.fill(_season_tint(GRASS[0], season))
	ground.blend_rect(_path_ink(source, rectangles, season), Rect2i(Vector2i.ZERO, source.get_size()), Vector2i.ZERO)
	return ground

static func _density(fields: FastNoiseLite, at: Vector2) -> float:
	return fields.get_noise_2dv(at) * 0.76 + fields.get_noise_2dv(at * 2.13 + Vector2(517, 189)) * 0.24

static func _paint_tufts(bitmap: Image, fields: FastNoiseLite, masks: PackedByteArray, columns: int, season: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 11893
	var size := bitmap.get_size()
	var leaves: Array[Color] = []
	for color: Color in [Color("566543"), Color("77894e"), Color("96a361"), Color("caba74")]:
		leaves.append(_season_tint(color, season))
	var stamps: Array[Image] = []
	for pixels: Array in TUFTS:
		var stamp := Image.create_empty(9, pixels.size(), false, Image.FORMAT_RGBA8)
		for y: int in pixels.size():
			var row: String = pixels[y]
			for x: int in row.length():
				var leaf := "-*+o".find(row[x])
				if leaf >= 0:
					stamp.set_pixel(x, y, leaves[leaf])
		stamps.append(stamp)
	for sample: int in range(size.x * size.y / 90):
		var at := Vector2i(random.randi_range(10, size.x - 20), random.randi_range(10, size.y - 20))
		var tile := at / Grid.SIZE
		if masks[tile.y * columns + tile.x] != 15:
			continue
		var field := _density(fields, Vector2(at))
		var care := 0.55 if Rect2i(506, 416, 700, 374).has_point(at) else 1.0
		var edge := mini(mini(at.x, size.x - at.x), mini(at.y, size.y - at.y))
		var probability := (0.012 + pow(clampf(field + 0.54, 0.0, 1.0), 2.5) * 0.23) * care
		if random.randf() > probability * clampf(float(edge) / 70.0, 0.0, 1.0):
			continue
		var stamp_index := random.randi_range(0, 2)
		if field > 0.07 and sample % 14 == 0:
			stamp_index = 3
		var image := stamps[stamp_index]
		# Leave the entire path boundary clean, including the corner of a stamp
		# that would otherwise spill from this cell onto a neighbouring tile.
		var far := (at + image.get_size() - Vector2i.ONE) / Grid.SIZE
		if masks[far.y * columns + far.x] == 15 and masks[tile.y * columns + far.x] == 15 \
				and masks[far.y * columns + tile.x] == 15:
			bitmap.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)

static func _path_ink(source: Image, rectangles: Dictionary, season: int) -> Image:
	if _path_inks.has(season):
		return _path_inks[season]
	var ink := Image.create_empty(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
	for corners: int in 15:
		var tile := Rect2i(rectangles[corners])
		var grass := _grass_mask(source, tile, corners)
		var bounds := Rect2i(Vector2i.ZERO, tile.size)
		for y: int in tile.size.y:
			for x: int in tile.size.x:
				var at := Vector2i(x, y)
				var earth := grass[y * tile.size.x + x] == 0
				var edge := _edge_distance(grass, bounds, at, int(earth))
				var grain := (x * 31 + y * 17 + (x * y + corners) % 23) % 53
				var shade := TRACK_RIM
				if earth:
					var pigment: Color = SOIL[1 + grain % 3] if grain < 4 else SOIL[0]
					var weight := clampf(float(edge - 1) / float(TRACK_FEATHER), 0.0, 1.0)
					shade = shade.lerp(pigment, weight)
					shade.a = lerpf(0.62 if grain < 34 else 0.48, 1.0, weight)
				elif edge < TRACK_FEATHER:
					shade.a = float(TRACK_FEATHER - edge) * (0.10 if grain < 37 else 0.068)
				else:
					continue
				if season == 3:
					shade = shade.lerp(Color(0.63, 0.62, 0.54, shade.a), 0.17)
				ink.set_pixelv(tile.position + at, shade)
	_path_inks[season] = ink
	return ink

static func _grass_mask(source: Image, tile: Rect2i, corners: int) -> PackedByteArray:
	var grass := PackedByteArray()
	grass.resize(tile.size.x * tile.size.y)
	var pending: Array[Vector2i] = []
	for i: int in 4:
		if (corners & (1 << i)) != 0:
			var corner := Vector2i(i % 2, i / 2) * (tile.size - Vector2i.ONE)
			pending.append(corner)
			grass[corner.y * tile.size.x + corner.x] = 1
	# Retain grass connected to a Wang corner. Source flecks inside the dirt
	# are pigment marks. Feathering those marks would draw a repeated lattice.
	var next := 0
	var bounds := Rect2i(Vector2i.ZERO, tile.size)
	while next < pending.size():
		var at := pending[next]
		next += 1
		for direction: Vector2i in CARDINAL:
			var point := at + direction
			if not bounds.has_point(point):
				continue
			var index := point.y * tile.size.x + point.x
			if grass[index] == 0 and source.get_pixelv(tile.position + point) != SOURCE_EARTH:
				grass[index] = 1
				pending.append(point)
	return grass

static func _edge_distance(grass: PackedByteArray, bounds: Rect2i, at: Vector2i, target: int) -> int:
	for distance: int in range(1, TRACK_FEATHER + 1):
		for direction: Vector2i in CARDINAL:
			var adjacent := at + direction * distance
			if bounds.has_point(adjacent) and grass[adjacent.y * bounds.size.x + adjacent.x] == target:
				return distance
	return TRACK_FEATHER + 1

static func _season_tint(color: Color, season: int) -> Color:
	var shift: Vector3 = SEASON_SHIFT[clampi(season, 0, SEASON_SHIFT.size() - 1)] / 255.0
	return Color(color.r + shift.x, color.g + shift.y, color.b + shift.z, color.a)

