extends "res://tests/test_net_E_natural_approach02.gd"
## Reuses the existing real-input navigation, untouched-map audit and focus checks.
const Motion = preload("res://scripts/net_motion_family.gd")
const NET_MAIN = "res://docs/evidence/e1_net_normal_support_20261112/main_net_after_rod_candidate01.gd.txt"
const NET_MAIN_SHA = "514a4e2232c2d0bc92e024335f5ca946041a9351a65412033be43b7255e1befa"
const FEEDBACK_MAIN = "res://docs/evidence/e1_net_capture_feedback_20261112/main_net_feedback_candidate01.gd.txt"
const FEEDBACK_MAIN_SHA = "0c7b0a9c403842eaf911779c2b870e52a58ce0164dea8b23142bf23d90ef4de7"
const NET_POINTER_SHA = "99e762ea55b174e67b3fbd7cae52b6ab8f9c0aebadfec42e91e95a060aedbf18"
const ROD_POINTER_SHA = "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const PROFILE = "res://assets/art/net_actions_v1/family_raised_candidate01.json"
const PROFILE_SHA = "6a6f504086bfcefb651e91a1fb0bc73ad035060247638edc07e9776f8e97f3da"
var legacy_feedback := false
var feedback_observations: Array[Dictionary] = []
var profile: Dictionary = {}
var candidate: NetMotionFamily
const VERTICAL_FREEZE = "res://docs/evidence/e1_net_capture_feedback_20261112/source_freeze01.json"
const Opening = preload("res://scripts/review/net_vertical_family_opening01.gd")
const LOOK = {"left": Vector2.LEFT, "down_left": Vector2(-0.7071067811865476, 0.7071067811865476),
	"right": Vector2.RIGHT, "down": Vector2.DOWN, "down_right": Vector2(0.7071067811865476, 0.7071067811865476), "up": Vector2.UP,
	"up_right": Vector2(0.7071067811865476, -0.7071067811865476), "up_left": Vector2(-0.7071067811865476, -0.7071067811865476)}
var active_view := "up"
var north_axis := false
var north_axis_prediction := Vector2.INF
var native_rate := 30

func _face_step() -> float:
	return 112.0 / native_rate
var global_guards: Array[Dictionary] = []

func _hashes() -> Dictionary:
	var freeze: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(VERTICAL_FREEZE))
	var hashes: Dictionary = {}
	for path: String in freeze.pins: hashes[path] = FileAccess.get_sha256(path)
	return hashes

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg == "--capture" and not capture: capture = true
		elif arg == "--rate-60": native_rate = 60
		elif arg == "--baseline-feedback": legacy_feedback = true
		elif arg == "--view-south": active_view = "down"
		elif arg == "--view-southwest": active_view = "down_left"
		elif arg == "--view-west": active_view = "left"
		elif arg == "--view-northeast": active_view = "up_right"
		elif arg == "--view-northwest": active_view = "up_left"
		elif arg == "--north-axis": north_axis = true
		elif arg == "--view-southeast": active_view = "down_right"
		elif arg == "--view-east": active_view = "right"
		elif arg.begins_with("--evidence-root=") and output_root.is_empty(): output_root = arg.trim_prefix("--evidence-root=")
		else: quit(2); return
	if north_axis and active_view != "up": quit(2); return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		quit(2)
		return
	if (capture and DisplayServer.get_name() == "headless") or DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	var freeze: Variant = JSON.parse_string(FileAccess.get_file_as_string(VERTICAL_FREEZE))
	if not freeze is Dictionary or not freeze.get("pins") is Dictionary: quit(2); return
	before_sources = _hashes()
	if not check(before_sources == freeze.pins, "All frozen controller sources before real input"):
		await _finish("setup_failed")
		return
	game = root.get_node_or_null("Game")
	if not check(game != null, "Native Game loaded"): await _finish("setup_failed"); return
	old_pack = game.pack().duplicate(true)
	old_override = str(game.save_override)
	if not check(old_override.is_empty(), "No existing private save owner"): await _finish("setup_failed"); return
	private_dir = "user://net_se_vertical_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(private_dir) and DirAccess.make_dir_recursive_absolute(private_dir) == OK,
		"Fresh private progress namespace"): await _finish("setup_failed"); return
	game.save_override = private_dir + "/story.json"
	owns_progress = true
	var main_path := NET_MAIN if legacy_feedback else FEEDBACK_MAIN
	var main_sha := NET_MAIN_SHA if legacy_feedback else FEEDBACK_MAIN_SHA
	if not check(FileAccess.get_sha256(main_path) == main_sha and _selectors_exact(), "Exact private proposal, with both actual normal selectors"):
		await _finish("setup_failed")
		return
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(main_path)
	if not check(script.reload() == OK and script.can_instantiate(), "Exact proposed Main compiles in memory"):
		await _finish("setup_failed")
		return
	main = script.new()
	root.add_child(main)
	main.set_process(false)
	if not check(main._net_selected and main._net_motion != null and main._rod_selected and main._rod_presentation != null,
		"Both normal selectors chose their complete families through native ready"):
		await _finish("setup_failed")
		return
	candidate = main._net_motion
	profile = JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	driver = Driver.new(main, 1.0 / native_rate)
	root.size = Vector2i(960, 540)
	root.content_scale_size = Vector2i(960, 540)
	root.title = "Lunavale | aviso de captura | " + active_view
	if main.music != null: main.music.set_volume(0)
	if capture and not await _focus_start(): await _finish("setup_failed"); return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		check(false, "Actual title and prologue available")
		await _finish("setup_failed")
		return
	main.set_region("forest", Vector2(800, 544), false)
	arrival = {"requested": [800, 544], "resolved": [main.hero.x, main.hero.y], "scope": "One declared map arrival"}
	native_forest = _immutable_world()
	initial_bugs = main.world.bugs.duplicate(true)
	await driver.tap_key(KEY_7)
	if not check(main.tool == 6 and main.world.region == "forest", "Actual key7 selects net in untouched forest"):
		await _finish("setup_failed")
		return
	_geometry_guards()
	await _photo("native_arrival")
	var se_step_ok := await _face_view()
	if not check(se_step_ok and _mouth_clear(14.0), "Near-arrival empty approach remains clear of all insects"):
		await _finish("route_not_demonstrated")
		return
	for level: int in [0, 1, 2, 3]:
		global_guards.append(await _gesture("empty_level%d" % level, level, false, false, level == 3))
		if not failures.is_empty(): await _finish("invariant_failed"); return

	var relative_miss := Vector2(LOOK[active_view]) * 8.0
	var relative_hit := Opening.center_offset(active_view)
	if north_axis: relative_hit.x = .75
	selected_navigation_id = _choose_target(relative_miss, relative_hit)
	if not check(not selected_navigation_id.is_empty(), "A native insect has path and LOS for near-miss and mouth approaches"):
		await _finish("route_not_demonstrated")
		return
	for expect_capture: bool in [false, true]:
		var relative := relative_hit if expect_capture else relative_miss
		if not await _approach(selected_navigation_id, relative):
			check(false, "Native moving insect could not be approached in the bounded route")
			await _finish("route_not_demonstrated")
			return
		var label := "natural_capture" if expect_capture else "natural_near_miss"
		await _photo(label + "_positioned")
		attempts.append(await _gesture(label, 3, expect_capture, true))
		if not failures.is_empty(): await _finish("invariant_failed"); return
		if expect_capture:
			check(str(attempts.back().id) == selected_navigation_id, "Same native insect was approached and captured")
			if north_axis:
				var event: Dictionary = attempts.back().event
				var bug: Dictionary = event.candidates[int(event.choice.index)]
				check(absf(float(bug.position.x) - float(event.origin.x)) <= 3.0, "Real north capture approximately on the exact feet axis")
				check(north_axis_prediction.is_finite() and north_axis_prediction.distance_to(bug.position) < .001,
					"Read-only orbit forecast matches the actual contact position")
	check(_immutable_world() == native_forest, "No prop, collider, insect base/phase, resource or map geometry was fitted")
	check(feedback_observations.size() == 6, "All four empty attempts and the two natural contacts observed")
	await _other_floating_feedback()
	await _finish("completed" if failures.is_empty() else "invariant_failed")

func _geometry_guards() -> void:
	var fixture_path := "res://docs/evidence/e1_net_north_vertical_20261112/rear_cycle01/reach_comparison01.json"
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	var data: Dictionary = fixture.measurements[active_view]
	var center_native: Array = data.native_center
	var vertices: Array = data.candidate_native_inside_vertices
	check(Vector2(center_native[0], center_native[1]) == Opening.CENTERS[active_view]
		and vertices.size() == Opening.RIMS[active_view].size(), "Opening matches frozen authored inward rim")
	for index: int in range(vertices.size()):
		var vertex: Array = vertices[index]
		check(Vector2(vertex[0], vertex[1]) == Opening.RIMS[active_view][index], "Literal authored opening vertex " + str(index))
	var origin := Vector2(120.25, 222.375)
	var center := origin + Opening.center_offset(active_view)
	if active_view == "up":
		var north: Array[Dictionary] = [{"id": "north_axis", "position": Vector2(origin.x, center.y), "LOS": true, "removed": false}]
		var on_axis := Opening.choose(active_view, origin, north)
		check(on_axis.valid and on_axis.found and on_axis.opening_distance_squared > 0.0 and on_axis.opening_distance_squared <= 9.0,
			"Exact north ray meets the physical insect radius at the partly occluded inward rim")
	var insects: Array[Dictionary] = [
		{"id": "blocked", "position": center, "LOS": false, "removed": false},
		{"id": "already_removed", "position": center, "LOS": true, "removed": true},
		{"id": "feet", "position": origin + Vector2(7, 7), "LOS": true, "removed": false},
		{"id": "old_far", "position": origin + Vector2(35, 39), "LOS": true, "removed": false},
	]
	var empty := Opening.choose(active_view, origin, insects)
	check(empty.valid and not empty.found, "Blocked, removed, near-feet and old-range insects all refused")
	insects.append({"id": "first", "position": center, "LOS": true, "removed": false})
	insects.append({"id": "tie", "position": center, "LOS": true, "removed": false})
	var hit := Opening.choose(active_view, origin, insects)
	check(hit.valid and hit.found and hit.id == "first" and hit.opening_distance_squared == 0.0,
		"Current opening captures and preserves declaration order for exact ties")
	insects.append({"id": "first", "position": center, "LOS": true, "removed": false})
	check(not Opening.choose(active_view, origin, insects).valid, "Duplicate identity refuses the whole snapshot")

func _mouth_clear(minimum: float) -> bool:
	var center: Vector2 = main.hero + Opening.center_offset(active_view)
	for bug: Dictionary in main.world.bugs:
		if not game.removed.has(bug.id) and main.bug_position(bug).distance_to(center) <= minimum: return false
	return true

func _choose_target(near_relative: Vector2, hit_relative: Vector2) -> String:
	var best := INF
	var result := ""
	for bug: Dictionary in main.world.bugs:
		var at: Vector2 = main.bug_position(bug)
		var near_goal := at - near_relative - Vector2(LOOK[active_view]) * _face_step()
		var hit_goal := at - hit_relative - Vector2(LOOK[active_view]) * _face_step()
		var path := _path(near_goal)
		if path.is_empty() or _path(hit_goal).is_empty(): continue
		if not main.world.has_line_of_sight(near_goal, at) or not main.world.has_line_of_sight(hit_goal, at): continue
		var distance := 0.0
		var previous: Vector2 = main.hero
		for waypoint: Vector2 in path:
			distance += previous.distance_to(waypoint)
			previous = waypoint
		routes.append({"event": "candidate", "id": str(bug.id), "near_goal": near_goal, "hit_goal": hit_goal, "distance": distance})
		if distance < best:
			best = distance
			result = str(bug.id)
	return result

func _face_view() -> bool:
	var endpoint: Vector2 = main.hero + Vector2(LOOK[active_view]) * _face_step()
	if not main.world.walkable(endpoint) or _exit_at(endpoint): return false
	driver.steer(LOOK[active_view])
	var moved := _tick()
	driver.release_all()
	await process_frame
	return moved and main.actor_direction(main.facing) == active_view

func _orbit_at_contact_after_facing(bug: Dictionary) -> Vector2:
	# Forecast the existing orbit without changing elapsed, bug position or phase.
	# One real Up step sets facing before the native contact ticks begin.
	var horizon: float = driver.dt
	var remaining := .32
	while remaining > .16:
		remaining = maxf(0.0, remaining - driver.dt)
		horizon += driver.dt
	var at: float = main.elapsed + horizon
	return Vector2(bug.pos) + Vector2(sin(at * .8 + float(bug.phase)) * 20.0, cos(at + float(bug.phase)) * 9.0)

func _approach(id: String, relative: Vector2) -> bool:
	var stalled := 0
	while steps < 20 * native_rate - 40:
		var bug := _bug(id)
		if bug.is_empty() or game.removed.has(id): return false
		var axis_attempt := north_axis and relative.y < -20.0
		var at: Vector2 = _orbit_at_contact_after_facing(bug) if axis_attempt else main.bug_position(bug)
		var goal := at - relative - Vector2(LOOK[active_view]) * _face_step()
		if main.hero.distance_to(goal) <= maxf(2.8, _face_step() * .84):
			if not axis_attempt: return await _face_view()
			var origin: Vector2 = main.hero + Vector2.UP * _face_step()
			var aligned_x := absf(at.x - origin.x)
			var line_of_sight: bool = main.world.has_line_of_sight(origin, at)
			var witness: Array[Dictionary] = [{"id": id, "position": at, "LOS": line_of_sight, "removed": false}]
			var can_touch := Opening.choose(active_view, origin, witness)
			routes.append({"event": "axis_position_observation", "step": steps, "predicted_contact": at,
				"origin_after_real_up_step": origin, "horizontal_gap": aligned_x, "candidate_intersects": can_touch.get("found", false)})
			if aligned_x <= 3.0 and can_touch.get("found", false):
				north_axis_prediction = at
				return await _face_view()
			# Let the native orbit continue if the current stance would be
			# slightly off axis. No action or target is injected.
			driver.release_all()
			if not _tick(): return false
			await process_frame
			continue
		var path := _path(goal)
		if path.is_empty() or not main.world.has_line_of_sight(goal, at): return false
		routes.append({"event": "observe_replan", "id": id, "step": steps, "goal": goal, "relative": relative, "native_insect": at})
		var segment_end := mini(20 * native_rate - 40, steps + ceili(.4 * native_rate))
		for waypoint: Vector2 in path:
			while main.hero.distance_to(waypoint) > maxf(2.0, _face_step() * .75) and steps < segment_end:
				var delta: Vector2 = waypoint - main.hero
				var axis := Vector2(signf(delta.x) if absf(delta.x) > .15 else 0.0,
					signf(delta.y) if absf(delta.y) > .15 else 0.0)
				if _exit_at(main.hero + axis.normalized() * _face_step()): driver.release_all(); return false
				var before: Vector2 = main.hero
				driver.steer(delta)
				if not _tick(): driver.release_all(); return false
				stalled = stalled + 1 if main.hero.distance_to(before) < .01 else 0
				if stalled >= 12: driver.release_all(); return false
			if steps >= segment_end: break
		driver.release_all()
		await process_frame
	return false

func _gesture(label: String, level: int, expect_capture: bool, photograph: bool, pause: bool = false) -> Dictionary:
	var original_failures := failures.size()
	game.equipment = level
	var inventory: Dictionary = game.inventory.duplicate(true)
	var collection: Dictionary = game.collection.duplicate(true)
	var skills: Dictionary = game.skills.duplicate(true)
	var removed: Dictionary = game.removed.duplicate(true)
	var receipts: Dictionary = game.reward_receipts.duplicate(true)
	var energy: float = game.energy
	var origin: Vector2 = main.hero
	await driver.tap_key(KEY_SPACE)
	var context: Dictionary = main._net_context.duplicate(true)
	if not check(main.net_pending and main.net_timer == .32 and main.attack_timer == .36 and
		context.get("view") == active_view and context.get("level") == level and main._net_motion == candidate and context.get("origin") == origin,
		label + " starts native clock and immutable global context"):
		return {"passed": false}
	check(game.energy == energy and main.active_work_intent.is_empty() and main.pending_tool_action.is_empty(),
		label + " begins freely without energy or target intent")
	check(not main.resolve_net_contact() and not main._net_context.consumed, label + " refuses an early callback")
	await driver.tap_key(KEY_SPACE)
	check(main._net_context == context and main.net_timer == .32, label + " repeated input cannot restart the gesture")
	game.equipment = (level + 1) % 4
	var raised: bool = profile.directions[active_view].has("key_starts_ms")
	var top_seen := false
	if pause:
		for tick: int in range(3):
			if not _tick(): break
			var shown: Dictionary = main.net_action_pose(origin)
			if raised and shown.get("frame", -1) == 2: top_seen = true
		await driver.tap_key(KEY_ESCAPE)
		var timer: float = main.net_timer
		var elapsed_before: float = main.elapsed
		for tick: int in range(12): driver.step()
		check(main.ui.modal and main.net_pending and main.net_timer == timer and main.elapsed == elapsed_before,
			"Native pause freezes the action and living insect orbit")
		await driver.tap_key(KEY_ESCAPE)
		check(not main.ui.modal, "Native cancel resumes the gesture")
	var events := 0
	var seen_keys: Dictionary = {}
	var descent: Array[Dictionary] = []
	var expected_contact: Dictionary = {}
	while main.attack_timer > 0 and steps < 20 * native_rate:
		var pending: bool = main.net_pending
		var previous_toast: String = main.ui.toast_label.text
		var before_count: int = main.particles.size()
		if not _tick(): break
		if pending and not main.net_pending:
			events += 1
			check(main._net_context.get("consumed", false), "Real Main consumed its contact token")
			var insects: Array[Dictionary] = []
			for insect: Dictionary in main.world.bugs:
				var at: Vector2 = main.bug_position(insect)
				insects.append({"id": str(insect.id), "position": at, "LOS": main.world.has_line_of_sight(origin, at),
					"removed": removed.has(insect.id)})
			var choice_at_contact := candidate.choose(active_view, origin, insects)
			expected_contact = {"choice": choice_at_contact, "origin": origin, "candidates": insects,
				"elapsed": main.elapsed, "observed_after_native_event": true}
			_observe_feedback(label, choice_at_contact, previous_toast, before_count)
		if main.net_timer <= 0: continue
		var shown: Dictionary = main.net_action_pose(origin)
		check(shown.valid and main._net_context.get("view") == active_view and main._net_context.get("level") == level
			and main._net_motion == candidate and main.hero == origin,
			label + " exact source persists through live global upgrade and feet stay fixed")
		var key: int = shown.frame
		if key == 6 and shown.valid:
			var logical: Vector2 = origin + Opening.center_offset(active_view)
			check(shown.contact_expected.distance_to(logical) < .001 and shown.working_edge.distance_to(logical) <= .708,
				"Prepared aperture and logical centre share one registration")
		if raised and key == 2: top_seen = true
		if photograph and (key in [3, 4, 5, 6, 7, 8, 9] or (raised and key == 2)) and not seen_keys.has(key):
			seen_keys[key] = true
			if key in [3, 4, 5, 6] or (raised and key == 2):
				descent.append({"key": key, "elapsed": .32 - main.net_timer, "edge": shown.working_edge})
			await _photo(label + "_pose%02d" % key)
	if raised: check(top_seen, label + " prep appears in real Main")
	check(events == 1 and not expected_contact.is_empty() and main.attack_timer == 0 and main.net_timer == 0,
		label + " one contact and native cooldown complete")
	check(not main.resolve_net_contact() and main._net_context.is_empty(), label + " no duplicate contact or lingering context")
	var event := expected_contact
	var choice: Dictionary = event.get("choice", {})
	var id: String = str(choice.get("id", ""))
	check(choice.get("valid", false) and bool(choice.get("found", false)) == expect_capture, label + " correct real contact result")
	if expect_capture and not id.is_empty():
		var bug := _bug(id)
		var species: Dictionary = main.bug_species(bug)
		inventory[species.category] = int(inventory.get(species.category, 0)) + 1
		collection[species.category] = int(collection.get(species.category, 0)) + 1
		collection[species.id] = int(collection.get(species.id, 0)) + 1
		skills.nature = int(skills.nature) + 18
		removed[id] = true
	check(game.inventory == inventory and game.collection == collection and game.skills == skills and game.removed == removed and
		game.reward_receipts == receipts and game.energy == energy - (3 if expect_capture else 0),
		label + " native inventory, collection, XP, removal, fee and no extra receipt")
	if photograph:
		_check_native_descent(descent)
		await _photo(label + "_recovered")
	return {"label": label, "level": level, "id": id, "event": event, "expected_capture": expect_capture,
		"descent": descent, "passed": failures.size() == original_failures}

func _selectors_exact() -> bool:
	return (FileAccess.get_sha256(Motion.PUBLICATION) == NET_POINTER_SHA
		and FileAccess.get_sha256("res://assets/art/rod_actions_v1/publication.json") == ROD_POINTER_SHA)


func _observe_feedback(label: String, choice: Dictionary, previous_toast: String, before_count: int) -> void:
	var id: String = choice.get("id", "")
	var notice: String = main.ui.toast_label.text
	var visible: bool = main.ui.toast_label.is_visible_in_tree()
	var toast_rect: Rect2 = main.ui.toast_label.get_global_rect()
	var projection: Transform2D = main.get_global_transform_with_canvas()
	var feet_screen := projection * Vector2(main.hero)
	var world_copies: Array[Vector2] = []
	if id.is_empty():
		check(not choice.get("found", false) and notice == previous_toast and main.particles.size() <= before_count,
			label + " miss gives no capture notification or world label")
	else:
		var species: Dictionary = main.bug_species(_bug(id))
		var name: String = species.name
		for particle: Dictionary in main.particles:
			if str(particle.text) == name and particle.color == Color("e3d3fa"):
				world_copies.append(projection * Vector2(particle.pos))
		check(not main.ui.modal and visible and main.ui.toast_timer > 0.0
			and notice == name + " registrado no caderno de campo.", "One visible native HUD confirmation names the registered species")
		check(world_copies.size() == (1 if legacy_feedback else 0), "World copy agrees with the exact A/B source")
	feedback_observations.append({"label": label, "captured_id": id, "toast": notice,
		"toast_visible": visible, "toast_rect": [toast_rect.position.x, toast_rect.position.y, toast_rect.size.x, toast_rect.size.y],
		"feet_screen": [feet_screen.x, feet_screen.y], "world_copies": world_copies})


func _other_floating_feedback() -> void:
	var origin: Vector2 = main.hero
	const MARKER := "Marcador de efeito da bancada"
	main.float_text(origin, MARKER, Color("f7e1a0"))
	var created: Dictionary = main.particles.back()
	check(created.text == MARKER and created.pos == origin - Vector2(0, 42) and created.life == 1.2,
		"Shared floating feedback still creates its original label")
	driver.step()
	var active: Dictionary = main.particles.back()
	check(active.text == MARKER and active.pos.y < origin.y - 42.0 and active.life < 1.2,
		"Shared floating feedback still rises and ages")
	await driver.advance(1.3)
	check(main.particles.all(func(item: Dictionary) -> bool: return str(item.text) != MARKER),
		"Shared floating feedback still expires")


func _check_native_descent(samples: Array[Dictionary]) -> void:
	var rows_for_view: Array = profile.directions[active_view].rows
	var raised: bool = profile.directions[active_view].has("key_starts_ms")
	if not check(samples.size() == (5 if raised else 4), "All descent poses at real native cadence"): return
	for index: int in range(1, samples.size()):
		var before: Dictionary = samples[index - 1]
		var after: Dictionary = samples[index]
		var prior_rim: Array = rows_for_view[before.key].actor_mouth
		var current_rim: Array = rows_for_view[after.key].actor_mouth
		var authored := Vector2(current_rim[0] - prior_rim[0], current_rim[1] - prior_rim[1]) * Motion.SCALE
		var observed: Vector2 = after.edge - before.edge
		var rounding := (observed - authored).abs()
		var interval: float = float(after.elapsed) - float(before.elapsed)
		check(after.key == before.key + 1 and absf(interval - 1.0 / 30.0) < .00001,
			"Regular descent cadence with no missing intermediate pose")
		check(authored.x == 0.0 and authored.y > 0.0 and authored.y <= 13.0 and observed.y > 0.0
			and rounding.x <= 1.0002 and rounding.y <= 1.0002, "Rendered opening follows the signed drop")

func _photo(stage: String) -> void:
	if not capture: return
	main.queue_redraw()
	for tick: int in range(3): await process_frame
	await RenderingServer.frame_post_draw
	if not check(DisplayServer.window_is_focused() and not focus_lost and not main._app_interrupted,
		"Focus valid for " + stage): return
	var image := root.get_texture().get_image()
	var path := output_root + "/%02d_%s.png" % [png_count, stage]
	if check(image.get_size() == Vector2i(960, 540) and image.save_png(path) == OK, "Native forest capture " + stage):
		rows.append({"stage": stage, "steps": steps, "hero": main.hero, "elapsed": main.elapsed,
			"net_timer": main.net_timer, "source": main.net_action_pose(main.hero), "png": path, "sha256": FileAccess.get_sha256(path)})
		png_count += 1

func _finish(status: String) -> void:
	if driver != null:
		for failure: String in driver.failures: check(false, failure)
		driver.release_all()
		driver.main = null
		driver.tree = null
		driver = null
	if is_instance_valid(main):
		check(main._net_context.is_empty(), "Real Main clears transient net context")
		check(steps <= 20 * native_rate, "Bounded real-input route")
		var cleanup: Dictionary = await Shutdown.shutdown(self, main)
		main = null
		check(cleanup.released, "Native private scene and audio released")
	if owns_progress:
		check(game.unpack(old_pack), "Private Game state restored")
		game.save_override = old_override
		for name: String in DirAccess.get_files_at(private_dir):
			check(DirAccess.remove_absolute(private_dir + "/" + name) == OK, "Only owned private progress removed")
		check(DirAccess.remove_absolute(private_dir) == OK, "Private directory removed")
	if not before_sources.is_empty(): check(before_sources == _hashes(), "Controller, sources and normal files unchanged")
	if capture and focus_armed:
		focus_armed = false
		_focus_event("all_readbacks_finished")
	check(_selectors_exact(), "Both normal pointers are byte-identical after the private test")
	var passed := status == "completed" and failures.is_empty()
	var report := {
		"schema": "lv_net_feedback_native01", "status": status, "passed": passed,
		"scope": "Real input after a declared arrival in an unmodified forest. No human or family approval.",
		"checks": checks, "failures": failures, "arrival": arrival, "navigation_id": selected_navigation_id,
		"initial_insects": initial_bugs, "routes": routes, "native_steps": steps, "rate": native_rate, "view": active_view, "north_axis": north_axis, "north_axis_prediction": north_axis_prediction, "actual_attempts": attempts,
		"global_guards": global_guards, "pngs": rows, "focus_ledger": focus_ledger, "focus_lost": focus_lost,
		"main_normal_modified": false, "normal_selectors_active": true, "legacy_feedback": legacy_feedback,
		"profile_sha": PROFILE_SHA, "main_candidate_sha": NET_MAIN_SHA if legacy_feedback else FEEDBACK_MAIN_SHA,
		"feedback": feedback_observations,
	}
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null: quit(2); return
	file.store_string(JSON.stringify(report, "\t", true, true))
	file.close()
	print(JSON.stringify({"status": status, "checks": checks, "failures": failures.size(), "pngs": png_count}))
	quit(0 if passed else 1)
