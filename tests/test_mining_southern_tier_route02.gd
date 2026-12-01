extends "res://tests/test_mining_southern_tier_fixture02.gd"

const ROUTES := [
	{"view":"down_right","id":"ore:1:1:false:0","pair":8,"size":Vector2i.ONE},
	{"view":"down","id":"ore:1:1:false:0","pair":1,"size":Vector2i.ONE},
	{"view":"down_left","id":"ore:1:1:false:1","pair":9,"size":Vector2i(2,2)},
]
const ALTERNATE_ROUTES := [
	{"view":"down_left","id":"ore:1:1:false:0","pair":9,"size":Vector2i.ONE},
	{"view":"down_right","id":"ore:1:1:false:1","pair":8,"size":Vector2i(2,2)},
	{"view":"down","id":"ore:1:1:false:1","pair":1,"size":Vector2i(2,2)},
]
const UPGRADE_INPUTS := [{"copper": 5, "wood": 4}, {"iron": 6, "wood": 6}, {"crystal": 8, "gear": 2}]
const MATERIALS := ["starter", "copper", "iron", "lunar"]
var requested_tier := MATERIALS.find(OS.get_environment("LUNAVALE_SE_JOINT_UPGRADE"))

func _buy_review_tier() -> bool:
	for index: int in range(requested_tier):
		var price := (index + 1) * 100
		var result: Dictionary = game.grant_reward("review:southern_tier:%d" % index,
			{"source": "story", "items": UPGRADE_INPUTS[index], "money": price}, false)
		var funds: int = game.money
		if not _check(result.get("success", false) and game.upgrade() and game.equipment == index + 1 and game.money == funds - price,
			"Change material through the actual upgrade transaction"):
			return false
	return _check(game.equipment == requested_tier, "Captured gear comes from the new upgrade")

var alternate := OS.get_environment("LUNAVALE_MINING_SOUTHERN_ALTERNATE") == "1"
var sequence: Array[Dictionary] = []
var logical_inputs := 0
var controller_id := 0
var shared_world_id := 0

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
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
	if not _check(requested_tier in [1, 2, 3] and game.equipment == 0 and game.select_dungeon_generation(2, CAPABILITIES, SIZES, false).get("valid", false),
		"New story with starter and the private V2 floor"):
		await _finish_joint()
		return
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	controller_id = main.get_instance_id()
	shared_world_id = main.world.get_instance_id()
	var routes: Array = (ALTERNATE_ROUTES if alternate else ROUTES).duplicate(true)
	routes.append({"view":"down_right","id":"ore:1:1:false:0","pair":8,"size":Vector2i.ONE,"upgrade":true} if alternate
		else {"view":"down_right","id":"ore:1:1:false:1","pair":8,"size":Vector2i(2,2),"upgrade":true})
	for route: Dictionary in routes:
		if route.get("upgrade", false) and not _buy_review_tier():
			break
		if not await _run_route(route):
			break
	logical_inputs = driver.event_count
	for error: String in driver.failures:
		_check(false, error)
	await _finish_joint()

func _run_route(entry: Dictionary) -> bool:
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
	if not await _walk_pair(route):
		return false
	await driver.tap_key(KEY_4)
	if not _check(main.actor_direction(main.facing) == entry.view and main.tool == 3 and main.mining_preview().is_empty(),
		"Keyboard reaches the free stance and the selected view"):
		return false
	if not await _joint_gesture(entry, ore, false):
		return false
	var heading: Vector2 = Vector2(route.step).normalized()
	driver.steer(heading)
	var reached := false
	for step: int in range(20):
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
	var effects: int = main.contact_fx_snapshot().events.size()
	var copper: int = game.count("copper")
	var xp := int(game.skills.get("mining", 0))
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and main.actor_direction(intent.heading) == entry.view and intent.tier == game.equipment
		and main.pending_tool_action.get("strength") == 1 + int(intent.tier),
		"Fresh input captures the current direction on the same controller"):
		return false
	var debit := 0.0
	var contact: Dictionary = {}
	var count := 0
	var keys := {}
	for tick: int in range(30):
		var energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += energy - float(game.energy)
		if entry.view == "down_right":
			var pose: Dictionary = main.se_tier_readback()
			if not pose.is_empty():
				if not _check(pose.valid and pose.feet == feet and pose.paths == ([] if pose.key == 4 else [pose.expected]),
					"The current material owns each visible SE key"):
					return false
				keys[pose.key] = pose.expected
		if pending and main.pending_tool_action.is_empty():
			count += 1
			var geometry: Dictionary = main.tile_resource_pose(ore)
			var target_after: bool = main.semantic_mining_layers(main.motion_snapshot()).is_empty() and geometry.sort_position.y > main.hero.y
			var visible: bool
			if entry.view == "down":
				visible = main.south_visible_contact(ore, target_after).contact
			elif entry.view == "down_left":
				var measured: Dictionary = main.southwest_visible_contact(ore, target_after)
				if not _check(measured.witness or measured.reason_code == "PresentationRefused:no_closed_pixel_contact",
					"Sudoeste uses the signed presentation"):
					return false
				visible = measured.witness
			else:
				var measured: Dictionary = main.bevel_optical(ore, target_after)
				if not _check(measured.get("valid", false), "Sudeste uses the signed presentation"):
					return false
				visible = measured.nearest_gap == 0.0
			contact = {"view":entry.view,"id":entry.id,"admitted":admitted,"visible":visible,
				"cell":intent.cell,"feet":feet,"reticle":main.mining_target_cell_snapshot()}
		if not _check(main.hero == feet and _in_floor() and not main.ui.modal,
			"Gesture retains planted feet and world"):
			return false
	var after_hp: int = game.get_resource_hp(entry.id, 2)
	var depleted := admitted and after_hp == 0
	var events: Array = main.contact_fx_snapshot().events
	contact.merge({"hp_before":hp,"hp_after":after_hp,"energy":debit,"depleted":depleted,"tier":int(intent.tier),"keys":keys,
		"copper_delta":game.count("copper")-copper,"xp_delta":int(game.skills.get("mining", 0))-xp})
	if not _check(count == 1 and not contact.is_empty() and after_hp == (maxi(0, hp - 1 - int(intent.tier)) if admitted else hp) and
		(entry.view != "down_right" or keys.size() == 5) and
		is_equal_approx(debit, 4.0 if admitted else 0.0) and events.size() - effects == int(admitted) and
		game.count("copper")-copper == int(depleted) and int(game.skills.get("mining", 0))-xp == (8 if depleted else 0),
		"One native transaction, no cross-view duplicate effect or reward"):
		return false
	sequence.append(contact)
	if admitted:
		var event: Dictionary = events[-1]
		contact["effect"] = event
		contact["optical"] = main.bevel_optical(ore)
		if not _check(contact.visible and event.visual_status == "closed_contact" and event.witness.direction == entry.view
			and event.marks_after == event.marks_before + 1 and (entry.view != "down_right" or int(event.witness.captured_tier) == int(intent.tier)), "Fresh visual effect comes from the current direction and gear"):
			return false
	elif not _check(not contact.visible, "Free gesture keeps the visible head off the stone"):
		return false
	await driver.advance(.1)
	return _check(main.active_work_intent.is_empty() and main.pending_tool_action.is_empty() and main.active_mining_family == null,
		"Action cleared before the next orientation")

func _finish_joint() -> void:
	await _destroy_main()
	var restored := false
	if owns_override:
		restored = game.unpack(old_pack)
		game.save_override = old_override
		_check(restored and str(game.save_override) == old_override, "Isolated progress restored")
	if not source_before.is_empty():
		_check(_hashes() == source_before, "Signed sources stayed literal")
	_check(sequence.size() == 8, "All three directions executed on the same scene")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_southern_tier_route02","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"cases":sequence,"inputs":logical_inputs,"alternate":alternate,"restored":restored,"normal_publication":false}, "\t", true, true))
	file.close()
	print("SOUTHERN JOINT | checks=%d actions=%d failures=%d" % [checks, sequence.size(), failures.size()])
	quit(0 if failures.is_empty() else 1)
