extends "res://tests/test_mining_scan_east_remaining01.gd"

const PAIR_VIEW := "right"
const PAIR_SMALL_ROW := "bottom"
const PAIR_LARGE_ROW := "bottom"
const PAIR_LARGE_ID := "ore:1:1:false:7"
const PAIR_LARGE_SOURCE := FACE_SOURCE
const PAIR_PHASE := -10.35
const PAIR_DISTANCES := [16.75, 17.5, 18.25]
const PAIR_HEADING := Vector2.RIGHT

func _pair_declared_row() -> String:
	return east_row

func _load_freeze8() -> bool:
	# Same finalized Net03 branch as west_faces02; this draft has no staging fallback.
	if not _check(FileAccess.get_sha256(GATE03) == GATE03_SHA
		and FileAccess.get_sha256(FREEZE8) == CORE_SHA and FileAccess.get_sha256(HEAD_FREEZE) == PILOT_SHA,
		"Committed Net03 receipt and original mining closures"):
		return false
	var gate: Variant = JSON.parse_string(FileAccess.get_file_as_string(GATE03))
	if not _check(gate is Dictionary and gate.get("schema") == "lv_net_retake_local_release03"
		and gate.get("passed", false) and gate.get("local_normal_selected", false)
		and gate.get("combined_Main") == RELEASE_MAIN and gate.get("rod_pointer_sha256") == ROD_RELEASE
		and gate.get("net_pointer_sha256") == NET03 and gate.get("net_profile_sha256") == NET_PROFILE03
		and int(gate.get("native_suites", 0)) == 84 and gate.get("normal_smoke", {}).has("north")
		and gate.get("normal_smoke", {}).has("south"), "Finalized Net03 release with both native smoke witnesses"):
		return false
	var core: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FREEZE8))
	var pilot: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HEAD_FREEZE))
	expected_pins8 = core.pins.duplicate(true)
	expected_pins8.merge(pilot)
	expected_pins8.merge({FREEZE8: CORE_SHA, HEAD_FREEZE: PILOT_SHA, GATE03: GATE03_SHA,
		"res://scripts/main.gd": RELEASE_MAIN, "res://assets/art/rod_actions_v1/publication.json": ROD_RELEASE,
		"res://assets/art/net_actions_v1/publication.json": NET03,
		"res://assets/art/net_actions_v1/vertical_retake_candidate03.json": NET_PROFILE03,
		"res://tools/test-rod-net-release-v12.ps1": "1163e45c0e31b20656ee09436edb3a58f687857e95cd2cf4c93ba887d7b9331d",
		"res://tools/test.ps1": "82a6fbbcd5e96e493c4a59cd0a95d50e33ca3afba7e72e45678c4d1547441a46",
		_review_main_path(): "b66cd1218da7185cfc19b5165197a1bbc17f330852b5b9e156d3ab6ce5bc9266",
		"res://tests/test_mining_scan_published_four01.gd": "9ee2d8f1b74693f457d9f3074309ea22803025f83cf78fa1228b76fbd03385c6",
		PRIOR_HOLDOUT: PRIOR_HOLDOUT_SHA, UPPER03: UPPER03_SHA, CROWN_AUDIT: CROWN_AUDIT_SHA,
		LANE_FIXTURE: LANE_FIXTURE_SHA, FACE_VARIANT: FACE_VARIANT_SHA,
		FACE_SOURCE: FACE_SOURCE_SHA, PRIOR_FACE: PRIOR_FACE_SHA}, true)
	if not _check(expected_pins8.get("res://scripts/touch_controls.gd") == "fd781b80fcc9530b2db8a76fffce70ce5570c28c7978b77d4c6ace844bc31124",
		"Historical East adapter pin stays exact"):
		return false
	expected_pins8["res://scripts/touch_controls.gd"] = "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
	expected_pins8["res://docs/evidence/e1_touch_emulation_order_20261112/local_touch_release01.json"] = "111fce88f245465a1cab34b07166286fede6af3e32d91b75590e60926e8f7c33"
	expected_pins8["res://tests/test_mining_scan_east_remaining01.gd"] = "a8a40550b96deb8a9add0b0a85c64ef000f0b9d2ad2344b36de9515126ca4978"
	var own_path: String = get_script().resource_path
	expected_pins8[own_path] = FileAccess.get_sha256(own_path)
	for path: String in expected_pins8:
		if not _check(not str(expected_pins8[path]).is_empty()
			and FileAccess.get_sha256(path) == str(expected_pins8[path]), "Pinned East remainder source: " + path):
			return false
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LANE_FIXTURE))
	for path: String in fixture.source_hashes:
		var pin: String = fixture.source_hashes[path]
		if not _check(FileAccess.get_sha256(path) == pin, "Literal pose layer: " + path):
			return false
		expected_pins8[path] = pin
	crown_audit = JSON.parse_string(FileAccess.get_file_as_string(CROWN_AUDIT))
	var audit_pins: Dictionary = crown_audit.source_hashes
	return _check(audit_pins.get("fixture01.json") == LANE_FIXTURE_SHA and audit_pins.get("source.png") == FACE_SOURCE_SHA
		and audit_pins.get("variant_pending01.json") == FACE_VARIANT_SHA
		and crown_audit.has("crown02_stop_x_minus9_incomplete"), "Diagnostic design refers to exact existing poses and facet02")

## Exact paired-stance observer. Private only; run with --only-60.
const PAIR_CONDITIONS := ["center", "first_R2_eligible", "first_collision"]
const PAIR_TOLERANCE := .02
const PAIR_PRIOR_IMAGE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const PAIR_PRIOR_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const PAIR_DELTA := 1.0 / 60.0

func _case8(row: Dictionary) -> bool:
	if not _check(only60 and not case_capture and rate == 60 and view == PAIR_VIEW, "Paired input review uses native 60Hz movement"):
		return false
	var expected_row: String = PAIR_SMALL_ROW if size == Vector2i.ONE else PAIR_LARGE_ROW
	if not _check((size == Vector2i.ONE or size == Vector2i(2, 2)) and expected_row == _pair_declared_row(),
		"Signed one-tile or named two-tile route"):
		return false
	if not await _create_main() or not await _start_private_story("paired_stance_" + str(current_case)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Existing isolated V2 mine"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Generated floor preserved"):
		return false
	var route := _find_route()
	var expected_id: String = "ore:1:1:false:0" if size == Vector2i.ONE else PAIR_LARGE_ID
	if not _check(not route.is_empty() and route.step == Vector2i(PAIR_HEADING) and route.ore.id == expected_id,
		"Actual approach uses the signed generated copper and direction"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var footprint: Rect2i = Grid.footprint(ore)
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _check(geometry.get("valid", false) and _footprint_count(ore_id) == size.x * size.y
		and (size == Vector2i.ONE or geometry.get("source") == PAIR_LARGE_SOURCE),
		"Actual tile ownership and registered optical source"):
		return false
	var face_x: float = float(footprint.position.x if PAIR_HEADING.x > 0 else footprint.end.x) * 32.0
	var reference := Vector2(face_x, Grid.center(route.cell).y)
	var index := PAIR_CONDITIONS.find(probe_condition)
	if not _check(index >= 0, "Signed paired approach distance index"):
		return false
	var requested := Vector2(-float(PAIR_HEADING.x) * float(PAIR_DISTANCES[index]), PAIR_PHASE)
	var goal := reference + requested
	var start := Grid.center(route.far) + Vector2(0, PAIR_PHASE)
	if not _check(main.world.walkable(start) and main.world.walkable(goal), "Matched origin and stance are natively walkable"):
		return false
	if not await driver.walk_to(start, 2.0) or not _pair_walk_axis(start.y, true):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == 0, "Real starter pickaxe input"):
		return false
	var events: int = driver.event_count
	if not _pair_walk_axis(goal.x, false):
		return false
	var feet: Vector2 = main.hero
	if not _check(feet.distance_to(goal) <= PAIR_TOLERANCE and main.actor_direction(main.facing) == view
		and driver.event_count > events and driver.failures.is_empty(), "Final stance from keyboard movement within explicit tolerance"):
		return false
	var selection: Dictionary = main.mining_head_cell_snapshot()
	var preview: Dictionary = main.mining_preview()
	var current: Dictionary = main.bevel_optical(ore, false)
	var prior: Dictionary = _pair_prior_optical(geometry) if size == Vector2i(2, 2) else {}
	if not _check(selection.get("accepted", false) and current.get("valid", false)
		and (size == Vector2i.ONE or prior.get("valid", false)) and main.hero == feet,
		"Both optical masks read at the same native feet with one unchanged logical selection"):
		return false
	var projected_pose := _pair_pose_signature(reference)
	if not _check(not projected_pose.is_empty(), "Recorded exact actor and steel draw transforms"):
		return false
	var reached: Vector2i = selection.reached
	var reference_cell := Grid.cell_at(reference)
	var normalized_cell := reached - reference_cell
	var normalized_footprint := footprint.position - reference_cell
	var head: Vector2 = selection.head
	var feet_row: Vector2i = Grid.cell_at(Vector2(head.x, feet.y))
	var cardinal: Vector2i = Grid.target_cell(feet, PAIR_HEADING)
	if not _check((preview.get("resource_id") == ore_id) == footprint.has_point(reached), "Selection owns the whole exact cell"):
		return false
	if not _check(_in_floor() and not main.ui.modal and main.world.data == canonical.data and _neighbors() == neighbors_before
		and game.get_resource_hp(ore_id, 2) == 2 and _footprint_count(ore_id) == size.x * size.y
		and main.pending_tool_action.is_empty() and main.contact_fx_snapshot().events.is_empty(),
		"No strike, no effects, no HP change or world edit"):
		return false
	row.status = "recorded"
	row.completed = true
	small_rows.append({"case": row.case, "condition": probe_condition, "ore": ore_id, "direction": view,
		"footprint": [footprint.position.x, footprint.position.y, size.x, size.y], "signed_face_relative": [requested.x, requested.y],
		"actual_face_relative": [feet.x - reference.x, feet.y - reference.y], "position_error": feet.distance_to(goal),
		"feet": [feet.x, feet.y], "tolerance": PAIR_TOLERANCE, "input_events_last_segment": driver.event_count - events,
		"draw_rect": geometry.draw_rect, "surface": geometry.get("source"), "selected": selection,
		"reached_relative": [normalized_cell.x, normalized_cell.y], "projected_pose": projected_pose,
		"footprint_relative": [normalized_footprint.x, normalized_footprint.y, size.x, size.y],
		"selection_admits": footprint.has_point(reached), "cardinal": cardinal, "cardinal_admits": footprint.has_point(cardinal),
		"feet_row": feet_row, "feet_row_admits": footprint.has_point(feet_row), "current": current, "prior_same_geometry": prior})
	return true

func _pair_walk_axis(coordinate: float, vertical: bool) -> bool:
	# Use native input for every step. Only a sub-frame final delta is allowed.
	for index: int in range(80):
		var before: Vector2 = main.hero
		var error: float = coordinate - (before.y if vertical else before.x)
		if absf(error) <= PAIR_TOLERANCE * .5:
			break
		driver.steer(Vector2(0, signf(error)) if vertical else Vector2(signf(error), 0))
		driver.dt = minf(PAIR_DELTA, absf(error) / float(main.WALK_SPEED))
		driver.step()
		if main.hero.distance_to(before) < .0001 or not _in_floor() or main.ui.modal:
			break
	driver.release_all()
	driver.dt = PAIR_DELTA
	driver.step()
	var actual: float = main.hero.y if vertical else main.hero.x
	return _check(absf(actual - coordinate) <= PAIR_TOLERANCE * .5 and _in_floor(), "Physical axis reaches matched stance without position assignment")

func _pair_pose_signature(reference: Vector2) -> Array[Dictionary]:
	var pose: Dictionary = main._published_contact_pose()
	var relative: Array[Dictionary] = []
	if not pose.get("valid", false):
		return relative
	for command: Dictionary in pose.commands:
		var record := {"kind": command.kind, "path": command.path, "source": command.source, "depth": command.depth}
		var destination: Rect2 = command.destination
		if command.kind == "equipment":
			var at: Vector2 = command.origin - reference
			record.merge({"origin": [at.x, at.y], "rotation": command.rotation, "factor": command.factor,
				"destination": destination})
		else:
			destination.position -= reference
			record["destination"] = destination
		relative.append(record)
	return relative

func _pair_prior_optical(geometry: Dictionary) -> Dictionary:
	# A/B source pixels under the same K2 projection and unchanged resource geometry.
	var pose: Dictionary = main._published_contact_pose()
	if not pose.get("valid", false):
		return {}
	var head: Dictionary = main.diagnostic8.heads[view]
	var surface: Dictionary = main._sw_surface(geometry).duplicate(true)
	surface.source = PAIR_PRIOR_IMAGE
	surface.source_sha256 = PAIR_PRIOR_SHA
	surface.variant_id = "copper_2x2_large01_take02"
	var rock: Image = main.diagnostic8.source_image(PAIR_PRIOR_IMAGE)
	var steel: Image = main.diagnostic8.source_image(head.source)
	if rock == null or steel == null:
		return {}
	var observer: RefCounted = main.diagnostic8.raster
	for command: Dictionary in pose.commands:
		if command.kind == "equipment" and command.source == head.command_source:
			return main.diagnostic8._measure(observer._head_mask(command, head, steel),
				observer._surface_mask(geometry.draw_rect, surface, rock), command, pose.commands,
				geometry.draw_rect, pose.working_edge, false)
	return {}

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private session restored")
	var after := _hashes()
	if not source_before.is_empty():
		_check(after == source_before, "Signed sources preserved")
	_check(small_rows.size() == 3 and only60, "Three physically matched points in each run")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema": "lv_mining_paired_stance01", "passed": failures.is_empty(),
		"view": view, "restored": restored, "checks": checks, "failures": failures, "cases": small_rows,
		"sources_before": source_before, "sources_after": after, "normal_publication": false}, "\t", true, true))
	file.close()
	quit(0 if failures.is_empty() else 1)
