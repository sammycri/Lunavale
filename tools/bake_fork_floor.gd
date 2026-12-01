extends SceneTree
## Rebuilds the four authored raster patches from the campaign path layout and palette.
const Woods := preload("res://scripts/e3_whispering_woods.gd")
const Terrain := preload("res://scripts/vertical_slice_terrain.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const FORK_FLOOR := Woods.FORK_FLOOR
const FLOOR_SAMPLE := 2
const FLOOR_TRANSITION := Woods.FLOOR_TRANSITION
const NAMES := ["primavera", "verao", "outono", "inverno"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_FIG_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	var output := OS.get_environment("LUNAVALE_E7_FIG_BAKE_ASSETS")
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or output.is_empty():
		push_error("Informe o perfil isolado e a pasta de saída das texturas.")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://bake_fig_%d" % OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_region("forest", Woods.FORK, false)
	var rectangles := Terrain.Wang.tile_rects(Terrain.PATH_ATLAS)
	var success := true
	for season in NAMES.size():
		var patch := _bake_fork_floor(scene.world.layout.paths, Terrain._seasonal_atlases_for("forest", season),
			Rect2i(rectangles[0]).position, Rect2i(rectangles[15]).position)
		var hash_bytes := HashingContext.new()
		hash_bytes.start(HashingContext.HASH_SHA256)
		hash_bytes.update(Terrain.bake(scene.world, true, season).get_data())
		print("TERRAIN ", NAMES[season], " ", hash_bytes.finish().hex_encode())
		var result := patch.save_png(output.path_join("figueira-" + NAMES[season] + ".png"))
		if result != OK:
			push_error("Não foi possível salvar a textura de %s." % NAMES[season])
			success = false
	var teardown := await Shutdown.shutdown(self, scene)
	if success and teardown.released:
		print("PASS: quatro texturas sazonais da clareira.")
	quit(0 if success and teardown.released else 1)

static func _bake_fork_floor(paths: Array, variants: Array[Image], earth_origin: Vector2i, grass_origin: Vector2i) -> Image:
	var size := FORK_FLOOR.size / FLOOR_SAMPLE
	var distances := _fork_path_distances(paths, size)
	var period := Grid.SIZE * 2 / FLOOR_SAMPLE
	var dirt_palette := PackedColorArray()
	var grass_palette := PackedColorArray()
	for y in period:
		for x in period:
			var at := Vector2i(x, y) * FLOOR_SAMPLE
			var local := Vector2i(at.x % Grid.SIZE, at.y % Grid.SIZE)
			var phase := ((at.x / Grid.SIZE) + (at.y / Grid.SIZE) * 2) % variants.size()
			var atlas := variants[phase]
			dirt_palette.append(Color("9e7b51").lerp(atlas.get_pixelv(earth_origin + local), 0.42))
			grass_palette.append(atlas.get_pixelv(grass_origin + local))
	var palette_start := FORK_FLOOR.position / FLOOR_SAMPLE
	var patch := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		var offset := ((palette_start.y + y) % period) * period
		var y_distance := mini(y, size.y - 1 - y)
		for x in size.x:
			var index := offset + (palette_start.x + x) % period
			var color := grass_palette[index]
			var distance := distances[y * size.x + x]
			if distance < 13.0:
				var edge := distance + 3.0 * sin(x * 0.17 + y * 0.08) + 2.0 * sin(y * 0.21 - x * 0.27)
				color = dirt_palette[index].lerp(color, smoothstep(-4.0, 8.0, edge))
				var grain := posmod(x * 139 ^ y * 233 ^ x * y * 13, 71)
				if edge < 5.0 and grain < (8 if edge > -9.0 else 3):
					color = color.lightened(0.07) if grain % 2 == 0 else color.darkened(0.08)
			var edge_distance := mini(y_distance, mini(x, size.x - 1 - x))
			color.a = smoothstep(0.0, float(FLOOR_TRANSITION / FLOOR_SAMPLE), float(edge_distance))
			patch.set_pixel(x, y, color)
	return patch

static func _fork_path_distances(paths: Array, size: Vector2i) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	result.resize(size.x * size.y)
	result.fill(128.0)
	var patch_origin := Vector2(FORK_FLOOR.position)
	for path: Dictionary in paths:
		var points: PackedVector2Array = path.points
		var radius := float(path.width) * 0.5
		for i in range(1, points.size()):
			var start := points[i - 1]
			var end := points[i]
			var box := Rect2(start, Vector2.ZERO).expand(end).grow(radius + 13.0)
			var first := Vector2i(((box.position - patch_origin) / FLOOR_SAMPLE).floor()).clamp(Vector2i.ZERO, size)
			var last := Vector2i(((box.end - patch_origin) / FLOOR_SAMPLE).ceil()).clamp(Vector2i.ZERO, size)
			for y in range(first.y, last.y):
				for x in range(first.x, last.x):
					var point := patch_origin + Vector2(x, y) * FLOOR_SAMPLE
					var nearest := Geometry2D.get_closest_point_to_segment(point, start, end)
					var index := y * size.x + x
					result[index] = minf(result[index], point.distance_to(nearest) - radius)
	return result
