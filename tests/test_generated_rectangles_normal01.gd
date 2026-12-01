extends "res://tests/test_copper_large_main_flow.gd"
## Both real V2 copper rectangles in the normal Main. The stone artwork is
## compiled independently as a read-only profile probe, with no placed stone.
const MAIN_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const SHAPES := [Vector2i(2, 1), Vector2i(1, 2)]
const REQUESTED := [Vector2i.ONE, Vector2i(2, 1), Vector2i(1, 2)]
const RECT_CAPABILITIES := ["copper/1x1", "copper/2x1", "copper/1x2"]
const WIDE := "res://assets/art/tile_resources_v1/large_family01/stone_2x1/take01/variant_pending01.json"
const DEEP := "res://assets/art/tile_resources_v1/large_family01/stone_1x2/take02/variant_pending02.json"
const SIGNED := {
	"res://scripts/main.gd": MAIN_SHA,
	WIDE: "cbd2708d03b32ffb250fef38da0e46c5531d01348765808b81913eecfc03aa28",
	DEEP: "926f6b40fca957e50cbedc2b2892d5bee106f54020e70e07c87ddb82f47e983b",
	"res://assets/art/action_v6/mining_publication.json": "e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b",
}
var original_game: Dictionary = {}
var current_shape := Vector2i.ZERO
var geometry_witness: Array[Dictionary] = []
var approaches: Array[Dictionary] = []
var coverage: Array[Dictionary] = []
var sources_initial: Dictionary = {}
var original_state_restored := false

func _run() -> void:
	var token := "%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	for argument: String in OS.get_cmdline_user_args():
		if not output_root.is_empty() or not argument.begins_with("--evidence-root="):
			push_error("Only --evidence-root is supported by this headless rectangle witness")
			quit(2)
			return
		output_root = argument.trim_prefix("--evidence-root=")
	if output_root.is_empty() or not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	sources_initial = _hashes()
	for path: String in SIGNED:
		if not _check(sources_initial.get(path, "") == SIGNED[path], "Exact candidate source: " + path):
			await _finish_rectangles()
			return
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "Exclusive private save fixture"):
		await _finish_rectangles()
		return
	original_game = game.pack().duplicate(true)
	owned_root = "user://generated_rectangles_" + token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root) == OK, "Fresh private save directory"):
		await _finish_rectangles()
		return
	game.save_override = owned_root + "/state.json"
	owns_override = true
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	driver = Driver.new(main, 1.0 / 60.0)
	if main.music != null: main.music.set_volume(0)
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		await _finish_rectangles()
		return
	var mining: Dictionary = main.mining_family_production_snapshot()
	if not _check(mining.get("enabled", false) and mining.get("valid", false) and mining.get("profile_sha256") == PUBLISHED_SHA and main.mining_family_review_snapshot().is_empty(), "Normal Main selects the published pickaxe family"):
		await _finish_rectangles()
		return
	if not _compile_stone_profiles():
		await _finish_rectangles()
		return
	for shape: Vector2i in SHAPES:
		current_shape = shape
		if shape != SHAPES[0]:
			# Fresh scenario boundary so the second shape starts with an untouched generated roster.
			game.new_game()
		if not _enter_generated_floor(): break
		if not await _probe_shape(): break
	await _finish_rectangles()

func _compile_stone_profiles() -> bool:
	var definitions: Array = []
	for path: String in [WIDE, DEEP]:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _check(parsed is Dictionary and parsed.kind == "stone" and parsed.fixture == false and parsed.review_status == "pending", "Actual pending stone source remains independent from copper roster"):
			return false
		definitions.append(parsed)
	var compiled: Dictionary = main.configure_tile_resource_review(definitions)
	if not _check(compiled.get("valid", false), "Exact native stone rectangles compile in normal Main"):
		return false
	for definition: Dictionary in definitions:
		var dimensions := Vector2i(int(definition.tile_size[0]), int(definition.tile_size[1]))
		var reservation := Rect2i(Vector2i(6, 6), dimensions)
		var center := Vector2(reservation.position) * Grid.SIZE + Vector2(dimensions) * (Grid.SIZE * 0.5)
		var probe := {"id":"study:geometry_only", "kind":"stone", "tile_origin":reservation.position, "tile_size":dimensions, "hp":2, "pos":center}
		var pose: Dictionary = main.tile_resource_pose(probe)
		_check(pose.get("valid", false) and not pose.get("fixture", true) and pose.get("source") == definition.path and pose.get("source_sha256") == definition.source_sha256, "The independent shape resolves its original source and registration")
		_check(pose.get("reservation_world") == Rect2(Vector2(reservation.position) * Grid.SIZE, Vector2(dimensions) * Grid.SIZE), "Registered stone keeps the exact two-cell reservation")
		geometry_witness.append({"shape":[dimensions.x, dimensions.y], "source":definition.path, "source_sha256":definition.source_sha256, "pose":pose})
	return failures.is_empty()

func _enter_generated_floor() -> bool:
	var selected: Dictionary = game.select_dungeon_generation(2, RECT_CAPABILITIES, REQUESTED, false)
	if not _check(selected.get("valid", false), "Private V2 opts in to both rectangular copper sizes"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, RECT_CAPABILITIES, REQUESTED)
	if not _check(canonical.get("valid", false), "Independent canonical generated layout is available"):
		return false
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	driver.nav_key = ""
	return _check(_in_floor() and main.world.data == canonical.data and main.hero == Grid.center(canonical.data.spawn)
		and main.enemies.size() == canonical.data.enemies.size() and main.world.resources.size() == canonical.data.ores.size() + canonical.data.chests.size(),
		"Normal Main consumes the complete real generated roster, terrain and spawn")

func _shape_name() -> String:
	return "%dx%d" % [current_shape.x, current_shape.y]

func _directional_access(area: Rect2i, id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var start := Grid.cell_at(main.hero)
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			var cell := Vector2i(x, y)
			for step: Vector2i in Grid.CELL_STEPS:
				var outside := cell - step
				if area.has_point(outside) or not main.world.navigation.is_in_boundsv(outside) or not main.world.walkable(Grid.center(outside)):
					continue
				if not main.world.has_line_of_sight(Grid.center(outside), Grid.center(cell), id):
					continue
				var path: PackedVector2Array = main.world.navigation.get_point_path(start, outside)
				if path.is_empty(): continue
				result.append({"cell":cell, "outside":outside, "step":step, "direction":main.actor_direction(Vector2(step)), "distance":path.size()})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.distance) < int(b.distance))
	return result

func _approach_generated(choice: Dictionary, id: String) -> bool:
	var started: int = driver.event_count
	if not _check(await driver.walk_to(Grid.center(choice.outside), 2.2), "Native walk reaches generated stance: " + str(choice)):
		return false
	if not _check(_in_floor() and not main.ui.modal and Grid.cell_at(main.hero) == choice.outside, "Real feet are outside the generated target"):
		return false
	var heading: Vector2 = Vector2(choice.step).normalized()
	driver.steer(heading)
	driver.step()
	driver.release_all()
	driver.step()
	var intent: Dictionary = main.work_intent("pickaxe")
	var found: Dictionary = Grid.resource_at(main.world.resources, choice.cell, game.removed)
	var actual_direction: String = main.actor_direction(main.facing)
	var preview: Dictionary = main.mining_preview(intent)
	var accepted := _check(intent.get("cell") == choice.cell and actual_direction == choice.direction
		and found.get("status") == "found" and str(found.resource.id) == id and preview.get("resource_id") == id,
		"Facing, whole occupied cell and actual unblocked mining preview acquired by input")
	approaches.append({"shape":_shape_name(), "id":id, "direction":choice.direction, "from_cell":str(choice.outside), "selected_cell":str(choice.cell),
		"actual_intent":intent, "mining_preview_id":preview.get("resource_id"), "actual_feet":[main.hero.x, main.hero.y], "input_events":driver.event_count - started, "passed":accepted})
	return accepted

func _probe_shape() -> bool:
	var ranked: Array[Dictionary] = []
	var accessible: Dictionary = {}
	for item: Dictionary in main.world.resources:
		var reservation := Grid.footprint(item)
		if item.kind != "copper" or reservation.size != current_shape: continue
		var routes := _directional_access(reservation, str(item.id))
		var views: Dictionary = {}
		for option: Dictionary in routes:
			views[option.direction] = true
			if not accessible.has(option.direction) or int(option.distance) < int(accessible[option.direction].distance):
				accessible[option.direction] = option.merged({"id":str(item.id)})
		if not routes.is_empty(): ranked.append({"id":str(item.id), "origin":reservation.position, "routes":routes, "views":views, "distance":routes[0].distance})
	if not _check(not ranked.is_empty(), "Actual generated rectangular ore has physically accessible approaches for " + _shape_name()):
		return false
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.views.size() > b.views.size() if a.views.size() != b.views.size() else int(a.distance) < int(b.distance))
	var chosen: Dictionary = ranked[0]
	ore_id = chosen.id
	ore_origin = chosen.origin
	neighbors_before = _neighbors()
	var expected: Array = accessible.keys()
	expected.sort()
	var tested: Dictionary = {}
	var chosen_views: Dictionary = chosen.views
	for option: Dictionary in chosen.routes:
		if not await _approach_generated(option, ore_id): return false
		tested[option.direction] = true
	for name: String in expected:
		if tested.has(name): continue
		if not await _approach_generated(accessible[name], accessible[name].id): return false
		tested[name] = true
	var unreachable: Array[String] = []
	for step: Vector2i in Grid.CELL_STEPS:
		var name: String = main.actor_direction(Vector2(step))
		if not tested.has(name): unreachable.append(name)
	coverage.append({"shape":_shape_name(), "ore_id":ore_id, "ore_origin":str(ore_origin), "generated_candidates":ranked.size(),
		"chosen_perimeter_accesses":chosen.routes.size(), "chosen_views":chosen_views.keys(), "accessible_views":expected,
		"input_verified_views":tested.keys(), "no_navigable_stance_in_generated_roster":unreachable,
		"layout_digest":Dispatch.layout_digest(2, main.world.data)})
	if not _check(_footprint_count(ore_id) == 2 and game.get_resource_hp(ore_id, 2) == 2, "Both occupied cells share one generated ID and HP2"):
		return false
	for cell: Vector2i in _cells():
		if not _check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)), "Both occupied cells block navigation and body collision"):
			return false
	var index := 0
	for cell: Vector2i in _cells():
		var candidates := _directional_access(Rect2i(ore_origin, current_shape), ore_id).filter(func(row: Dictionary) -> bool: return row.cell == cell)
		if not _check(not candidates.is_empty(), "Each cell has a live reachable strike stance"):
			return false
		if not await _approach_generated(candidates[0], ore_id) or not await _strike(cell, 2 - index, 1 - index, index, index * 8):
			return false
		index += 1
	if not _check(_neighbors() == neighbors_before and main.world.data == canonical.data and _footprint_count(ore_id) == 0,
		"Depletion preserves the full canonical layout and every unrelated generated resource"):
		return false
	for cell: Vector2i in _cells():
		if not _check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)) and await driver.walk_to(Grid.center(cell), 2.2),
			"Depleted rectangle releases each cell for real movement"):
			return false
	return true

func _cells() -> Array[Vector2i]:
	return [ore_origin, ore_origin + (Vector2i.RIGHT if current_shape.x == 2 else Vector2i.DOWN)]

func _hashes() -> Dictionary:
	var pins: Dictionary = super._hashes()
	for path: String in [WIDE, DEEP, "res://scripts/dungeon_landmarks.gd", get_script().resource_path]:
		pins[path] = FileAccess.get_sha256(path)
	for definition: String in [WIDE, DEEP]:
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(definition))
		if raw is Dictionary and raw.get("path") is String:
			pins[raw.path] = FileAccess.get_sha256(raw.path)
	return pins

func _finish_rectangles() -> void:
	await _destroy_main()
	if owns_override:
		game.save_override = ""
		original_state_restored = _check(game.unpack(original_game), "Restore original in-memory state")
		for name: String in DirAccess.get_files_at(owned_root):
			_check(DirAccess.remove_absolute(owned_root + "/" + name) == OK, "Remove only the owned fixture save")
		_check(DirAccess.remove_absolute(owned_root) == OK, "Remove owned fixture directory")
	var final_pins := _hashes()
	_check(final_pins == sources_initial, "All source files remain byte-identical")
	_check(coverage.size() == 2 and strike_rows.size() == 4, "Both generated sizes and four real strikes completed")
	var report := {"schema":"lv_generated_rectangles_normal01", "passed":failures.is_empty(), "failures":failures, "checks":checks,
		"coverage":coverage, "approaches":approaches, "strikes":strike_rows, "native_stone_geometry_probes":geometry_witness,
		"inputs":driver_sessions, "teardowns":teardown_rows, "sources_before":sources_initial, "sources_after":final_pins,
		"private_progress_restored":original_state_restored, "production_changed":false, "visual_acceptance":false,
		"scope":"Normal Main, isolated title/prologue, controlled entrance at canonical V2 spawn. Real input in generated copper footprints, all physically navigable directions observed. Stone source probes compile pending art only; no generated stone or authored copper rectangle is claimed. Live enemies remain active."}
	var output := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if output == null:
		quit(2)
		return
	output.store_string(JSON.stringify(report, "\t", true, true))
	output.close()
	print("GENERATED RECTANGLES | checks=", checks, " | approaches=", approaches.size(), " | strikes=", strike_rows.size(), " | failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
