extends "res://tests/test_mining_west_lattice_paired02.gd"

const CYCLE_PINS := {
	"res://scripts/dungeon_landmarks.gd": "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef",
	"res://docs/evidence/e1_discovery_next_gate/local_wayfinding_release01.json": "e905346ca80f0f490f8558a243d1b60630d0897d57cec42f3cd226a2a7f50baf",
	"res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26",
	"res://tools/test.ps1": "43f17af5d08a34e0534ece95ef94523f27b99d8d2ab0d7ee5b5e4af876869e2f",
	"res://project.godot": "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06",
	"res://scripts/touch_controls.gd": "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c",
	"res://scripts/combat_feedback_layout.gd": "9f2872fdbf3532952c190850d2419567de69b031e40bb33e6e0dd67aabc55e71",
	"res://assets/art/rigid_actions_v1/sword/publication.json": "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91",
	"res://assets/art/rigid_actions_v1/sword/profile_scene_rehearsal01.json": "2aa5f1ebff6d7dbfa498ac31fc6158ac50a95c0c6c40bd4f32c51d00bde944da",
	"res://docs/evidence/e1_sword_full_gate/local_sword_release01.json": "f683eacb0d812e5ed767e30212c163ae6dd4223323679d056031866855825999",
	"res://tests/test_mining_scan_west_bilateral_touch01.gd": "2ef3b5a79f308b43d74bde8e7f30c52be1b099732235d32f6377022a24140a8b",
	"res://tests/test_mining_west_lattice_paired02.gd": "e4a395a89d36f5a184782496a67281dde02a2a27cd6d2a8443595de9ebdd6469",
	"res://tests/test_mining_west_lattice_paired01.gd": "5951e90e5e99979e5edb3f8d7f813cce30bfdaaaaa372bac306106390a0512b5",
	"res://tests/test_mining_west_lattice_scan01.gd": "036e139e877bbf19c9b5c89598ab66fa4197e4d8158fc24da187a2ff4c67f8ce",
	"res://assets/art/action_v6/mining_publication.json": "e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b",
	"res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json": "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae",
	"res://assets/art/action_v6/mining_west_grounded01/contact01/fixture01.json": "c6aea1ef660a3eec5990eedc754db7bf63366325bb7640cd4977a5ce812487ca",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/west_contact_pilot01/native_west_contact01.zip": "93a79cc8f9e5fbfaf257dc542636624f96f8d951de3d8704cd385703b7e53133",
}

## Three complete real-input cycles on the existing private West controller.
const CYCLE_RENDERER := preload("res://scripts/semantic_renderer.gd")
const CYCLE_CENTER := Vector2(467.9508361816406, 213.8365936279297)
const CYCLE_OFFSETS := {"center": 0.0, "first_R2_eligible": -1.0, "first_collision": 1.0}
const CYCLE_KEYS := [0.0, 0.1, 0.14, 0.18, 0.4]
const CYCLE_DURATION := 0.475
const CYCLE_CONTACT := 0.14
var cycle_frames: Array[Dictionary] = []

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in CYCLE_PINS:
		if not _check(FileAccess.get_sha256(path) == CYCLE_PINS[path], "Continuous West authority: " + path):
			return false
		expected_pins8[path] = CYCLE_PINS[path]
	return true

func _case8(row: Dictionary) -> bool:
	if not _check(only60 and rate == 60 and size == Vector2i.ONE and west_row == "single" and view == "left", "West starter cycle uses the signed 60Hz 1x1 route"):
		return false
	if not await _create_main() or (case_capture and not await _acquire_focus()):
		return false
	caption.visible = false
	if not await _start_private_story("west_continuous_" + str(current_case)):
		return false
	if not _check(main._sword_selected and main._net_selected and main._rod_selected and game.equipment == 0, "Actual published families and initial pickaxe tier"):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Signed V2 mine is isolated to the private story"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(_in_floor() and main.world.data == canonical.data, "Real unedited mine layout"):
		return false
	var route: Dictionary = _find_route()
	if not _check(not route.is_empty() and route.step == Vector2i.LEFT and route.ore.id == "ore:1:1:false:0", "Signed original copper and West approach"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var offset: float = CYCLE_OFFSETS[probe_condition]
	var requested := CYCLE_CENTER + Vector2(offset, 0.0)
	var stage := Vector2(Grid.center(route.far).x, requested.y)
	if not _check(main.world.walkable(stage) and main.world.walkable(requested), "Subpixel stance is physically walkable"):
		return false
	if not await driver.walk_to(stage, 2.0) or not _pair_walk_axis(requested.y, true):
		return false
	await driver.tap_key(KEY_4)
	if not _pair_walk_axis(requested.x, false):
		return false
	var feet: Vector2 = main.hero
	var expected_hit := offset <= 0.0
	var expected_shift := Vector2.LEFT if offset == 0.0 else Vector2.ZERO
	var expected_cell := Vector2i(13, 6) if expected_hit else Vector2i(14, 6)
	var selection: Dictionary = main.mining_head_cell_snapshot()
	var before: Dictionary = main.bevel_optical(ore, false)
	if not _check(feet.distance_to(requested) <= .02 and main.actor_direction(main.facing) == "left"
		and main.tool == 3 and main.tile_resource_pose(ore).get("source") == LATTICE_SOURCE_SMALL
		and selection.get("reached") == expected_cell and before.get("valid", false)
		and (before.get("nearest_gap") == 0.0) == expected_hit
		and (main.mining_preview().get("resource_id") == ore_id) == expected_hit,
		"Real keyboard reaches exact same lane; signed cell, copper and optical result agree"):
		return false
	var name := "west_1x1_%+dpx" % int(offset)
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
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.heading == Vector2.LEFT and intent.tier == 0
		and not main.pending_tool_action.is_empty() and main.active_mining_family != null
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
		var native: Dictionary = main.active_mining_family.resolve(float(motion.phase), feet, 47.0, "left", 0, main.world.region)
		if not _check(native.get("valid", false) and pose.get("valid", false) and observation.get("native_key") == key
			and observation.get("captured_tier") == 0 and main.mining_head_cell_snapshot().get("reached") == expected_cell,
			"Literal clock, active clip, immutable tier and cell match every rendered tick"):
			return false
		var support: Dictionary = _cycle_support(pose)
		if not _check(not support.is_empty() and absf(float(support.y) - feet.y) <= 3.0, "Body source has a projected support pixel near the fixed foot height"):
			return false
		if key == 2:
			var unshifted: Dictionary = CYCLE_RENDERER.prepare(main.west_grounded_sample, main.west_grounded_gear, feet, 47.0)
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
	if not _check(is_equal_approx(debit, 4.0 if expected_hit else 0.0) and hp == (1 if expected_hit else 2) and events.size() == int(expected_hit)
		and game.count("copper") == copper_before and int(game.skills.get("mining", 0)) == xp_before
		and _footprint_count(ore_id) == 1 and _neighbors() == neighbors_before and main.world.data == canonical.data,
		"Exactly one HP/cost4/effect on the occupied cell, or a free miss; no rewards or altered world"):
		return false
	if expected_hit:
		var event: Dictionary = events[0]
		if not _check(event.get("visual_status") == "closed_contact" and int(event.marks_after) == int(event.marks_before) + 1,
			"Actual hit resolves a fresh closed visual witness and one mark"):
			return false
	row.status = "executed"
	row.completed = true
	small_rows.append({"case":name, "feet":feet, "requested":requested, "relative_x":offset, "cell":expected_cell,
		"expected_shift":expected_shift, "hp":hp, "debit":debit, "contact_tick":contact_tick, "hit_events":events,
		"frames":frames, "key_support_trace":snapshots, "pre_strike_optical":before})
	return true

func _cycle_check_k2(pose: Dictionary, unshifted: Dictionary, support: Dictionary, shift: Vector2, observation: Dictionary) -> bool:
	if not _check(unshifted.get("valid", false) and observation.get("mode") == "west_grounded_review"
		and pose.get("west_lattice_shift") == shift and pose.primary_error <= 2.0 and pose.secondary_error <= 2.0
		and is_equal_approx(pose.primary_error, unshifted.primary_error) and is_equal_approx(pose.secondary_error, unshifted.secondary_error)
		and Vector2(pose.working_edge) == Vector2(unshifted.working_edge) + shift,
		"Only K2 gets the expected rigid displacement; both actual palms and steel stay attached"):
		return false
	var commands: Array = unshifted.commands.duplicate(true)
	for command: Dictionary in commands:
		if command.kind == "equipment":
			command.origin += shift
		else:
			var destination: Rect2 = command.destination
			destination.position += shift
			command.destination = destination
	var raw_support: Dictionary = _cycle_support(unshifted)
	return _check(pose.commands == commands and not raw_support.is_empty() and support.y == raw_support.y
		and is_equal_approx(float(support.left_x) - float(raw_support.left_x), shift.x)
		and is_equal_approx(float(support.right_x) - float(raw_support.right_x), shift.x),
		"K2 visible sole projection changes by the declared whole-assembly x shift only")

func _cycle_support(pose: Dictionary) -> Dictionary:
	# Read the lowest opaque row from the actual body layers. This is a source
	# projection, while the captured native frames show the real occlusion.
	var result: Dictionary = {}
	for command: Dictionary in pose.commands:
		if command.kind != "body":
			continue
		var source: Rect2i = Rect2i(command.source)
		var destination: Rect2 = command.destination
		var image: Image = main._observe_image(command.path)
		if image == null or not Rect2i(Vector2i.ZERO, image.get_size()).encloses(source):
			return {}
		for y: int in range(source.end.y - 1, source.position.y - 1, -1):
			var first := source.end.x
			var last := source.position.x - 1
			for x: int in range(source.position.x, source.end.x):
				if image.get_pixel(x, y).a > 0.0:
					first = mini(first, x)
					last = maxi(last, x)
			if last < first:
				continue
			var pixel_y: float = destination.position.y + (float(y - source.position.y) + .5) * destination.size.y / float(source.size.y)
			var left_x: float = destination.position.x + (float(first - source.position.x) + .5) * destination.size.x / float(source.size.x)
			var right_x: float = destination.position.x + (float(last - source.position.x) + .5) * destination.size.x / float(source.size.x)
			if result.is_empty() or pixel_y > float(result.y):
				result = {"y":pixel_y, "left_x":left_x, "right_x":right_x, "source":command.path, "source_row":y}
			elif is_equal_approx(pixel_y, float(result.y)):
				result.left_x = minf(float(result.left_x), left_x)
				result.right_x = maxf(float(result.right_x), right_x)
			break
	return result

func _cycle_record(frames: Array[Dictionary], name: String, tick: int, key: int, feet: Vector2, motion: Dictionary, pose: Dictionary, support: Dictionary) -> bool:
	var frame := {"tick":tick, "key":key, "feet":feet, "feet_screen":driver.world_to_screen(feet),
		"camera":main.camera.position, "motion":motion, "support":support, "primary_error":pose.get("primary_error"),
		"secondary_error":pose.get("secondary_error"), "visual_shift":pose.get("west_lattice_shift", Vector2.ZERO)}
	if case_capture:
		main.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if not _check(DisplayServer.window_is_focused() and not sticky_focus_lost, "Native viewport focus held for each frame"):
			return false
		var path := output_root + "/%s_%02d.png" % [name, tick + 1]
		var image := root.get_texture().get_image()
		if not _check(image.get_size() == Vector2i(960, 540) and image.save_png(path) == OK, "Native 1x image recorded"):
			return false
		frame["path"] = path
		frame["sha256"] = FileAccess.get_sha256(path)
	frames.append(frame)
	cycle_frames.append(frame)
	return true

func _finish8() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Private session restored")
	var after := _hashes()
	if not source_before.is_empty():
		_check(after == source_before, "All signed sources and published selectors preserved")
	_check(small_rows.size() == 3 and cycle_frames.size() == 93 and not sticky_focus_lost, "Three complete 31-frame cycles with uninterrupted focus")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_west_lattice_continuous01", "passed":failures.is_empty(),
		"checks":checks, "failures":failures, "cases":small_rows, "recorded_frames":cycle_frames.size(),
		"capture":capture, "focus_lost":sticky_focus_lost, "restored":restored,
		"sources_before":source_before, "sources_after":after, "normal_publication":false}, "\t", true, true))
	file.close()
	quit(0 if failures.is_empty() else 1)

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
	expected_pins8["res://scripts/dungeon_landmarks.gd"] = CYCLE_PINS["res://scripts/dungeon_landmarks.gd"]
	expected_pins8[MAIN_SOURCE] = CYCLE_PINS[MAIN_SOURCE]
	expected_pins8[NET_03_FORWARDER] = CYCLE_PINS[NET_03_FORWARDER]
	for path: String in expected_pins8:
		if not _check(FileAccess.get_sha256(path) == expected_pins8[path], "Exact west source " + path):
			return false
	return true
