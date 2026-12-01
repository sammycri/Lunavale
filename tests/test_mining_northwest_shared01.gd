extends "res://tests/test_mining_head_cell_published01.gd"

const NW_REVIEW := "res://tests/review_main_mining_northwest_shared01.gd"
const NW_PINS := {
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json": "481f7c3405c3c7188f235bc38889d095c82a8f077a449d7f8c93c0300b27b00d",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://assets/art/rod_actions_v1/publication.json": "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7",
	"res://assets/art/net_actions_v1/publication.json": "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de",
	"res://tests/review_main_head_cell_published01.gd": "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4",
	"res://tests/test_mining_head_cell_published01.gd": "5497f776effba4f4eb5bf842b49a180b33e2ea78c48e7ab423687ea411d3525f",
	"res://tests/test_mining_scan_published_four01.gd": "9ee2d8f1b74693f457d9f3074309ea22803025f83cf78fa1228b76fbd03385c6",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://tests/review_main_mining_northwest_shared01.gd": "3e866f9956131e754fe6ca7f7ba95af7bc5904c3b2233915fc78245844743591",
}

const NW_STEPS := {"center":0.0, "first_R2_eligible":-5.0, "first_collision":5.0}
var nw_scope := ""

func _run() -> void:
	nw_scope = OS.get_environment("LUNAVALE_MINING_REVIEW_NW_SCOPE")
	if nw_scope not in ["sweep", "gestures"] or OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW") != "up_left":
		push_error("Choose NW scope sweep/gestures and view up_left")
		quit(2)
		return
	await super._run()

func _review_main_path() -> String:
	return NW_REVIEW

func _load_freeze8() -> bool:
	var core_sha := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
	var pilot_sha := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
	if not _check(FileAccess.get_sha256(FREEZE8) == core_sha and FileAccess.get_sha256(HEAD_FREEZE) == pilot_sha, "Literal prior mining source freezes"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot)
	expected_pins8.merge({FREEZE8:core_sha, HEAD_FREEZE:pilot_sha}, true)
	expected_pins8.merge(NW_PINS, true)
	expected_pins8[get_script().resource_path] = FileAccess.get_sha256(get_script().resource_path)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Exact NW dependency " + path):
			return false
	return true

func _create_main() -> bool:
	if not await super._create_main():
		return false
	return _check(main._sword_selected and main._net_selected and main._rod_selected and main.configure_nw_common_review(),
		"Current normal families and both shared copper surfaces registered in private Main")

func _case8(row: Dictionary) -> bool:
	if not _check(not case_capture and only60 and rate == 60 and view == "up_left", "Headless NW starter matrix at 60Hz"):
		return false
	if nw_scope == "sweep":
		return await _nw_sweep(row)
	return await _nw_gesture(row)

func _nw_sweep(row: Dictionary) -> bool:
	if not await _create_main() or not await _start_private_story("northwest_sweep_" + str(current_case)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Select signed V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Original V2 floor"):
		return false
	var route: Dictionary = _find_route()
	if not _check(not route.is_empty() and route.step == Vector2i(-1, -1), "Original reachable generated NW copper"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var geometry: Dictionary = main.tile_resource_pose(ore)
	var source: String = geometry.get("source", "")
	if not _check(main.nw_common_surfaces.has(source) and NW_PINS.has(source), "Actual ore uses exact common copper source"):
		return false
	var heading := Vector2(route.step).normalized()
	var tangent := Vector2(-heading.y, heading.x)
	var lane: float = NW_STEPS[probe_condition]
	var start := Grid.center(route.far) + tangent * lane
	if not _check(await driver.walk_to(start, 2.0) and main.hero.distance_to(start) <= 2.0 and _in_floor(), "Native input to exterior lane"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == 0, "Actual key4 selects starter"):
		return false
	driver.dt = 1.0 / rate
	var step_size: Vector2 = heading * float(main.WALK_SPEED) * driver.dt
	var stopped := false
	var stopped_by_ore := false
	var samples: Array[Dictionary] = []
	driver.steer(heading)
	for i: int in range(ceili(1.2 * rate)):
		var previous: Vector2 = main.hero
		driver.step()
		var feet: Vector2 = main.hero
		var selection: Dictionary = main.mining_head_cell_snapshot()
		var preview: Dictionary = main.mining_preview()
		var pose: Dictionary = main._published_contact_pose()
		var ordered_after: bool = geometry.sort_position.y > feet.y
		var unpartitioned: Dictionary = main.bevel_optical(ore, false)
		var ordered: Dictionary = main.bevel_optical(ore, ordered_after)
		stopped = (feet - previous).distance_to(step_size) > .001
		if stopped:
			stopped_by_ore = not main.world.walkable(previous + step_size) and main.world.walkable(previous + step_size, ore_id)
		samples.append({"step":i + 1, "feet":[feet.x, feet.y], "selected":selection,
			"admitted":preview.get("resource_id") == ore_id, "working_edge":pose.get("working_edge"),
			"valid":unpartitioned.get("valid", false) and ordered.get("valid", false),
			"source_gap":unpartitioned.get("nearest_gap"), "ordered_gap":ordered.get("nearest_gap"),
			"target_after":ordered_after, "covered_by_target":ordered.get("covered_by_later_target"),
			"visible_steel":ordered.get("visible_after_own_actor"), "collision":stopped, "ore_collision":stopped_by_ore})
		if stopped or not _in_floor() or main.ui.modal:
			break
	driver.release_all()
	driver.step()
	row.case = "northwest_%dx%d_%d_lane%+d" % [size.x, size.y, rate, int(lane)]
	row.status = "recorded"
	row.completed = true
	var footprint: Rect2i = Grid.footprint(ore)
	small_rows.append({"case":row.case, "view":view, "lane":lane, "ore":ore_id, "surface":source,
		"footprint":[footprint.position.x, footprint.position.y, size.x, size.y], "samples":samples,
		"stopped":stopped, "stopped_by_ore":stopped_by_ore, "draw_rect":geometry.draw_rect, "target_sort_y":geometry.sort_position.y})
	return _check(stopped and _in_floor() and not main.ui.modal and main.actor_direction(main.facing) == view
		and main.world.data == canonical.data and _neighbors() == neighbors_before and game.get_resource_hp(ore_id, 2) == 2
		and _footprint_count(ore_id) == size.x * size.y and main.contact_fx_snapshot().events.is_empty(),
		"Real collision ends sweep; original HP, occupancy and neighbors")

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private game restored")
	var source_after := _hashes()
	if not source_before.is_empty():
		_check(source_after == source_before, "Pinned inputs unchanged")
	_check(small_rows.size() == 3 and not capture, "Complete headless three-case scope")
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null:
		quit(2)
		return
	report.store_string(JSON.stringify({"schema":"lv_mining_northwest_shared01", "technical_passed":failures.is_empty(),
		"scope":nw_scope, "view":view, "footprint":size, "checks":checks, "technical_failures":failures,
		"cases":small_rows, "restored":restored, "sources_before":source_before, "sources_after":source_after,
		"normal_publication":false}, "\t", true, true))
	report.close()
	quit(0 if failures.is_empty() else 1)

func _nw_gesture(row: Dictionary) -> bool:
	var stance := "two_cells_away" if probe_condition == "center" else probe_condition
	row.case = "%s_%dx%d_%d_%s" % [view, size.x, size.y, rate, stance]
	row.direction = view
	if not await _create_main(): return false
	if case_capture and not await _acquire_focus(): return false
	if not await _start_private_story("published_" + str(current_case)): return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Select the existing V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Unedited native floor"):
		return false
	var route := _find_route()
	if not _check(not route.is_empty(), "Generated copper and accessible two-tile approach"):
		return false
	var ore: Dictionary = route.ore
	var source: String = main.tile_resource_pose(ore).get("source", "")
	if not _check(main.nw_common_surfaces.has(source) and NW_PINS.has(source), "Exact shared ore at actual strike"):
		return false
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	if not _check(game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y, "Original ore HP and occupied tiles"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3, "Real pickaxe slot"):
		return false
	var samples: Array[Dictionary] = []
	if not await _reach_stance(route, samples): return false
	var chosen := _probe_small(ore)
	var should_hit: bool = probe_condition != "center"
	if not _check(chosen.selection.get("accepted", false) and chosen.preview_matches == should_hit,
		"Farther stance misses and admitted stances select this ore"):
		return false
	await driver.tap_key(KEY_SPACE)
	if not _check(Intent.validate(main.active_work_intent) and main.active_mining_family != null, "Real input starts the full gesture"):
		return false
	driver.dt = 1.0 / rate
	var debit := 0.0
	var consumed := 0
	var contact: Dictionary = {}
	for tick: int in range(1, ceili(.475 * rate) + 2):
		var expected_energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected_energy - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
			contact = _probe_small(ore)
			if case_capture and not await _small_capture(row.case): return false
	var events: Array = main.contact_fx_snapshot().events
	small_rows.append({"case": row.case, "view": view, "footprint": size, "rate": rate, "condition": stance,
		"ore": ore_id, "surface":source, "route": route, "samples": samples, "chosen": chosen, "K2": contact, "energy_debit": debit,
		"HP_after": game.get_resource_hp(ore_id, 2), "feedback": events})
	if not _check(consumed == 1 and is_equal_approx(debit, 4.0 if should_hit else 0.0)
		and game.get_resource_hp(ore_id, 2) == (1 if should_hit else 2), "One native contact, exact HP and energy"):
		return false
	if not _check(main.world.data == canonical.data and _neighbors() == neighbors_before and _footprint_count(ore_id) == size.x * size.y,
		"Original floor, occupancy and neighbors preserved"):
		return false
	if not _check(events.size() == int(should_hit) and contact.get("optical", {}).get("valid", false), "Native K2 raster and one event only on hit"):
		return false
	if should_hit:
		var event: Dictionary = events[0]
		small_rows.back()["optical_passed"] = event.visual_status == "closed_contact" and event.marks_after == event.marks_before + 1
	row.status = "executed"
	row.completed = true
	return true

