extends "res://tests/test_mining_head_cell_published01.gd"

const NW_REVIEW := "res://tests/review_main_mining_northwest_recovery01.gd"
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
	branch_scope = OS.get_environment("LUNAVALE_MINING_NW_BRANCH_SCOPE")
	branch_offset = OS.get_environment("LUNAVALE_MINING_NW_BRANCH_OFFSET").to_float()
	tested_tier = NW_TEST_MATERIALS.find(OS.get_environment("LUNAVALE_MINING_NW_TIER"))
	if tested_tier < 0:
		push_error("Select one of the four real materials")
		quit(2)
		return
	if branch_scope not in ["sweep","admitted","free"] or branch_offset not in [-2.0,0.0,2.0]:
		push_error("Choose branch sweep/admitted/free and offset -2/0/2")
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
	expected_pins8[NW_REVIEW] = BRANCH_CONTROLLER_PIN
	expected_pins8[BRANCH_ARCHIVE] = BRANCH_ARCHIVE_PIN
	expected_pins8.merge(NW_TIER_PINS,true)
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
	if not _check(only60 and rate == 60 and view == "up_left" and branch_offset == -2.0 and tested_tier in [0,2],
		"Northwest continuous matrix at 60Hz, starter/iron and signed boundary lanes"):
		return false
	if prior_cases.is_empty() and not _branch_load_baseline():
		return false
	branch_scope = "admitted" if probe_condition == "first_R2_eligible" else "free"
	if probe_condition == "first_collision":
		branch_offset = 2.0
		prior_cases.clear()
		if not _branch_load_baseline():
			return false
	return await _nw_branch_strike(row)

func _nw_sweep(row: Dictionary) -> bool:
	if not await _create_main() or not await _start_private_story("northwest_sweep_" + str(current_case)) or not _nw_advance_equipment():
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
	var lane: float = NW_STEPS[probe_condition] + branch_offset
	var start := Grid.center(route.far) + tangent * lane
	if not _check(await driver.walk_to(start, 2.0) and main.hero.distance_to(start) <= 2.0 and _in_floor(), "Native input to exterior lane"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == tested_tier, "Actual key4 selects the purchased pickaxe"):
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
			"admitted":preview.get("resource_id") == ore_id, "working_edge":pose.get("working_edge"),"branch":pose.get("nw_branch"),"shift":pose.get("nw_shift"),
			"valid":unpartitioned.get("valid", false) and ordered.get("valid", false),
			"source_gap":unpartitioned.get("nearest_gap"), "ordered_gap":ordered.get("nearest_gap"),
			"target_after":ordered_after, "covered_by_target":ordered.get("covered_by_later_target"),
			"visible_steel":ordered.get("visible_after_own_actor"), "collision":stopped, "ore_collision":stopped_by_ore})
		if stopped or not _in_floor() or main.ui.modal:
			break
	driver.release_all()
	driver.step()
	if not _branch_verify_sweep(samples,lane):
		return false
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
	_check(small_rows.size() == 3 and small_images.size() == (99 if capture else 0) and not sticky_focus_lost,
		"Complete three 33-frame gestures, original focus retained")
	var report := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if report == null:
		quit(2)
		return
	report.store_string(JSON.stringify({"schema":"lv_private_nw_continuous01", "technical_passed":failures.is_empty(),
		"scope":"continuous","capture":capture,"images":small_images,"lanes":[-7,7],"view":view, "tier":tested_tier, "material":NW_TEST_MATERIALS[tested_tier], "footprint":size, "checks":checks, "technical_failures":failures,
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


const BRANCH_ARCHIVE := "res://docs/evidence/e1_mining_published_four_20261111/northwest_shared01/alignment01/native_northwest_alignment_probes01.zip"
const BRANCH_ARCHIVE_PIN := "c299776f48c1f9f7e02f16ba530fc15d1d2fb9b69aa7e87ce1f2eee14ec93c05"
const BRANCH_CONTROLLER_PIN := "d2da37a5925ecd84dc74a0b3114349f1924042b585e21a0a38b68a72399815e5"
var branch_scope := ""
var branch_offset := 0.0
var prior_cases: Dictionary = {}

func _branch_load_baseline() -> bool:
	var archive := ZIPReader.new()
	if not _check(FileAccess.get_sha256(BRANCH_ARCHIVE) == BRANCH_ARCHIVE_PIN and archive.open(BRANCH_ARCHIVE) == OK, "Signed original stance and cell archive"):
		return false
	var dimensions := "%dx%d" % [size.x,size.y]
	var folder := "combined01/" + dimensions if size == Vector2i.ONE else "combined02/" + dimensions
	if branch_offset != 0.0:
		folder = "dense01/%d_%s" % [int(branch_offset),dimensions]
	var raw: Dictionary = JSON.parse_string(archive.read_file(folder + "/native/report01.json").get_string_from_utf8())
	archive.close()
	for row: Dictionary in raw.cases:
		prior_cases[float(row.lane)] = row
	return _check(prior_cases.size() == 3, "Three archived real walking routes")

func _branch_verify_sweep(samples: Array[Dictionary], lane: float) -> bool:
	var original: Array = prior_cases[lane].samples
	if not _check(original.size() == samples.size(), "Same number of physical positions"):
		return false
	for i: int in range(samples.size()):
		var before: Dictionary = original[i]
		var after: Dictionary = samples[i]
		var feet := Vector2(float(before.feet[0]),float(before.feet[1]))
		var current := Vector2(float(after.feet[0]),float(after.feet[1]))
		if not _check(feet.distance_to(current) < .002 and str(after.selected.reached) == str(before.selected.reached)
			and str(after.selected.requested) == str(before.selected.requested) and after.admitted == before.admitted
			and after.collision == before.collision and after.ore_collision == before.ore_collision,
			"Same feet, cells, transaction admission and collision for the full input frame"):
			return false
		if not _check(after.valid and after.ordered_gap != null and after.source_gap == after.ordered_gap and ((after.ordered_gap == 0) == after.admitted)
			and after.branch == ("admitted" if after.admitted else "free"), "Projected contact agrees with unchanged admitted or free branch"):
			push_error("Lane %d step %d admitted=%s gap=%s shift=%s feet=%s" % [int(lane),after.step,str(after.admitted),str(after.ordered_gap),str(after.shift),str(after.feet)])
			return false
	return true

func _branch_choose_stance(lane: float) -> Dictionary:
	var fallback := {}
	for row: Dictionary in prior_cases[lane].samples:
		if row.collision or row.admitted != (branch_scope == "admitted"):
			continue
		if row.admitted:
			return row
		fallback = row
	return fallback

func _branch_check_pose(summary: Dictionary, intent: Dictionary) -> bool:
	var family: RefCounted = main.active_mining_family
	var elapsed: float = main.tool_timeline_elapsed()
	var key: int = family.key_for_elapsed(elapsed)
	var phase: float = family.phase_for_elapsed(elapsed)
	var pose: Dictionary = main.nw_live_pose(main.hero,phase)
	var plan: Dictionary = main.nw_current_plan()
	if not _check(pose.get("valid",false) and pose.nw_branch == branch_scope and plan.sequence == int(intent.sequence),
		"Native draw uses the same presentation branch and captured action sequence"):
		return false
	var original: Dictionary = pose.nw_original
	var signed_source: String = main.nw_tier_heads[tested_tier].source
	if not _check(family.texture(signed_source) != null and family.snapshot().intent.tier == tested_tier,
		"Captured material owns its original runtime texture"):
		return false
	var shift: Vector2 = pose.nw_shift
	var old_body: Array = original.commands.filter(func(c): return c.kind == "body")
	var new_body: Array = pose.commands.filter(func(c): return c.kind == "body")
	var original_tools: Array = original.commands.filter(func(c): return c.kind == "equipment")
	var current_tools: Array = pose.commands.filter(func(c): return c.kind == "equipment")
	if not _check(old_body.size() == 1 and not new_body.is_empty() and original_tools.size() == current_tools.size(),
		"Literal body atlas and rigid equipment segments preserved"):
		return false
	var reference: Dictionary = old_body[0]
	var feet_unchanged := new_body == old_body if shift == Vector2.ZERO else true
	if shift != Vector2.ZERO:
		var soles := 0
		for line: Dictionary in new_body:
			var y: float = line.destination.position.y - reference.destination.position.y
			if y < main.NW_PLANTED_ROW:
				continue
			soles += 1
			var source_y: float = reference.source.position.y + floorf((y+.5) * reference.source.size.y / reference.destination.size.y)
			feet_unchanged = feet_unchanged and line.path == reference.path and line.depth == reference.depth \
				and line.source.position.x == reference.source.position.x and line.source.position.y == source_y \
				and line.destination.position.x == reference.destination.position.x
		feet_unchanged = feet_unchanged and soles == int(reference.destination.size.y - main.NW_PLANTED_ROW)
	var rigid := true
	var delta := 0.0
	for i: int in range(original_tools.size()):
		var before: Dictionary = original_tools[i]
		var after: Dictionary = current_tools[i]
		var angle: float = after.rotation - before.rotation
		if i == 0:
			delta = angle
		rigid = rigid and is_equal_approx(angle,delta) and before.origin + shift == after.origin
		rigid = rigid and before.path == after.path and after.path == signed_source and before.source == after.source and before.factor == after.factor \
			and before.destination == after.destination and before.depth == after.depth
	var secondary_active: bool = pose.nw_resolved_sample.sockets.secondary_active
	if not _check(feet_unchanged and rigid and pose.primary_error <= 2.0 and (not secondary_active or pose.secondary_error <= 2.0)
		and (absf(rad_to_deg(delta)) <= (42.001 if branch_scope == "free" else 16.001)) and (elapsed < (.450 if branch_scope == "free" else .246) - .000001 or shift == Vector2.ZERO),
		"Both grips and four planted rows preserved, same gear geometry, exact recovery"):
		return false
	if key == 2:
		var projection: Dictionary = main._published_contact_pose()
		if not _check(projection.commands == pose.commands, "The native draw and measured impact use the same commands in K2"):
			return false
	summary.ticks += 1
	summary.keys[key] = true
	summary.max_primary = maxf(summary.max_primary,pose.primary_error)
	if secondary_active:
		summary.max_secondary = maxf(summary.max_secondary,pose.secondary_error)
	summary.max_shift = maxf(summary.max_shift,shift.length())
	summary.max_angle = maxf(summary.max_angle,absf(rad_to_deg(delta)))
	return true

func _nw_branch_strike(row: Dictionary) -> bool:
	if not await _create_main() or not await _start_private_story("northwest_sweep_" + str(current_case)) or not _nw_advance_equipment():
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
	var lane := 7.0 if probe_condition == "first_collision" else -7.0
	var start := Grid.center(route.far) + tangent * lane
	if not _check(await driver.walk_to(start, 2.0) and main.hero.distance_to(start) <= 2.0 and _in_floor(), "Native input to exterior lane"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.tool == 3 and game.equipment == tested_tier, "Actual key4 selects the purchased pickaxe"):
		return false
	driver.dt = 1.0 / rate
	var step_size: Vector2 = heading * float(main.WALK_SPEED) * driver.dt
	var signed_target := _branch_choose_stance(lane)
	var stopped := false
	var stopped_by_ore := false
	var samples: Array[Dictionary] = []
	driver.steer(heading)
	for i: int in range(int(signed_target.step)):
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
	var feet: Vector2 = main.hero
	var recorded := Vector2(float(signed_target.feet[0]), float(signed_target.feet[1]))
	var final: Dictionary = samples.back()
	if not _check(not stopped and feet.distance_to(recorded) < .002 and samples.size() == int(signed_target.step)
		and final.admitted == signed_target.admitted and final.valid and ((final.ordered_gap == 0) == final.admitted)
		and str(final.selected.reached) == str(signed_target.selected.reached),
		"Exact prior feet/cell and corrected projection in the native stance"):
		push_error("Actual native lane %d step %d gap %s" % [int(lane),int(signed_target.step),str(final.ordered_gap)])
		return false
	var boundary_label := "free_minus7" if probe_condition == "center" else "hit_minus7" if probe_condition == "first_R2_eligible" else "free_plus7"
	var capture_label := "nw_%s_%dx%d_%s" % [NW_TEST_MATERIALS[tested_tier],size.x,size.y,boundary_label]
	if case_capture and not _check(DisplayServer.window_is_focused() and not sticky_focus_lost,"Focus before original continuous frames"):
		return false
	if not await _nw_capture_frame(capture_label,0):
		return false
	await driver.tap_key(KEY_SPACE)
	if not await _nw_capture_frame(capture_label,1):
		return false
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	var plan: Dictionary = main.nw_current_plan().duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.tier == tested_tier and main.active_mining_family != null and int(main.pending_tool_action.get("strength",-1)) == 1 + tested_tier
		and plan.branch == branch_scope and plan.cell == final.selected.reached and plan.target_id == (ore_id if final.admitted else ""),
		"Space starts every gesture before optional captured presentation, with original reached cell"):
		return false
	var copper_before: int = game.count("copper")
	var xp_before: int = int(game.skills.get("mining",0))
	var debit := 0.0
	var consumed := 0
	var contact: Dictionary = {}
	var pose_audit := {"ticks":0,"keys":{},"max_primary":0.0,"max_secondary":0.0,"max_shift":0.0,"max_angle":0.0}
	nw_recovery_rows.clear()
	if branch_scope == "free" and not _nw_verify_recovery(ore):
		return false
	for tick: int in range(ceili(.475 * rate) + 2):
		var expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += expected - float(game.energy)
		if not await _nw_capture_frame(capture_label,tick+2):
			return false
		if main.active_mining_family != null:
			if not _check(main.nw_current_plan() == plan and main.active_work_intent == intent, "Visual branch and gameplay intent immutable across native clock"):
				return false
			if not _branch_check_pose(pose_audit,intent) or (branch_scope == "free" and not _nw_verify_recovery(ore)):
				return false
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
			var ordering: bool = geometry.sort_position.y > feet.y
			contact = {"source":main.bevel_optical(ore,false),"ordered":main.bevel_optical(ore,ordering),"tick":tick+1}
	var events: Array = main.contact_fx_snapshot().events
	var hit: bool = signed_target.admitted
	if not _nw_idle_after_free():
		return false
	var hp: int = game.get_resource_hp(ore_id,2)
	var hp_expected := maxi(0,2 - 1 - tested_tier) if hit else 2
	var depleted := hp_expected == 0
	var copper_delta: int = game.count("copper") - copper_before
	var xp_delta: int = int(game.skills.get("mining",0)) - xp_before
	if not _check(consumed == 1 and hp == hp_expected and is_equal_approx(debit,4.0 if hit else 0.0)
		and copper_delta == int(depleted) and xp_delta == (8 if depleted else 0)
		and _footprint_count(ore_id) == (0 if depleted else size.x * size.y) and game.removed.has(ore_id) == depleted
		and events.size() == int(hit) and main.hero == feet and _in_floor() and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"One original HP/cost/target or free swing without cost and with the same feet, occupancy, floor and neighbors"):
		return false
	if not _check(pose_audit.keys.size() == 5 and contact.ordered.valid and contact.ordered.nearest_gap != null
		and ((contact.ordered.nearest_gap == 0) == hit)
		and (not hit or (events[0].visual_status == "closed_contact" and events[0].marks_after == events[0].marks_before + 1
			and str(events[0].witness.intent.cell) == str(intent.cell) and events[0].witness.captured_tier == tested_tier
			and events[0].witness.gear_source == main.nw_tier_heads[tested_tier].source)),
		"Five native keys, visible steel and exactly one mark on an admitted hit; no visual contact on the free swing"):
		return false
	row.case = capture_label
	row.status = "executed"
	row.completed = true
	small_rows.append({"case":row.case,"condition":boundary_label,"view":view,"lane":lane,"draw_rect":geometry.draw_rect,"ore":ore_id,"surface":source,"feet":[feet.x,feet.y],
		"before_gap":signed_target.ordered_gap,"selected_cell":final.selected.reached,"stance_step":signed_target.step,
		"plan":plan,"contact":contact,"hp":hp,"debit":debit,"events":events,"pose_audit":pose_audit,"recovery":nw_recovery_rows.duplicate(true),
		"gear_source":main.nw_tier_heads[tested_tier].source,"strength":1+tested_tier,"copper_delta":copper_delta,"xp_delta":xp_delta})
	return true

const NW_TIER_PINS := {
	"res://docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/nw_tier_geometry01.json":"8e0e3dd7405c06a1f215143818e8a8b161870e92c7d98263cbe1c6f226894228",
	"res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json":"fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
	"res://assets/art/action_v6/mining_publication.json":"e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b",
	"res://assets/art/action_v6/mining_northwest_projection01/tool01/source02.png":"b17b0e62732ba2e138b5cd5afb3bfb5c9d74a0b32354094112723287984b15ed",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/NW/native_sources01/nw-copper03/full.png":"b98b556d4a2c52f172c5263f4f0b5b89720b807d1a5ecf42579ba5d634b0d24e",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/NW/native_sources01/nw-iron03/full.png":"76754712860e733f7e94ddad2aaec11e10e1d41eb1dc7e22b2d06fc4d3448bfa",
	"res://assets/art/action_v6/mining_lunavale_tiers03_expansion01/NW/native_sources01/nw-lunar03/full.png":"0611d49bd9ba32ed9996190b599c92e0e543b158d5ae127288f215882e9ffd96",
}

const NW_TEST_MATERIALS := ["starter","copper","iron","lunar"]
const NW_TEST_COSTS := [{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2}]
var tested_tier := -1

func _nw_advance_equipment() -> bool:
	for level: int in range(tested_tier):
		var price := 100 * (level + 1)
		var cost: Dictionary = NW_TEST_COSTS[level]
		var receipt := "review:nw_tiers:%d:%d:%d" % [tested_tier,current_case,level]
		var reward: Dictionary = game.grant_reward(receipt,{"source":"story","items":cost,"money":price},false)
		var before_money: int = game.money
		var before_items := {}
		for item: String in cost:
			before_items[item] = game.count(item)
		if not _check(reward.get("success",false) and game.upgrade() and game.equipment == level + 1 and game.money == before_money - price,
			"Real equipment purchase from a private story reward"):
			return false
		for item: String in cost:
			if not _check(game.count(item) == int(before_items[item]) - int(cost[item]), "Original upgrade recipe cost " + item):
				return false
	return _check(game.equipment == tested_tier and main.nw_tiers_ready, "Actual upgraded tier and every signed atlas available")

func _nw_capture_frame(label: String, tick: int) -> bool:
	if not case_capture:
		return true
	if not await _small_capture(label + "_%02d" % tick):
		return false
	var record: Dictionary = small_images.back()
	var active: bool = main.active_mining_family != null and main.tool_action_timer > 0
	var elapsed: float = main.tool_timeline_elapsed()
	record.merge({"tick":tick,"elapsed":elapsed,"actor_feet":main.hero,"focused":DisplayServer.window_is_focused(),
		"animation_key":main.active_mining_family.key_for_elapsed(elapsed) if active else -1,
		"action_active":active,"case":label,"material":NW_TEST_MATERIALS[tested_tier]},true)
	return true

var nw_recovery_rows: Array[Dictionary] = []

func _nw_visible_over_ore(pose: Dictionary, ore: Dictionary) -> int:
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not geometry.get("valid",false):
		return -1
	if geometry.sort_position.y > main.hero.y:
		return 0
	var surface: Dictionary = main._sw_surface(geometry)
	var stone: Image = main._observe_image(surface.source)
	if stone == null or surface.source != geometry.source:
		return -1
	var observer: RefCounted = main.diagnostic8.raster
	var terrain: Dictionary = observer._surface_mask(geometry.draw_rect,surface,stone)
	var origin := Vector2i(geometry.draw_rect.position)
	var visible := {}
	for tool: Dictionary in pose.commands:
		if tool.kind != "equipment":
			continue
		var image: Image = main._observe_image(tool.path)
		if image == null:
			return -1
		var rotation: float = tool.rotation
		var scale: float = tool.factor
		var bounds: Rect2 = tool.destination
		var tool_origin: Vector2 = tool.origin
		var minimum := Vector2.INF
		var maximum := -Vector2.INF
		for corner: Vector2 in [bounds.position,bounds.end,Vector2(bounds.position.x,bounds.end.y),Vector2(bounds.end.x,bounds.position.y)]:
			var point := tool_origin + corner.rotated(rotation)*scale
			minimum = minimum.min(point)
			maximum = maximum.max(point)
		for y: int in range(floori(minimum.y),ceili(maximum.y)):
			for x: int in range(floori(minimum.x),ceili(maximum.x)):
				var pixel := Vector2i(x,y)
				if not terrain.has(pixel-origin):
					continue
				var native := (Vector2(pixel) + Vector2(.5,.5) - tool_origin).rotated(-rotation)/scale
				if not bounds.has_point(native):
					continue
				var source: Rect2 = tool.source
				var sample := Vector2i((source.position+(native-bounds.position)*source.size/bounds.size).floor())
				if image.get_pixelv(sample).a <= 0:
					continue
				var own: Dictionary = observer._head_visible(pixel,pose.commands,tool,Callable(main,"_observe_image"))
				if not own.get("valid",false):
					return -1
				if own.visible:
					visible[pixel] = true
	return visible.size()

func _nw_verify_recovery(ore: Dictionary) -> bool:
	var family: RefCounted = main.active_mining_family
	var age: float = main.tool_timeline_elapsed()
	var key: int = family.key_for_elapsed(age)
	var pose: Dictionary = main.nw_live_pose(main.hero,family.phase_for_elapsed(age))
	if not _check(pose.get("valid",false) and pose.nw_branch == "free","Free sequence produces native recovery pose"):
		return false
	var count := _nw_visible_over_ore(pose,ore)
	var rotations: Array = pose.commands.filter(func(c): return c.kind == "equipment").map(func(c): return float(c.rotation))
	if not _check(count == 0 and not rotations.is_empty(),"No visible part of free equipment paints over copper on any active tick"):
		push_error("Free visible tool over copper at K%d, age %.3f: %d" % [key,age,count])
		return false
	if key == 4 and age >= .450 - .000001:
		var original: Array = pose.nw_original.commands.filter(func(c): return c.kind == "body")
		var actual: Array = pose.commands.filter(func(c): return c.kind == "body")
		if not _check(pose.nw_shift == Vector2.ZERO and actual == original,
			"Full original body is back before the action transitions to idle"):
			return false
	var angle: float = rotations.front()
	var last: Dictionary = nw_recovery_rows.back() if not nw_recovery_rows.is_empty() else {}
	if key == 4 and last.get("key",-1) == 3:
		if not _check(absf(rad_to_deg(wrapf(angle - float(last.angle),-PI,PI))) <= 18.0,
			"Recovery changes absolute tool direction by at most eighteen degrees at K3/K4"):
			return false
	nw_recovery_rows.append({"age":age,"key":key,"angle":angle,"shift":pose.nw_shift,"overlap_px":count,
		"original_body":pose.nw_shift == Vector2.ZERO,"primary":pose.primary_error,
		"secondary":pose.secondary_error if pose.nw_resolved_sample.sockets.secondary_active else null})
	return true

func _nw_idle_after_free() -> bool:
	if branch_scope != "free":
		return true
	var landed := 0
	for row: Dictionary in nw_recovery_rows:
		if row.key == 4 and row.original_body:
			landed += 1
	return _check(landed >= 2 and main.active_mining_family == null and main.tool_action_timer == 0.0
		and main.motion_snapshot().state == "idle", "Original body settles for two sampled K4 ticks before native idle")
