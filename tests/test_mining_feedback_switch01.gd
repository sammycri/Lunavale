extends SceneTree
## Native input and presentation regression for the inactive production patch.
const Driver = preload("res://tests/real_input_driver.gd")
const Approach = preload("res://tests/work_contact_approach.gd")
const Contract = preload("res://tests/normal_mining_test_contract.gd")
const Layout = preload("res://scripts/combat_feedback_layout.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Main := "res://scripts/main.gd"
const Candidate := "res://tests/review_main_mining_feedback_production01.gd"
const Scene := "res://scenes/main.tscn"
const BASE_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const INSETS := Vector4(42, 28, 36, 24)
const COMPACT_INSETS := Vector4(42, 16, 36, 12)
const DT := 1.0 / 60.0

var failures: Array[String] = []
var checks := 0
var output := ""
var viewport := Vector2i(960, 540)
var staged := false
var game: Node
var main: Node
var driver: RefCounted
var original: Dictionary
var save_path := ""
var case_name := ""
var results: Dictionary = {}
var observations: Dictionary = {}
var draw_callbacks := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, description: String) -> bool:
	checks += 1
	if not ok:
		failures.append(case_name + ": " + description)
	return ok

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output = arg.trim_prefix("--evidence-root=")
		elif arg == "--compact":
			viewport = Vector2i(640, 360)
	if not output.begins_with("res://test-results/") or output.contains("..") 		or DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	game = root.get_node("Game")
	if not check(FileAccess.get_sha256(Main) == BASE_SHA and game.save_override.is_empty(),
		"Normal Main pinned and progress override available"):
		_finish()
		return
	original = game.pack().duplicate(true)
	save_path = "user://mining_feedback_switch_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	game.save_override = save_path
	for patched: bool in [false, true]:
		staged = patched
		case_name = "candidate" if staged else "baseline"
		results[case_name] = await _case()
	check(not results.baseline.is_empty() and results.baseline == results.candidate,
		"Native tool intent, timings, transactions and sword layout identical")
	check(FileAccess.get_sha256(Main) == BASE_SHA, "Live Main bytes still original")
	_finish()

func _case() -> Dictionary:
	var scene: PackedScene = load(Scene) as PackedScene
	var script: Script = load(Candidate if staged else Main) as Script
	if not check(scene != null and script != null and script.can_instantiate(), "Real Main scene and requested source"):
		return {}
	main = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	main.music.set_volume(0)
	main.draw.connect(func() -> void: draw_callbacks += 1)
	driver = Driver.new(main, DT)
	root.size = viewport
	root.content_scale_size = viewport
	await driver.settle()
	main.new_game()
	main.ui.close()
	game.flags["dungeon_seed"] = "82424"
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	var insets := COMPACT_INSETS if viewport.x == 640 else INSETS
	main.touch_controls.configure({"mode":"on", "safe_insets":insets})
	main.touch_controls.set_input_focus(true)
	main._sync_safe_ui()
	await driver.settle()
	var safe := Rect2(Vector2(insets.x, insets.y), Vector2(viewport) - Vector2(insets.x+insets.z, insets.y+insets.w))
	check(main.get_viewport_rect().size == Vector2(viewport) and main.ui.safe_ui_rect() == safe,
		"Native logical viewport and asymmetric HUD insets")
	var family: Dictionary = main.mining_family_production_snapshot()
	check(family.get("enabled", false) and family.get("valid", false) and main._sword_family != null,
		"Published sword and published pickaxe, no review profiles")
	var enemy := _find_enemy()
	var ore := _find_ore()
	observations[case_name+"_fixtures"] = {"enemy":not enemy.is_empty(),"ore":not ore.is_empty(),"world":str(main.world.bounds)}
	var row := {}
	if check(not enemy.is_empty() and not ore.is_empty(), "Native generated slime and reachable copper"):
		var sword := await _sword(enemy)
		var mining := await _mining(ore, enemy)
		row = {"sword":sword, "mining":mining, "input_events":driver.event_count}
	observations[case_name+"_draw_callbacks"] = draw_callbacks
	draw_callbacks = 0
	var release: Dictionary = await Shutdown.shutdown(self, main)
	check(release.released, "Scene and audio release")
	driver = null
	main = null
	return row

func _find_enemy() -> Dictionary:
	for enemy: Dictionary in main.enemies:
		if enemy.kind != "slime":
			continue
		var facing := Vector2.DOWN
		var profile: Dictionary = main._sword_family.capture("down", 0)
		for gap: int in range(14, 61, 2):
			var feet := Vector2(enemy.pos) - facing * gap
			if not main.world.walkable(feet) or not main.world.has_line_of_sight(feet, enemy.pos):
				continue
			if main._sword_family.evaluate(profile, feet, "slime", enemy.pos).get("hit", false):
				if _usable_screen_position(feet, facing, enemy.pos):
					return {"slime":enemy, "hero":feet}
	return {}

func _find_ore() -> Dictionary:
	for ore: Dictionary in main.world.resources:
		if ore.kind != "copper":
			continue
		for choice: Dictionary in Approach.candidates(main.world, ore):
			if choice.heading == Vector2.RIGHT and choice.cell_margin >= 8 and main.world.walkable(Vector2(choice.feet)+Vector2(0,23)) \
				and _usable_screen_position(choice.feet, choice.heading, Vector2(choice.feet)+Vector2(0,23)):
				return {"ore":ore, "choice":choice}
	return {}

func _usable_screen_position(feet: Vector2, heading: Vector2, target: Vector2) -> bool:
	_place(feet, heading)
	var safe: Rect2 = main.ui.safe_ui_rect()
	var position: Vector2 = main.get_global_transform_with_canvas() * target
	return safe.grow(-40).has_point(position)

func _place(feet: Vector2, facing: Vector2) -> void:
	# Geometry-only setup. All subsequent gestures and slot changes enter through input.
	main.hero = feet
	main.facing = facing
	main.update_camera(0.0, true)

func _sword(enemy_row: Dictionary) -> Dictionary:
	var enemy: Dictionary = enemy_row.slime
	_place(enemy_row.hero, Vector2.DOWN)
	# Keep the genuine generated enemy as the sole target for the contract.
	main.enemies = [enemy]
	enemy.cooldown = 5.0
	await driver.tap_key(KEY_5)
	var energy: float = game.energy
	var hp: float = enemy.hp
	await _touch_use(21)
	check(main.sword_active and main.sword_pending and main.tool == 4 and game.energy == energy - 5,
		"One touch creates one captured sword action and one charge")
	await driver.tap_key(KEY_4)
	check(main.tool == 3 and main.sword_active and main.sword_pending and main.motion_snapshot().equipment_kind == "sword",
		"Mid-windup slot change retains sword action, facing and profile")
	var effects: Array[Dictionary] = []
	var contact_tick := 0
	for tick: int in range(1, 24):
		var pending: bool = main.sword_pending
		driver.step()
		if pending and not main.sword_pending:
			contact_tick = tick
		if tick in [1, 9, 12, 22]:
			effects.append(_feedback(enemy))
	check(contact_tick > 0 and not main.sword_active and game.energy == energy - 5 and enemy.hp < hp,
		"Exactly one sword contact survives switching to picaxe")
	var particles := _sword_particles()
	check(particles.size() == 1 and particles[0].sword_feedback_enemy == enemy.id,
		"Sword damage particle keeps its original identity")
	return {"tick":contact_tick, "hp":enemy.hp, "energy":game.energy, "effects":effects, "damage":particles[0].text if particles.size() == 1 else ""}

func _mining(ore_row: Dictionary, enemy_row: Dictionary) -> Dictionary:
	var ore: Dictionary = ore_row.ore
	var choice: Dictionary = ore_row.choice
	var enemy: Dictionary = enemy_row.slime
	_place(choice.feet, choice.heading)
	# A controlled enemy position next to the native deposit forces the overlays to compete.
	var foe_feet := Vector2(choice.feet) + Vector2(0, 23)
	check(main.world.walkable(foe_feet), "Overlap fixture uses open ground beside the real ore")
	enemy.pos = foe_feet
	enemy.cooldown = 5.0
	await driver.tap_key(KEY_4)
	var source: Dictionary = main.work_intent("pickaxe")
	var aim: Dictionary = main.mining_preview(source)
	if not check(aim.get("allowed", false) and aim.resource_id == ore.id, "Native pickaxe admits the declared copper cell"):
		return {}
	var clock: Dictionary = Contract.expected(main, choice.heading)
	var before: Dictionary = {"energy":game.energy,"inventory":game.count("copper"),"xp":game.skills.mining,"hp":ore.hp}
	var contacts: Array[Dictionary] = []
	var notice_ticks := 0
	var coexistence := 0
	var modes: Dictionary = {}
	for hit: int in range(2):
		await driver.tap_key(KEY_4)
		var sequence: int = main.work_sequence
		await _touch_use(31 + hit)
		check(main.work_sequence == sequence + 1 and Contract.capture_matches(main, clock),
			"Touch commits one published pickaxe gesture with the unchanged literal clock")
		await driver.tap_key(KEY_5)
		check(main.tool == 4 and main.active_work_intent.family == "pickaxe" and main.motion_snapshot().equipment_kind == "pickaxe",
			"Mid-windup sword slot preserves pickaxe intent and prepared motion")
		var events := 0
		var contact_tick := 0
		var energy_at_contact := 0.0
		for tick: int in range(1, 84 if hit == 1 else 30):
			var pending: bool = not main.pending_tool_action.is_empty()
			driver.step()
			if pending and main.pending_tool_action.is_empty():
				contact_tick = tick
				energy_at_contact = game.energy
				events += 1
			if staged and hit == 1 and game.removed.has(ore.id):
				var bars := _feedback(enemy)
				var rows: Array[Dictionary] = main._layout_mining_notices(main.motion_snapshot(), main._sword_feedback_layout)
				if not rows.is_empty():
					notice_ticks += 1
					var row: Dictionary = rows[0]
					modes[row.mode] = int(modes.get(row.mode, 0)) + 1
					var placed: Rect2 = row.placed
					var layout: RefCounted = main._sword_feedback_layout
					check(row.id == ore.id and row.text == "+1 " + game.item_name("copper")
						and placed.has_area() and layout.safe.encloses(placed)
						and layout.blockers.all(func(box: Rect2) -> bool: return not placed.intersects(box)),
						"Ore award stays visible outside sword numbers, bar, hero and touch")
					if not bars.numbers.is_empty():
						coexistence += 1
						observations["mixed_notice"] = {"mode":row.mode,"position":str(placed),"bars":bars}
					observations["last_notice"] = {"mode":row.mode,"position":str(placed),"bars":bars}
		check(events == 1 and contact_tick == ceili(float(clock.contact_seconds) / DT),
			"Slot change leaves exactly one contact at the original published tick")
		contacts.append({"tick":contact_tick,"hp":ore.hp,"energy_at_contact":energy_at_contact,
			"removed":game.removed.has(ore.id),"marks":main.contact_marks.size()})
	if staged:
		check(notice_ticks == 71 and coexistence > 0 and main.particles.all(func(item: Dictionary) -> bool: return not item.has("mineral_notice_id")),
			"Notice lasts its native lifetime and shares space with the remaining sword damage number")
		observations["mixed_notice_frames"] = coexistence
		observations["notice_ticks"] = notice_ticks
		observations["modes"] = modes
	check(game.removed.has(ore.id) and contacts[0].energy_at_contact == before.energy - 4 and contacts[1].energy_at_contact == before.energy - 8 and game.count("copper") == before.inventory + 1
		and game.skills.mining == before.xp + 8, "Two touches deplete one deposit with the exact rewards and costs")
	return {"before":before,"contacts":contacts,"inventory":game.count("copper"),"xp":game.skills.mining}

func _feedback(enemy: Dictionary) -> Dictionary:
	var motion: Dictionary = main.motion_snapshot()
	var visual: Dictionary = main.prepare_sword_visual(main.hero, 47.0, motion.equipment_tier) if motion.equipment_kind == "sword" else {}
	var layout: RefCounted = main._sword_feedback_layout
	var registered: Dictionary = main.prepare_combat_feedback(motion, visual)
	var preferred := Rect2(Vector2(enemy.pos)-Vector2(18,45),Vector2(36,4))
	layout.place_bar(str(enemy.id), preferred, registered[str(enemy.id)].bounds, enemy.pos)
	for particle: Dictionary in _sword_particles():
		var font := ThemeDB.fallback_font
		var width := font.get_string_size(particle.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var wanted := Rect2(Vector2(particle.pos)-Vector2(width*.5,font.get_ascent(14)),Vector2(width,font.get_height(14)))
		layout.place_number(str(particle.sword_feedback_enemy), wanted, Vector2(particle.pos)-Vector2(particle.sword_feedback_start))
	var box: Rect2 = layout.bars[str(enemy.id)].placed
	check(box.has_area() and layout.safe.encloses(box), "Enemy retains a visible bar inside safe area")
	for control: Rect2 in main.touch_controls.snapshot().controls.values():
		var view_box: Rect2 = main.touch_controls.get_global_transform_with_canvas() * control
		check(not box.intersects(view_box), "Enemy bar avoids real touch control")
		for number: Dictionary in layout.numbers:
			check(Rect2(number.placed).has_area() and not Rect2(number.placed).intersects(view_box),
				"Native sword damage number avoids real touch control")
	var numbers: Array[String] = []
	for number: Dictionary in layout.numbers:
		numbers.append(str(number.placed))
	return {"bar":str(box),"numbers":numbers}

func _sword_particles() -> Array:
	return main.particles.filter(func(item: Dictionary) -> bool: return item.has("sword_feedback_enemy"))

func _touch_use(index: int) -> void:
	var touch: Control = main.touch_controls
	var screen: Vector2 = touch.get_global_transform_with_canvas() * touch.control_rect("use_tool").get_center()
	var edges: Array[bool] = []
	var callback := func(action: String, pressed: bool, _strength: float) -> void:
		if action == "use_tool":
			edges.append(pressed)
	touch.action_emitted.connect(callback)
	_screen_touch(index, screen, true)
	await driver.settle(2)
	var held: bool = touch.snapshot().owners.get(index) == "use_tool"
	_screen_touch(index, screen, false)
	_emulated_mouse(screen, true)
	_emulated_mouse(screen, false)
	await driver.settle(2)
	touch.action_emitted.disconnect(callback)
	check(held and edges == [true, false] and touch.snapshot().owners.is_empty() and not Input.is_action_pressed("use_tool"),
		"Actual virtual Usar takes one touch and suppresses the paired emulated mouse")

static func _screen_touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

static func _emulated_mouse(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.device = InputEvent.DEVICE_ID_EMULATION
	event.button_index = MOUSE_BUTTON_LEFT
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	event.position = position
	event.global_position = position
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _finish() -> void:
	var restored := false
	if not original.is_empty():
		restored = game.unpack(original)
		game.save_override = ""
		for ending: String in ["", ".tmp", ".bak"]:
			var path := save_path + ending
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		check(restored and not FileAccess.file_exists(save_path), "Original Game restored and private save removed")
	var report := {"passed":failures.is_empty(), "checks":checks, "failures":failures, "viewport":str(viewport),
		"restored":restored, "results":results, "observations":observations, "normal_publication":false,
		"source_pins":{Main:FileAccess.get_sha256(Main),Candidate:FileAccess.get_sha256(Candidate),
			"res://tests/mining_feedback_production01.gd":FileAccess.get_sha256("res://tests/mining_feedback_production01.gd")}}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t", true, true) + "\n")
	file.close()
	quit(0 if report.passed else 1)
