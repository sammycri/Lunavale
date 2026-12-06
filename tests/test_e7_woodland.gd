extends SceneTree

const Grid := preload("res://scripts/world_grid.gd")
const Trees := preload("res://scripts/woodland.gd")
const Market := preload("res://scripts/market_offers.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Wild := preload("res://scripts/woodland_wildlife.gd")
const Weather := preload("res://scripts/vale_weather.gd")
const Explorations := preload("res://scripts/generation/dungeon_exploration_state.gd")

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_WOODLAND_QA").replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(sandbox + "/"):
		push_error("Use uma pasta de dados isolada para validar árvores.")
		quit(2)
		return
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://woodland_" + str(OS.get_process_id())
	root.add_child(scene)
	var game := root.get_node("Game")
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if ok:
		ok = await _exercise(scene, game, driver)
	driver.release_all()
	for error: String in driver.failures:
		push_error(error)
	var botanical: bool = "garden" in scene.world
	var teardown := await Shutdown.shutdown(self, scene)
	ok = ok and teardown.released
	if ok and botanical:
		ok = await _legacy_squirrel(game)
	print("%s: machado, queda, drop durável, plantio sem arar, crescimento e fauna." % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)

func _legacy_squirrel(game:Node) -> bool:
	var scene:Node=load("res://tests/fixtures/legacy_woodland.gd").new()
	scene.save_directory="user://tree_profiles_%d"%OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	var driver:=Driver.new(scene)
	var ok:=await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if ok:ok=await _squirrel(scene,game,driver,false,true)
	driver.release_all()
	for error:String in driver.failures:push_error(error)
	var teardown:=await Shutdown.shutdown(self,scene)
	return ok and teardown.released


func _exercise(scene: Node, game: Node, driver: RefCounted) -> bool:
	var legacy: Dictionary = game.pack().duplicate(true)
	legacy.erase("woodland_trees")
	if not game.unpack(legacy) or not game.woodland_trees.is_empty():
		return driver.fail("Save5 anterior sem árvores não abriu.")
	var axe_offer: Array = Market.for_resident("bento").filter(func(offer: Array) -> bool: return offer[0] == Trees.Axe).front()
	var seed_offer: Array = Market.for_resident("nilo").filter(func(offer: Array) -> bool: return offer[0] == Trees.Seed).front()
	if not game.buy(Trees.Axe, 1, axe_offer[2]) or not game.buy(Trees.Seed, 1, seed_offer[2]):
		return driver.fail("Machado ou bolota indisponível na loja.")
	if not game.move_inventory_stack(game.inventory_positions().find(Trees.Axe), 0):
		return driver.fail("Machado não entrou na barra.")
	var tree: Dictionary = scene.world.woodland_sites.values().front()
	var foot: Vector2 = tree.pos
	var cell := Grid.cell_at(foot)
	var start := Vector2.INF
	for offset: Vector2i in Grid.CELL_STEPS:
		var candidate := Grid.center(cell + offset)
		if not scene.world.woodland_tree_at(cell, candidate).is_empty() and scene.world.walkable(candidate):
			start = candidate
			break
	if not start.is_finite():
		return driver.fail("Nenhuma aproximação alcança o tronco.")
	scene.set_region("farm", start, false)
	var selected: Dictionary = scene.world.woodland_tree_at(cell, start)
	var site: String = selected.woodland_id
	await driver.tap_key(KEY_1)
	if not await _check_axe_aim(scene, game, driver, cell, site):
		return false
	var empty := Grid.INVALID_CELL
	for direction: Vector2i in Grid.CELL_STEPS:
		var candidate := Grid.cell_at(start) + direction
		if candidate != cell and scene.world.woodland_tree_at(candidate, start).is_empty():
			empty = candidate
			break
	var before: float = game.energy
	game.action_rest = 3.0
	await driver.mouse_click_world(Grid.center(empty))
	if scene.tool_action != "hero_axe":
		return driver.fail("O machado não fez gesto livre.")
	await driver.advance(32.0 / 60.0)
	if game.energy != before or int(game.woodland_trees.get(site, {}).get("hp", -1)) != Trees.HIT_POINTS - 1:
		return driver.fail("O golpe vazio consumiu energia ou feriu a árvore.")
	_hover(driver, foot)
	var sequence_before: int = scene.work_sequence
	before = game.energy
	driver.press_key(KEY_SPACE)
	for hit in range(1, Trees.HIT_POINTS):
		if scene.tool_action != "hero_axe" or scene.actor_direction(scene.tool_visual_facing).contains("_"):
			return driver.fail("A pose do machado não limitou a apresentação às quatro vistas.")
		if scene.active_work_intent.get("cell") != cell:
			return driver.fail("O machado mirou %s do lugar %s, em vez de %s." % [
				str(scene.active_work_intent.get("cell")), str(scene.hero), str(cell)])
		await driver.advance(12.0 / 60.0)
		if int(game.woodland_trees.get(site, {}).get("hp", Trees.HIT_POINTS)) != Trees.HIT_POINTS - hit:
			return driver.fail("O machado causou dano ainda na preparação.")
		await driver.advance(6.0 / 60.0)
		if int(game.woodland_trees.get(site, {}).get("hp", -1)) != Trees.HIT_POINTS - hit - 1:
			return driver.fail("Golpe %d não danificou %s. Estado: %s. Pendente: %s" % [
				hit + 1, site, str(game.woodland_trees.get(site)), str(scene.pending_tool_action)])
		if hit < Trees.HIT_POINTS - 1:
			await driver.advance(11.0 / 60.0)
	driver.release_key(KEY_SPACE)
	print("MACHADO mantido sequências=%d hp=%d energia=%.1f→%.1f pilhas=%d" %
		[scene.work_sequence - sequence_before, game.woodland_trees[site].hp, before, game.energy, game.visible_ground_rewards().size()])
	if scene.work_sequence != sequence_before + 2 or not is_equal_approx(game.energy, before - 8.0):
		return driver.fail("Uma pressão mantida em dois ciclos deve completar exatamente dois impactos de quatro de energia.")
	if not scene.world.walkable(foot) or not scene.world.woodland_falls.has(site):
		return driver.fail("A queda não liberou o pé do tronco.")
	if game.visible_ground_rewards().size() != 1 or not scene.ground_loot.visible.is_empty():
		return driver.fail("O prêmio deve existir no save e aparecer no fim da queda.")
	if not game.last_save_result.success or not FileAccess.file_exists(game.save_override):
		return driver.fail("Falha ao registrar a queda. Resultado %s, destino com %d caracteres." % [str(game.last_save_result),ProjectSettings.globalize_path(game.save_override).length()])
	var checkpoint: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not checkpoint is Dictionary or int(checkpoint.get("woodland_trees", {}).get(site, {}).get("hp", -1)) != 0 \
			or checkpoint.get("ground_reward_locations", {}).size() != 1:
		return driver.fail("O checkpoint durante a queda perdeu a árvore ou o saque.")
	await _capture("machado-contato")
	await driver.advance(28.0 / 60.0)
	await _capture("copa-caindo")
	await driver.advance(22.0 / 60.0)
	if scene.work_sequence != sequence_before + 2:
		return driver.fail("Soltar o machado antes de chegar ao toco ainda iniciou outro golpe.")
	if scene.ground_loot.visible.size() != 1 or game.count("wood") != 0:
		return driver.fail("A madeira foi entregue fora do chão.")
	await _capture("madeira-no-chao")
	if not game.save_game() or not game.load_game() or int(game.woodland_trees[site].hp) != 0:
		return driver.fail("Árvore cortada ou saque não persistiu.")
	var pile: Dictionary = game.visible_ground_rewards().front()
	scene.set_region("farm", pile.position, false)
	await driver.advance(80.0 / 60.0)
	if game.count("wood") != 5 or game.count(Trees.Seed) != 2 or not game.visible_ground_rewards().is_empty():
		return driver.fail("Passar sobre o saque não recolheu madeira e bolota uma vez.")
	var seed_cell := Vector2i(25, 20)
	if not scene.world.can_plant_woodland(seed_cell):
		for x in range(14, 28):
			if scene.world.can_plant_woodland(Vector2i(x, 20)):
				seed_cell = Vector2i(x, 20)
				break
	scene.set_region("farm", Grid.center(seed_cell + Vector2i.DOWN), false)
	if not game.move_inventory_stack(game.inventory_positions().find(Trees.Seed), 0):
		return driver.fail("Bolota não entrou na barra.")
	await driver.tap_key(KEY_1)
	await driver.mouse_click_world(Grid.center(seed_cell))
	var planted_id := Trees.id_for("farm", seed_cell)
	if game.plots.has("%d,%d" % [seed_cell.x, seed_cell.y]) or not game.woodland_trees.has(planted_id) \
			or game.count(Trees.Seed) != 1 or scene.world.walkable(Grid.center(seed_cell)):
		return driver.fail("A bolota não foi plantada no solo sem arar.")
	if not game.save_game() or not game.load_game() or not game.woodland_trees.has(planted_id):
		return driver.fail("A muda não sobreviveu ao save.")
	game.day += Trees.GROWTH_DAYS
	if Trees.growth(int(game.woodland_trees[planted_id].planted), game.day) != 1.0:
		return driver.fail("O crescimento da árvore não progrediu com os dias.")
	if not _season_matrix(game, driver):
		return false
	if not await _squirrel(scene, game, driver, false) or not await _squirrel(scene, game, driver, true) \
			or (not "garden" in scene.world and not await _squirrel(scene, game, driver, false, true)):
		return false
	return await _ground_and_water(scene, game, driver)

func _check_axe_aim(scene: Node, game: Node, driver: RefCounted, tree_cell: Vector2i, site: String) -> bool:
	var origin := Grid.cell_at(scene.hero)
	var toward_tree := tree_cell - origin
	var away := origin - toward_tree
	var far_point := Grid.center(origin + toward_tree * 3)
	for step: Vector2i in Grid.CELL_STEPS:
		var target := origin + step
		if not scene.world.woodland_tree_at(target, scene.hero).is_empty():
			continue
		await driver.mouse_click_world(Grid.center(target))
		var view: Vector2 = scene.tool_visual_facing
		if scene.active_work_intent.get("cell") != target or not (view in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]):
			return driver.fail("Machado perdeu a célula %s ou animou em diagonal %s." % [step, view])
		await driver.advance(0.52)
	# Finish an empty stroke with the character looking away from the tree.
	await driver.mouse_click_world(Grid.center(away))
	await driver.advance(0.52)
	var energy: float = game.energy
	game.action_rest = 10.0
	_hover(driver, far_point)
	var preview: Vector2i = scene.farm_target_cell()
	await driver.mouse_click_world(far_point)
	var captured: Vector2i = scene.active_work_intent.get("cell", Grid.INVALID_CELL)
	_hover(driver, Grid.center(away))
	var during_swing: Vector2i = scene.farm_target_cell()
	await driver.advance(0.52)
	var hp: int = game.woodland_trees.get(site, {}).get("hp", Trees.HIT_POINTS)
	print("MACHADO alvo=%s prévia=%s clique=%s durante=%s após=%s hp=%d energia=%.1f→%.1f" %
		[tree_cell, preview, captured, during_swing, scene.farm_target_cell(), hp, energy, game.energy])
	if preview != tree_cell or captured != tree_cell or during_swing != tree_cell or scene.farm_target_cell() != away:
		return driver.fail("O destaque do machado divergiu da célula realmente atingida, ou não acompanhou a mira depois da recuperação.")
	if hp != Trees.HIT_POINTS - 1 or not is_equal_approx(game.energy, energy - 4.0):
		return driver.fail("O único golpe no tronco precisa produzir um impacto e um débito de quatro.")
	return true

func _hover(driver: RefCounted, point: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = driver.world_to_screen(point)
	event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _season_matrix(game: Node, driver: RefCounted) -> bool:
	for region: String in Wild.HABITATS:
		var possible_days := 0
		var visible_minutes := 0
		for day in range(1, 225):
			var weather := Weather.kind_for_day(day)
			var record := Wild.daily_encounter(game.world_seed, day, region, weather)
			if record != Wild.daily_encounter(game.world_seed, day, region, weather):
				return driver.fail("A fauna mudou ao repetir a mesma região e dia.")
			if record.is_empty():
				continue
			if weather == "wind" or (weather == "rain" and record.species != Wild.DUCK) \
					or (weather == "snow" and record.species != Wild.HARE):
				return driver.fail("Uma espécie apareceu fora de seu clima.")
			if record.start < 420 or record.end > 1439 or record.end - record.start > 89:
				return driver.fail("Janela de fauna fora dos limites de relógio.")
			possible_days += 1
			visible_minutes += int(record.end) - int(record.start)
		var frequency := float(visible_minutes) / (224.0 * 1019.0)
		print("FAUNA %s | %d/224 dias | %.2f%% do tempo" % [region, possible_days, frequency * 100])
		if possible_days < 20 or possible_days > 112 or frequency > 0.04:
			return driver.fail("Frequência fora do intervalo de revisão em " + region)
	return true

func _next_encounter(scene: Node, game: Node, region: String, species: int) -> Dictionary:
	for day in range(game.day + 1, game.day + 200):
		var plan := Wild.daily_encounter(game.world_seed, day, region, Weather.kind_for_day(day))
		if plan.get("species", -1) != species:
			continue
		game.day = day
		game._install_explorations(Explorations.empty(game.world_seed, game.day))
		game.minutes = float(plan.start) - 1.0
		scene.set_region(region, plan.home, false)
		var wild = scene.world.wild_animals
		if not wild.animals.is_empty():
			return {}
		game.minutes = float(plan.start) + 1.0
		wild.update(scene.world, Vector2.INF, false, 1.0 / 60.0)
		if not wild.animals.is_empty():
			return plan
	return {}

func _squirrel(scene: Node, game: Node, driver: RefCounted, cut_tree: bool, legacy: bool = false) -> bool:
	var plan: Dictionary
	var hero := Vector2.INF
	var region := ""
	for habitat: String in (["forest", "farm", "marsh", "grove"] if legacy else ["forest"]):
		for attempt in (6 if legacy else 18):
			plan = _next_encounter(scene, game, habitat, Wild.SQUIRREL)
			if plan.is_empty():
				break
			var feet: Vector2 = scene.world.wild_animals.animals[0].feet
			for offset: Vector2 in [Vector2(0, 36), Vector2(36, 0), Vector2(-36, 0), Vector2(0, -36), Vector2(22, 23), Vector2(-20, 22)]:
				var candidate := feet + offset
				var route: Dictionary = scene.world.wild_animals._escape_route(scene.world, feet, candidate)
				if not scene.world.has_line_of_sight(feet, candidate) or route.is_empty():
					continue
				if route.tree.native_visual.has("trunk_native") == legacy or (cut_tree and not route.tree.has("woodland_id")):
					continue
				hero = candidate
				region = habitat
				break
			if hero.is_finite():
				break
		if hero.is_finite():
			break
	if not hero.is_finite():
		return driver.fail("Nenhum encontro permitiu uma ação no perfil de tronco pedido.")
	var wild = scene.world.wild_animals
	var minutes: float = game.minutes
	var first_home: Vector2 = wild.animals[0].home
	scene.set_region("stone", Vector2(728, 706), false)
	scene.set_region(region, hero, false)
	if wild.animals.size() != 1 or wild.animals[0].home != first_home or game.minutes != minutes:
		return driver.fail("O portal alterou a oportunidade de fauna.")
	var squirrel: Dictionary = wild.animals[0]
	scene.ui.toast_timer = 0.0
	scene.update_camera(0.0, true)
	var states := {}
	var previous := ""
	var prefix := "legacy" if legacy else "cut" if cut_tree else "live"
	var cut := false
	var detail_lines: Array[Dictionary] = []
	for frame in 210:
		driver.step()
		var state: String = squirrel.state
		var route: Dictionary = squirrel.route
		states[state] = true
		if state in ["mount", "climb"] and Vector2(squirrel.feet).distance_to(route.entry) > 0.51:
			return driver.fail("Subida começou antes de alcançar o pé do tronco.")
		if state == "climb":
			if route.tree.native_visual.has("trunk_native") == legacy:
				return driver.fail("A fuga usou o perfil de tronco errado.")
			var path: PackedVector2Array = route.path
			var supported := false
			for index in range(path.size() - 1):
				if Geometry2D.get_closest_point_to_segment(squirrel.anchor, path[index], path[index + 1]).distance_to(squirrel.anchor) < 0.01:
					supported = true
			if not supported:
				return driver.fail("As patas saíram do caminho cadastrado na textura.")
			if cut_tree and not cut and squirrel.time > 0.10:
				for hit in range(Trees.HIT_POINTS):
					var result: Dictionary = game.cut_woodland(route.tree.woodland_id, 0.0, route.entry)
					if not result.success:
						return driver.fail("Não foi possível derrubar a árvore usada na fuga.")
					scene.world.animate_woodland_hit(route.tree, result.receipt, Vector2.RIGHT, scene.elapsed)
				cut = true
		if state != previous or (state in ["approach", "mount", "climb", "land"] and frame % 5 == 0):
			previous = state
			var label := "fauna-%s-%03d-%s" % [prefix, frame, state]
			detail_lines.append({"frame":frame, "state":state, "foot":str(squirrel.feet),
				"hand":str(squirrel.anchor), "entry":str(route.get("entry")), "art":str(route.get("tree", {}).get("native_visual", {}).get("path", ""))})
			scene.queue_redraw()
			await _capture(label)
		if state == "gone":
			break
	_write_fauna_trace(prefix, game.day, plan, detail_lines)
	for state: String in ["alert", "approach", "mount", "climb", "gone"]:
		if not states.has(state):
			return driver.fail("Estado %s ausente no percurso de fauna %s." % [state, prefix])
	if cut_tree and (not cut or not states.has("land") or not states.has("escape")):
		return driver.fail("Derrubar o tronco não fez o esquilo soltar e fugir pelo solo.")
	if not game.last_save_result.get("success", false):
		return driver.fail("A fuga não gravou o checkpoint: %s." % str(game.last_save_result))
	if not game.load_game() or int(game.flags.get(Wild.spent_key(region), 0)) != game.day:
		return driver.fail("Continuação não preservou a fuga.")
	scene.set_region(region, hero, false)
	if not wild.animals.is_empty():
		return driver.fail("A fuga voltou a aparecer na mesma janela após recarregar.")
	return true

func _ground_and_water(scene: Node, game: Node, driver: RefCounted) -> bool:
	var hare_plan := _next_encounter(scene, game, "forest", Wild.HARE)
	if hare_plan.is_empty():
		return driver.fail("Nenhuma oportunidade de lebre no bosque.")
	var wild = scene.world.wild_animals
	var hare: Dictionary = wild.animals.front()
	var hare_start: Vector2 = hare.feet
	var hunter: Vector2 = scene.world.nearest_walkable(hare_start + Vector2(-32, 0))
	scene.hero = hunter
	scene.ui.toast_timer = 0.0
	for frame in 38:
		driver.step()
	if hare.state != "escape" or hare_start.distance_to(hare.feet) < 10.0 or not scene.world.walkable(hare.feet):
		return driver.fail("A lebre não fugiu pelo solo livre.")
	scene.queue_redraw()
	await _capture("fauna-hare-ground")
	var duck_plan := _next_encounter(scene, game, "lake", Wild.DUCK)
	if duck_plan.is_empty():
		return driver.fail("Nenhuma oportunidade de pato no lago.")
	var duck: Dictionary = wild.animals.front()
	var duck_start: Vector2 = duck.feet
	scene.hero = scene.world.nearest_walkable(duck_start)
	scene.ui.toast_timer = 0.0
	for frame in 40:
		driver.step()
	if duck.state != "escape" or float(duck.lift) < 8.0 or not wild._swimmable(scene.world, duck.feet):
		return driver.fail("O pato não bateu as asas para fugir da água. Estado %s, altura %s, ponto %s, jogador %s." % [
			duck.state, str(duck.lift), str(duck.feet), str(scene.hero)])
	scene.queue_redraw()
	await _capture("fauna-duck-flight")
	return true

func _write_fauna_trace(id: String, day: int, plan: Dictionary, frames: Array[Dictionary]) -> void:
	var folder := OS.get_environment("LUNAVALE_WOODLAND_CAPTURE")
	if not folder.is_empty():
		DirAccess.make_dir_recursive_absolute(folder)
		var file := FileAccess.open(folder.path_join("fauna-" + id + ".json"), FileAccess.WRITE)
		if file != null:
			file.store_string(JSON.stringify({"day":day, "start":plan.start, "end":plan.end, "frames":frames}, "  "))

func _capture(name: String) -> void:
	var folder := OS.get_environment("LUNAVALE_WOODLAND_CAPTURE")
	if folder.is_empty() or DisplayServer.get_name() == "headless":
		return
	DirAccess.make_dir_recursive_absolute(folder)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.save_png(folder.path_join(name + ".png")) != OK:
		push_error("Não foi possível gravar a captura: " + name)
