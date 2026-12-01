extends "res://tests/test_mining_west_shared_copper01.gd"

const PAIR_VIEW := "left"
const PAIR_SMALL_ROW := "single"
const PAIR_LARGE_ROW := "top"
const PAIR_LARGE_ID := "ore:1:1:false:1"
const PAIR_LARGE_SOURCE := LATTICE_SOURCE_LARGE
const PAIR_PHASE := 5.84
const PAIR_DISTANCES := [20.25, 21.0, 21.75]
const PAIR_HEADING := Vector2.LEFT

func _pair_declared_row() -> String:
	return west_row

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
	return _lattice_validate_pair(small_rows.back())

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

func _lattice_validate_pair(record: Dictionary) -> bool:
	var old: Dictionary = lattice_pair_cases.get(record.case, {})
	if not _check(not old.is_empty() and record.signed_face_relative == old.signed_face_relative
		and Vector2i(int(record.reached_relative[0]), int(record.reached_relative[1])) == Vector2i(int(old.reached_relative[0]), int(old.reached_relative[1])) and record.selection_admits == old.selection_admits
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
