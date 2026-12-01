extends "res://tests/test_mining_head_cell_s01.gd"
## Use the same real mine and input driver for four published K2 poses.
const PUBLISHED_REVIEW := "res://tests/review_main_mining_ne_lean_depth03.gd"
const PUBLISHED_PAIRS := {"right": 5, "left": 7, "up_right": 10, "up_left": 11}
const TOOLS_RELEASE := "res://docs/evidence/e1_net_normal_support_20261112/local_release_gate01.json"
const TOOLS_RELEASE_SHA := "c444b7b1862ccc32b84f56ff0f1ba7d3c737aa2cf11bf2339f3c015e9080f693"

const NE_COMMON_PINS := {
	"res://tests/review_main_mining_ne_lean_depth03.gd": "883548f5c723d5dcae854a209130987b1532733344ad631fe84bbcd1118807a2",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json": "481f7c3405c3c7188f235bc38889d095c82a8f077a449d7f8c93c0300b27b00d",
	"res://tests/test_mining_head_cell_published01.gd": "5497f776effba4f4eb5bf842b49a180b33e2ea78c48e7ab423687ea411d3525f",
	"res://tests/review_main_head_cell_published01.gd": "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4",
	"res://docs/evidence/e1_mining_SE_fixed_gesture_20261031/Main_freeze02.json": "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30",
	"res://docs/evidence/e1_mining_head_cell_20261111/source_freeze01.json": "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27",
	"res://scripts/outdoor_layouts.gd": "1caa4aab9c231d4782c8c0ea25ad70efb381e9918ce5d16735791e0055576c1c",
	"res://scripts/game_state.gd": "c7d448cbe94f4b2584a48855a56c6df679cf7ba248256e6d29ba1823cef99014",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://assets/art/rod_actions_v1/publication.json": "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7",
	"res://assets/art/net_actions_v1/publication.json": "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de",
	"res://tests/test_discovery_approach_native01.gd": "1f8c20798cc07b208bd62514df7f579c6022633205775b092c75ddc5f040e441",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://tests/review_main_mining_ne_common01.gd": "6f0dee04265625171d2c0955daf350c1217e88d559c9518c2e14ff53edd057e7"
}

var use_common := false
var route_index := 0
var edge := ""
var extra_slide_steps := 0
var view := ""
var size := Vector2i.ONE

func _run() -> void:
	view = OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW")
	var art := OS.get_environment("LUNAVALE_MINING_REVIEW_NE_ART")
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	if DisplayServer.get_name() == "headless" or view != "up_right" or art != "common" or footprint not in ["1x1", "2x2"]:
		push_error("Choose a published review view and footprint")
		quit(2)
		return
	if footprint == "2x2": size = Vector2i(2, 2)
	var route := OS.get_environment("LUNAVALE_MINING_REVIEW_NE_ROUTE")
	if not route.is_valid_int() or int(route) < 0:
		push_error("Choose a numbered NE route")
		quit(2)
		return
	route_index = int(route)
	edge = OS.get_environment("LUNAVALE_MINING_REVIEW_NE_EDGE")
	if edge not in ["standard", "west", "south"]:
		push_error("Choose the west or south occupied boundary")
		quit(2)
		return
	var extra := OS.get_environment("LUNAVALE_MINING_REVIEW_NE_SLIDE_STEPS")
	if not extra.is_empty():
		if edge != "south" or footprint != "2x2" or not extra.is_valid_int() or int(extra) not in [8, 9]:
			push_error("Choose eight or nine extra steps on the 2x2 south challenge")
			quit(2)
			return
		extra_slide_steps = int(extra)
	use_common = true
	await super._run()

func _load_freeze8() -> bool:
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var head: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	if not _check(core.pins.size() >= 231 and head.size() == 3, "Signed native input closure"):
		return false
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(head, true)
	expected_pins8.merge(NE_COMMON_PINS, true)
	var own: String = get_script().resource_path
	expected_pins8[own] = FileAccess.get_sha256(own)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned NE input: " + path):
			return false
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
	if not _check(main.configure_ne_common_art(use_common), "Common source, pose and footprint load exactly"):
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
	if not await _small_capture(row.case + "_00"): return false
	await driver.tap_key(KEY_SPACE)
	if not _check(Intent.validate(main.active_work_intent) and main.active_mining_family != null, "Real input starts the full gesture"):
		return false
	driver.dt = 1.0 / rate
	var debit := 0.0
	var consumed := 0
	var contact: Dictionary = {}
	var phases: Array[Dictionary] = []
	for tick: int in range(1, ceili(.475 * rate) + 2):
		var expected_energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected_energy - float(game.energy)
		if not await _small_capture(row.case + "_%02d" % tick): return false
		if main.active_mining_family != null:
			var lean: Dictionary = main.ne_presentation_probe()
			if not _check(lean.valid and lean.rigid_tool and lean.planted_feet,
				"Render commands preserve gear shape and planted lower rows"):
				return false
			if not _check(should_hit and size == Vector2i(2,2) or lean.shift == Vector2.ZERO,
				"Small and empty strikes are original"):
				return false
			phases.append({"age":main.tool_timeline_elapsed(),"lean":lean})
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
			contact = _probe_small(ore)
	var events: Array = main.contact_fx_snapshot().events
	if not _check(consumed == 1 and is_equal_approx(debit, 4.0 if should_hit else 0.0)
		and game.get_resource_hp(ore_id, 2) == (1 if should_hit else 2), "One native contact, exact HP and energy"):
		return false
	if not _check(main.world.data == canonical.data and _neighbors() == neighbors_before and _footprint_count(ore_id) == size.x * size.y,
		"Original floor, occupancy and neighbors preserved"):
		return false
	if not _check(events.size() == int(should_hit) and contact.get("optical", {}).get("valid", false), "Native K2 raster and one event only on hit"):
		return false
	var event: Dictionary = events[0] if should_hit else {}
	var effect_pass: bool = not should_hit or (event.visual_status == "closed_contact" and event.marks_after == event.marks_before + 1)
	var slide: Array[Dictionary] = []
	if probe_condition == "first_collision":
		slide = _trace_slide(route)
	small_rows.append({"case": row.case, "view": view, "footprint": size, "rate": rate, "condition": stance,
		"ore": ore_id, "route": route, "samples": samples, "chosen": chosen, "K2": contact, "energy_debit": debit,
		"HP_after": game.get_resource_hp(ore_id, 2), "feedback": events, "effect_passed": effect_pass, "slide": slide, "phases": phases})
	return true

func _probe_small(resource: Dictionary) -> Dictionary:
	var result := super._probe_small(resource)
	var geometry: Dictionary = main.tile_resource_pose(resource)
	result["asset"] = geometry.source
	result["anchor"] = geometry.ground_anchor_world
	result["variant"] = geometry.variant_id
	result["presentation"] = main.ne_presentation_probe()
	return result

func _trace_slide(route: Dictionary) -> Array[Dictionary]:
	var samples: Array[Dictionary] = []
	driver.dt = 1.0 / rate
	driver.steer(Vector2(route.step).normalized())
	for step: int in range(ceili(.2 * rate)):
		driver.step()
		samples.append(_probe_small(route.ore))
		if not _in_floor() or not samples[-1].preview_matches:
			break
	driver.release_all()
	driver.step()
	return samples

func _find_route() -> Dictionary:
	var ordinal := 0
	var pair: Array = PAIRS[PUBLISHED_PAIRS[view]].duplicate()
	if size == Vector2i.ONE or edge == "west":
		pair[2] = Vector2i.ZERO
	elif edge == "south":
		pair[2] = Vector2i(1, 1)
	for ore: Dictionary in main.world.resources:
		if ore.kind != "copper" or Grid.footprint(ore).size != size: continue
		var route := _pair_approach(ore, pair)
		if not route.valid: continue
		var far: Vector2i = route.outside - route.step
		var start := Grid.cell_at(main.hero)
		if not main.world.navigation.is_in_boundsv(far) or not main.world.walkable(Grid.center(far)): continue
		if main.world.navigation.get_point_path(start, far).is_empty(): continue
		if not main.world.has_line_of_sight(Grid.center(far), Grid.center(route.cell), str(ore.id)): continue
		if ordinal != route_index:
			ordinal += 1
			continue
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
	if stopped and probe_condition == "first_collision":
		for step: int in range(extra_slide_steps):
			driver.step()
			var after_slide := _probe_small(route.ore)
			samples.append(after_slide)
			if not _check(after_slide.preview_matches and _in_floor(), "Native sliding retains the same admitted tile"):
				return false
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
	_check(small_rows.size() == expected and small_images.size() == expected * 31 and not sticky_focus_lost,
		"Complete three-stance matrix and capture focus")
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null: quit(2); return
	report.store_string(JSON.stringify({"schema": "lv_mining_published_pose_cell_review01", "passed": failures.is_empty(),
		"view": view, "footprint": size, "checks": checks, "failures": failures, "cases": small_rows, "images": small_images,
		"art": "common", "route_index": route_index, "edge": edge, "extra_slide_steps": extra_slide_steps, "sources_before": source_before, "sources_after": _hashes(), "planned": planned8, "restored": restored, "normal_publication": false}, "\t", true, true))
	report.close()
	print("MINING CELL | %s %s | checks=%d failures=%d samples=%d" % [view, size, checks, failures.size(), small_rows.size()])
	quit(0 if failures.is_empty() else 1)
