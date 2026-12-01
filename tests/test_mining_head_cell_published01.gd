extends "res://tests/test_mining_head_cell_s01.gd"
## Use the same real mine and input driver for four published K2 poses.
const PUBLISHED_REVIEW := "res://tests/review_main_head_cell_published01.gd"
const PUBLISHED_PAIRS := {"right": 5, "left": 7, "up_right": 10, "up_left": 11}
const TOOLS_RELEASE := "res://docs/evidence/e1_net_normal_support_20261112/local_release_gate01.json"
const TOOLS_RELEASE_SHA := "c444b7b1862ccc32b84f56ff0f1ba7d3c737aa2cf11bf2339f3c015e9080f693"

var view := ""
var size := Vector2i.ONE

func _run() -> void:
	view = OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW")
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	if not PUBLISHED_PAIRS.has(view) or footprint not in ["1x1", "2x2"]:
		push_error("Choose a published review view and footprint")
		quit(2)
		return
	if footprint == "2x2": size = Vector2i(2, 2)
	await super._run()

func _load_freeze8() -> bool:
	var main_path := "res://scripts/main.gd"
	var rod := "res://assets/art/rod_actions_v1/publication.json"
	var net := "res://assets/art/net_actions_v1/publication.json"
	if not FileAccess.file_exists(rod) and not FileAccess.file_exists(net):
		if not super._load_freeze8(): return false
	else:
		if not _check(FileAccess.get_sha256(TOOLS_RELEASE) == TOOLS_RELEASE_SHA
			and FileAccess.get_sha256(FREEZE8) == "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
			and FileAccess.get_sha256(HEAD_FREEZE) == "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1",
			"Signed tool release and original mining sources"):
			return false
		var release: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TOOLS_RELEASE))
		var original: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
		var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
		expected_pins8 = original.pins.duplicate()
		expected_pins8.merge(pilot)
		expected_pins8[HEAD_FREEZE] = FileAccess.get_sha256(HEAD_FREEZE)
		expected_pins8[TOOLS_RELEASE] = TOOLS_RELEASE_SHA
		expected_pins8[main_path] = release.combined_Main
		expected_pins8[rod] = release.rod_pointer_sha256
		expected_pins8[net] = release.net_pointer_sha256
		for path: String in expected_pins8:
			if not _check(FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned native dependency: " + path):
				return false
	for path: String in [_review_main_path(), get_script().resource_path]:
		var digest := FileAccess.get_sha256(path)
		if not _check(not digest.is_empty(), "Review source present: " + path): return false
		expected_pins8[path] = digest
	return true

func footprint_size() -> Vector2i:
	return size

func _review_main_path() -> String:
	return PUBLISHED_REVIEW

func _create_main() -> bool:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var script := load(_review_main_path()) as Script
	if not _check(scene != null and scene.can_instantiate() and script != null and script.can_instantiate(), "Private Main compiles"):
		return false
	main = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	if not _check(main.published_offsets.size() == PUBLISHED_PAIRS.size(), "All four metal landmarks resolve"):
		return false
	driver = Driver.new(main, 1.0 / 60.0)
	if main.music != null: main.music.set_volume(0)
	await driver.settle()
	var published: Dictionary = main.mining_family_production_snapshot()
	if not _check(published.get("valid", false) and published.get("profile_sha256") == PUBLISHED_SHA, "Original normal mining profile"):
		return false
	var profiles: Array = []
	for path: String in [SMALL_VARIANT, LARGE_VARIANT]:
		profiles.append(JSON.parse_string(FileAccess.get_file_as_string(path)))
	if not _check(main.configure_tile_resource_review(profiles).get("valid", false), "Exact copper profiles"):
		return false
	var layer := CanvasLayer.new()
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(14, 88)
	layer.add_child(caption)
	return true

func _case8(row: Dictionary) -> bool:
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
		"ore": ore_id, "route": route, "samples": samples, "chosen": chosen, "K2": contact, "energy_debit": debit,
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
		_check(event.visual_status == "closed_contact" and event.marks_after == event.marks_before + 1,
			"Steel visibly reaches copper and leaves one mark")
	return true

func _find_route() -> Dictionary:
	var pair: Array = PAIRS[PUBLISHED_PAIRS[view]].duplicate()
	if size == Vector2i.ONE: pair[2] = Vector2i.ZERO
	for ore: Dictionary in main.world.resources:
		if ore.kind != "copper" or Grid.footprint(ore).size != size: continue
		var route := _pair_approach(ore, pair)
		if not route.valid: continue
		var far: Vector2i = route.outside - route.step
		var start := Grid.cell_at(main.hero)
		if not main.world.navigation.is_in_boundsv(far) or not main.world.walkable(Grid.center(far)): continue
		if main.world.navigation.get_point_path(start, far).is_empty(): continue
		if not main.world.has_line_of_sight(Grid.center(far), Grid.center(route.cell), str(ore.id)): continue
		return {"ore": ore, "outside": route.outside, "far": far, "step": route.step, "cell": route.cell}
	return {}

func _reach_stance(route: Dictionary, samples: Array[Dictionary]) -> bool:
	var heading := Vector2(route.step).normalized()
	var start: Vector2i = route.outside if probe_condition == "first_collision" else route.far
	if not _check(await driver.walk_to(Grid.center(start), 2.0) and _in_floor() and not main.ui.modal, "Walk to the intended exterior stance"):
		return false
	driver.steer(heading)
	driver.step()
	var sample := _probe_small(route.ore)
	samples.append(sample)
	var stopped := probe_condition == "center"
	if not stopped:
		var natural_step: Vector2 = heading * float(main.WALK_SPEED) * driver.dt
		for tick: int in range(1, 33):
			var before: Vector2 = main.hero
			driver.step()
			sample = _probe_small(route.ore)
			samples.append(sample)
			stopped = sample.preview_matches if probe_condition == "first_R2_eligible" else (main.hero - before).distance_to(natural_step) > .001
			if stopped: break
	driver.release_all()
	driver.step()
	return _check(stopped and main.actor_direction(main.facing) == view, "First selection or collision reached by directional input")

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private game state restored")
	if not source_before.is_empty(): _check(_hashes() == source_before, "Pinned native inputs preserved")
	var expected := 3 if only60 else 9
	_check(small_rows.size() == expected and small_images.size() == (expected if capture else 0) and not sticky_focus_lost,
		"Complete three-stance matrix and capture focus")
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null: quit(2); return
	report.store_string(JSON.stringify({"schema": "lv_mining_published_pose_cell_review01", "passed": failures.is_empty(),
		"view": view, "footprint": size, "checks": checks, "failures": failures, "cases": small_rows, "images": small_images,
		"planned": planned8, "restored": restored, "normal_publication": false}, "\t", true, true))
	report.close()
	print("MINING CELL | %s %s | checks=%d failures=%d samples=%d" % [view, size, checks, failures.size(), small_rows.size()])
	quit(0 if failures.is_empty() else 1)
