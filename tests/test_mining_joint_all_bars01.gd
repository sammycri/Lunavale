extends "res://tests/test_mining_joint_all_bars_fixture01.gd"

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
	{"view":"left","id":"ore:1:1:false:1","pair":6,"size":Vector2i(2,2)},
	{"view":"down_left","id":"ore:1:1:false:5","pair":9,"size":Vector2i.ONE},
	{"view":"up_left","id":"ore:1:1:false:11","pair":11,"size":Vector2i.ONE},
	{"view":"down_right","id":"ore:1:1:false:9","pair":8,"size":Vector2i.ONE},
	{"view":"down","id":"ore:1:1:false:6","pair":1,"size":Vector2i.ONE},
	{"view":"up","id":"ore:1:1:false:3","pair":2,"size":Vector2i.ONE},
	{"view":"up_right","id":"ore:1:1:false:7","pair":10,"size":Vector2i(2,2)},
	{"view":"right","id":"ore:1:1:false:13","pair":5,"size":Vector2i(2,2)},
]
var requested_tier := MATERIALS.find(OS.get_environment("LUNAVALE_MINING_JOINT_MATERIAL"))
var only_direction := OS.get_environment("LUNAVALE_MINING_JOINT_DIRECTION")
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
	main.joint_notice_sampled.connect(_record_joint_notices)
	canonical = Dispatch.generate(2, "82424", 1, false, CAPABILITIES, SIZES)
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	if not _check(main.south_bridge.ready and main.ne_tiers_ready and main.nw_tiers_ready and main.sw_materials.valid, "Directional sources loaded"):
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
		if not only_direction.is_empty() and route.view != only_direction:
			continue
		if not await _run_route(route):
			await driver.advance(.6)
	if failures.is_empty():
		await driver.advance(1.22)
		_validate_joint_notices()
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
	if entry.view in ["up", "up_left", "up_right", "right", "left"]:
		var far: Vector2i = route.outside - route.step
		if not _check(main.world.walkable(Grid.center(far)) and await driver.walk_to(Grid.center(far), 2.0),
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
	var effects: int = main.contact_fx_snapshot().events.size()
	var copper: int = game.count("copper")
	var xp := int(game.skills.get("mining", 0))
	var label := "%02d_%s_%s" % [sequence.size(), entry.view, "hit" if admitted else "free"]
	if capture and not await _joint_capture(label, 0):
		return false
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and main.actor_direction(intent.heading) == entry.view
		and intent.tier == requested_tier and main.action_equipment_tier == requested_tier
		and main.pending_tool_action.get("strength") == 1 + requested_tier,
		"Fresh input captures the current direction on the same controller"):
		return false
	var debit := 0.0
	var contact: Dictionary = {}
	var count := 0
	var nw_frames := 0
	var bridge_frames := 0
	var se_frames := {}
	var ne_preparation := {}
	for tick: int in range(30):
		var energy: float = _expected_energy_after_tick(driver.dt)
		var pending: bool = not main.pending_tool_action.is_empty()
		driver.step()
		debit += energy - float(game.energy)
		if capture and not await _joint_capture(label, tick + 1):
			return false
		if entry.view == "down_right" and main.active_mining_family != null:
			var se: Dictionary = main.se_tier_readback()
			if not _check(se.get("valid",false) and se.feet == feet and se.paths == ([] if se.key == 4 else [se.expected]),
				"Live SE poses use the signed material"):
				return false
			se_frames[se.key] = se.expected
		if entry.view == "down" and main.south_bridge_is_live():
			var bridge: Dictionary = main._s8_pose(feet)
			if not _check(bridge.get("valid", false) and bridge.feet == feet, "South passes through the authored intermediate"):
				return false
			bridge_frames += 1
		if entry.view == "up_right" and not admitted and main.active_mining_family != null:
			var key: int = main.active_mining_family.key_for_elapsed(main.tool_timeline_elapsed())
			if key in [0, 1] and not ne_preparation.has(key):
				var pose: Dictionary = main.ne_windup_optical(ore, key, requested_tier)
				if not _check(main._windup_active_key() == key and pose.get("valid", false) and not pose.closed and pose.visible_head > 0,
					"NE preparation keeps the visible steel off the stone"):
					return false
				ne_preparation[key] = pose
		if entry.view == "up_left" and main.active_mining_family != null:
			var pose: Dictionary = main.nw_live_pose(feet, float(main.motion_snapshot().phase))
			if not _check(pose.get("valid", false) and pose.primary_error <= 2.0 and main.nw_current_plan().sequence == intent.sequence and pose.nw_branch == ("admitted" if admitted else "free"),
				"Current NW capture retains the body and chosen projection branch"):
				return false
			nw_frames += 1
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
			"Gesture retains planted feet and world: " + str([entry.view,admitted,tick,feet,main.hero,_in_floor(),main.ui.modal])):
			return false
	var after_hp: int = game.get_resource_hp(entry.id, 2)
	var depleted := admitted and after_hp == 0
	var events: Array = main.contact_fx_snapshot().events
	contact.merge({"hp_before":hp,"hp_after":after_hp,"energy":debit,"depleted":depleted,
		"copper_delta":game.count("copper")-copper,"xp_delta":int(game.skills.get("mining", 0))-xp,"nw_frames":nw_frames,"bridge_frames":bridge_frames,"ne_preparation":ne_preparation,"se_frames":se_frames,"tier":requested_tier,"size":entry.size})
	contact["contact_callbacks"] = count
	contact["event_delta"] = events.size() - effects
	contact["goal"] = entry
	sequence.append(contact)
	if not _check(count == 1 and contact.has("cell") and (entry.view != "down" or bridge_frames > 0)
		and (entry.view != "up_right" or admitted or ne_preparation.size() == 2) and (entry.view != "down_right" or se_frames.size() == 5) and after_hp == (maxi(0,hp - 1 - requested_tier) if admitted else hp) and
		is_equal_approx(debit, 4.0 if admitted else 0.0) and events.size() - effects == int(admitted) and
		game.count("copper")-copper == int(depleted) and int(game.skills.get("mining", 0))-xp == (8 if depleted else 0),
		"One native transaction, no cross-view duplicate effect or reward: " + str(contact)):
		return false
	if admitted:
		var event: Dictionary = events[-1]
		contact["effect"] = event
		contact["optical"] = main.bevel_optical(ore)
		if not _check(contact.visible and event.visual_status == "closed_contact" and event.witness.direction == entry.view
			and event.marks_after == event.marks_before + 1 and int(event.witness.get("captured_tier",0)) == requested_tier,
			"Fresh visual effect comes from the current direction and material: " + str(event)):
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
	_check(sequence.size() == (16 if only_direction.is_empty() else 2), "All eight directions executed on the same scene")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_joint_all_bars01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"cases":sequence,"images":small_images,"inputs":logical_inputs,"notices":notice_frames,"notice_samples":notice_samples,"alternate":alternate,"restored":restored,"requested_tier":requested_tier,"direction":only_direction,"upgrades":upgrade_receipts,"normal_publication":false}, "\t", true, true))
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
	frame["bridge"] = main.south_bridge_is_live()
	frame["elapsed"] = main.tool_timeline_elapsed()
	frame["focused"] = DisplayServer.window_is_focused()
	var labels: Array[Dictionary] = []
	for row: Dictionary in main.inspect_mineral_reward_rows(false):
		labels.append({"id":row.id,"serial":row.serial,"view":row.view,"mode":row.mode,
			"placed":row.placed,"legacy":row.legacy,"actor":row.actor})
	frame["notices"] = labels
	if label.get_slice("_",1) == "right":
		var layout: RefCounted = main._sword_feedback_layout
		var pose: Array[Rect2] = main._joint_reward_pickaxe_bounds(main.motion_snapshot())
		if pose.is_empty():
			pose = main._reward_actor_bounds(main.motion_snapshot())
		var screen_pose: Array[Rect2] = []
		for bounds: Rect2 in pose:
			screen_pose.append(layout.screen(bounds))
		var bars: Dictionary = layout.snapshot().bars
		for bar: Dictionary in bars.values():
			if not Rect2(bar.enemy).has_area() or not Rect2(bar.enemy).intersects(layout.safe):
				continue
			if not _check(Rect2(bar.placed).has_area() and layout.safe.encloses(bar.placed)
				and screen_pose.all(func(bounds: Rect2) -> bool: return not bounds.intersects(bar.placed))
				and labels.all(func(notice_row: Dictionary) -> bool: return not Rect2(notice_row.placed).intersects(bar.placed)),
				"Onscreen enemy retains an intact bar away from the miner and the notice"):
				return false
		frame["bars"] = bars
		frame["bar_actor"] = screen_pose
	return true

var notice_frames: Dictionary = {}
var notice_samples := 0

func _record_joint_notices(rows: Array[Dictionary]) -> void:
	for row: Dictionary in rows:
		var area: Rect2 = row.placed
		var legacy: Rect2 = row.legacy
		var old_intersects: bool = row.actor.any(func(bounds: Rect2) -> bool: return legacy.intersects(bounds))
		_check(area.has_area() and Rect2(row.safe).encloses(area) and not row.actor.is_empty()
			and row.blockers.all(func(bounds: Rect2) -> bool: return not area.intersects(bounds)),
			"Whole mineral label is visible and avoids the actual actor, gear, contact and HUD")
		var serial: int = row.serial
		if not notice_frames.has(serial):
			notice_frames[serial] = {"id":row.id,"view":row.view,"text":row.text,"samples":[]}
		var record: Dictionary = notice_frames[serial]
		var samples: Array = record.samples
		var position: Vector2 = area.position if row.mode == "hud" else Rect2(row.local).position
		if not samples.is_empty():
			var previous: Dictionary = samples.back()
			_check(float(previous.life) >= float(row.life) and record.id == row.id and record.view == row.view,
				"Same notice follows its original resource and native clock")
		else:
			_check(row.actor_mode == row.view and float(row.life) > 1.16 and row.text == "+1 " + game.item_name("copper"),
				"Depletion immediately places the original notice beside the live signed pose")
		samples.append({"life":row.life,"legacy":row.legacy,"placed":area,"position":position,
			"mode":row.mode,"actor_mode":row.actor_mode,"legacy_intersects":old_intersects,"feet":row.hero})
		notice_samples += 1

func _validate_joint_notices() -> bool:
	var depleted := sequence.filter(func(row: Dictionary) -> bool: return row.depleted)
	if not _check(depleted.size() == (0 if requested_tier == 0 else (8 if only_direction.is_empty() else 1))
		and notice_frames.size() == depleted.size() and main.mineral_reward_rows().is_empty(),
		"Each depleted reserve produces one lifetime-complete notice"):
		return false
	for index: int in range(depleted.size()):
		var transaction: Dictionary = depleted[index]
		var record: Dictionary = notice_frames[index+1]
		if not _check(record.id == transaction.id and record.view == transaction.view and record.samples.size() >= 65
			and float(record.samples.back().life) <= .025, "Each native reward owns one complete visible notice"):
			return false
	return true
