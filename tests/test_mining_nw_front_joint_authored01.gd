extends "res://tests/test_mining_nw_front_joint_authored01_fixture.gd"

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
	var routes := ALTERNATE_ROUTES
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

const W03_CASES := "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/w03_reach01/front01/joint01/fixtures/cases01.json"
const W03Raster = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const W03_ART := "authored"
var w03_raster := W03Raster.new()
var w03_images: Dictionary = {}
var w03_palettes: Dictionary = {}
var w03_masks: Dictionary = {}
var w03_overlap_cache: Dictionary = {}
var w03_rates: Array[int] = [30,60,144]

func _run_route(entry: Dictionary) -> bool:
	var matrix: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(W03_CASES))
	var rows: Array = matrix.matrix[W03_ART]
	var ore: Dictionary = _resource(entry.id)
	if not _check(rows.size() == 47 and not ore.is_empty() and Grid.footprint(ore).size == Vector2i(2,2),
		"The 47 archived front-cell admissions use the same generated 2x2 reserve"):
		return false
	var pristine: Dictionary = game.pack().duplicate(true)
	var pristine_hp: int = ore.hp
	for row: Dictionary in rows:
		if OS.get_environment("LUNAVALE_NW_FRONT_PILOT") == "1" and Vector2i(int(row.lane),int(row.step)) not in [Vector2i(0,21),Vector2i(0,24),Vector2i(0,30),Vector2i(7,20),Vector2i(7,26)]:
			continue
		for rate: int in w03_rates:
			if not _check(game.unpack(pristine) and game.get_resource_hp(ore.id,2) == 2,
				"Reset isolated save to the same unbroken ore between native strikes"):
				return false
			ore.hp = pristine_hp
			main.world.refresh_resource_navigation()
			driver.dt = 1.0 / 60.0
			var feet := Vector2(row.feet[0],row.feet[1])
			if not _check(await _walk_archived_northwest(feet),"Keyboard reaches W03 step %d" % int(row.step)):
				return false
			await driver.tap_key(KEY_4)
			var selection: Dictionary = main.mining_preview()
			if not _check(selection.get("resource_id") == ore.id and selection.get("cell") == Vector2i(30,11)
				and main.actor_direction(main.facing) == "up_left" and main.world.data == canonical.data,
				"Natural route reaches the original selected cell and immutable floor"):
				return false
			if not await _w03_strike(entry,ore,row,rate):
				return false
	return true

func _w03_strike(entry: Dictionary, ore: Dictionary, row: Dictionary, rate: int) -> bool:
	var feet: Vector2 = main.hero
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _check(geometry.source_sha256 == row.source_sha256 and (geometry.sort_position.y > feet.y) == row.target_front,
		"The correct signed stone retains its archived depth relative to the hero"):
		return false
	var old_copper: int = game.count("copper")
	var old_xp: int = int(game.skills.get("mining",0))
	var cell := Vector2i(30,11)
	var point := Vector2(row.mark[0],row.mark[1])
	var wanted: int = int(row.angle)
	await driver.tap_key(KEY_SPACE)
	var action: RefCounted = main.active_mining_family
	var intent: Dictionary = main.active_work_intent.duplicate(true)
	if not _check(Intent.validate(intent) and intent.origin == feet and main._frame_cell(intent).get("reached") == cell and intent.tier == requested_tier
		and action != null and action._northwest_front_angle == wanted,
		"Keyboard captures exact cell, material, and signed front angle: " + str([row.step,rate,wanted,action._northwest_front_angle if action else -1,intent,main._frame_cell(intent)])):
		return false
	var original: Dictionary = main._mining_family_production.capture_branch(intent,true,Vector2i(2,2))
	if not _check(original.valid,"Native unmodified control pose is available"):
		return false
	var reference: RefCounted = original.capture
	var nominal := _w03_pose(action,feet,140)
	var witness: Dictionary = main._mining_frame_contact.evaluate(nominal,nominal.get("contact_head",action.contact_head()),
		geometry,feet.y,main._frame_texture)
	if not _check(witness.get("witness",false) and witness.point == point and (wanted == 0 or Grid.cell_at(witness.point) == cell),
		"Native K2 proves the selected contact and archived point: " + str([row.step,rate,witness.get("point"),point])):
		return false
	if wanted < 0:
		var baseline := _w03_pose(reference,feet,140)
		baseline["contact_bounds"] = Grid.rect(cell)
		var missed: Dictionary = main._mining_frame_contact.evaluate(baseline,baseline.get("contact_head",reference.contact_head()),
			geometry,feet.y,main._frame_texture)
		if not _check(not missed.get("witness",false) and Grid.cell_at(nominal.working_edge) == Vector2i(30,11)
			and witness.get("visible_head_pixels") == int(row.expected_visible) and witness.get("kind") == "edge"
			and int(witness.contact_counts.edge) >= 2 and witness.get("actual_head_depth") == -10,
			"The adjusted metal meets two or more visible edges behind the actual stone: " + str(witness)):
			return false
	else:
		for age: int in [0,100,140,180,400]:
			var measured := _w03_pose(action,feet,age)
			var unmodified := _w03_pose(reference,feet,age)
			if not _check(measured.commands == unmodified.commands and measured.working_edge == unmodified.working_edge,
				"Existing contact keeps every original command and projection"):
				return false
	var pre_max := 0
	var recovery_max := 0
	var callback_count := 0
	var debit := 0.0
	var contact_age := -1.0
	var hit_mark := Vector2.INF
	var projected_cell := Vector2i.ZERO
	var rendered_contact: Variant = null
	driver.dt = 1.0 / rate
	for tick: int in range(ceili(.475 * rate) + 3):
		var pending: bool = not main.pending_tool_action.is_empty()
		var marks_before: int = main.contact_marks.size()
		var energy: float = _expected_energy_after_tick(driver.dt)
		driver.step()
		debit += energy - float(game.energy)
		var ms: float = main.tool_timeline_elapsed() * 1000.0
		if main.active_mining_family != null:
			var prepared := _w03_pose(action,feet,ms)
			var phase: float = action.phase_for_elapsed(ms / 1000.0)
			var display: Dictionary = main.semantic_action_pose("hero",feet,intent.heading,"pickaxe",phase,47,requested_tier)
			if not _check(prepared.get("valid",false) and prepared.feet == feet and main.hero == feet and _in_floor()
				and display.get("valid",false) and display.prepared == prepared,
				"Joint Main renders the same commands from the actual frozen feet and floor"):
				return false
			var commands: Array[Dictionary] = main.SemanticRendererScript.resolve_commands(display.prepared.commands,main._frame_texture)
			if not _check(commands.size() == 3 and commands.size() == prepared.commands.size(),
				"Every body and separate equipment layer resolves through the joint Main texture path"):
				return false
			if wanted < 0 and (prepared.start_ms < 140 or prepared.start_ms == 180):
				var touching := _w03_tool_touch(prepared,geometry)
				if prepared.start_ms < 140:
					pre_max = maxi(pre_max,touching)
				else:
					recovery_max = maxi(recovery_max,touching - _w03_tool_touch(_w03_pose(reference,feet,ms),geometry))
			if wanted < 0 and pending and main.pending_tool_action.is_empty():
				var shown: Dictionary = main._mining_frame_contact.evaluate(prepared,
					prepared.get("contact_head",action.contact_head()),geometry,feet.y,main._frame_texture)
				rendered_contact = shown.get("point",Vector2.INF)
		if pending and main.pending_tool_action.is_empty():
			callback_count += 1
			contact_age = ms
			projected_cell = main.active_mining_contact.get("cell",Grid.INVALID_CELL)
			if main.contact_marks.size() == marks_before + 1 and main.contact_marks.back().kind == "mineral":
				hit_mark = main.contact_marks.back().position
	driver.dt = 1.0 / 60.0
	var hp: int = game.get_resource_hp(entry.id,2)
	var copper: int = game.count("copper") - old_copper
	var xp: int = int(game.skills.get("mining",0)) - old_xp
	var depleted := requested_tier > 0
	var report := {"id":ore.id,"group":row.group,"lane":row.lane,"step":row.step,"rate":rate,"tier":requested_tier,"feet":feet,"angle":wanted,"cell":projected_cell,
		"impact":hit_mark,"nominal_impact":witness.point,"rendered_impact":rendered_contact,"hp_after":hp,"energy":debit,
		"copper_delta":copper,"xp_delta":xp,"callbacks":callback_count,"contact_age_ms":contact_age,
		"pre_touch":pre_max,"recovery_touch":recovery_max,"visible_head_pixels":witness.visible_head_pixels,
		"edge_count":witness.contact_counts.edge,"metal_depth":witness.actual_head_depth,"source_sha256":geometry.source_sha256}
	sequence.append(report)
	return _check(callback_count == 1 and hit_mark == point and projected_cell == cell and is_equal_approx(debit,4.0)
		and hp == (0 if depleted else 1) and copper == int(depleted) and xp == (8 if depleted else 0)
		and contact_age >= 140.0 and contact_age <= 140.0 + 1000.0/rate and pre_max == 0 and recovery_max == 0
		and (wanted == 0 or rendered_contact == point) and main.active_work_intent.is_empty()
		and main.pending_tool_action.is_empty() and main.active_mining_family == null and main._mining_frame_selection.is_empty(),
		"Same native mark, independent transaction, clean reset and no added contact outside K2: " + str(report))

func _w03_pose(action: RefCounted, feet: Vector2, ms: float) -> Dictionary:
	var phase: float = action.phase_for_elapsed(ms / 1000.0)
	return action.resolve(phase,feet,47,"up_left",requested_tier,"mine").get("prepared",{})

func _w03_image(path: String) -> Image:
	if not w03_images.has(path):
		var texture: Texture2D = main._frame_texture(path)
		if texture != null:
			w03_images[path] = texture.get_image()
	return w03_images.get(path)

func _w03_tool_touch(pose: Dictionary, geometry: Dictionary) -> int:
	var signature := str([pose.commands,geometry.source,geometry.draw_rect])
	if w03_overlap_cache.has(signature):
		return w03_overlap_cache[signature]
	var stone := str([geometry.source,geometry.draw_rect])
	if not w03_masks.has(stone):
		var surface := {"source":geometry.source,"source_sha256":geometry.source_sha256,"variant_id":geometry.variant_id,
			"native_canvas":Vector2(geometry.native_canvas),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
		var rock: Dictionary = w03_raster._surface_mask(geometry.draw_rect,surface,_w03_image(geometry.source))
		var closed := {}
		var inside := {}
		var origin := Vector2i(Rect2(geometry.draw_rect).position)
		for pixel: Vector2i in rock:
			inside[pixel+origin] = true
			for y: int in range(-1,2):
				for x: int in range(-1,2):
					closed[pixel+origin+Vector2i(x,y)] = true
		w03_masks[stone] = {"closed":closed,"inside":inside}
	var pixels := {}
	for gear: Dictionary in pose.commands:
		if gear.kind != "equipment":
			continue
		var key := str([gear.path,gear.source])
		var image := _w03_image(gear.path)
		if not w03_palettes.has(key):
			var palette := {}
			for y: int in range(int(gear.source.position.y),int(gear.source.end.y)):
				for x: int in range(int(gear.source.position.x),int(gear.source.end.x)):
					var pixel := image.get_pixel(x,y)
					if pixel.a > 0.0:
						palette[int(pixel.to_rgba32())] = true
			w03_palettes[key] = palette.keys()
		var definition := {"head_region":gear.source,"metal_rgba32":w03_palettes[key],"rotation":gear.rotation,"factor":gear.factor,
			"command_source":gear.source,"command_destination":gear.destination,"source":gear.path}
		var drawn: Dictionary = w03_raster._head_mask(gear,definition,image)
		for pixel: Vector2i in drawn:
			var at := Vector2i(gear.origin)+pixel
			if w03_masks[stone].closed.has(at) and not w03_masks[stone].inside.has(at) and w03_raster._head_visible(at,pose.commands,gear,_w03_image).get("visible",false):
				pixels[at] = true
	w03_overlap_cache[signature] = pixels.size()
	return pixels.size()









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
	_check(sequence.size() == (15 if OS.get_environment("LUNAVALE_NW_FRONT_PILOT") == "1" else 141), "Every declared front case ran")
	var file := FileAccess.open(output_root + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(2)
		return
	file.store_string(JSON.stringify({"schema":"lv_mining_nw_front_native01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"controller_instance":controller_id,"world_instance":shared_world_id,
		"cases":sequence,"art":W03_ART,"rates":w03_rates,"images":small_images,"world":"res://scripts/world.gd","lifecycle":lifecycle,"frame_profile_sha":"cdf750d285bce4dae49a0bdcce04e27260a8462a6201e5b94c069fe4b709ce95","inputs":logical_inputs,"alternate":alternate,"restored":restored,"requested_tier":requested_tier,"direction":only_direction,"upgrades":upgrade_receipts,"normal_publication":false,"bundle_install":true,"authored_copper_diagnostic":true}, "\t", true, true))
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

