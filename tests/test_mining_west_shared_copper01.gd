extends "res://tests/test_mining_scan_west_bilateral_touch01.gd"

const LATTICE_NATIVE_PINS := {
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://tests/review_main_mining_west_lattice_planted01.gd": "97a7403a28305b40c0ded56d7bb069b969936b55c5057cca536bfa4648e9afd7",
	"res://tests/review_main_mining_west_shared_copper01.gd": "154d7da7dffe198cf9167bbb76c9e68f2f14d344fcbb9237bdc77546bcb01e44",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_west_contact_pilot01/small/source.png": "59bedc08a6445b759d933693289cf6a8619019c711cd00dd57f7ff47dcb3e681",
	"res://assets/art/tile_resources_v1/private_west_contact_pilot01/small/variant_pending01.json": "ff1194ba27966a6b293a3e287e87279e0da79cb45fe8383ec266e5302cd6f759",
	"res://assets/art/tile_resources_v1/private_west_contact_pilot01/large/source.png": "e79c0579d86232b3528a5e44f75ca72d02ac18baa0813b13135d1cd9a660db06",
	"res://assets/art/tile_resources_v1/private_west_contact_pilot01/large/variant_pending01.json": "34e73d648eccf4a81f5b2fbbe0a0946651e7100691844b9e4ee20ba37f01769d",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/west_contact_pilot01.json": "f629e5d83f8a8112cde31e02d3b468b6fd4fb42308a8e3dafa102c090e703c51",
	"res://docs/evidence/e1_mining_published_four_20261111/west_scan01/pose02/bilateral03/native_west_bilateral_touch01.zip": "1d8100ba9de1c33ff43f59b4da7b63cd73ed85383286659aac2d8172eb291317",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/paired_native01.zip": "0d3f8caf4397ed57c6b88de9a4dab4d021a4aa4240a4c171d7b1c28d3a3faad8",
	"res://tests/render_lattice_policy01.gd": "889a75c085b123e3f6095f66bb7a0e8b6a3a4551b518a6e48334a429d4394e5e",
	"res://tests/review_main_mining_west_lattice01.gd": "ad291a30646c5e53125e284b96cdc8f313fa21bf4f49f907c09221c1665fc714"
}

## Private scan adapter. The base supplies the signed movement/geometry harness.
const LATTICE_MAIN := "res://tests/review_main_mining_west_shared_copper01.gd"
const LATTICE_RECEIPT := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/west_contact_pilot01.json"
const LATTICE_BASELINE := "res://docs/evidence/e1_mining_published_four_20261111/west_scan01/pose02/bilateral03/native_west_bilateral_touch01.zip"
const LATTICE_PAIR_BASELINE := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/paired_native01.zip"
const LATTICE_SOURCE_SMALL := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png"
const LATTICE_SOURCE_LARGE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png"
var lattice_receipt: Dictionary = {}
var lattice_scan_cases: Dictionary = {}
var lattice_pair_cases: Dictionary = {}

func _review_main_path() -> String:
	if west_grounded_scan_active:
		return LATTICE_MAIN
	return super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in LATTICE_NATIVE_PINS:
		if not _check(FileAccess.get_sha256(path) == LATTICE_NATIVE_PINS[path], "Pinned West lattice input " + path):
			return false
		expected_pins8[path] = LATTICE_NATIVE_PINS[path]
	lattice_receipt = JSON.parse_string(FileAccess.get_file_as_string(LATTICE_RECEIPT))
	if not _check(lattice_receipt.samples == 794 and lattice_receipt.west_pose_shifts.size() == 1, "Signed 794-sample proof"):
		return false
	lattice_scan_cases = _lattice_read_zip(LATTICE_BASELINE, west_row + "/native/report01.json")
	var pair_row := "west_small" if size == Vector2i.ONE else "west_large"
	if size == Vector2i.ONE or west_row == "top":
		lattice_pair_cases = _lattice_read_zip(LATTICE_PAIR_BASELINE, pair_row + "/native/report01.json")
	return _check(lattice_scan_cases.size() == 3 and (west_row == "bottom" or lattice_pair_cases.size() == 3),
		"Three archived controls per applicable route")

func _lattice_read_zip(path: String, member: String) -> Dictionary:
	var zip := ZIPReader.new()
	if zip.open(path) != OK:
		return {}
	var report: Variant = JSON.parse_string(zip.read_file(member).get_string_from_utf8())
	zip.close()
	if not report is Dictionary or not report.get("passed", false):
		return {}
	var output := {}
	for row: Dictionary in report.cases:
		output[row.case] = row
	return output

func _create_main() -> bool:
	if not await super._create_main():
		return false
	return _check(main.configure_west_lattice_review(), "Private copper variants compile and preserve native registration")

func _lattice_expected_shift(name: String, step: int) -> Vector2:
	for row: Dictionary in lattice_receipt.west_pose_shifts:
		if row.case == name and int(row.step) == step:
			return Vector2(float(row.visual_x_shift), 0.0)
	return Vector2.ZERO

func _lattice_shift_equal(raw: Variant, expected: Vector2) -> bool:
	return raw is Array and raw.size() == 2 and Vector2(float(raw[0]), float(raw[1])) == expected

func _lattice_validate_scan(record: Dictionary) -> bool:
	var prior: Dictionary = lattice_scan_cases.get(record.case, {})
	if not _check(not prior.is_empty() and prior.ore == record.ore and prior.samples.size() == record.samples.size()
		and _west_grounded_footprint(prior.footprint) == _west_grounded_footprint(record.footprint)
		and record.geometry.source == (LATTICE_SOURCE_SMALL if size == Vector2i.ONE else LATTICE_SOURCE_LARGE), "Same native case, resource, footprint and route length"):
		return false
	var changed := 0
	var shifted := 0
	for index: int in range(record.samples.size()):
		var sample: Dictionary = record.samples[index]
		var baseline: Dictionary = prior.samples[index]
		var feet := Vector2(float(sample.feet[0]), float(sample.feet[1]))
		var prior_feet := Vector2(float(baseline.feet[0]), float(baseline.feet[1]))
		var expected_shift := _lattice_expected_shift(record.case, index + 1)
		if not _check(feet.distance_to(prior_feet) < .002 and str(sample.selected.reached) == str(baseline.selected.reached)
			and sample.preview_occupies == baseline.preview_occupies and sample.ore_collision == baseline.ore_collision,
			"Original footsteps, cell, admission and collision at each West step"):
			return false
		if not _check(_lattice_shift_equal(sample.lattice_shift, expected_shift) and sample.preview_occupies == (sample.gap == 0.0),
			"Predicted display-only shift and optical agreement at each West step"):
			return false
		sample["previous_gap"] = baseline.gap
		changed += int((sample.gap == 0.0) != (baseline.gap == 0.0))
		shifted += int(expected_shift != Vector2.ZERO)
	record["west_lattice_changed_contact_count"] = changed
	record["west_lattice_shifted_pose_count"] = shifted
	return true

func _lattice_validate_pair(record: Dictionary) -> bool:
	var old: Dictionary = lattice_pair_cases.get(record.case, {})
	if not _check(not old.is_empty() and record.signed_face_relative == old.signed_face_relative
		and record.reached_relative == old.reached_relative and record.selection_admits == old.selection_admits
		and record.surface == (LATTICE_SOURCE_SMALL if size == Vector2i.ONE else LATTICE_SOURCE_LARGE),
		"Exact paired target position and unchanged cell and admission"):
		return false
	var here: Array = record.actual_face_relative
	var there: Array = old.actual_face_relative
	if not _check(Vector2(float(here[0]), float(here[1])).distance_to(Vector2(float(there[0]), float(there[1]))) < .002
		and JSON.parse_string(JSON.stringify(record.projected_pose, "", true, true)) == old.projected_pose and (record.current.nearest_gap == 0.0) == record.selection_admits,
		"Exact prior projected pose and corrected paired optical contact"):
		return false
	record["west_lattice_previous_gap"] = old.current.nearest_gap
	return true

func _case8(row: Dictionary) -> bool:
	if not _check(not case_capture, "West sweep records actual geometry headlessly"):
		return false
	if not await _create_main() or not await _start_private_story("west_scan_" + str(current_case)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Existing isolated V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Unchanged generated floor"):
		return false
	var route := _find_route()
	if not _check(not route.is_empty() and route.step == Vector2i.LEFT, "Walkable generated route on the requested West side"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var footprint: Rect2i = Grid.footprint(ore)
	var phase: float = WEST_PHASE[probe_condition]
	var lane_start := Grid.center(route.far) + Vector2(0, phase)
	if not _check(await driver.walk_to(lane_start, 2.0) and main.hero.distance_to(lane_start) <= 2.0 and _in_floor(),
		"Actual input walks to the declared west exterior lane"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == 0, "Actual starter pickaxe slot"):
		return false
	driver.dt = 1.0 / rate
	var full_step := Vector2.LEFT * float(main.WALK_SPEED) * float(driver.dt)
	var samples: Array[Dictionary] = []
	var collision := false
	var ore_collision := false
	var first_admission := -1
	var first_contact := -1
	var gaps_on_admission := 0
	var touches_without_admission := 0
	var invalid_readbacks := 0
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _check(geometry.get("valid", false) and _footprint_count(ore_id) == size.x * size.y, "Source and native tile footprint resolve"):
		return false
	driver.steer(Vector2.LEFT)
	for step: int in range(1, ceili(1.2 * rate) + 1):
		var before: Vector2 = main.hero
		driver.step()
		var feet: Vector2 = main.hero
		var prepared: Dictionary = main._published_contact_pose()
		var shift: Vector2 = prepared.get("west_lattice_shift", Vector2.INF)
		var selection: Dictionary = main.mining_head_cell_snapshot()
		var preview: Dictionary = main.mining_preview()
		var above_actor: bool = float(geometry.sort_position.y) > feet.y
		var unpartitioned: Dictionary = main.bevel_optical(ore, above_actor)
		var source_only: Dictionary = main.bevel_optical(ore, false)
		var admitted: bool = preview.get("resource_id") == ore_id
		var valid: bool = source_only.get("valid", false)
		var touched: bool = valid and source_only.get("nearest_gap") == 0.0
		collision = (feet - before).distance_to(full_step) > .001
		if collision:
			ore_collision = not main.world.walkable(before + full_step) and main.world.walkable(before + full_step, ore_id)
		if admitted and first_admission < 0:
			first_admission = step
		if touched and first_contact < 0:
			first_contact = step
		gaps_on_admission += int(valid and admitted and not touched)
		touches_without_admission += int(touched and not admitted)
		invalid_readbacks += int(not valid)
		samples.append({"step": step, "feet": [feet.x, feet.y], "phase": fposmod(feet.y, 32.0) - 16.0,
			"lattice_shift": [shift.x, shift.y],
			"selected": selection, "preview_occupies": admitted, "gap": source_only.get("nearest_gap"), "valid": valid,
			"visible_steel_pixels": source_only.get("visible_after_own_actor"), "collision": collision, "ore_collision": ore_collision,
			"unpartitioned_target_later": above_actor, "unpartitioned_gap": unpartitioned.get("nearest_gap"),
			"unpartitioned_target_cover": unpartitioned.get("covered_by_later_target")})
		if collision or not _in_floor() or main.ui.modal:
			break
	driver.release_all()
	driver.step()
	row.case = "west_%s_%dx%d_%d_y%+d" % [west_row, size.x, size.y, rate, int(phase)]
	var head: Dictionary = main.diagnostic8.heads.left
	var region: Rect2 = head.head_region
	small_rows.append({"case": row.case, "view": view, "rate": rate, "row": west_row, "lane": phase, "ore": ore_id,
		"route": route, "footprint": [footprint.position.x, footprint.position.y, size.x, size.y], "geometry": geometry,
		"head": {"source": head.source, "source_sha256": head.source_sha256, "metal_rgba32": head.metal_rgba32,
			"region": [region.position.x, region.position.y, region.size.x, region.size.y]},
		"first_admission_step": first_admission, "first_closed_source_contact_step": first_contact,
		"admitted_gaps": gaps_on_admission, "touches_without_admission": touches_without_admission,
		"invalid_readbacks": invalid_readbacks, "collision": collision, "ore_collision": ore_collision, "samples": samples})
	if not _check(collision and ore_collision and invalid_readbacks == 0 and _in_floor() and not main.ui.modal
		and main.actor_direction(main.facing) == view and main.world.data == canonical.data and _neighbors() == neighbors_before
		and game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y,
		"Actual ore collision, valid optical readbacks, unchanged shared HP and no swings"):
		return false
	var record: Dictionary = small_rows.back()
	if not _lattice_validate_scan(record):
		return false
	if size == Vector2i(2, 2) and probe_condition == "first_collision":
		return await _west_bilateral_strike(record)
	return true

func _load_west_net03_freeze() -> bool:
	var release_pins := _verified_net03_pins()
	if release_pins.is_empty():
		return false
	var core_sha := "c19a303e2c26cf33bb244111b4c37437704bea3e3d024d81cfe165c383035d30"
	var pilot_sha := "90b5463af7fcc7d51f46c2588f9476a7247eef8244d6a9f2c6e2918e284153d1"
	if not _check(FileAccess.get_sha256(FREEZE8) == core_sha and FileAccess.get_sha256(HEAD_FREEZE) == pilot_sha,
		"Original mining source closures remain literal"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot)
	expected_pins8.merge({FREEZE8: core_sha, HEAD_FREEZE: pilot_sha, MAIN_SOURCE: WEST_MAIN_SOURCE_SHA, ROD_POINTER: ROD_SHA,
		NET_POINTER: NET_03_SHA, NET_03_PROFILE: NET_03_PROFILE_SHA,
		NET_03_WRAPPER: NET_03_WRAPPER_SHA, NET_03_FORWARDER: NET_03_FORWARDER_SHA}, true)
	expected_pins8.merge(release_pins)
	var touch_release := "res://docs/evidence/e1_touch_emulation_order_20261112/local_touch_release01.json"
	if not _check(FileAccess.get_sha256(touch_release) == "111fce88f245465a1cab34b07166286fede6af3e32d91b75590e60926e8f7c33", "Exact active touch release receipt"):
		return false
	expected_pins8[touch_release] = FileAccess.get_sha256(touch_release)
	expected_pins8["res://tests/test_mining_scan_west_bilateral03.gd"] = "47ae2bb37f45a580f281d2c2e59fcb864ea257d12d2deaad473554410a15b5be"
	expected_pins8["res://scripts/touch_controls.gd"] = "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
	expected_pins8[NET_03_FORWARDER] = "82a6fbbcd5e96e493c4a59cd0a95d50e33ca3afba7e72e45678c4d1547441a46"
	expected_pins8[_review_main_path()] = "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4"
	var own_path: String = get_script().resource_path
	expected_pins8[own_path] = FileAccess.get_sha256(own_path)
	expected_pins8[MAIN_SOURCE] = LATTICE_NATIVE_PINS[MAIN_SOURCE]
	expected_pins8[NET_03_FORWARDER] = LATTICE_NATIVE_PINS[NET_03_FORWARDER]
	expected_pins8.merge(LATTICE_NATIVE_PINS, true)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Exact west source " + path):
			return false
	return true
