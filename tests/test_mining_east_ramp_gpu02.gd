extends "res://tests/test_mining_east_grip_paired01.gd"

const EAST_RAMP_GPU_PINS := {
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_grip_native_sources01.json": "4f11db11a73a060180c6d23e5321c29aa97044852cb11962acf3e3e97c57e0fa",
	"res://docs/evidence/e1_mining_E_lane_20261111/seam_selector01/east_contact_pilot01/east_grip_easing01.json": "a8b8f94727d290c3f01306e6cb6544b7b72fa351f8120109b8cef3d6ce777e71",
	"res://assets/art/action_v6/private_east_grip_ramp01/K0_palmas_descida.png": "dc1b7aadd75d7c5332fb8f378e6cbfab29009e4f95cda5952432dc8bf3b83a31",
	"res://tests/east_grip_ramp01.gd": "2c02204de075ddb7374f01aeda0014dda01822ef2f2da5062bb17ad70fe76463",
	"res://tests/review_main_mining_east_ramp01.gd": "7af9190828c68e3b80437038ba151b40c8d78b1bf67064d3d575ac2fea1807dc",
	"res://tests/test_mining_east_grip_scan01.gd": "7edcd767abb639e9b90c01c90275070a7b6b2df14280420bc3a82cbd799a4e3e",
	"res://tests/test_mining_east_grip_paired01.gd": "b748f8faeb58cd1832b43109728f1256b195c8eadf22d85fd63e76919f822aa0"
}

## One real GPU route, with adjacent hit and free-swing stances.
const EAST_RAMP_MAIN := "res://tests/review_main_mining_east_ramp01.gd"
const STANCES := [Vector2(-16.6812134, -9.8424377), Vector2(-16.75, -10.35)]
var east_ramp_runs: Array[Dictionary] = []
var east_ramp_frames: Array[Dictionary] = []

func _review_main_path() -> String:
	return EAST_RAMP_MAIN

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	for path: String in EAST_RAMP_GPU_PINS:
		if not _check(FileAccess.get_sha256(path) == EAST_RAMP_GPU_PINS[path], "Pinned East continuous preview " + path):
			return false
		expected_pins8[path] = EAST_RAMP_GPU_PINS[path]
	return true

func _run() -> void:
	var arguments := OS.get_cmdline_user_args()
	for arg: String in arguments:
		if arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
	if DisplayServer.get_name() == "headless" or "--capture" not in arguments or "--only-60" not in arguments \
		or not output_root.begins_with("res://test-results/") or output_root.contains("..") \
		or output_root.contains(char(92)) or DirAccess.dir_exists_absolute(output_root):
		push_error("Use focused GPU, --only-60, and a fresh evidence root")
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	view = "right"
	size = Vector2i.ONE
	east_row = "bottom"
	east_set = "critical"
	east_grip_scope = "paired"
	only60 = true
	rate = 60
	case_capture = true
	root.size = Vector2i(960, 540)
	root.content_scale_size = root.size
	root.focus_exited.connect(_on_focus_exited)
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "No competing progress owner"):
		await _finish_ramp_gpu()
		return
	old_override = str(game.save_override)
	old_pack = game.pack().duplicate(true)
	if not _load_freeze8():
		await _finish_ramp_gpu()
		return
	source_before = _hashes()
	owned_root = "user://east_grip_ramp_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(DirAccess.make_dir_recursive_absolute(owned_root) == OK, "Fresh private progress root"):
		await _finish_ramp_gpu()
		return
	owns_override = true
	for index: int in range(STANCES.size()):
		var directory := owned_root + "/stance_" + str(index)
		if not _check(DirAccess.make_dir_recursive_absolute(directory) == OK, "Private stance save"):
			break
		game.save_override = directory + "/state.json"
		if not await _capture_east_ramp_stance(index):
			break
		await _destroy_main()
	await _finish_ramp_gpu()

func _capture_east_ramp_stance(index: int) -> bool:
	if not await _create_main() or not _check(main.configure_east_grip_ramp(), "Exact K0 cuff bridge"):
		return false
	if not await _acquire_focus() or not await _start_private_story("east_grip_ramp_" + str(index)):
		return false
	if not _check(game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false), "Generated mine selected"):
		return false
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	var route := _find_route()
	if not _check(not route.is_empty() and route.ore.id == "ore:1:1:false:0" and _in_floor() and main.world.data == canonical.data,
		"Original east copper lane on the generated floor"):
		return false
	var ore: Dictionary = route.ore
	ore_id = ore.id
	ore_origin = ore.tile_origin
	neighbors_before = _neighbors()
	var relative: Vector2 = STANCES[index]
	var start := Grid.center(route.far) + Vector2(0, relative.y)
	var goal := Vector2(float(ore_origin.x) * 32.0, Grid.center(route.cell).y) + relative
	if not await driver.walk_to(start, 2.0) or not _pair_walk_axis(start.y, true):
		return false
	await driver.tap_key(KEY_4)
	if not _pair_walk_axis(goal.x, false):
		return false
	var feet: Vector2 = main.hero
	var should_hit := index == 0
	var preview: Dictionary = main.mining_preview()
	if not _check(feet.distance_to(goal) < .02 and (preview.get("resource_id") == ore_id) == should_hit,
		"Actual keyboard approach reaches admitted or free stance"):
		return false
	await driver.tap_key(KEY_SPACE)
	var frozen: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(frozen) and frozen.origin == feet and frozen.heading == Vector2.RIGHT,
		"Real swing keeps the existing immutable work origin"):
		return false
	var shift_last := Vector2.ZERO
	var debit := 0.0
	var consumed := 0
	var saw_bridge := false
	var saw_contact := false
	var label_text := "admitido" if should_hit else "livre"
	for tick: int in range(31):
		var energy_expected: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += energy_expected - float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			consumed += 1
		var state: Dictionary = main.east_grip_ramp_snapshot()
		if not _check(state.get("valid", false) and main.hero == feet, "Ramped pose remains valid at the fixed feet"):
			return false
		var shift: Vector2 = state.shift
		var delta := (shift - shift_last).abs()
		if not _check(delta.x <= 1.0 and delta.y <= 1.0, "At most one raster pixel per axis between consecutive frames"):
			return false
		shift_last = shift
		saw_bridge = saw_bridge or bool(state.bridge)
		if int(state.key) == 2:
			saw_contact = true
			if not _check(shift == (Vector2(2, 2) if should_hit else Vector2(2, -2)), "Full signed grip shift at actual K2"):
				return false
		if state.active and int(state.key) == 2:
			if not _check(float(state.primary_error) <= 2.0 and float(state.secondary_error) <= 2.0,
				"Both palms stay inside tolerance at the authored two-hand impact"):
				return false
		elif state.active:
			var elapsed: float = main.tool_timeline_elapsed()
			var phase: float = main.active_mining_family.phase_for_elapsed(elapsed)
			var stock: Dictionary = main.active_mining_family.resolve(phase, feet, 47.0, "right", 0, main.world.region)
			var signed_pose: Dictionary = stock.get("prepared", {})
			if not _check(signed_pose.get("valid", false)
				and is_equal_approx(float(state.primary_error), float(signed_pose.get("primary_error", INF)))
				and is_equal_approx(float(state.secondary_error), float(signed_pose.get("secondary_error", INF))),
				"The translated preparation or recovery keeps the signed authored grip, including released or hidden sockets"):
				return false
		caption.text = "Leste | %s | K%d | %d ms" % [label_text, int(state.key), roundi(float(state.get("elapsed", .475)) * 1000.0)]
		main.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s_%03d.png" % [output_root, label_text, tick]
		var image: Image = root.get_texture().get_image()
		if not _check(not sticky_focus_lost and DisplayServer.window_is_focused() and image.get_size() == Vector2i(960, 540)
			and image.save_png(path) == OK, "Focused original 960x540 GPU frame"):
			return false
		east_ramp_frames.append({"path": path, "sha256": FileAccess.get_sha256(path), "tick": tick, "stance": label_text,
			"state": state, "feet_screen": driver.world_to_screen(feet)})
	var events: Array = main.contact_fx_snapshot().events
	var hp: int = game.get_resource_hp(ore_id, 2)
	if not _check(saw_contact and saw_bridge == (not should_hit) and consumed == 1 and is_equal_approx(debit, 4.0 if should_hit else 0.0)
		and events.size() == int(should_hit) and hp == (1 if should_hit else 2) and _neighbors() == neighbors_before
		and main.world.data == canonical.data and _footprint_count(ore_id) == 1,
		"Real clock, HP, effects, cost, footprint and cuff selection stay exact"):
		return false
	if should_hit and not _check(events[0].get("visual_status") == "closed_contact", "The actual E hit has a visible surface witness"):
		return false
	east_ramp_runs.append({"stance": label_text, "feet": feet, "work": frozen, "cost": debit, "HP": hp,
		"consumed": consumed, "bridge": saw_bridge, "effects": events})
	return true

func _finish_ramp_gpu() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored, "Isolated progress restored")
	var after := _hashes()
	if not source_before.is_empty():
		_check(source_before == after, "Preview preserves all source pins")
	var passed := failures.is_empty() and restored and east_ramp_runs.size() == 2 and east_ramp_frames.size() == 62
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema": "lv_east_grip_ramp_gpu01", "passed": passed, "restored": restored,
		"normal_publication": false, "checks": checks, "failures": failures, "cases": east_ramp_runs,
		"frames": east_ramp_frames, "sources_before": source_before, "sources_after": after}, "\t", true, true))
	file.close()
	quit(0 if passed else 1)
