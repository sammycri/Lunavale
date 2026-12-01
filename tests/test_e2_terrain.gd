extends SceneTree

const Terrain := preload("res://scripts/vertical_slice_terrain.gd")
const Grid := preload("res://scripts/world_grid.gd")
const FIELD_FACE := Color("9c7b51")
const FARM_WALK := Color("9d7346")

var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world: Node2D = load("res://scripts/world.gd").new()
	root.add_child(world)
	var art_out := OS.get_environment("LUNAVALE_E2_TERRAIN_EVIDENCE")
	for region: String in Terrain.REGIONS:
		world.configure(region)
		var start := Time.get_ticks_usec()
		var ground := Terrain.bake(world)
		var bake_ms := (Time.get_ticks_usec() - start) / 1000.0
		_check(ground != null, "%s bakes a terrain layer" % region)
		if ground == null:
			continue
		print("%s raster: %s; first bake: %.1f ms" % [region, ground.get_size(), bake_ms])
		_check(ground.get_size() == Vector2i(1600, 1088), "%s raster matches world bounds" % region)
		_check(ground.detect_alpha() == Image.ALPHA_NONE, "%s is opaque" % region)
		_check_transitions(world)
		_check_paths(region, ground)
		_check_terrain_contact(world)
		if not art_out.is_empty():
			_check(ground.save_png(art_out.path_join("%s.png" % region)) == OK, "%s raster saved" % region)
	world.configure("lake")
	_check(not world.visual_terrain_renderer.is_valid(), "Leaving the route clears the previous ground callback")
	_check(Terrain.bake(world) == null, "Lake remains outside the E2 route")
	world.free()
	for failure: String in failures:
		push_error(failure)
	print("%s: %d E2 ground checks" % ["PASS" if failures.is_empty() else "FAIL", checks])
	quit(0 if failures.is_empty() else 1)

func _check_seasons() -> void:
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	for region: String in Terrain.REGIONS + Terrain.EXPANSION_REGIONS:
		world.configure(region)
		var tiles := Terrain.map_tiles(world)
		var grass: Array[Vector2i] = []
		var path: Array[Vector2i] = []
		for index in tiles.size():
			var sample := Vector2i(index % 50, index / 50) * Grid.SIZE + Vector2i(16, 16)
			if region == "farm" and Terrain.FARM_PLOTS.has_point(Grid.cell_at(Vector2(sample))):
				continue
			if tiles[index] == 15 and grass.size() < 12:
				grass.append(sample)
			elif tiles[index] == 0 and path.size() < 12:
				path.append(sample)
		_check(grass.size() == 12 and path.size() == 12, "Seasonal palette samples present in " + region)
		var base := Terrain.bake(world, true, 0)
		for season in range(1, 4):
			var changed := Terrain.bake(world, true, season)
			_check(changed != null and changed.get_size() == base.get_size() and changed.detect_alpha() == Image.ALPHA_NONE,
				"Season %d preserves image bounds in %s" % [season, region])
			for pixel in grass:
				_check(changed.get_pixelv(pixel) != base.get_pixelv(pixel), "Season %d colors vegetation in %s at %s" % [season, region, pixel])
			for pixel in path:
				_check(changed.get_pixelv(pixel) == base.get_pixelv(pixel), "Season %d preserves pavement in %s at %s" % [season, region, pixel])
			if region == "farm":
				_check(changed.get_pixel(16 * Grid.SIZE + 16, 18 * Grid.SIZE + 16) == FIELD_FACE, "Seasonal palette preserves cultivated soil")
	world.free()

func _check_transitions(world: Node2D) -> void:
	var tiles := Terrain.map_tiles(world)
	_check(tiles.size() == 50 * 34, "%s maps the entire 50×34 cell field" % world.region)
	_check(tiles.count(15) > 500, "%s preserves grassy areas" % world.region)
	_check(tiles.count(0) > 10, "%s has paths with actual width" % world.region)
	_check(tiles.count(15) + tiles.count(0) < tiles.size(), "%s contains grass/path transitions" % world.region)
	for y in 34:
		for x in 50:
			var mask := tiles[y * 50 + x]
			if x < 49:
				var east := tiles[y * 50 + x + 1]
				_check(((mask >> 1) & 5) == (east & 5), "Shared vertices across the east edge")
			if y < 33:
				var south := tiles[(y + 1) * 50 + x]
				_check(((mask >> 2) & 3) == (south & 3), "Shared vertices across the south edge")

func _check_paths(region: String, ground: Image) -> void:
	if region == "farm":
		for p: Vector2i in [Vector2i(800,448), Vector2i(1599,544), Vector2i(680,492), Vector2i(656,575)]:
			_check(ground.get_pixelv(p) == FARM_WALK, "Farm route includes %s" % p)
		for y in range(18,24):
			for x in range(16,24):
				_check(ground.get_pixelv(Vector2i(Grid.center(Vector2i(x,y)))) == FIELD_FACE, "Centered plantable soil")
		for cell: Vector2i in [Vector2i(15,19),Vector2i(24,19),Vector2i(20,17),Vector2i(20,24)]:
			_check(ground.get_pixelv(Vector2i(Grid.center(cell))) != FIELD_FACE, "Crop field ends at cell borders")
	elif region == "town":
		for p: Vector2i in [Vector2i(384,416), Vector2i(800,352), Vector2i(800,386), Vector2i(0,544), Vector2i(786,625)]:
			var color := ground.get_pixelv(p)
			_check(color != FARM_WALK and color.r > 0.43 and color.r > color.g,
				"Paving reaches the route point %s (pixel %s)" % [p, color])
		_check(ground.get_pixel(15,16) == Color("6a6b41"), "Grass retains its original signed palette")

	elif region == "forest":
		for point: Vector2i in [Vector2i(800,320), Vector2i(1530,544)]:
			_check(ground.get_pixelv(point) == FARM_WALK, "Forest trail connects arch and east exit")
	elif region == "marsh":
		_check(ground.get_pixel(736, 443) == FARM_WALK, "A dry path reaches Rony's clearing")
	elif region == "stone":
		_check(ground.get_pixel(1184, 320).b > 0.25, "Quarry paving reaches the rails")

func _check_terrain_contact(world: Node2D) -> void:
	var walkable := PackedByteArray()
	var water := PackedByteArray()
	for y in range(32, 1088, 32):
		for x in range(32, 1600, 32):
			var point := Vector2(x, y)
			walkable.append(int(world.walkable(point)))
			water.append(int(world.touches_water(point)))
	_check(Terrain.install(world), "Preview accepts the installed terrain for " + str(world.region))
	_check(world.visual_terrain_renderer.is_valid() and world.visual_terrain_water.is_valid(), "World owns live terrain callbacks")
	var index := 0
	for y in range(32, 1088, 32):
		for x in range(32, 1600, 32):
			var point := Vector2(x, y)
			_check(int(world.touches_water(point)) == water[index] and int(world.walkable(point)) == walkable[index],
				"Terrain art preserves the shoreline and movement at " + str(point))
			index += 1

func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures.append(label)
