extends "res://tests/test_mining_scan_published_four01.gd"
## Input-only holdout of the East bands. Includes the formerly unseen top row.
const EAST_HOLDOUT_MAIN := "res://tests/review_main_head_cell_east_lanes01.gd"
const HOLDOUT_POSES := {"critical": [-5.75, .25, 5.75], "boundary": [-3.5, -2.5, 3.5], "seam": [-15.75, 13.25, 15.75]}
const HOLDOUT_STANCES := ["center", "first_R2_eligible", "first_collision"]
var east_row := ""
var east_set := ""

func _run() -> void:
	east_row = OS.get_environment("LUNAVALE_MINING_REVIEW_EAST_ROW")
	east_set = OS.get_environment("LUNAVALE_MINING_REVIEW_EAST_HOLDOUT")
	if east_row not in ["top", "bottom"] or not HOLDOUT_POSES.has(east_set) or OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW") != "right":
		push_error("Choose East row top/bottom and holdout critical/boundary/seam")
		quit(2)
		return
	await super._run()

func _review_main_path() -> String:
	return EAST_HOLDOUT_MAIN

func _find_route() -> Dictionary:
	if size == Vector2i.ONE or east_row == "bottom":
		return super._find_route()
	for ore: Dictionary in main.world.resources:
		if ore.kind != "copper" or Grid.footprint(ore).size != size:
			continue
		var route := _pair_approach(ore, PAIRS[4])
		if not route.valid:
			continue
		var far: Vector2i = route.outside - route.step
		if not main.world.navigation.is_in_boundsv(far) or not main.world.walkable(Grid.center(far)):
			continue
		if main.world.navigation.get_point_path(Grid.cell_at(main.hero), far).is_empty():
			continue
		if not main.world.has_line_of_sight(Grid.center(far), Grid.center(route.cell), str(ore.id)):
			continue
		return {"ore": ore, "outside": route.outside, "far": far, "step": route.step, "cell": route.cell}
	return {}

func _walk_to_phase(start: Vector2) -> bool:
	if not await driver.walk_to(start, 2.0):
		return false
	# Fine vertical adjustment is still a normal movement input, with no actor assignment.
	driver.dt = 1.0 / 240.0
	for index: int in range(12):
		var error: float = start.y - main.hero.y
		if absf(error) <= .245:
			break
		driver.steer(Vector2(0, signf(error)))
		driver.step()
	driver.release_all()
	driver.step()
	return _check(absf(start.y - main.hero.y) <= .245 and _in_floor(), "Native approach reached requested Y tolerance")

func _case8(row: Dictionary) -> bool:
	if not _check(not case_capture, "Diagnostic scan uses native input and source-pixel readback"):
		return false
	if not await _create_main() or not await _start_private_story("east_holdout_" + str(current_case)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Original generated mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data and main.east_source_valid, "Unedited mine with private East controller"):
		return false
	var route := _find_route()
	if not _check(not route.is_empty(), "Native approach is available for the selected row"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var lane: float = HOLDOUT_POSES[east_set][HOLDOUT_STANCES.find(probe_condition)]
	if not await _walk_to_phase(Grid.center(route.far) + Vector2(0, lane)):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3, "Real pickaxe slot"):
		return false
	driver.dt = 1.0 / rate
	var natural_step: Vector2 = Vector2.RIGHT * float(main.WALK_SPEED) * float(driver.dt)
	var footprint: Rect2i = Grid.footprint(ore)
	var samples: Array[Dictionary] = []
	var stopped := false
	driver.steer(Vector2.RIGHT)
	for step: int in range(ceili(1.2 * rate)):
		var before: Vector2 = main.hero
		driver.step()
		var feet: Vector2 = main.hero
		var selection: Dictionary = main.mining_head_cell_snapshot()
		var optical: Dictionary = main.bevel_optical(ore)
		stopped = (feet - before).distance_to(natural_step) > .001
		samples.append({"step": step + 1, "feet": [feet.x, feet.y], "phase": fposmod(feet.y, 32.0) - 16.0,
			"selected": selection, "preview_occupies": main.mining_preview().get("resource_id") == ore_id,
			"gap": optical.get("nearest_gap"), "valid": optical.get("valid", false), "collision": stopped})
		if stopped:
			break
	driver.release_all()
	driver.step()
	row.case = "east_%s_%s_%dx%d_%d_%.2f" % [east_set, east_row, size.x, size.y, rate, lane]
	small_rows.append({"case": row.case, "view": view, "rate": rate, "lane": lane, "ore": ore_id,
		"footprint": [footprint.position.x, footprint.position.y, size.x, size.y], "route": route,
		"samples": samples, "collision": stopped})
	return _check(stopped and _in_floor() and not main.ui.modal and main.actor_direction(main.facing) == view
		and main.world.data == canonical.data and _neighbors() == neighbors_before and game.get_resource_hp(ore_id, 2) == 2,
		"Original collision, resources, and HP preserved; observed optical gaps are kept in the report")
