extends "res://tests/test_mining_head_cell_published01.gd"
## Read-only sweep from an exterior tile through physical collision.
const LANES := {"center": 0.0, "first_R2_eligible": -5.0, "first_collision": 5.0}

func _case8(row: Dictionary) -> bool:
	if not _check(not case_capture, "Scan is read-only geometry and requires headless"): return false
	if not await _create_main() or not await _start_private_story("scan_" + str(current_case)): return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Original generated mine"): return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Unedited generated floor"): return false
	var route := _find_route()
	if not _check(not route.is_empty(), "Same independent generated approach"): return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var heading := Vector2(route.step).normalized()
	var side := Vector2(-heading.y, heading.x)
	var lane: float = LANES[probe_condition]
	var lane_start := Grid.center(route.far) + side * lane
	if not _check(await driver.walk_to(lane_start, 2.0) and main.hero.distance_to(lane_start) <= 2.0 and _in_floor(),
		"Real input reaches the declared exterior lane"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3, "Real pickaxe slot"): return false
	driver.dt = 1.0 / rate
	var natural_step: Vector2 = heading * float(main.WALK_SPEED) * driver.dt
	var expected_footprint: Rect2i = Grid.footprint(ore)
	var samples: Array[Dictionary] = []
	var stopped := false
	driver.steer(heading)
	for step: int in range(ceili(1.2 * rate)):
		var before: Vector2 = main.hero
		driver.step()
		var selection: Dictionary = main.mining_head_cell_snapshot()
		var geometry: Dictionary = main.tile_resource_pose(ore)
		var target_after: bool = geometry.sort_position.y > main.hero.y and view not in ["right", "left"]
		var optical: Dictionary = main.bevel_optical(ore, target_after)
		var feet: Vector2 = main.hero
		stopped = (feet - before).distance_to(natural_step) > .001
		samples.append({"step": step + 1, "feet": [feet.x, feet.y], "selected": selection,
			"gap": optical.get("nearest_gap"), "valid": optical.get("valid", false), "collision": stopped})
		if stopped: break
	driver.release_all()
	driver.step()
	var label := "%s_%dx%d_%d_lane%+d" % [view, size.x, size.y, rate, int(lane)]
	var head: Dictionary = main.diagnostic8.heads[view]
	var region: Rect2 = head.head_region
	row.case = label
	small_rows.append({"case": label, "view": view, "rate": rate, "lane": lane, "ore": ore_id,
		"footprint": [expected_footprint.position.x, expected_footprint.position.y, size.x, size.y],
		"heading": [heading.x, heading.y], "samples": samples,
		"head": {"source": head.source, "source_sha256": head.source_sha256, "metal_rgba32": head.metal_rgba32,
			"region": [region.position.x, region.position.y, region.size.x, region.size.y]}})
	return _check(stopped and _in_floor() and not main.ui.modal and main.actor_direction(main.facing) == view
		and main.world.data == canonical.data and _neighbors() == neighbors_before and game.get_resource_hp(ore_id, 2) == 2,
		"Physical collision reached with original ore, unchanged HP and no gesture")
