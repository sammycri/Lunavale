extends SceneTree
## Production-shaped code in the genuine scene with declared placements and a private save.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Main = "res://scripts/main.gd"
const Candidate = "res://tests/review_main_mining_feedback_production01.gd"
const Scene = "res://scenes/main.tscn"
const BASE_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
var failures: Array[String] = []
var checks := 0
var output := ""
var save_path := ""
var game: Node
var original: Dictionary
var receipt: Dictionary = {}
var teardown: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, description: String) -> bool:
	checks += 1
	if not ok:
		failures.append(description)
	return ok

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output = arg.trim_prefix("--evidence-root=")
	if not output.begins_with("res://test-results/") or output.contains("..") 		or DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	game = root.get_node("Game")
	if not check(FileAccess.get_sha256(Main) == BASE_SHA and game.save_override.is_empty(),
		"Live Main is original and save override unclaimed"):
		_finish(false)
		return
	original = game.pack().duplicate(true)
	save_path = "user://mining_feedback_replay_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	game.save_override = save_path
	var baseline := await _case(false)
	var candidate := await _case(true)
	check(not baseline.is_empty() and baseline == candidate, "Original and staged controller yield identical mining transactions")
	check(FileAccess.get_sha256(Main) == BASE_SHA, "Live Main bytes remain unchanged")
	receipt["baseline"] = baseline
	receipt["candidate"] = candidate
	_finish(true)

func _case(staged: bool) -> Dictionary:
	var scene: PackedScene = load(Scene) as PackedScene
	var script: Script = load(Candidate if staged else Main) as Script
	if not check(scene != null and script != null and script.can_instantiate(), "Native Main scene and selected script compile"):
		return {}
	var main: Node = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	main.music.set_volume(0)
	var driver := Driver.new(main)
	await driver.settle()
	main.new_game()
	main.ui.close()
	game.flags["dungeon_seed"] = "82424"
	main.set_region("mine", Vector2.ZERO, false, 1, false)
	await driver.settle()
	var enemy: Dictionary = {}
	var ore: Dictionary = {}
	for unit: Dictionary in main.enemies:
		if unit.kind == "slime":
			enemy = unit
			break
	for resource: Dictionary in main.world.resources:
		if resource.kind == "copper":
			ore = resource
			break
	if not check(not enemy.is_empty() and not ore.is_empty(), "Generated native slime and copper"):
		teardown.append(await Shutdown.shutdown(self, main))
		return {}
	# Scope: reproducible overlap fixture. The bar is positioned for an actual slime.
	main.hero = Vector2(enemy.pos) - Vector2(0, 17)
	main.camera.position = main.hero
	await driver.tap_key(KEY_4)
	check(main.tool == 3, "Pickaxe selected by normal hotbar input")
	if staged:
		check(not main.combat_feedback_visible() and main._mining_feedback_active(),
			"Mining chooses a layout with the sword feedback gate closed")
		var sword_layout: RefCounted = main._sword_feedback_layout
		main._sword_feedback_layout = null
		var motion: Dictionary = main.motion_snapshot()
		check(motion.equipment_kind == "" and main.mining_feedback_pose(motion).is_empty(),
			"No prepared pickaxe profile in the first layout case")
		var layout: RefCounted = main._mining_feedback.bar_layout
		var registered: Dictionary = main._prepare_feedback_layout(motion, {}, layout)
		var preferred := Rect2(Vector2(enemy.pos) - Vector2(18, 45), Vector2(36, 4))
		var bounds: Array[Rect2] = main._mining_feedback_actor_bounds(motion)
		check(bounds.any(func(box: Rect2) -> bool: return preferred.intersects(box)),
			"Legacy enemy bar intersects the player silhouette")
		var placed: Rect2 = layout.place_bar(str(enemy.id), preferred, registered[str(enemy.id)].bounds, enemy.pos)
		var entry: Dictionary = layout.bars[str(enemy.id)]
		check(placed.has_area() and entry.below and layout.safe.encloses(entry.placed)
			and not entry.placed.intersects(entry.enemy)
			and bounds.all(func(box: Rect2) -> bool: return not placed.intersects(box)),
			"Visible bar stays beside its slime and clear of the hero without sword or pickaxe profile")
		receipt["bar"] = {"legacy":str(preferred), "placed":str(placed), "enemy":str(entry.enemy),
			"below":entry.below, "safe":str(layout.safe), "inputs":driver.event_count}
		main._sword_feedback_layout = sword_layout
		await driver.tap_key(KEY_5)
		check(main.combat_feedback_visible() and not main._mining_feedback_active(),
			"Switching back restores the published sword gate")
		await driver.tap_key(KEY_4)
	var before := {"inventory":game.count("copper"), "energy":game.energy, "xp":game.skills.get("mining",0)}
	var ordinary: bool = main.resolve_resource_hit(ore, 1, 4, ore.pos)
	var interim := {"particles":main.particles.size(), "removed":game.removed.has(ore.id), "hp":ore.hp}
	var deplete: bool = main.resolve_resource_hit(ore, 5, 4, ore.pos)
	var after := {"inventory":game.count("copper"), "energy":game.energy, "xp":game.skills.get("mining",0),
		"removed":game.removed.has(ore.id), "marks":main.contact_marks.size()}
	if check(ordinary and deplete and not interim.removed and interim.particles == 0 and after.removed
		and after.inventory == before.inventory + 1 and after.energy == before.energy - 8,
		"Two native transactions preserve HP, cost, one reward and two native marks"):
		var particle: Dictionary = main.particles.back()
		after["text"] = particle.text
		after["life"] = particle.life
		if staged:
			check(particle.get("mineral_notice_id") == ore.id,
				"Only the native depletion particle is tagged with the original resource")
			var motion: Dictionary = main.motion_snapshot()
			var notices: Array[Dictionary] = main._layout_mining_notices(motion, main._mining_feedback.bar_layout)
			check(notices.size() == 1 and notices[0].placed.has_area() and notices[0].id == ore.id,
				"Original reward is visible through the production-shaped notice path")
			if not notices.is_empty():
				receipt["notice"] = {"mode":notices[0].mode, "placed":str(notices[0].placed), "text":notices[0].text}
			main.facing = Vector2.RIGHT
			await driver.tap_key(KEY_SPACE)
			var action: Dictionary = main.motion_snapshot()
			var prepared: Dictionary = main.mining_feedback_pose(action)
			check(action.equipment_kind == "pickaxe" and prepared.get("valid", false) and not prepared.commands.is_empty(),
				"Native Space input makes the published prepared pose available")
			if prepared.get("valid", false):
				var actor: Array[Rect2] = main._mining_feedback_actor_bounds(action)
				var bar_layout: RefCounted = main._mining_feedback.bar_layout
				var registered: Dictionary = main._prepare_feedback_layout(action, {}, bar_layout)
				var preferred := Rect2(Vector2(enemy.pos) - Vector2(18, 45), Vector2(36, 4))
				var chosen: Rect2 = bar_layout.place_bar(str(enemy.id), preferred, registered[str(enemy.id)].bounds, enemy.pos)
				check(actor.size() > 1 and chosen.has_area()
					and actor.all(func(box: Rect2) -> bool: return not chosen.intersects(box)),
					"Optional prepared body and equipment bounds protect the real pickaxe silhouette")
				receipt["prepared"] = {"commands":prepared.commands.size(), "bounds":actor.size(), "placed":str(chosen)}
	teardown.append(await Shutdown.shutdown(self, main))
	return {"before":before, "interim":interim, "after":after}

func _finish(restore: bool) -> void:
	var restored := false
	if restore:
		restored = game.unpack(original)
		game.save_override = ""
		for ending: String in ["", ".tmp", ".bak"]:
			var path := save_path + ending
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
		check(restored and not FileAccess.file_exists(save_path), "Private save removed and Game restored")
	check(teardown.all(func(item: Dictionary) -> bool: return item.released), "Scenes and audio released")
	var report := {"passed":failures.is_empty(), "checks":checks, "failures":failures, "restored":restored,
		"receipt":receipt, "teardown":teardown, "base_sha":FileAccess.get_sha256(Main),
		"candidate_sha":FileAccess.get_sha256(Candidate), "normal_publication":false}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t", true, true) + "\n")
	file.close()
	quit(0 if report.passed else 1)
