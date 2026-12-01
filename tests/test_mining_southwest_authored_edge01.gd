extends "res://tests/test_mining_southwest_authored_edge01_fixture.gd"

const MATERIALS := ["starter", "copper", "iron", "lunar"]
const UPGRADE_INPUTS := [{"copper": 5, "wood": 4}, {"iron": 6, "wood": 6}, {"crystal": 8, "gear": 2}]
# Each gesture pair gets its own natural reserve so upgrades can deplete it.
const ROUTES := [
	{"view":"left","id":"ore:1:1:false:0","pair":7,"size":Vector2i.ONE},
	{"view":"right","id":"ore:1:1:false:7","pair":5,"size":Vector2i(2,2)},
	{"view":"up_left","id":"ore:1:1:false:5","pair":11,"size":Vector2i.ONE},
	{"view":"down_right","id":"ore:1:1:false:9","pair":8,"size":Vector2i.ONE},
	{"view":"down","id":"ore:1:1:false:13","pair":1,"size":Vector2i(2,2)},
	{"view":"down_left","id":"ore:1:1:false:1","pair":9,"size":Vector2i(2,2)},
	{"view":"up_right","id":"ore:1:1:false:8","pair":10,"size":Vector2i.ONE},
	{"view":"up","id":"ore:1:1:false:3","pair":2,"size":Vector2i.ONE},
]
const ALTERNATE_ROUTES := [
	{"view":"left","id":"ore:1:1:false:13","pair":6,"size":Vector2i(2,2)},
	{"view":"down_left","id":"ore:1:1:false:5","pair":9,"size":Vector2i.ONE},
	{"view":"up_left","id":"ore:1:1:false:1","pair":11,"size":Vector2i(2,2)},
	{"view":"down_right","id":"ore:1:1:false:9","pair":8,"size":Vector2i.ONE},
	{"view":"down","id":"ore:1:1:false:6","pair":1,"size":Vector2i.ONE},
	{"view":"up","id":"ore:1:1:false:3","pair":2,"size":Vector2i.ONE},
	{"view":"up_right","id":"ore:1:1:false:7","pair":10,"size":Vector2i(2,2)},
	{"view":"right","id":"ore:1:1:false:2","pair":5,"size":Vector2i.ONE},
]
const SOUTHWEST_REPLAY := {"starter_standard":[Vector2(1005.621, 337.3566),Vector2(992.3019409179688,341.798583984375)],"starter_alternate":[Vector2(240.6053, 529.053),Vector2(236.6455, 533.0129)],"copper_standard":[Vector2(1005.511, 337.318),Vector2(992.3019409179688,341.798583984375)],"copper_alternate":[Vector2(240.2851, 529.053),Vector2(236.3253, 533.0129)],"iron_standard":[Vector2(1005.511, 337.318),Vector2(992.3019409179688,341.798583984375)],"iron_alternate":[Vector2(240.2851, 529.053),Vector2(236.3253, 533.0129)],"lunar_standard":[Vector2(1005.511, 337.318),Vector2(992.3019409179688,341.798583984375)],"lunar_alternate":[Vector2(240.2851, 529.053),Vector2(236.3253, 533.0129)]}
var requested_tier := MATERIALS.find(OS.get_environment("LUNAVALE_MINING_JOINT_MATERIAL"))
var only_direction := OS.get_environment("LUNAVALE_MINING_JOINT_DIRECTION")
var replay_northeast := OS.get_environment("LUNAVALE_NORTHEAST_REPLAY") == "1"
var slow_contact := OS.get_environment("LUNAVALE_MINING_SLOW_CONTACT") == "1"
var replay_northwest := OS.get_environment("LUNAVALE_NORTHWEST_REPLAY") == "1"
var replay_west := OS.get_environment("LUNAVALE_WEST_REPLAY") == "1"
var east_band := OS.get_environment("LUNAVALE_MINING_EAST_BAND")
var upgrade_receipts: Array[Dictionary] = []

func _buy_joint_tier() -> bool:
	for index: int in range(requested_tier):
		var price := (index + 1) * 100
		var reward: Dictionary = game.grant_reward("review:joint_tier:%d" % index,
			{"source":"story","items":UPGRADE_INPUTS[index],"money":price}, false)
		var funds: int = game.money
		var items: Dictionary = game.inventory.duplicate(true)
		if not _check(reward.get("success",false) and game.upgrade() and game.equipment == index + 1 and game.money == funds - price,
			"Change material through the normal upgrade transaction"):
			return false
		for item: String in UPGRADE_INPUTS[index]:
			if not _check(game.count(item) == int(items[item]) - UPGRADE_INPUTS[index][item], "Upgrade consumes the required item once"):
				return false
		upgrade_receipts.append({"tier":game.equipment,"price":price,"inputs":UPGRADE_INPUTS[index]})
	return _check(game.equipment == requested_tier and _in_floor(), "Equipped material, unchanged floor")

var alternate := OS.get_environment("LUNAVALE_MINING_SOUTHERN_ALTERNATE") == "1"
var sequence: Array[Dictionary] = []
var logical_inputs := 0
var controller_id := 0
var shared_world_id := 0

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
		elif arg == "--capture":
			capture = true
		else:
			quit(2)
			return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or char(92) in output_root or DirAccess.dir_exists_absolute(output_root):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		quit(2)
		return
	game = root.get_node_or_null("Game")
	if not _check(game != null and str(game.save_override).is_empty(), "No conflicting progress owner"):
		await _finish_joint()
		return
	old_pack = game.pack().duplicate(true)
	old_override = str(game.save_override)
	if not _load_freeze8():
		await _finish_joint()
		return
	source_before = _hashes()
	owned_root = "user://mining_southern_joint_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(DirAccess.make_dir_recursive_absolute(owned_root) == OK, "Private progress root"):
		await _finish_joint()
		return
	owns_override = true
	game.save_override = owned_root + "/story.json"
	if not await _create_main() or not await _start_private_story("joint_south"):
		await _finish_joint()
		return
	if not _check(requested_tier in [0, 1, 2, 3] and game.equipment == 0 and game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false),
		"New story with starter and the private V2 floor"):
		await _finish_joint()
		return
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(main._mining_family_production != null and main._mining_family_production.get_script().resource_path == "res://scripts/mining_frame_family.gd", "Directional sources loaded"):
		await _finish_joint()
		return
	if capture and not await _acquire_focus():
		await _finish_joint()
		return
	controller_id = main.get_instance_id()
	shared_world_id = main.world.get_instance_id()
	if not _buy_joint_tier():
		await _finish_joint()
		return
	var routes := ALTERNATE_ROUTES if alternate else ROUTES
	for route: Dictionary in routes:
		if route.view not in ["down", "down_right", "down_left", "up", "right", "left", "up_left", "up_right"] or (not only_direction.is_empty() and route.view != only_direction):
			continue
		if not await _run_route(route):
			await driver.advance(.6)
	if failures.is_empty():
		await _check_rehearsal_continue()
	logical_inputs = driver.event_count
	for error: String in driver.failures:
		_check(false, error)
	await _finish_joint()

func _run_route(entry: Dictionary) -> bool:
	if entry.view == "down_left":
		return await _replay_southwest(entry)
	if replay_northeast and entry.view == "up_right" and entry.size == Vector2i(2,2):
		return await _replay_northeast(entry)
	if replay_northwest and entry.view == "up_left":
		return await _replay_northwest(entry)
	var ore: Dictionary = _resource(entry.id)
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == entry.size and _in_floor() and
		main.world.data == canonical.data and main.get_instance_id() == controller_id and main.world.get_instance_id() == shared_world_id,
		"The same Main and generated floor own every route"):
		return false
	var pair: Array = PAIRS[entry.pair].duplicate()
	if entry.size == Vector2i.ONE:
		pair[2] = Vector2i.ZERO
	var route := _pair_approach(ore, pair)
	if not _check(route.valid and main.world.has_line_of_sight(Grid.center(route.outside), Grid.center(route.cell), str(ore.id)),
		"Native generated route is available"):
		return false
	if entry.view in ["up", "up_left", "up_right", "right", "left"]:
		var far: Vector2i = route.outside - route.step
		var stance := Grid.center(far)
		if entry.view == "right":
			stance.y += float({"high":-6.0, "center":0.0, "low":7.0}.get(east_band, 0.0))
		if not _check(main.world.walkable(stance) and await driver.walk_to(stance, 2.0),
			"Walk to the generated exterior stance"):
			return false
		driver.steer(Vector2(route.step).normalized())
		driver.step()
		driver.release_all()
		driver.step()
	elif not await _walk_pair(route):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.actor_direction(main.facing) == entry.view and main.tool == 3 and main.mining_preview().is_empty(),
		"Keyboard reaches the free stance and the selected view"):
		return false
	if not await _joint_gesture(entry, ore, false):
		return false
	if replay_west and entry.view == "left" and entry.size == Vector2i(2,2):
		if not _check(await _walk_archived_west() and main.mining_preview().get("resource_id") == entry.id
			and main.mining_preview().get("cell") == route.cell, "Reach the archived West stance using input"):
			return false
		return await _joint_gesture(entry, ore, true)
	var heading: Vector2 = Vector2(route.step).normalized()
	driver.steer(heading)
	var reached := false
	for step: int in range(55 if entry.view in ["up", "up_left", "up_right", "right", "left"] else 20):
		driver.step()
		var preview: Dictionary = main.mining_preview()
		if preview.get("resource_id") == entry.id and preview.get("cell") == route.cell:
			reached = true
			break
	driver.release_all()
	driver.step()
	if not _check(reached and main.actor_direction(main.facing) == entry.view and main.mining_preview().get("resource_id") == entry.id,
		"Physical movement reaches the exact admitted tile"):
		return false
	return await _joint_gesture(entry, ore, true)

func _joint_gesture(entry: Dictionary, ore: Dictionary, admitted: bool) -> bool:
	var feet: Vector2 = main.hero
	var hp: int = game.get_resource_hp(entry.id, 2)
	var copper: int = game.count("copper")
	var xp := int(game.skills.get("mining", 0))
	var selection: Dictionary = main.mining_target_cell_snapshot()
	var label := "%02d_%s_%s" % [sequence.size(), entry.view, "hit" if admitted else "free"]
	if capture and not await _joint_capture(label, 0):
		return false
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	var capture_family: RefCounted = main.active_mining_family
	if not _check(Intent.validate(intent) and intent.origin == feet and intent.tier == requested_tier
		and capture_family != null and capture_family.get_script().resource_path == "res://scripts/mining_frame_family.gd",
		"Native key captures the selected frame family and immutable equipment"):
		return false
	var frozen: Dictionary = main._frame_cell(intent).duplicate(true)
	var follow: bool = capture_family._southwest_follow
	if not _check(follow == (true and admitted and entry.size == Vector2i(2,2)),
		"Only an admitted 2×2 that needed a mark captures the adjustment at " + str(feet)):
		return false
	if replay_west and entry.view == "left" and entry.size == Vector2i(2,2):
		if not _check(capture_family._west_follow == admitted, "The one-pixel follow-through is frozen only on the admitted archived stance"):
			return false
	if entry.view == "right" and not _check(frozen.get("east_band") == ("center" if east_band.is_empty() else east_band),
		"The native stance belongs to the requested East band"):
		return false
	if not _check(frozen.accepted and frozen.requested == selection.cell and capture_family.contact_head().is_empty() == not admitted,
		"Reticle, frozen projection and pose branch agree"):
		return false
	# Move the pointer after the action captured it. The frame is still valid
	# on the previously selected cell, including at the callback tick.
	var previous_pointer: Vector2 = main.pointer_work_point
	main.pointer_work_point = Grid.center(frozen.reached + Vector2i(4, 4))
	var debit := 0.0
	var count := 0
	var frames: Dictionary = {}
	var impact := Vector2.INF
	var contact_cell := Vector2i.ZERO
	var contact_age := -1.0
	var contact_time: float = capture_family.contact_seconds()
	var delayed := false
	var seen_depths: Dictionary = {}
	for tick: int in range(30):
		var pending: bool = not main.pending_tool_action.is_empty()
		var marks_before: int = main.contact_marks.size()
		var dt: float = driver.dt
		if admitted and slow_contact and pending and main.tool_timeline_elapsed() >= contact_time - .03:
			delayed = true
			driver.dt = .09
		var energy: float = _expected_energy_after_tick(driver.dt)
		driver.step()
		driver.dt = dt
		debit += energy - float(game.energy)
		if capture and not await _joint_capture(label, tick + 1):
			return false
		if main.active_mining_family != null:
			var phase: float = capture_family.phase_for_elapsed(main.tool_timeline_elapsed())
			var shown: Dictionary = main.semantic_action_pose("hero", feet, intent.heading, "pickaxe", phase, 47, requested_tier)
			if not _check(shown.get("valid",false) and shown.prepared.feet == feet and main._frame_cell(intent) == frozen,
				"Every prepared frame retains the native feet and captured projection"):
				return false
			var commands: Array[Dictionary] = main.SemanticRendererScript.resolve_commands(shown.prepared.commands, capture_family.texture)
			if not _check(commands.size() == shown.prepared.commands.size() and not commands.is_empty(), "All native pose commands resolve to imported textures"):
				return false
			frames[int(shown.prepared.start_ms)] = commands.size()
			if follow and shown.prepared.start_ms == 190:
				var templates: Array = capture_family._active_frames.filter(func(row: Dictionary) -> bool: return row.start_ms == 190)
				var template: Dictionary = templates[0]
				for index: int in shown.prepared.commands.size():
					var base: Dictionary = template.commands[index]
					var actual: Dictionary = shown.prepared.commands[index]
					var okay: bool = actual.depth == base.depth and actual.path == base.path and actual.source == base.source
					if base.kind == "equipment":
						okay = okay and actual.origin == (feet+Vector2(base.origin)).round()+Vector2(base.post_snap)+Vector2.DOWN
						okay = okay and actual.rotation == base.rotation and actual.factor == base.factor
					else:
						var offset := Vector2.DOWN if base.depth == 20 else Vector2.ZERO
						var rect: Rect2 = base.destination
						okay = okay and actual.destination.position == (feet+rect.position).round()+Vector2(base.post_snap)+offset
					if not _check(okay,"Preserve the plant, material and grip through the corrected key"):
						return false
			if entry.view == "up_right" and shown.prepared.has("contact_head"):
				var depth: int = shown.prepared.contact_head.expected_depth
				seen_depths[depth] = true
				if replay_northeast and admitted and entry.size == Vector2i(2,2):
					var alive: bool = not game.removed.has(entry.id)
					if not _check(depth == (10 if alive else -10), "NE prepared depth follows the original live target"):
						return false
					var partition: Dictionary = main.semantic_mining_layers(main.motion_snapshot())
					if not _check(partition.get("split",false) == alive, "NE draw path splits only the live foreground head"):
						return false
			if replay_northwest and entry.view == "up_left" and admitted and shown.prepared.start_ms == 140:
				var head: Dictionary = shown.prepared.get("contact_head", {})
				if not _check(not head.is_empty() and absf(head.definition.rotation-capture_family.contact_head().definition.rotation) > .01,
					"Native NW contact follows the rotated head while the stone can deplete"):
					return false
		if pending and main.pending_tool_action.is_empty():
			count += 1
			if main.contact_marks.size() > marks_before and main.contact_marks.back().kind == "mineral":
				impact = main.contact_marks.back().position
			contact_cell = main.active_mining_contact.get("cell", Grid.INVALID_CELL)
			contact_age = main.tool_timeline_elapsed()
		if not _check(main.hero == feet and _in_floor() and not main.ui.modal, "Gesture keeps planted feet and the actual World"):
			return false
	main.pointer_work_point = previous_pointer
	var remaining: int = game.get_resource_hp(entry.id, 2)
	var depleted := admitted and remaining == 0
	sequence.append({"view":entry.view, "id":entry.id, "size":entry.size, "tier":requested_tier, "admitted":admitted,
		"feet":feet,"southwest_follow":follow, "east_band":frozen.get("east_band",""), "west_follow":capture_family._west_follow, "northwest_plan":capture_family._northwest_plan, "northeast_plan":capture_family._northeast_plan, "work_intent_cell":intent.cell, "projected_cell":frozen.reached, "contact_cell":contact_cell,
		"hp_before":hp, "hp_after":remaining, "energy":debit, "copper_delta":game.count("copper")-copper,
		"xp_delta":int(game.skills.get("mining", 0))-xp, "impact":impact, "contact_age":contact_age,
		"frames":frames, "callbacks":count, "depleted":depleted, "seen_depths":seen_depths.keys(), "delayed":delayed})
	var contact_frame := roundi(contact_time * 1000.0)
	var timing_ok: bool = not frames.has(contact_frame) and contact_age >= .18 if delayed \
		else frames.has(contact_frame) and contact_age >= contact_time and contact_age <= contact_time + driver.dt
	if not _check(count == 1 and timing_ok
		and remaining == (maxi(0,hp - 1 - requested_tier) if admitted else hp)
		and absf(debit - (4.0 if admitted else 0.0)) < .001
		and game.count("copper")-copper == int(depleted)
		and int(game.skills.get("mining", 0))-xp == (8 if depleted else 0)
		and (contact_cell == frozen.reached if admitted else contact_cell == Grid.INVALID_CELL),
		"Only one native callback resolves the captured cell and transaction"):
		return false
	if not _check(impact.is_finite() == admitted, "The native southwest hit requires a visible mark: " + str(sequence.back())):
		return false
	await driver.advance(.1)
	return _check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty()
		and main.active_mining_family == null and main._mining_frame_selection.is_empty(),
		"Ordinary completion clears the prepared capture and cell")

func _finish_joint() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Isolated progress restored")
	if not source_before.is_empty():
		_check(_hashes() == source_before, "Signed sources stayed literal")
	_check(sequence.size() == (16 if only_direction.is_empty() else 2), "All eight directions executed on the same scene")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_frame_southwest01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"cases":sequence,"images":small_images,"world":"res://scripts/world.gd","lifecycle":lifecycle,"frame_profile_sha":"cdf750d285bce4dae49a0bdcce04e27260a8462a6201e5b94c069fe4b709ce95","inputs":logical_inputs,"alternate":alternate,"restored":restored,"requested_tier":requested_tier,"direction":only_direction,"upgrades":upgrade_receipts,"normal_publication":false,"bundle_install":true,"authored_copper_diagnostic":true}, "\t", true, true))
	file.close()
	print("SOUTHERN JOINT | checks=%d actions=%d failures=%d" % [checks, sequence.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)

func _joint_capture(label: String, tick: int) -> bool:
	if not await _small_capture("%s_%02d" % [label, tick]):
		return false
	var frame: Dictionary = small_images.back()
	var active: bool = main.active_mining_family != null
	frame["key"] = main.active_mining_family.key_for_elapsed(main.tool_timeline_elapsed()) if active else -1
	frame["actor_feet"] = main.hero
	frame["marks"] = main.contact_marks.duplicate(true)
	frame["notices"] = main._mining_feedback._hud.rows.duplicate(true)
	frame["bars"] = main._mining_feedback.bar_layout.snapshot().bars
	frame["elapsed"] = main.tool_timeline_elapsed()
	frame["focused"] = DisplayServer.window_is_focused()
	return true

var lifecycle: Dictionary = {}

func _check_rehearsal_continue() -> void:
	var inventory: Dictionary = game.inventory.duplicate(true)
	var xp: Dictionary = game.skills.duplicate(true)
	var energy: float = game.energy
	var floor_namespace: String = game.current_dungeon_namespace()
	var saved_hp: Dictionary = {}
	for row: Dictionary in sequence:
		saved_hp[row.id] = game.get_resource_hp(row.id, 2)
	await driver.tap_key(KEY_SPACE)
	if not _check(main.active_mining_family != null and not main.pending_tool_action.is_empty(),
		"New live swing remains pending before the pause"):
		return
	await driver.tap_key(KEY_ESCAPE)
	if not _check(main.ui.modal and not main.pending_tool_action.is_empty(), "Pause freezes the pending work"):
		return
	if not _check(await driver.activate_button("Menu principal"), "Pause menu saves and returns to title"):
		return
	if not _check(not main.started and main.active_mining_family == null and main.pending_tool_action.is_empty()
		and main._mining_frame_selection.is_empty(), "Native title cancels the pending frame and selection"):
		return
	if not _check(await driver.activate_button("Continuar"), "Continue loads the private save by input"):
		return
	if not _check(main.started and _in_floor() and game.current_dungeon_namespace() == floor_namespace,
		"Continue restored the same generated floor and namespace"):
		return
	for id: String in saved_hp:
		_check(game.get_resource_hp(id, 2) == saved_hp[id], "Continue preserves native ore HP and removal")
	_check(absf(game.energy - energy) < .0001 and _same_saved_counts(game.inventory, inventory) and _same_saved_counts(game.skills, xp) and main.contact_marks.is_empty()
		and main.pending_tool_action.is_empty(), "Cancelled action never debits, creates a reward or replays its effect: " +
		str([energy,game.energy,_same_saved_counts(game.inventory, inventory),_same_saved_counts(game.skills, xp),main.contact_marks.size()]))
	lifecycle = {"namespace":floor_namespace,"resources":saved_hp,"pending_cancelled":true,"continued":true}

func _same_saved_counts(after: Dictionary, before: Dictionary) -> bool:
	if after.size() != before.size():
		return false
	for key: String in before:
		if not after.has(key) or float(after[key]) != float(before[key]):
			return false
	return true

func _walk_archived_west() -> bool:
	var target := Vector2(1010.901611328125,367.106689453125)
	if not await driver.walk_to(target,2.0):
		return false
	var navigation_step: float = driver.dt
	for axis: Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
		var remaining := (target - Vector2(main.hero)).dot(axis)
		if absf(remaining) <= .00005:
			continue
		driver.steer(axis * signf(remaining))
		driver.dt = absf(remaining) / main.WALK_SPEED
		driver.step()
		driver.release_all()
	driver.steer(Vector2.LEFT)
	driver.dt = 0.0
	driver.step()
	driver.release_all()
	driver.dt = navigation_step
	return main.hero == target

# Original input-derived stances from native_northwest_tiers01.zip.
func _replay_northwest(entry: Dictionary) -> bool:
	var small: bool = entry.size == Vector2i.ONE
	var replay: Dictionary = entry.duplicate()
	if small:
		replay.id = "ore:1:1:false:3"
	var ore: Dictionary = _resource(replay.id)
	var free_feet := Vector2(1037.360107421875,194.7250213623047) if small else Vector2(1005.681396484375,419.3884582519531)
	var hit_feet := Vector2(1036.0401611328125,216.2032012939453) if small else Vector2(1004.3614501953125,440.1483154296875)
	var cell := Vector2i(31,5) if small else Vector2i(30,12)
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == replay.size and _in_floor()
		and main.world.data == canonical.data and main.get_instance_id() == controller_id and main.world.get_instance_id() == shared_world_id,
		"The archived NW approach uses the same generated reserve and scene"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(await _walk_archived_northwest(free_feet) and main.mining_preview().is_empty(),
		"Physical input reaches the archived free stance"):
		return false
	if not await _joint_gesture(replay, ore, false):
		return false
	if not _check(sequence.back().northwest_plan == {"free":true,"shift":Vector2(5,0),"angle":10.0},
		"Archived free stance captures its own follow-through"):
		return false
	if not _check(await _walk_archived_northwest(hit_feet) and main.mining_preview().get("resource_id") == replay.id
		and main.mining_preview().get("cell") == cell, "Physical input reaches the archived admitted tile"):
		return false
	if not await _joint_gesture(replay, ore, true):
		return false
	var expected := {"free":false,"shift":Vector2(-3,-4) if small else Vector2(-5,-5),"angle":12.0 if small else 16.0}
	var witness := Vector2(1013.5,183) if small else Vector2(981,405)
	return _check(sequence.back().northwest_plan == expected and sequence.back().impact == witness,
		"Admitted NW lean and steel witness reproduce the signed stance: " + str(sequence.back()))

func _walk_archived_northwest(target: Vector2, heading: Vector2 = Vector2(-1,-1)) -> bool:
	if not await driver.walk_to(target,2.0):
		return false
	var navigation_step: float = driver.dt
	for axis: Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
		var remaining := (target - Vector2(main.hero)).dot(axis)
		if absf(remaining) <= .00005:
			continue
		driver.steer(axis * signf(remaining))
		driver.dt = absf(remaining) / main.WALK_SPEED
		driver.step()
		driver.release_all()
	driver.steer(heading.normalized())
	driver.dt = 0.0
	driver.step()
	driver.release_all()
	driver.dt = navigation_step
	return main.hero.distance_to(target) <= .00015


# West edge of the large reserve recorded by the signed NE depth pilot.
func _replay_northeast(entry: Dictionary) -> bool:
	var ore: Dictionary = _resource(entry.id)
	var free_feet := Vector2(499.2063,174.3713)
	var hit_feet := Vector2(534.9968,137.3194)
	var heading := Vector2(1,-1)
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == entry.size and _in_floor()
		and main.world.data == canonical.data and main.get_instance_id() == controller_id and main.world.get_instance_id() == shared_world_id,
		"The archived NE approach uses the same generated reserve and scene"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(await _walk_archived_northwest(free_feet,heading) and main.mining_preview().is_empty(),
		"Physical input reaches the archived NE free stance"):
		return false
	if not await _joint_gesture(entry,ore,false):
		return false
	if not _check(await _walk_archived_northwest(hit_feet,heading) and main.mining_preview().get("resource_id") == entry.id
		and main.mining_preview().get("cell") == Vector2i(17,3)
		and Vector2(main.tile_resource_pose(ore).sort_position).y > main.hero.y,
		"Physical input reaches the archived NE admitted tile with the rock in front"):
		return false
	if not await _joint_gesture(entry,ore,true):
		return false
	var row: Dictionary = sequence.back()
	var expected_depths := [] if slow_contact else [10 if requested_tier == 0 else -10]
	return _check(row.northeast_plan.shift == Vector2(4,-3) and row.seen_depths == expected_depths,
		"NE translation stays frozen while depth follows the visible state: " + str(row))



func _replay_southwest(entry: Dictionary) -> bool:
	var name: String = MATERIALS[requested_tier] + ("_alternate" if alternate else "_standard")
	var recorded: Array = SOUTHWEST_REPLAY[name]
	var ore: Dictionary = _resource(entry.id)
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == entry.size and _in_floor()
		and main.world.data == canonical.data and main.get_instance_id() == controller_id and main.world.get_instance_id() == shared_world_id,
		"The same generated floor owns the southwest reserve"):
		return false
	await driver.tap_key(KEY_4)
	if not _check(await _walk_archived_northwest(recorded[0],Vector2(-1,1)) and main.mining_preview().is_empty(),
		"Native input reaches the signed free stance"):
		return false
	if not await _joint_gesture(entry,ore,false):
		return false
	if not _check(await _walk_archived_northwest(recorded[1],Vector2(-1,1)) and main.mining_preview().get("resource_id") == entry.id,
		"Native input reaches the signed admitted southwest stance"):
		return false
	return await _joint_gesture(entry,ore,true)
