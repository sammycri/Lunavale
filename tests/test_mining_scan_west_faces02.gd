extends "res://tests/test_mining_scan_published_four01.gd"
## Read-only source witness for West 1x1 and either West 2x2 route.
const PUBLISHED_SCANNER := "res://tests/test_mining_scan_published_four01.gd"
const PUBLISHED_SCANNER_SHA := "9ee2d8f1b74693f457d9f3074309ea22803025f83cf78fa1228b76fbd03385c6"
const WEST_PAIR := {"top": 6, "bottom": 7, "single": 7}
const WEST_PHASE := {"center": 0.0, "first_R2_eligible": -5.0, "first_collision": 5.0}
const NET_POINTER := "res://assets/art/net_actions_v1/publication.json"
const ROD_POINTER := "res://assets/art/rod_actions_v1/publication.json"
const MAIN_SOURCE := "res://scripts/main.gd"
const WEST_MAIN_SOURCE_SHA := "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
const ROD_SHA := "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const NET_PREVIOUS_SHA := "99e762ea55b174e67b3fbd7cae52b6ab8f9c0aebadfec42e91e95a060aedbf18"
const NET_03_SHA := "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de"
const NET_03_PROFILE := "res://assets/art/net_actions_v1/vertical_retake_candidate03.json"
const NET_03_PROFILE_SHA := "83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6"
const NET_03_GATE := "res://docs/evidence/e1_net_retake_release_20261112/local_release_gate03.json"
const NET_03_RECEIPT := "res://test-results/e1_net_retake_promotion_01/promotion_receipt03.json"
const NET_03_WRAPPER := "res://tools/test-rod-net-release-v12.ps1"
const NET_03_WRAPPER_SHA := "1163e45c0e31b20656ee09436edb3a58f687857e95cd2cf4c93ba887d7b9331d"
const NET_03_FORWARDER := "res://tools/test.ps1"
const NET_03_FORWARDER_SHA := "9f562e1cabec60ddab42109310ceef9859b46ae514f4c779c9d61240e4238436"

var west_row := ""

func _run() -> void:
	west_row = OS.get_environment("LUNAVALE_MINING_REVIEW_WEST_ROW")
	var footprint := OS.get_environment("LUNAVALE_MINING_REVIEW_FOOTPRINT")
	var valid_route := (footprint == "1x1" and west_row == "single") or (footprint == "2x2" and west_row in ["top", "bottom"])
	if OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW") != "left" or not valid_route:
		push_error("West scan requires VIEW=left and FOOTPRINT=1x1/WEST_ROW=single or FOOTPRINT=2x2/WEST_ROW=top|bottom")
		quit(2)
		return
	await super._run()

func _load_freeze8() -> bool:
	var active_net := FileAccess.get_sha256(NET_POINTER)
	if active_net == NET_PREVIOUS_SHA:
		if not super._load_freeze8():
			return false
	elif active_net == NET_03_SHA:
		if not _load_west_net03_freeze():
			return false
	else:
		return _check(false, "Expected a known installed net release")
	expected_pins8[PUBLISHED_SCANNER] = PUBLISHED_SCANNER_SHA
	return _check(FileAccess.get_sha256(PUBLISHED_SCANNER) == PUBLISHED_SCANNER_SHA, "Original signed scanner stays exact")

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
	expected_pins8[_review_main_path()] = "2bd189e1c6896f2d69d099224f9ebe610cfd16b74a77457b1d61dbcc2ebc41a4"
	var own_path: String = get_script().resource_path
	expected_pins8[own_path] = FileAccess.get_sha256(own_path)
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Exact west source " + path):
			return false
	return true

func _verified_net03_pins() -> Dictionary:
	if FileAccess.file_exists(NET_03_GATE):
		var gate: Variant = JSON.parse_string(FileAccess.get_file_as_string(NET_03_GATE))
		if not _check(gate is Dictionary and gate.get("schema") == "lv_net_retake_local_release03"
			and gate.get("passed", false) and gate.get("combined_Main") == WEST_MAIN_SOURCE_SHA
			and gate.get("rod_pointer_sha256") == ROD_SHA and gate.get("net_pointer_sha256") == NET_03_SHA
			and gate.get("net_profile_sha256") == NET_03_PROFILE_SHA and int(gate.get("native_suites", 0)) == 84
			and gate.has("normal_smoke"), "Committed Net 03 release receipt and normal smoke"):
			return {}
		return {NET_03_GATE: FileAccess.get_sha256(NET_03_GATE)}
	var journal_path := OS.get_environment("LUNAVALE_MINING_REVIEW_NET_PROMOTION_RECEIPT")
	if journal_path.is_empty():
		journal_path = NET_03_RECEIPT
	if not _check(journal_path.begins_with("res://test-results/") and journal_path.ends_with("/promotion_receipt03.json")
		and not journal_path.contains("..") and not journal_path.contains("\\") and FileAccess.file_exists(journal_path),
		"Net 03 requires the completed promotion receipt, including after a temporary test activation"):
		return {}
	var receipt: Variant = JSON.parse_string(FileAccess.get_file_as_string(journal_path))
	var installed := {"pointer": NET_03_SHA, "wrapper": NET_03_WRAPPER_SHA, "forwarder": NET_03_FORWARDER_SHA}
	if not _check(receipt is Dictionary and receipt.get("schema") == "lv_net_retake_local_promotion03"
		and receipt.get("phase") == "promoted" and receipt.get("promoted", false)
		and receipt.get("after") == installed and receipt.get("candidate") == installed
		and receipt.get("untouched_after", {}).get("scripts/main.gd") == WEST_MAIN_SOURCE_SHA
		and receipt.get("untouched_after", {}).get("assets/art/rod_actions_v1/publication.json") == ROD_SHA,
		"Final promotion confirms Main, rod, wrapper and the new net selector"):
		return {}
	var preflight := journal_path.get_base_dir() + "/default_preflight/wrapper_report.json"
	if not _check(FileAccess.file_exists(preflight) and FileAccess.get_sha256(preflight) == receipt.get("default_preflight_sha256", ""),
		"Actual wrapper preflight belongs to the finalized promotion"):
		return {}
	return {journal_path: FileAccess.get_sha256(journal_path), preflight: str(receipt.default_preflight_sha256)}

func _find_route() -> Dictionary:
	var pair: Array = PAIRS[int(WEST_PAIR[west_row])].duplicate()
	if size == Vector2i.ONE:
		pair[2] = Vector2i.ZERO
	for ore: Dictionary in main.world.resources:
		if ore.kind != "copper" or Grid.footprint(ore).size != size:
			continue
		var route := _pair_approach(ore, pair)
		if not route.valid:
			continue
		var far: Vector2i = route.outside - route.step
		if not main.world.navigation.is_in_boundsv(far) or not main.world.walkable(Grid.center(far)):
			continue
		if main.world.navigation.get_point_path(Grid.cell_at(main.hero), far).is_empty():
			continue
		if not main.world.has_line_of_sight(Grid.center(far), Grid.center(route.cell), str(ore.id)):
			continue
		return {"ore": ore, "outside": route.outside, "far": far, "step": route.step, "cell": route.cell,
			"pair": str(pair[0]), "pair_index": int(WEST_PAIR[west_row])}
	return {}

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
	return _check(collision and ore_collision and invalid_readbacks == 0 and _in_floor() and not main.ui.modal
		and main.actor_direction(main.facing) == view and main.world.data == canonical.data and _neighbors() == neighbors_before
		and game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y,
		"Actual ore collision, valid optical readbacks, unchanged shared HP and no swings")
