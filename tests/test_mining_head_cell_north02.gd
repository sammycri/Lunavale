extends "res://tests/test_mining_head_cell_s01.gd"
## Real north copper approach in the private controller; source overrides K1, K2 and K3.
const PUBLISHED_REVIEW := "res://tests/review_main_head_cell_north02.gd"
const NORTH_PAIRS := {"left": 2, "right": 3}
var column := ""

var view := ""
var size := Vector2i.ONE

func _run() -> void:
	view = "up"
	column = OS.get_environment("LUNAVALE_MINING_REVIEW_NORTH_COLUMN")
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	if not NORTH_PAIRS.has(column) or footprint not in ["1x1", "2x2"]:
		push_error("Choose north column left/right and footprint 1x1/2x2")
		quit(2)
		return
	if footprint == "2x2": size = Vector2i(2, 2)
	await super._run()

func _load_freeze8() -> bool:
	var core_hash := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
	var pilot_hash := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
	if not _check(FileAccess.get_sha256(FREEZE8) == core_hash and FileAccess.get_sha256(HEAD_FREEZE) == pilot_hash,
		"Original core and pilot freezes are unchanged"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	if not _check(core.get("schema") == "lv_SE_fixed06_existing_approach_freeze01"
		and core.pins.size() == 435 and pilot.size() == 3, "Existing complete source closures"):
		return false
	expected_pins8 = core.pins.duplicate()
	expected_pins8.merge(pilot)
	expected_pins8[HEAD_FREEZE] = pilot_hash
	var main_path := "res://scripts/main.gd"
	var active_main := FileAccess.get_sha256(main_path)
	var rod := "res://assets/art/rod_actions_v1/publication.json"
	var net := "res://assets/art/net_actions_v1/publication.json"
	if active_main == "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa":
		expected_pins8[main_path] = active_main
		expected_pins8[rod] = "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
		expected_pins8[net] = "99e762ea55b174e67b3fbd7cae52b6ab8f9c0aebadfec42e91e95a060aedbf18"
		expected_pins8.merge({
			"res://scripts/rod_presentation.gd": "21f97949946018f0ce22d75e3fce29d00588a304ebabbb97e0be72d1db2cfd0e",
			"res://scripts/rod_motion_family.gd": "929ac1df3f5bf9bfabb31bf10ed8a066141672f32567bd99c9b4554e72ff9a6b",
			"res://scripts/net_motion_family.gd": "66b5115301338e4891d650662f328dfc7139b62626c3c925a21e971a36f7b46a",
		})
	elif not _check(active_main == str(core.pins[main_path]) and not FileAccess.file_exists(rod) and not FileAccess.file_exists(net),
		"Use the exact original Main or the exact combined release with both profiles"):
		return false
	expected_pins8.merge({
		"res://tests/review_main_head_cell_published01.gd": "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4",
		"res://tests/review_main_head_cell_north01.gd": "c2209fefdea14c1390e8a31d02101ec16027bff29a40ab17078cc39e03443629",
		"res://assets/art/action_v6/mining_north_shoulder_contact01/transition01/fixture01.json": "58d5047db009c17eaaeb3bece654359da455eb658c1954fd4af6e0568da576d5",
	})
	for path: String in [PUBLISHED_REVIEW, get_script().resource_path]:
		var digest := FileAccess.get_sha256(path)
		if not _check(not digest.is_empty(), "Review source present: " + path): return false
		expected_pins8[path] = digest
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned native dependency: " + path):
			return false
	return true

func footprint_size() -> Vector2i:
	return size

func _create_main() -> bool:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var script := load(PUBLISHED_REVIEW) as Script
	if not _check(scene != null and scene.can_instantiate() and script != null and script.can_instantiate(), "Private Main compiles"):
		return false
	main = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	if not _check(main.north_source_valid and main.published_offsets.has("up"), "Pinned north rig and metal landmark resolve"):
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
	row.case = "north_column_%s_%dx%d_%d_%s" % [column, size.x, size.y, rate, stance]
	row.PAIR_index = NORTH_PAIRS[column]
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
	var phase_readbacks: Dictionary = {}
	for tick: int in range(1, ceili(.475 * rate) + 2):
		var expected_energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected_energy - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
			contact = _probe_small(ore)
		var key: int = main._north_live_key()
		if key in [1, 2, 3] and not phase_readbacks.has(key):
			var observed: Dictionary = main.mining8_pose_snapshot()
			var pose: Dictionary = observed.get("pose", {})
			if not _check(observed.get("mode") == "north_shoulder_review" and pose.get("valid", false)
				and pose.get("north_key") == key and pose.primary_error <= 2.0 and pose.secondary_error <= 2.0,
				"North candidate prepared at the native key with both grips in tolerance"):
				return false
			if not _check(pose.commands.size() == 2 and pose.commands[0].kind == "equipment"
				and pose.commands[0].depth == -10 and pose.commands[1].kind == "body" and pose.commands[1].depth == 0,
				"Same negative depth and rigid gear, no tool drawn over the head"):
				return false
			phase_readbacks[key] = {"elapsed": main.tool_timeline_elapsed(), "pose": pose}
			if case_capture and not await _small_capture(str(row.case) + "_K" + str(key)): return false
	var events: Array = main.contact_fx_snapshot().events
	small_rows.append({"case": row.case, "view": view, "footprint": size, "rate": rate, "condition": stance,
		"ore": ore_id, "route": route, "samples": samples, "chosen": chosen, "K2": contact, "energy_debit": debit,
		"HP_after": game.get_resource_hp(ore_id, 2), "feedback": events, "authored_keys": phase_readbacks})
	if not _check(phase_readbacks.size() == 3 and main.north_error.is_empty(), "Native clock exposed K1, K2 and K3"):
		return false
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
		# Preserve all three route results even when one visual witness fails.
		small_rows.back()["optical_passed"] = event.visual_status == "closed_contact" and event.marks_after == event.marks_before + 1
	return true

func _find_route() -> Dictionary:
	var pair: Array = PAIRS[NORTH_PAIRS[column]].duplicate()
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
	_check(small_rows.size() == expected and small_images.size() == (expected * 3 if capture else 0) and not sticky_focus_lost,
		"Complete three-stance matrix and capture focus")
	for row: Dictionary in small_rows:
		if row.has("optical_passed"):
			_check(row.optical_passed, "Steel contact visible with one mark in " + str(row.case))
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null: quit(2); return
	report.store_string(JSON.stringify({"schema": "lv_mining_north_shoulder_cell_review02", "passed": failures.is_empty(),
		"view": view, "column": column, "footprint": size, "checks": checks, "failures": failures, "cases": small_rows, "images": small_images,
		"planned": planned8, "restored": restored, "normal_publication": false}, "\t", true, true))
	report.close()
	print("MINING CELL | %s %s | checks=%d failures=%d samples=%d" % [view, size, checks, failures.size(), small_rows.size()])
	quit(0 if failures.is_empty() else 1)
