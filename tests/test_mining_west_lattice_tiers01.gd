extends "res://tests/test_mining_west_lattice_planted_wayfinding01.gd"

const WEST_TIER_TEST_PINS := {
	"res://tests/test_mining_west_lattice_continuous_wayfinding01.gd": "b99706db481e22185f491d701fa60ab52b4396c36dcbcabcd01b4b2e017932ee",
	"res://tests/test_mining_west_lattice_planted_wayfinding01.gd": "2a1c7680ccfb5f636b891cb01e0873fd07d35d2444a06b89ab1f3dad56d008ba",
	"res://tests/review_main_mining_west_lattice_tiers01.gd": "e03133befd5fb61c909cddc0cb91f43863ea27b11871f3ca0a4056b353018556",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/west_tier_stances01.json": "80eeb5b5e94881bf5ada799385437aab7275d2afaccc1b121633b7d222c41f50",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/native_west_cycles01.json": "6d00f7b9ac5ae5bd4d0be7fc35837ef84c264638a5505ebfd72c4e38551adacd",
}

const WEST_TIER_REVIEW := "res://tests/review_main_mining_west_lattice_tiers01.gd"
const WEST_TIER_STANCES := "res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/continuous01/planted01/tiers01/west_tier_stances01.json"
const MATERIALS := ["starter", "copper", "iron", "lunar"]
const COSTS := [{"copper":5, "wood":4}, {"iron":6, "wood":6}, {"crystal":8, "gear":2}]

var tested_tier := -1
var west_tier_matrix: Dictionary = {}

func _run() -> void:
	tested_tier = MATERIALS.find(OS.get_environment("LUNAVALE_MINING_REVIEW_WEST_MATERIAL"))
	if tested_tier < 0:
		push_error("West material must be starter, copper, iron or lunar")
		quit(2)
		return
	await super._run()

func _review_main_path() -> String:
	return WEST_TIER_REVIEW if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in WEST_TIER_TEST_PINS:
		if not _check(FileAccess.get_sha256(path) == WEST_TIER_TEST_PINS[path], "Exact West tier source: " + path):
			return false
		expected_pins8[path] = WEST_TIER_TEST_PINS[path]
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string(WEST_TIER_STANCES))
	if not _check(fixture is Dictionary and fixture.schema == "lv_west_tier_stances01" and fixture.routes.size() == 3, "Signed routes use archived original generated stances"):
		return false
	west_tier_matrix = fixture.routes
	return true

func _advance_west_equipment() -> bool:
	for tier: int in range(tested_tier):
		var price := 100 * (tier + 1)
		var cost: Dictionary = COSTS[tier]
		var receipt := "review:west_tiers:%s:%d:%d" % [west_row, current_case, tier]
		var result: Dictionary = game.grant_reward(receipt, {"source":"story", "items":cost, "money":price}, false)
		var balance: int = game.money
		var counts: Dictionary = {}
		for item: String in cost:
			counts[item] = game.count(item)
		if not _check(result.get("success", false) and game.upgrade() and game.equipment == tier + 1 and game.money == balance - price,
			"Genuine equipment upgrade after an isolated ordinary reward"):
			return false
		for item: String in cost:
			if not _check(game.count(item) == int(counts[item]) - int(cost[item]), "Upgrade consumes original material cost: " + item):
				return false
	return _check(game.equipment == tested_tier, "Native equipped tier matches the requested material")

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
		and main.tool == 3 and main.tile_resource_pose(ore).get("source") == (LATTICE_SOURCE_SMALL if size == Vector2i.ONE else LATTICE_SOURCE_LARGE)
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
		"footprint":size, "route":west_row, "gear_source":main.west_tier_paths[tested_tier], "copper_delta":copper_delta, "xp_delta":xp_delta,
		"expected_shift":expected_shift, "hp":hp, "debit":debit, "contact_tick":contact_tick, "hit_events":events,
		"frames":frames, "key_support_trace":snapshots, "pre_strike_optical":before})
	return true

