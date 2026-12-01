extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Grid := preload("res://scripts/world_grid.gd")
const HoeProjection := preload("res://scripts/vertical_slice_hoe_motion.gd")
const MiningFamily := preload("res://scripts/mining_frame_family.gd")
const NetMotion := preload("res://scripts/net_motion_family.gd")
const Renderer := preload("res://scripts/semantic_renderer.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const TARGET := Vector2i(20, 20)
const FARM_CONTACT_TICKS := [13, 10, 13]
const FARM_RESULTS := ["tilled", "planted", "watered"]
const CAPTURE_DIRECTIONS := ["up", "up_right", "down", "down_left"]
const VIEWS := {
	"right": Vector2i.RIGHT, "down_right": Vector2i(1, 1),
	"down": Vector2i.DOWN, "down_left": Vector2i(-1, 1),
	"left": Vector2i.LEFT, "up_left": Vector2i(-1, -1),
	"up": Vector2i.UP, "up_right": Vector2i(1, -1),
}
var capture_root := ""

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_TEST_APPDATA").replace("\\", "/").simplify_path()
	var userdata := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	var base_mode := OS.get_environment("LUNAVALE_E5_CARDINAL_BASE")
	if sandbox.is_empty() or not userdata.begins_with(sandbox + "/") \
			or (base_mode.is_empty() and OS.get_cmdline_user_args() != PackedStringArray(["--e3-preview", "--e5-playtest=campanha-a"])) \
			or (not base_mode.is_empty() and base_mode != "release"):
		push_error("Use dados isolados com o perfil da expansão ou o jogo normal publicado.")
		quit(1)
		return
	if DisplayServer.get_name() != "headless" and OS.get_environment("LUNAVALE_E5_CARDINAL_CAPTURE") == "1":
		capture_root = sandbox.path_join("cardinal-frames")
		DirAccess.make_dir_recursive_absolute(capture_root)
	if base_mode.is_empty():
		_open_preview()
	else:
		var base := (load("res://scenes/main.tscn") as PackedScene).instantiate()
		base.name = "Lunavale"
		root.add_child(base)
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	var game := root.get_node("Game")
	if not scene.uses_cardinal_tool_visuals("hoe") or not scene.uses_cardinal_tool_visuals("net"):
		push_error("O perfil precisa usar enxada e rede cardinais.")
		quit(1)
		return
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	_stock_fixture_tools(0b1101111, 12)
	if ok:
		ok = await _farm(scene, game, driver)
	if ok:
		ok = await _watering_input_routes(scene, game, driver)
	if ok:
		ok = await _net(scene, game, driver)
	if ok:
		ok = await _rod(scene, game, driver)
	if ok and scene.uses_cardinal_tool_visuals("pickaxe"):
		ok = await _empty_mining(scene, game, driver)
	if ok and base_mode.is_empty() and OS.get_environment("LUNAVALE_E5_CARDINAL_MINING") == "1":
		ok = await _mining_candidate(scene, game, driver)
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	var teardown := await Shutdown.shutdown(self, scene)
	ok = ok and teardown.released
	var location := "expansão" if base_mode.is_empty() else "jogo normal"
	print("%s: oito entradas para cultivo, rede e vara no cenário %s." % ["PASS" if ok else "FAIL", location])
	quit(0 if ok else 1)

func _farm(scene: Node, game: Node, driver: RefCounted) -> bool:
	for direction: String in VIEWS:
		game.plots.clear()
		game.energy = 100.0
		game.action_rest = 30.0
		game.inventory["seed"] = 12
		var offset: Vector2i = VIEWS[direction]
		var feet := Grid.center(TARGET - offset)
		scene.set_region("farm", feet, false)
		for slot in FARM_RESULTS.size():
			await driver.tap_key(KEY_1 + slot)
			await driver.mouse_click_world(Grid.center(TARGET))
			var label := "%s/%s" % [direction, FARM_RESULTS[slot]]
			if scene.hero != feet or scene.active_work_intent.get("cell") != TARGET \
					or scene.actor_direction(scene.tool_action_facing) != direction:
				return driver.fail("Mira ou célula mudou: " + label)
			if "_" in direction and scene.tool_turn_pose(scene.motion_snapshot()).is_empty():
				return driver.fail("Faltou transição: " + label)
			if "_" in direction and slot == 0:
				var horizontal := Vector2(signf(offset.x), 0.0)
				var vertical := Vector2(0.0, signf(offset.y))
				print("ENXADA %s: %s %.1f px | %s %.1f px da célula"
					% [direction, scene.actor_direction(horizontal), _hoe_cell_distance(scene, horizontal, feet),
						scene.actor_direction(vertical), _hoe_cell_distance(scene, vertical, feet)])
			var saw_effect := false
			for tick in range(28):
				var motion: Dictionary = scene.motion_snapshot()
				var expected := _view(direction)
				if slot in [0, 2] and direction.begins_with("up"):
					expected = "up"
				elif slot == 0 and direction.begins_with("down"):
					expected = "down"
				if scene.tool_action_timer > 0.0 and motion.direction != expected:
					return driver.fail("Vista variou: %s no tick %d." % [label, tick])
				if scene.tool_action_timer > 0.0 and "_" in direction:
					if slot == 1:
						var pose: Dictionary = scene.body_seed_pose(motion.phase, feet)
						if pose.get("grain", {}).get("visible", false):
							saw_effect = Grid.cell_at(pose.grain.landing) == TARGET
					elif slot == 2:
						var pose: Dictionary = scene.watering_action_snapshot()
						if pose.get("flow", false):
							saw_effect = Grid.cell_at(pose.landing) == TARGET
				var applied: bool = game.plot_status(TARGET).get(FARM_RESULTS[slot], false)
				if applied != (tick >= int(FARM_CONTACT_TICKS[slot])):
					return driver.fail("Contato mudou: %s no tick %d." % [label, tick])
				if not await _capture(scene, direction, FARM_RESULTS[slot], tick):
					return driver.fail("Sem captura gráfica: " + label)
				driver.step()
			if "_" in direction and slot > 0 and not saw_effect:
				return driver.fail("Efeito fora da célula: " + label)
			if scene.motion_snapshot().direction != direction or game.plots.size() != 1:
				return driver.fail("Outra célula ou locomoção alterada: " + label)
		if not is_equal_approx(game.energy, 91.0) or game.count("seed") != 11:
			return driver.fail("Custo ou consumo alterado: " + direction)
	return true

func _watering_input_routes(scene: Node, game: Node, driver: RefCounted) -> bool:
	for mode: String in ["teclado", "controle", "toque"]:
		game.plots.clear()
		game.energy = 100.0
		game.action_rest = 30.0
		if not game.farm_action_result(TARGET, 0).success:
			return driver.fail("Sem canteiro no teste de " + mode)
		scene.set_region("farm", Grid.center(TARGET - Vector2i(1, -1)), false)
		await driver.tap_key(KEY_3)
		match mode:
			"teclado":
				driver.steer(Vector2(1, -1))
				driver.press_key(KEY_SHIFT)
				driver.step()
				driver.release_all()
				var approach: Dictionary = scene.motion_snapshot()
				if approach.state != "run" or approach.direction != "up_right":
					return driver.fail("Locomoção diagonal deixou de usar sua própria vista.")
				await driver.tap_key(KEY_SPACE)
				if scene.tool_turn_pose(scene.motion_snapshot()).get("state") != "run":
					return driver.fail("A transição deve começar na pose de corrida registrada.")
			"controle":
				_joy_axis(JOY_AXIS_LEFT_X, 0.72)
				_joy_axis(JOY_AXIS_LEFT_Y, -1.0)
				driver.step()
				_joy_axis(JOY_AXIS_LEFT_X, 0.0)
				_joy_axis(JOY_AXIS_LEFT_Y, 0.0)
				for pressed: bool in [true, false]:
					var event := InputEventJoypadButton.new()
					event.button_index = JOY_BUTTON_X
					event.pressed = pressed
					Input.parse_input_event(event)
					Input.flush_buffered_events()
			"toque":
				var emulation := Input.emulate_mouse_from_touch
				Input.emulate_mouse_from_touch = false
				for pressed: bool in [true, false]:
					var event := InputEventScreenTouch.new()
					event.index = 17
					event.position = driver.world_to_screen(Grid.center(TARGET))
					event.pressed = pressed
					Input.parse_input_event(event)
					Input.flush_buffered_events()
				Input.emulate_mouse_from_touch = emulation
		if scene.active_work_intent.get("cell") != TARGET or scene.motion_snapshot().direction != "up" \
				or scene.actor_direction(scene.tool_action_facing) != "up_right":
			return driver.fail("O regador mudou mira ou vista por " + mode)
		for tick in range(28):
			driver.step()
		if not game.plot_status(TARGET).watered or game.plots.size() != 1:
			return driver.fail("Regador sem efeito único por " + mode)
	print("CONTROLES: corrida diagonal e rega com teclado, controle e toque sintético.")
	return true

func _joy_axis(axis: int, strength: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = strength
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _view(direction: String) -> String:
	if "_" not in direction:
		return direction
	return "left" if direction.ends_with("left") else "right"

func _hoe_cell_distance(scene: Node, look: Vector2, feet: Vector2) -> float:
	var authored: Dictionary = scene.semantic_action_pose("hero", feet, look, "hoe", 0.5)
	var sample: Dictionary = authored.sample
	var prepared := Renderer.prepare(sample, authored.equipment, feet, 47.0)
	var edge: Vector2 = prepared.working_edge
	var key: int = sample.frame
	if sample.direction == "up":
		var factor := 47.0 / 56.0
		var pivot := Vector2(sample.pivot) - Vector2(sample.registration_offset)
		var size: Vector2 = sample.canvas
		edge = (feet - pivot * factor).round() + HoeProjection.EDGE[key] * (size * factor).round() / size
	elif sample.direction == "down":
		for command: Dictionary in prepared.commands:
			if command.kind == "equipment" and command.source == HoeProjection.FORWARD_SEGMENT:
				var shortening := Vector2(0, HoeProjection.SHORTENING[key]).rotated(command.rotation) * float(command.factor)
				edge -= shortening
				break
	var cell := Grid.rect(TARGET)
	return edge.distance_to(edge.clamp(cell.position, cell.end - Vector2.ONE))

func _net(scene: Node, game: Node, driver: RefCounted) -> bool:
	var baseline: Dictionary = game.pack().duplicate(true)
	for direction: String in VIEWS:
		if not game.unpack(baseline.duplicate(true)):
			return driver.fail("Progresso da rede inválido: " + direction)
		game.minutes = 480
		game.energy = 100.0
		game.action_rest = 30.0
		scene.set_region("forest", Vector2(800, 544), false)
		var stance := _net_stance(scene, direction)
		if stance.is_empty():
			return driver.fail("Sem aproximação para rede: " + direction)
		for tick in int(stance.wait):
			driver.step()
		var feet: Vector2 = stance.feet
		scene.set_region("forest", feet, false)
		await driver.tap_key(KEY_7)
		await driver.mouse_click_world(feet + Vector2(VIEWS[direction]) * 32.0)
		if "_" in direction:
			var vertical := "up" if direction.begins_with("up") else "down"
			var horizontal := _view(direction)
			print("ARO %s: %s %s | %s %s" % [direction, horizontal,
				_net_rim_distance(scene._net_motion, horizontal, feet, stance.point),
				vertical, _net_rim_distance(scene._net_motion, vertical, feet, stance.point)])
		var before: int = game.count("butterfly") + game.count("firefly")
		for tick in range(24):
			if scene.net_timer > 0.0:
				var pose: Dictionary = scene.net_action_pose(feet)
				var net_view := direction.split("_")[0]
				if scene.motion_snapshot().direction != net_view or not pose.get("valid", false):
					return driver.fail("Vista da rede mudou: " + direction)
			if scene.hero != feet or scene.actor_direction(scene.net_facing) != direction \
					or game.count("butterfly") + game.count("firefly") != before + int(tick >= 10) \
					or game.removed.has(stance.id) != (tick >= 10):
				return driver.fail("A abertura da rede mudou: %s no tick %d." % [direction, tick])
			if not await _capture(scene, direction, "rede", tick):
				return driver.fail("Sem captura gráfica da rede: " + direction)
			driver.step()
		if scene.net_timer > 0.0 or not is_equal_approx(game.energy, 97.0):
			return driver.fail("Retorno ou custo da rede mudou: " + direction)
	return true

func _net_stance(scene: Node, direction: String) -> Dictionary:
	var opening: Vector2 = scene._net_motion.opening_center(direction)
	var initial: float = scene.elapsed
	var result := {}
	for wait: int in range(0, 721, 20):
		scene.elapsed = initial + (wait + 10) / 60.0
		for bug: Dictionary in scene.world.bugs:
			var bug_at: Vector2 = scene.bug_position(bug)
			var feet := bug_at - opening
			if scene.insect_available(bug) and scene.world.walkable(feet) \
					and scene.world.has_line_of_sight(feet, bug_at):
				result = {"feet": feet, "id": bug.id, "wait": wait, "point": bug_at}
				break
		if not result.is_empty():
			break
	scene.elapsed = initial
	return result

func _net_rim_distance(motion: NetMotion, view: String, feet: Vector2, point: Vector2) -> String:
	var outline := PackedVector2Array()
	for vertex: Vector2 in motion._views[view].opening.vertices:
		outline.append(feet + vertex)
	var pose := motion.prepare(view, 0.16, feet)
	var gear: Array = pose.commands.filter(func(command: Dictionary) -> bool: return command.kind == "equipment")
	var smallest_angle := -1
	if gear.size() == 1:
		var grip: Vector2 = gear[0].origin
		for delta in range(31):
			for sign_value: int in [1, -1]:
				var rotation := deg_to_rad(delta * sign_value)
				var turned := PackedVector2Array()
				for vertex: Vector2 in outline:
					turned.append(grip + (vertex - grip).rotated(rotation))
				if _outline_distance(turned, point) <= NetMotion.INSECT_RADIUS:
					smallest_angle = delta
					break
			if smallest_angle >= 0:
				break
	return "%.1f px (compensação %s)" % [_outline_distance(outline, point),
		("%d°" % smallest_angle) if smallest_angle >= 0 else "acima de 30° ou sem alcance"]

func _outline_distance(outline: PackedVector2Array, point: Vector2) -> float:
	if Geometry2D.is_point_in_polygon(point, outline):
		return 0.0
	var closest := INF
	for index in outline.size():
		var edge := Geometry2D.get_closest_point_to_segment(point, outline[index], outline[(index + 1) % outline.size()])
		closest = minf(closest, edge.distance_to(point))
	return closest

func _rod(scene: Node, game: Node, driver: RefCounted) -> bool:
	for direction: String in VIEWS:
		game.energy = 100.0
		game.action_rest = 30.0
		game.minutes = 480
		scene.set_region("farm", Vector2(800, 544), false)
		await driver.tap_key(KEY_6)
		await driver.mouse_click_world(scene.hero + Vector2(VIEWS[direction]) * 32.0)
		var rendered: Dictionary = scene._hero_rod_visual(scene.hero)
		if scene.fishing != null or scene.motion_snapshot().direction != _view(direction) \
				or not rendered.get("valid", false) or rendered.has("tip"):
			return driver.fail("Lançamento em seco com pose ou linha inválida: " + direction)
		for tick in range(32):
			if not await _capture(scene, direction, "vara_seca", tick):
				return driver.fail("Sem captura gráfica da vara: " + direction)
			driver.step()
		if not is_equal_approx(game.energy, 100.0):
			return driver.fail("Lançamento em seco cobrou energia: " + direction)
		if not await _wet_cast(scene, game, driver, direction):
			return false
	return true

func _wet_cast(scene: Node, game: Node, driver: RefCounted, direction: String) -> bool:
	var look := Vector2(VIEWS[direction]).normalized()
	var stance := {}
	for region in ["lake", "marsh"]:
		scene.set_region(region, Vector2(800, 768), false)
		stance = _shore_stance(scene, look)
		if not stance.is_empty():
			break
	if stance.is_empty():
		return driver.fail("Sem margem natural: " + direction)
	var feet: Vector2 = stance.feet
	scene.set_region(scene.world.region, feet, false)
	scene.facing = look
	await driver.tap_key(KEY_SPACE)
	var receipt: String = "fishing:" + scene.fishing_session_id
	var before: int = game.count("fish")
	if scene.fishing == null or scene.bobber != stance.target or scene.motion_snapshot().direction != _view(direction):
		return driver.fail("Boia ou vista mudou: " + direction)
	for tick in range(18 * 60):
		if scene.fishing.state == "bite":
			break
		if tick < 33:
			var shown: Dictionary = scene._hero_rod_visual(feet)
			if not shown.get("valid", false) or not shown.has("tip") or game.reward_receipts.has(receipt):
				return driver.fail("Linha ou recompensa antes da fisgada: " + direction)
			if not await _capture(scene, direction, "vara_agua", tick):
				return driver.fail("Sem captura gráfica de pesca: " + direction)
		driver.step()
		if tick % 120 == 0:
			await process_frame
		if scene.fishing == null:
			return driver.fail("Sessão encerrou antes da fisgada: " + direction)
	if scene.fishing.state != "bite":
		return driver.fail("A boia não afundou: " + direction)
	await driver.tap_key(KEY_SPACE)
	driver.step()
	if scene.fishing != null or game.count("fish") != before + 2 or not game.reward_receipts.has(receipt):
		return driver.fail("A pesca não pagou a recompensa única: " + direction)
	return true

func _shore_stance(scene: Node, look: Vector2) -> Dictionary:
	for y: int in range(48, int(scene.world.bounds.y) - 16, 12):
		for x: int in range(48, int(scene.world.bounds.x) - 16, 12):
			var feet := Vector2(x, y)
			if not [96.0, 120.0, 144.0, 160.0].any(func(reach: float) -> bool: return scene.world.water_at(feet + look * reach)):
				continue
			if not scene.world.walkable(feet) or scene.world.water_at(feet):
				continue
			scene.hero = feet
			scene.facing = look
			var target: Vector2 = scene.fishing_target()
			if target.is_finite() and is_equal_approx(feet.direction_to(target).dot(look), 1.0):
				return {"feet": feet, "target": target}
	return {}

func _empty_mining(scene: Node, game: Node, driver: RefCounted) -> bool:
	for direction: String in VIEWS:
		var step: Vector2i = VIEWS[direction]
		var cell := TARGET + step
		scene.set_region("farm", Grid.center(TARGET), false)
		game.energy = 100.0
		game.action_rest = 30.0
		var feet: Vector2 = scene.hero
		await driver.tap_key(KEY_4)
		await driver.mouse_click_world(Grid.center(cell))
		if scene.tool_action != "hero_pickaxe" or not scene.active_mining_contact.is_empty() \
				or scene.active_work_intent.get("cell") != cell or scene.actor_direction(scene.tool_action_facing) != direction:
			return driver.fail("A picareta livre mudou a intenção: " + direction)
		for tick in range(31):
			if scene.tool_action_timer > 0.0 and scene.motion_snapshot().direction != direction.get_slice("_", 0):
				return driver.fail("A picareta livre mudou a vista: %s no tick %d." % [direction, tick])
			driver.step()
		if scene.hero != feet or scene.tool_action_timer > 0.0 or not is_equal_approx(game.energy, 100.0) \
				or scene.motion_snapshot().direction != direction:
			return driver.fail("A picareta livre alterou a energia, os pés ou a recuperação: " + direction)
	print("PICARETA LIVRE: oito entradas, quatro vistas e retorno sem custo.")
	return true

func _mining_candidate(scene: Node, game: Node, driver: RefCounted) -> bool:
	var baseline: Dictionary = game.pack().duplicate(true)
	var without_witness: Array[String] = []
	var without_base: Array[String] = []
	var with_alternative: Array[String] = []
	var cases := 0
	for size in [Vector2i.ONE, Vector2i(2, 2)]:
		for direction: String in VIEWS:
			var step: Vector2i = VIEWS[direction]
			var cell := Vector2i(32, 18) if size == Vector2i.ONE else Vector2i(29, 18) + Vector2i(int(step.x < 0), int(step.y < 0))
			for tier in range(4 if capture_root.is_empty() else 1):
				if not game.unpack(baseline.duplicate(true)):
					return driver.fail("Progresso de mineração inválido.")
				game.equipment = tier
				game.energy = 100.0
				game.action_rest = 30.0
				var feet := Grid.center(cell - step)
				scene.set_region("stone", feet, false)
				await driver.tap_key(KEY_4)
				await driver.mouse_click_world(Grid.center(cell))
				var label := "%s/%s/%d" % [str(size), direction, tier]
				var target: Dictionary = scene.active_mining_contact
				var visual := direction.get_slice("_", 0)
				if target.is_empty() or target.cell != cell or scene.motion_snapshot().direction != visual \
						or scene.actor_direction(scene.tool_action_facing) != direction:
					return driver.fail("Admissão ou vista mudou na mineração: " + label)
				var ore: Dictionary = scene.world.resources.filter(func(item: Dictionary) -> bool: return item.id == target.resource_id).front()
				var primary: Vector2 = scene._frame_contact_point(ore)
				if not primary.is_finite():
					without_witness.append(label)
				var original := _quarry_pose_witness(scene, ore, target, direction, tier)
				if not original.is_finite():
					without_base.append(label)
				if "_" in direction:
					var other := direction.get_slice("_", 1)
					if _quarry_pose_witness(scene, ore, target, other, tier).is_finite():
						with_alternative.append(label + " → " + other)
				var hp: int = ore.hp
				var remaining: int = maxi(0, hp - game.mining_force())
				var original_contact: float = MiningFamily.timing(direction).contact_seconds
				if not is_equal_approx(scene.tool_timeline_contact(), original_contact):
					return driver.fail("Relógio de contato mudou: " + label)
				var beat: int = ceili(original_contact * 60.0 - 0.00001)
				for tick in range(35):
					if scene.hero != feet or game.get_resource_hp(ore.id, hp) != (remaining if tick >= beat else hp):
						return driver.fail("Contato mudou na mineração: %s no tick %d." % [label, tick])
					if not await _capture(scene, direction, "pickaxe_%d" % size.x, tick):
						return driver.fail("Sem captura gráfica de mineração: " + label)
					driver.step()
				if not is_equal_approx(game.energy, 96.0) or game.removed.has(ore.id) != (remaining == 0):
					return driver.fail("Custo ou remoção mudou na mineração: " + label)
				cases += 1
	print("CANDIDATA MINERAÇÃO: %d casos funcionais, %d sem testemunho de contato: %s"
		% [cases, without_witness.size(), ", ".join(without_witness)])
	print("BASE MINERAÇÃO: %d sem testemunho de contato: %s" % [without_base.size(), ", ".join(without_base)])
	print("ALTERNATIVA MINERAÇÃO: %d com testemunho cardinal alternativo: %s"
		% [with_alternative.size(), ", ".join(with_alternative)])
	var signed_east: Array[int] = []
	for tier in range(4):
		if not game.unpack(baseline.duplicate(true)):
			return driver.fail("Progresso do controle leste inválido.")
		game.equipment = tier
		var cell := Vector2i(29, 18)
		var feet := Grid.center(cell - Vector2i.RIGHT) + Vector2(0, 3)
		scene.set_region("stone", feet, false)
		await driver.tap_key(KEY_4)
		await driver.mouse_click_world(Grid.center(cell))
		var target: Dictionary = scene.active_mining_contact
		if target.is_empty() or target.cell != cell or scene.actor_direction(scene.tool_action_facing) != "right":
			return driver.fail("O controle da faixa leste perdeu sua célula no tier %d." % tier)
		var ore: Dictionary = scene.world.resources.filter(func(item: Dictionary) -> bool: return item.id == target.resource_id).front()
		if scene._frame_contact_point(ore).is_finite():
			signed_east.append(tier)
	print("CONTROLE LESTE MINERAÇÃO: tiers com contato 2×2 na faixa aprovada: %s" % str(signed_east))
	return true

func _quarry_pose_witness(scene: Node, ore: Dictionary, target: Dictionary, view: String, tier: int) -> Vector2:
	var intent: Dictionary = scene.active_work_intent
	var profile: MiningFamily = scene._frame_profile_for(intent)
	var footprint: Rect2i = target.footprint
	var override_view := "" if "_" in view else view
	var captured := profile.capture_branch(intent, true, footprint.size, target, override_view)
	if not captured.valid:
		return Vector2.INF
	scene._freeze_mining_follow(captured.capture, target, view)
	return scene._mining_frame_witness(ore, captured.capture, view, tier, target)

func _capture(scene: Node2D, direction: String, family: String, tick: int) -> bool:
	if capture_root.is_empty() or direction not in CAPTURE_DIRECTIONS or (tick % 2 != 0 and tick != 1):
		return true
	scene.queue_redraw()
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return false
	var feet := Vector2i((scene.get_global_transform_with_canvas() * scene.hero).round())
	var size := Vector2i(220, 184) if family == "vara_agua" else Vector2i(164, 146)
	var top_left := (feet - Vector2i(size.x / 2, size.y / 2 + 21)).clamp(Vector2i.ZERO, image.get_size() - size)
	var image_path := capture_root.path_join("%s_%s_%02d.png" % [family, direction, tick])
	return image.get_region(Rect2i(top_left, size)).save_png(image_path) == OK
