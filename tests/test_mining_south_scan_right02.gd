extends "res://tests/test_mining_south_scan_right02_fixture.gd"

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
	await _scan_south()
	logical_inputs = driver.event_count
	for error: String in driver.failures:
		_check(false, error)
	await _finish_joint()

func _run_route(entry: Dictionary) -> bool:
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
		"feet":feet, "east_band":frozen.get("east_band",""), "west_follow":capture_family._west_follow, "northwest_plan":capture_family._northwest_plan, "northeast_plan":capture_family._northeast_plan, "work_intent_cell":intent.cell, "projected_cell":frozen.reached, "contact_cell":contact_cell,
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
	if not _check(admitted or not impact.is_finite(), "A free gesture must remain without an impact: " + str(sequence.back())):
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
	_check(not scan_rows.is_empty(), "The South sweep produced measurements")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_frame_south_continuous02","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"samples":scan_rows,"lanes":scan_lanes,"images":small_images,"world":"res://scripts/world.gd","lifecycle":lifecycle,"frame_profile_sha":"cdf750d285bce4dae49a0bdcce04e27260a8462a6201e5b94c069fe4b709ce95","inputs":logical_inputs,"alternate":alternate,"restored":restored,"requested_tier":requested_tier,"direction":only_direction,"upgrades":upgrade_receipts,"normal_publication":false,"bundle_install":true,"authored_copper_diagnostic":true}, "\t", true, true))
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

const ScanRaster = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const SouthCuff = preload("res://scripts/mining_frame_south.gd")
var scan_raster := ScanRaster.new()
var scan_images: Dictionary = {}
var scan_palettes: Dictionary = {}
var scan_rows: Array[Dictionary] = []
var scan_lanes: Array[Dictionary] = []

func _scan_south() -> void:
	await driver.tap_key(KEY_4)
	var ore: Dictionary = _resource("ore:1:1:false:13")
	if not _check(not ore.is_empty() and Grid.footprint(ore).size == Vector2i(2,2),"Native authored 2x2 reserve"):
		return
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _check(geometry.get("variant_id") == SouthCuff.VARIANT and geometry.get("source_pixel_sha256") == SouthCuff.SURFACE_PIXELS,
		"Exact signed South surface"):
		return
	var face := OS.get_environment("LUNAVALE_SOUTH_SCAN_FACE")
	var column := 1 if face == "right" else 0
	var center_x: float = Grid.center(ore.tile_origin+Vector2i(column,0)).x
	var outside_y: float = Grid.center(ore.tile_origin-Vector2i(0,1)).y
	var phases: Array[float] = []
	for tick: int in range(12):
		phases.append(float(tick)/60.0)
	for ms: int in range(164,190):
		phases.append(float(ms)/1000.0)
	phases.sort()
	for offset: float in [0.0643,-12.,-10.,-8.,-7.,-6.,-5.,-4.,-3.,-2.,-1.,.9541,1.,2.,3.,4.,5.,6.,7.,8.,10.,12.]:
		var x := center_x+offset
		var start := Vector2(x,outside_y-24.)
		if not main.world.walkable(start):
			scan_lanes.append({"offset":offset,"status":"blocked_start","start":start})
			continue
		var earlier_errors: int = driver.failures.size()
		if not await _walk_archived_northwest(start,Vector2.DOWN):
			scan_lanes.append({"offset":offset,"status":"unreachable_start","start":start,"actual":main.hero,"driver_failures":driver.failures.slice(earlier_errors)})
			driver.failures.resize(earlier_errors)
			continue
		var first := scan_rows.size()
		for step: int in range(35):
			if not _scan_south_point(ore,geometry,offset,step,phases):
				break
			var feet: Vector2 = main.hero
			driver.steer(Vector2.DOWN)
			driver.step()
			driver.release_all()
			if not _in_floor() or main.ui.modal:
				_check(false,"Native south lane remained on the floor: "+str([offset,step]))
				return
			if main.hero.distance_squared_to(feet)<.00001:
				break
		scan_lanes.append({"offset":offset,"status":"walked","start":start,"last":main.hero,"samples":scan_rows.size()-first})
	_check(not scan_rows.is_empty() and scan_rows.any(func(row: Dictionary) -> bool: return row.admitted),"The route has native south gestures and admitted strikes")

func _scan_south_point(ore: Dictionary, geometry: Dictionary, offset: float, step: int, phases: Array[float]) -> bool:
	var feet: Vector2 = main.hero
	var intent: Dictionary = main.work_intent("pickaxe")
	var selection: Dictionary = main._frame_cell(intent)
	var admission: Dictionary = main.mining_preview(intent)
	if not admission.is_empty() and admission.resource_id != ore.id:
		return true
	var hp: int = game.get_resource_hp(ore.id,2)
	var energy: float = game.energy
	driver.press_key(KEY_SPACE)
	driver.release_key(KEY_SPACE)
	var action: RefCounted = main.active_mining_family
	if not _check(action != null and main.active_work_intent.origin == feet and action.contact_seconds() == .19,
		"Keyboard selects the south family with planted feet and contact at 190 ms"):
		return false
	var follows: bool = action._south_follow
	var reach: Vector2 = action._south_reach
	if not _check(follows == (reach != Vector2.ZERO),"The frozen reach matches the capture state"):
		return false
	var admitted := not admission.is_empty()
	var old_contact: Dictionary = {}
	var new_contact: Dictionary = {}
	var old_gap: Dictionary = {}
	var new_gap: Dictionary = {}
	var changed_precontact: Array = []
	var precontact_checks := 0
	var maximum_precontact := 0
	if admitted:
		var base := _scan_south_pose(action,feet,.19,false)
		var selected := _scan_south_pose(action,feet,.19,follows)
		old_contact = main._mining_frame_contact.evaluate(base,base.get("contact_head",action.contact_head()),geometry,feet.y,main._frame_texture)
		new_contact = main._mining_frame_contact.evaluate(selected,selected.get("contact_head",action.contact_head()),geometry,feet.y,main._frame_texture)
		if not _check(new_contact.get("witness",false) and (not follows or Grid.cell_at(new_contact.point) == admission.cell),
			"Admitted south pose reaches the rock in the captured cell: "+str(feet)):
			return false
		if not old_contact.get("witness",false):
			old_gap = _scan_visible_gap(base,base.get("contact_head",action.contact_head()),geometry,feet)
		if not new_contact.get("witness",false):
			new_gap = _scan_visible_gap(selected,selected.get("contact_head",action.contact_head()),geometry,feet)
	if follows:
		for elapsed: float in phases:
			var base := _scan_south_pose(action,feet,elapsed,false)
			var selected := _scan_south_pose(action,feet,elapsed,true)
			if base.commands == selected.commands:
				continue
			var a := _scan_tool_pixels(geometry,base,admitted)
			var b := _scan_tool_pixels(geometry,selected,admitted)
			precontact_checks += 1
			maximum_precontact = maxi(maximum_precontact,maxi(a.closed,b.closed))
			if a.visible_pixels != b.visible_pixels or a.closed_pixels != b.closed_pixels:
				changed_precontact.append({"ms":elapsed*1000.,"key_ms":selected.start_ms,"old":a,"new":b})
	var projected: Dictionary = {}
	if admitted and not new_contact.get("witness",false):
		var trial := _scan_south_pose(action,feet,.19,false)
		SouthCuff.apply(trial,SouthCuff.SHIFT)
		var counter: Dictionary = main._mining_frame_contact.evaluate(trial,trial.get("contact_head",action.contact_head()),geometry,feet.y,main._frame_texture)
		projected = {"edge_cell":Grid.cell_at(trial.working_edge),"witness":counter,
			"witness_cell":Grid.cell_at(counter.point) if counter.get("witness",false) else Grid.INVALID_CELL}
	action._south_follow = follows
	main.cancel_tool_action()
	if not _check(game.get_resource_hp(ore.id,2)==hp and main.hero==feet and game.energy==energy,"A/B sampling preserves HP, energy and feet"):
		return false
	scan_rows.append({"feet":[feet.x,feet.y],"offset":offset,"step":step,"resource":ore.id,"admitted":admitted,
		"selected_cell":selection.get("reached"),"admitted_cell":admission.get("cell"),"follow":follows,"reach":reach,
		"baseline":old_contact,"candidate":new_contact,"gap_before":old_gap,"gap_after":new_gap,
		"fixed_projection":projected,"precontact_checks":precontact_checks,"maximum_precontact":maximum_precontact,
		"changed_precontact":changed_precontact})
	return true

func _scan_south_pose(action: RefCounted, feet: Vector2, elapsed: float, follow: bool) -> Dictionary:
	action._south_follow = follow
	var phase: float = action.phase_for_elapsed(elapsed)
	return action.resolve(phase,feet,47,"down",requested_tier,main.world.region).prepared

func _scan_texture(path: String) -> Image:
	if not scan_images.has(path):
		var texture: Texture2D = main._frame_texture(path)
		if texture != null:
			scan_images[path] = texture.get_image()
	return scan_images.get(path)

func _scan_surface(geometry: Dictionary) -> Dictionary:
	return {"source":geometry.source,"source_sha256":geometry.source_sha256,"variant_id":geometry.variant_id,
		"native_canvas":Vector2(geometry.native_canvas),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}

func _scan_tool_pixels(geometry: Dictionary, pose: Dictionary, admitted: bool) -> Dictionary:
	var surface := _scan_surface(geometry)
	var rect: Rect2 = geometry.draw_rect
	var rock: Image = _scan_texture(geometry.source)
	var mask: Dictionary = scan_raster._surface_mask(rect,surface,rock)
	var pos := Vector2i(rect.position)
	var target_after: bool = geometry.sort_position.y > main.hero.y
	var split: bool = admitted and main.SemanticRendererScript.world_partition(pose.commands,main.hero.y,geometry.sort_position.y).split
	var visible := 0
	var closed := 0
	var visible_pixels: Array = []
	var closed_pixels: Array = []
	var hidden := 0
	var point := Vector2i.ZERO
	for gear: Dictionary in pose.commands:
		if gear.kind != "equipment":
			continue
		var key := str([gear.path,gear.source])
		var art: Image = _scan_texture(gear.path)
		if art == null:
			continue
		if not scan_palettes.has(key):
			var palette := {}
			for y: int in range(int(gear.source.position.y),int(gear.source.end.y)):
				for x: int in range(int(gear.source.position.x),int(gear.source.end.x)):
					var pixel := art.get_pixel(x,y)
					if pixel.a>0.0:
						palette[int(pixel.to_rgba32())] = true
			scan_palettes[key] = palette.keys()
		var definition := {"head_region":gear.source,"metal_rgba32":scan_palettes[key],"rotation":gear.rotation,"factor":gear.factor,
			"command_source":gear.source,"command_destination":gear.destination,"source":gear.path}
		var drawn: Dictionary = scan_raster._head_mask(gear,definition,art)
		for pixel: Vector2i in drawn:
			var at := Vector2i(gear.origin)+pixel
			var touching := mask.has(at-pos)
			var near := touching
			for dx: int in [-1,0,1]:
				for dy: int in [-1,0,1]:
					near = near or mask.has(at-pos+Vector2i(dx,dy))
			if not near:
				continue
			var own: Dictionary = scan_raster._head_visible(at,pose.commands,gear,_scan_texture)
			if not own.get("visible",false):
				continue
			if target_after and not (split and gear.depth>0):
				hidden += int(touching)
			else:
				visible += int(touching)
				closed += 1
				closed_pixels.append(at)
				if touching:
					visible_pixels.append(at)
				point = at
	return {"visible":visible,"closed":closed,"visible_pixels":visible_pixels,"closed_pixels":closed_pixels,"behind_target":hidden,"sample_pixel":point,"target_after":target_after,"split":split}


func _scan_visible_gap(pose: Dictionary, head: Dictionary, geometry: Dictionary, feet: Vector2) -> Dictionary:
	if head.is_empty():
		return {}
	var definition: Dictionary = head.definition
	var rect: Rect2 = geometry.draw_rect
	var origin := Vector2i(rect.position)
	var stone: Dictionary = scan_raster._surface_mask(rect,_scan_surface(geometry),_scan_texture(geometry.source))
	var partition: Dictionary = main.SemanticRendererScript.world_partition(pose.commands,feet.y,geometry.sort_position.y)
	var covered: bool = geometry.sort_position.y > feet.y and not partition.split
	for command: Dictionary in pose.commands:
		if command.kind!="equipment" or command.path!=definition.source or command.source!=definition.command_source or command.depth!=head.expected_depth:
			continue
		var pixels: Dictionary = scan_raster._head_mask(command,definition,_scan_texture(command.path))
		var best := INF
		var pair := []
		for local: Vector2i in pixels:
			var point := local+Vector2i(command.origin)
			if (covered and stone.has(point-origin)) or not scan_raster._head_visible(point,pose.commands,command,_scan_texture).get("visible",false):
				continue
			for value: Vector2i in stone:
				var rock := value+origin
				var dx := maxi(0,absi(point.x-rock.x)-1)
				var dy := maxi(0,absi(point.y-rock.y)-1)
				var gap_squared := dx*dx+dy*dy
				if gap_squared<best:
					best = gap_squared
					pair = [[point.x,point.y],[rock.x,rock.y]]
		return {"gap_px":sqrt(best),"nearest_pixels":pair}
	return {}
