extends "res://tests/test_mining_west_lattice_tiers01.gd"

const WEST_SHARED_CONTROLLER := "res://tests/review_main_mining_west_shared_tiers01.gd"
const WEST_SHARED_SMALL := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png"
const WEST_SHARED_LARGE := "res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png"
const WEST_SHARED_PINS := {
	"res://tests/test_mining_west_lattice_tiers01.gd": "ce0d024602f457f378e893d21823e9a014fa77d8c54c3bee8ab07ef996075610",
	"res://tests/review_main_mining_west_shared_tiers01.gd": "bd057b099c8dbec940576e42d8a37d97d1f4176d0a312942bc42dd431cbe06e1",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/native_west_tiers01.json": "7c4d81f9c3b41462020f6769ec7f6d52cb371c02f597e44ed810066e1286be64",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/shared_copper01/receipt01.json": "481f7c3405c3c7188f235bc38889d095c82a8f077a449d7f8c93c0300b27b00d",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/source.png": "52e90122384045f69e01f1b964dead1e13a5866b7bd2647e2c35f18722e63e21",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/small/variant_pending01.json": "a9e676e6f96746904028e31a83904b2df5a9dfdf49680712efeaa01880ff7355",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/source.png": "71fcf8278516bcce2652b17aee14b08e3ba4008259384625929ea8c5a8684303",
	"res://assets/art/tile_resources_v1/private_east_contact_pilot01/large/variant_pending01.json": "faa3b18fe9c186b3ab37cc4e16f3f556e55867db3ca643b9480c31175dead45c",
}

func _review_main_path() -> String:
	return WEST_SHARED_CONTROLLER if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in WEST_SHARED_PINS:
		if not _check(FileAccess.get_sha256(path) == WEST_SHARED_PINS[path], "Exact shared copper and West source: " + path):
			return false
		expected_pins8[path] = WEST_SHARED_PINS[path]
	return true

func _case8(row: Dictionary) -> bool:
	if not _check(only60 and rate == 60 and west_tier_matrix.has(west_row) and view == "left", "West tiers use the signed 60Hz route matrix"):
		return false
	if not await _create_main() or (case_capture and not await _acquire_focus()):
		return false
	caption.visible = false
	if not await _start_private_story("west_tier_" + str(current_case)) or not _advance_west_equipment():
		return false
	if not _check(main._sword_selected and main._net_selected and main._rod_selected and game.equipment == tested_tier and main.west_tiers_ready, "Actual published families, equipped tier and validated texture/steel"):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Signed V2 mine is isolated to the private story"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Real unedited mine layout"):
		return false
	var signed_stance: Dictionary = west_tier_matrix[west_row][probe_condition]
	var route: Dictionary = _find_route()
	if not _check(not route.is_empty() and route.step == Vector2i.LEFT and route.ore.id == signed_stance.ore, "Signed original copper and West approach"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var requested := Vector2(float(signed_stance.feet[0]), float(signed_stance.feet[1]))
	var stage := Vector2(Grid.center(route.far).x, requested.y)
	if not _check(main.world.walkable(stage) and main.world.walkable(requested), "Subpixel stance is physically walkable"):
		return false
	if not await driver.walk_to(stage, 2.0) or not _pair_walk_axis(requested.y, true):
		return false
	await driver.tap_key(KEY_4)
	if not _pair_walk_axis(requested.x, false):
		return false
	var feet: Vector2 = main.hero
	var expected_hit: bool = signed_stance.expected_admission
	var expected_shift := Vector2(float(signed_stance.expected_x_shift), 0.0)
	var expected_cell := Vector2i(int(signed_stance.cell[0]), int(signed_stance.cell[1]))
	var selection: Dictionary = main.mining_head_cell_snapshot()
	var before: Dictionary = main.bevel_optical(ore, false)
	if not _check(feet.distance_to(requested) <= .02 and main.actor_direction(main.facing) == "left"
		and main.tool == 3 and main.tile_resource_pose(ore).get("source") == (WEST_SHARED_SMALL if size == Vector2i.ONE else WEST_SHARED_LARGE)
		and selection.get("reached") == expected_cell and before.get("valid", false)
		and (before.get("nearest_gap") == 0.0) == expected_hit
		and (main.mining_preview().get("resource_id") == ore_id) == expected_hit,
		"Real keyboard reaches exact same lane; signed cell, copper and optical result agree"):
		return false
	var name := "west_%s_%s_%s" % [west_row, MATERIALS[tested_tier], probe_condition]
	row.case = name
	var frames: Array[Dictionary] = []
	var resting: Dictionary = main.motion_snapshot()
	if not _check(main.tool_action_timer == 0.0 and not main.sword_active and not main.walking and main.pending_tool_action.is_empty(), "Neutral pose before Space"):
		return false
	if not await _cycle_record(frames, name, -1, -1, feet, resting, {}, {}):
		return false
	var copper_before: int = game.count("copper")
	var xp_before: int = int(game.skills.get("mining", 0))
	var event_count: int = main.contact_fx_snapshot().events.size()
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.heading == Vector2.LEFT and intent.tier == tested_tier
		and int(main.pending_tool_action.get("strength", -1)) == 1 + tested_tier and not main.pending_tool_action.is_empty() and main.active_mining_family != null
		and is_equal_approx(main.tool_timeline_duration(), CYCLE_DURATION) and is_equal_approx(main.tool_timeline_contact(), CYCLE_CONTACT),
		"Real Space captures one normal West action on the 475/140ms clock"):
		return false
	var debit := 0.0
	var consumed := 0
	var contact_tick := -1
	var visited_keys: Dictionary = {}
	var snapshots: Array[Dictionary] = []
	for tick: int in range(ceili(CYCLE_DURATION * rate) + 1):
		if tick > 0:
			var energy: float = _expected_energy_after_tick(driver.dt)
			var pending: bool = not main.pending_tool_action.is_empty()
			driver.step()
			debit += energy - float(game.energy)
			if pending and main.pending_tool_action.is_empty():
				consumed += 1
				contact_tick = tick
		var motion: Dictionary = main.motion_snapshot()
		if not _check(main.hero == feet and _in_floor() and not main.ui.modal and main.actor_direction(main.facing) == "left", "No movement, UI or view jump inside the committed cycle"):
			return false
		if main.active_mining_family == null:
			if not _check(tick == ceili(CYCLE_DURATION * rate) and main.tool_action_timer == 0.0 and not main.walking, "Exact end returns to idle"):
				return false
			if not await _cycle_record(frames, name, tick, -1, feet, motion, {}, {}):
				return false
			break
		var elapsed: float = main.tool_timeline_elapsed()
		var key := 0
		for index in range(1, CYCLE_KEYS.size()):
			if elapsed >= CYCLE_KEYS[index]:
				key = index
		var observation: Dictionary = main.mining8_pose_snapshot()
		var pose: Dictionary = observation.get("pose", {})
		var native: Dictionary = main.active_mining_family.resolve(float(motion.phase), feet, 47.0, "left", tested_tier, main.world.region)
		if not _check(native.get("valid", false) and pose.get("valid", false) and observation.get("native_key") == key
			and observation.get("captured_tier") == tested_tier and main.mining_head_cell_snapshot().get("reached") == expected_cell,
			"Literal clock, active clip, immutable tier and cell match every rendered tick"):
			return false
		var support: Dictionary = _cycle_support(pose)
		if not _check(not support.is_empty() and absf(float(support.y) - feet.y) <= 3.0, "Body source has a projected support pixel near the fixed foot height"):
			return false
		if key == 2:
			var unshifted: Dictionary = main.west_tier_unshifted_pose(feet, tested_tier)
			if not _check(pose.get("west_display_tier") == tested_tier and pose.get("west_gear_source") == main.west_tier_paths[tested_tier], "K2 uses the exact captured tier texture"):
				return false
			if not _cycle_check_k2(pose, unshifted, support, expected_shift, observation):
				return false
		else:
			if not _check(observation.get("mode") == "literal_published_normal" and pose == native.prepared,
				"Unchanged original K0/K1/K3/K4 body, rigid gear, layering and grips"):
				return false
		visited_keys[key] = true
		snapshots.append({"tick":tick, "key":key, "elapsed":elapsed, "support":support, "body_mode":observation.mode})
		if not await _cycle_record(frames, name, tick, key, feet, motion, pose, support):
			return false
	var events: Array = main.contact_fx_snapshot().events.slice(event_count)
	var hp: int = game.get_resource_hp(ore_id, 2)
	if not _check(visited_keys.size() == 5 and frames.size() == 31 and contact_tick == ceili(CYCLE_CONTACT * rate) and consumed == 1
		and main.pending_tool_action.is_empty() and main.active_work_intent.is_empty() and driver.failures.is_empty(), "All five keys, one contact event clock and full recovery"):
		return false
	var expected_hp := maxi(0, 2 - (1 + tested_tier)) if expected_hit else 2
	var depleted := expected_hp == 0
	var copper_delta: int = game.count("copper") - copper_before
	var xp_delta: int = int(game.skills.get("mining", 0)) - xp_before
	if not _check(is_equal_approx(debit, 4.0 if expected_hit else 0.0) and hp == expected_hp and events.size() == int(expected_hit)
		and copper_delta == int(depleted) and xp_delta == (8 if depleted else 0)
		and _footprint_count(ore_id) == (0 if depleted else size.x * size.y) and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"One paid hit or free miss; deplete all cells, one copper, eight XP, neighbors conserved"):
		return false
	if expected_hit:
		var event: Dictionary = events[0]
		if not _check(event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1,
			"Actual hit resolves a fresh closed visual witness and one mark"):
			return false
		if tested_tier > 0 and not _check(event.witness.get("display_tier") == tested_tier and event.witness.get("gear_source") == main.west_tier_paths[tested_tier], "Fresh native hit reads that tier metal mask"):
			return false
	row.status = "executed"
	row.completed = true
	small_rows.append({"case":name, "feet":feet, "requested":requested, "signed_stance":signed_stance, "cell":expected_cell, "tier":tested_tier, "material":MATERIALS[tested_tier],
		"footprint":size, "route":west_row, "stone_source":(WEST_SHARED_SMALL if size == Vector2i.ONE else WEST_SHARED_LARGE), "gear_source":main.west_tier_paths[tested_tier], "copper_delta":copper_delta, "xp_delta":xp_delta,
		"expected_shift":expected_shift, "hp":hp, "debit":debit, "contact_tick":contact_tick, "hit_events":events,
		"frames":frames, "key_support_trace":snapshots, "pre_strike_optical":before})
	return true

