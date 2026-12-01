extends "res://tests/playtest_vertical_slice.gd"
## Continuous readback from the E2 scene using real slot and pointer events.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Grid := preload("res://scripts/world_grid.gd")
const DIRECTIONS := {
	"up":Vector2i.UP, "up_left":Vector2i(-1,-1), "up_right":Vector2i(1,-1),
	"down":Vector2i.DOWN, "down_left":Vector2i(-1,1), "down_right":Vector2i(1,1),
	"right":Vector2i.RIGHT, "left":Vector2i.LEFT,
}
const STONE_CELL := Vector2i(32,18)
const COPPER_FOOTPRINT := Rect2i(29,18,2,2)
const OPEN_GROUND := Vector2(800,544)
const NET_CONTACT_TICKS := 10
const SHORE_NEAR := {
	"up":Vector2(1268,1060),"up_left":Vector2(1336,1064),"up_right":Vector2(1120,910),
	"down":Vector2(1370,528),"down_left":Vector2(1472,534),"down_right":Vector2(1136,558),
}

var _game: Node
var _main: Node2D
var _driver: RefCounted
var _baseline: Dictionary
var _captures: String
var _results: Array[Dictionary] = []
var _night_net := false

func _start() -> void:
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	_open_preview()
	_game = root.get_node("Game")
	_main = root.get_node("Lunavale")
	_main.set_process(false)
	_driver = Driver.new(_main)
	_captures = OS.get_environment("LUNAVALE_E2_PHOTOS")
	var ready: bool = await _driver.activate_button("Nova história") and await _driver.activate_button("Abrir a porta")
	if ready:
		_stock_fixture_tools(0b1101000)
		_baseline = _game.pack().duplicate(true)
		var args := OS.get_cmdline_user_args()
		_night_net = "--net-night" in args
		var families := ["pickaxe","copper","net","rod"]
		for family: String in families:
			if ready and (args.is_empty() or "--" + family in args or (_night_net and family == "net")):
				ready = await _family(family)
	for failure: String in _driver.failures:
		push_error(failure)
	if not _captures.is_empty():
		var receipt := FileAccess.open(_captures.path_join("field_profiles.json"),FileAccess.WRITE)
		if receipt != null: receipt.store_string(JSON.stringify(_results,"\t"))
	var shutdown := await Shutdown.shutdown(self,_main)
	if ready and shutdown.released and not _results.is_empty():
		print("PASS: %d E2 field-tool profiles. Contact, recovery and blank ground verified." % _results.size())
		quit(0)
	else:
		quit(1)

func _family(family: String) -> bool:
	for view: String in DIRECTIONS:
		if family in ["rod","net"] and view in ["left","right"]: continue
		for tier: int in range(1 if family == "net" else 4):
			for target: bool in [true,false]:
				if not _game.unpack(_baseline.duplicate(true)):
					return _driver.fail("Cannot restore field-tool fixture.")
				_game.equipment = tier
				_game.energy = 100.0
				_game.action_rest = 30.0
				var label := "%s_%s_%d_%s" % [family,view,tier,"target" if target else "empty"]
				var valid := false
				match family:
					"pickaxe", "copper": valid = await _mining(view,tier,target,label,family == "copper")
					"net": valid = await _net(view,target,label)
					"rod": valid = await _rod(view,tier,target,label)
				if not valid: return false
	return true

func _mining(view: String, tier: int, target: bool, label: String, large: bool) -> bool:
	var step: Vector2i = DIRECTIONS[view]
	var hit_cell := STONE_CELL
	if large:
		hit_cell = COPPER_FOOTPRINT.position + Vector2i(int(step.x < 0),int(step.y < 0))
	var ore_id := "stone:%d:%s" % [_game.day,"sample_copper" if large else "sample_stone"]
	var hp := 2 if large else 1
	if not target: _game.removed[ore_id] = true
	var feet := Grid.center(hit_cell - step)
	_main.set_region("stone",feet,false)
	if not Vector2(_main.hero).is_equal_approx(feet):
		return _driver.fail("Blocked quarry stance: " + label)
	await _driver.tap_key(KEY_4)
	await _driver.mouse_click_world(Grid.center(hit_cell))
	var intent: Dictionary = _main.active_work_intent
	if intent.get("cell") != hit_cell or intent.get("tier") != tier or _main.motion_snapshot().direction != view:
		return _driver.fail("The pickaxe did not lock its aimed cell or tier: " + label)
	var contact: float = _main.tool_timeline_contact()
	var beat := ceili(contact * 60.0 - 0.00001)
	var loot_id := "ground-resource:%d:%s" % [_game.day,ore_id]
	var keys: Array = []
	for tick: int in 35:
		var paid: bool = _game.reward_receipts.has(loot_id)
		var effect: bool = target and tick >= beat
		var expected_hp := maxi(0,hp - 1 - tier) if effect else (hp if target else 0)
		if paid != (effect and expected_hp == 0) or _game.get_resource_hp(ore_id,hp) != expected_hp or _main.hero != feet:
			return _driver.fail("Wrong mining contact tick or planted feet: %s at %d" % [label,tick])
		if _main.tool_action_timer > 0.0:
			var motion: Dictionary = _main.motion_snapshot()
			var pose: Dictionary = _main.semantic_action_pose("hero",feet,motion.vector,"pickaxe",motion.phase,47,tier)
			if pose.is_empty():
				return _driver.fail("Missing pickaxe artwork: " + label)
			var frame: int = int(pose.get("prepared",{}).get("frame",pose.get("sample",{}).get("frame",-1)))
			if frame not in keys: keys.append(frame)
		if not await _photo(label,tick): return false
		_driver.step()
	if _main.tool_action_timer > 0 or not _main.semantic_render_errors.is_empty() or not _main.mining_family_last_error.is_empty():
		return _driver.fail("Pickaxe did not return cleanly: " + label)
	_results.append({"case":label,"contact_ms":roundi(1000.0 * contact),"cell":[hit_cell.x,hit_cell.y],
		"first_effect_tick":beat if target else -1,"pose_keys":keys})
	return true

func _net(view: String, target: bool, label: String) -> bool:
	_game.minutes = 1200 if _night_net else 480
	var territory := "marsh" if _night_net else "forest"
	_main.set_region(territory,OPEN_GROUND,false)
	var motion: RefCounted = _main._net_motion
	if motion == null: return _driver.fail("Net art is unavailable.")
	var feet: Vector2 = _main.hero
	var insect := ""
	if target:
		var approach := _net_approach(view)
		if approach.is_empty(): return _driver.fail("No dry stance near a generated insect: " + label)
		feet = approach.position
		insect = approach.id
		for tick: int in int(approach.wait): _driver.step()
	elif motion.choose(view,feet,_insects_at(_main.elapsed + NET_CONTACT_TICKS / 60.0)).get("found",false):
		return _driver.fail("Blank net stance is occupied: " + label)
	_main.set_region(territory,feet,false)
	await _driver.tap_key(KEY_7)
	await _driver.mouse_click_world(feet + Vector2(DIRECTIONS[view]) * 32)
	if _main.net_timer <= 0 or _main.motion_snapshot().direction != view:
		return _driver.fail("The net did not lock the requested view: " + label)
	var base_count: int = _game.count("butterfly") + _game.count("firefly")
	var keys: Array = []
	for tick: int in 26:
		var captured: int = _game.count("butterfly") + _game.count("firefly") - base_count
		if captured != (1 if target and tick >= NET_CONTACT_TICKS else 0) or _main.hero != feet:
			return _driver.fail("Wrong net contact or feet: %s at %d" % [label,tick])
		if _main.net_timer > 0:
			var pose: Dictionary = _main.net_action_pose(feet)
			if not pose.get("valid",false): return _driver.fail("Missing net artwork: " + label)
			if pose.frame not in keys: keys.append(pose.frame)
		if not await _photo(label,tick): return false
		_driver.step()
	if _main.net_timer > 0 or _game.removed.has(insect) != target or _game.energy != (97.0 if target else 100.0):
		return _driver.fail("Net recovery or payment differed: " + label)
	_results.append({"case":label,"contact_ms":160,"caught":insect,"night_test":_night_net,"pose_keys":keys})
	return true

func _insects_at(seconds: float) -> Array[Dictionary]:
	var forecast: Array[Dictionary] = []
	for bug: Dictionary in _main.world.bugs:
		var phase := float(bug.phase)
		var point := Vector2(bug.pos) + Vector2(sin(seconds * 0.8 + phase) * 20,cos(seconds + phase) * 9)
		forecast.append({"id":str(bug.id),"position":point,"removed":false,"LOS":true,
			"species":_main.bug_species(bug).category})
	return forecast

func _net_approach(view: String) -> Dictionary:
	var center: Vector2 = _main._net_motion.opening_center(view)
	# Let the native flight pass a collider instead of moving the insect.
	for wait: int in range(0,721,20):
		var forecast := _insects_at(_main.elapsed + (wait + NET_CONTACT_TICKS) / 60.0)
		for insect: Dictionary in forecast:
			if _night_net and insect.species != "firefly": continue
			var stance: Vector2 = insect.position - center
			if _main.world.walkable(stance) and _main.world.has_line_of_sight(stance,insect.position):
				return {"position":stance,"id":insect.id,"wait":wait}
	return {}

func _rod(view: String, tier: int, target: bool, label: String) -> bool:
	var look := Vector2(DIRECTIONS[view]).normalized()
	var feet := OPEN_GROUND
	_game.minutes = 480
	if target:
		_main.set_region("lake",Vector2(800,768),false)
		feet = _shore(look)
		if not feet.is_finite(): return _driver.fail("No natural shoreline for " + label)
	_main.set_region("lake" if target else "farm",feet,false)
	_game.rng.seed = 81427
	await _driver.tap_key(KEY_6)
	await _driver.mouse_click_world(feet + look * 32)
	if (_main.fishing != null) != target or _main.motion_snapshot().direction != view or _main.action_equipment_tier != tier:
		return _driver.fail("Wrong rod view, tier or water session: " + label)
	if _game.energy != (97.0 if target else 100.0):
		return _driver.fail("Wrong fee on cast: " + label)
	var id: String = _main.fishing_session_id
	var before: int = _game.count("fish")
	var keys: Array = []
	for tick: int in 33:
		var visual: Dictionary = _main._hero_rod_visual(feet)
		if (target or _main.tool_action_timer > 0) and not visual.get("valid",false):
			return _driver.fail("Missing rod artwork: %s at %d" % [label,tick])
		if not visual.is_empty():
			if visual.has("tip") != target:
				return _driver.fail("Dry cast rendered a line or wet cast lost one: " + label)
			if visual.pose.pose_id not in keys: keys.append(visual.pose.pose_id)
		if _game.reward_receipts.has("fishing:" + id): return _driver.fail("Reward before bite: " + label)
		if not await _photo(label,tick,Vector2i(350,324)): return false
		_driver.step()
	if target:
		for tick: int in 18 * 60:
			if _main.fishing == null or _main.fishing.state == "bite": break
			_driver.step()
			if tick % 120 == 0: await process_frame
		if _main.fishing == null or _main.fishing.state != "bite":
			return _driver.fail("Rod never reached a bite: " + label)
		await _driver.tap_key(KEY_SPACE)
		_driver.step()
		if _main.fishing != null or not _game.reward_receipts.has("fishing:" + id) or _game.count("fish") != before + 2:
			return _driver.fail("The fresh press at the bite must pay once: " + label)
		for tick: int in range(34,58):
			if not await _photo(label,tick,Vector2i(350,324)): return false
			_driver.step()
	if not _main._hero_rod_visual(feet).is_empty() or (not target and _game.energy != 100.0):
		return _driver.fail("Rod did not cleanly return to idle: " + label)
	_results.append({"case":label,"caught":target,"pose_keys":keys,"feet":[feet.x,feet.y]})
	return true

func _shore(look: Vector2) -> Vector2:
	# Calibrate the starting stance against the existing shoreline query.
	# The actual cast follows a fresh arrival and a native click.
	var direction: String = _main.actor_direction(look)
	var preferred: Vector2 = SHORE_NEAR[direction]
	var best := Vector2.INF
	var distance := INF
	var residents: Array[Vector2] = []
	for person: Dictionary in _main.available_npcs():
		residents.append(_main.npc_position(person))
	for y: int in range(410,1080,16):
		for x: int in range(980,1590,16):
			var stance := Vector2(x,y)
			var score := preferred.distance_squared_to(stance)
			if score >= distance: continue
			if not _main.world.walkable(stance) or _main.world.water_at(stance): continue
			if residents.any(func(center: Vector2): return center.distance_squared_to(stance) < 56.0 ** 2):
				continue
			_main.hero = stance
			_main.facing = look
			var water: Vector2 = _main.fishing_target()
			if water.is_finite() and _main.actor_direction(stance.direction_to(water)) == direction:
				best = stance
				distance = score
	return best

func _photo(label: String, tick: int, size: Vector2i = Vector2i(150,144)) -> bool:
	if _captures.is_empty() or tick % 2 != 0:
		return true
	_main.queue_redraw()
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return _driver.fail("Missing screen readback: " + label)
	var feet := Vector2i((_main.get_global_transform_with_canvas() * _main.hero).round())
	var top_left := feet - Vector2i(size.x/2, size.y/2 + 10)
	top_left = top_left.clamp(Vector2i.ZERO,image.get_size()-size)
	return image.get_region(Rect2i(top_left,size)).save_png(_captures.path_join("%s_%02d.png" % [label,tick])) == OK
