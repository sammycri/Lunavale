extends "res://tests/playtest_vertical_slice.gd"
## Reproduz a gravação periódica no quadro de golpe e o retorno após a pausa.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const State := preload("res://scripts/game_state.gd")

func _start() -> void:
	var isolated := OS.get_environment("LUNAVALE_E5_RESILIENCE_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or "--e3-preview" not in OS.get_cmdline_user_args():
		push_error("Use APPDATA isolado e --e3-preview para o teste da gravação em combate.")
		quit(2)
		return
	_open_preview()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	scene.set_process(false)
	var driver := Driver.new(scene)
	var success := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if success:
		success = await _fight(driver)
	if success:
		success = await _guardian_checkpoint(driver)
	if success:
		success = _hazard_and_travel(driver)
	for failure: String in driver.failures:
		push_error(failure)
	driver.release_all()
	var shutdown := await Shutdown.shutdown(self, scene)
	if success and shutdown.released:
		print("PASS: BL-052 preserva o combate, a pausa e os saques com o salvamento periódico.")
	quit(0 if success and shutdown.released else 1)

func _visit_floors(game: Node, scene: Node) -> bool:
	game.region = "stone"
	game.quest_index = State.Content.QUESTS.size()
	game.set_flag("home")
	if not game.prepare_abyss_expedition().valid:
		return false
	for index in range(1, 13):
		game.region = "mine"
		game.flags["current_floor"] = index
		game.flags["endless_run"] = true
		if not game.prepare_dungeon_floor(index, true).valid:
			return false
	scene.set_region("mine", Vector2.ZERO, true, 1, true)
	return game.last_save_result.success

func _fight(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	_stock_fixture_tools(1 << 4)
	if not _visit_floors(game, scene):
		return driver.fail("O progresso com 12 pisos do Abismo não abriu.")
	if scene.enemies.is_empty():
		return driver.fail("O primeiro piso semeado precisa de um inimigo.")
	var enemy: Dictionary = scene.enemies[0]
	var lane := _find_lane(scene.world, enemy, scene.hero)
	if lane.is_empty():
		return driver.fail("O primeiro piso precisa de espaço de combate fora da área segura.")
	var direction: Vector2 = lane.direction
	scene.hero = lane.start
	enemy.pos = Vector2(lane.start) + direction * 38.0
	enemy.hp = 1.0
	enemy.cooldown = 100.0
	scene.enemies = [enemy]
	driver.steer(direction)
	await driver.advance(0.035)
	driver.release_all()
	var save_path: String = game.save_override
	var saved := FileAccess.get_sha256(save_path)
	scene.autosave = 60.0
	driver.step()
	if scene.sword_active or saved != FileAccess.get_sha256(save_path):
		return driver.fail("A ameaça ao alcance precisa adiar o automático mesmo antes de empunhar a espada.")
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	if not scene.sword_pending:
		return driver.fail("A entrada real deve armar o golpe antes do quadro medido.")
	var started := Time.get_ticks_usec()
	driver.step()
	var attack_frame_ms := (Time.get_ticks_usec() - started) / 1000.0
	var wrote_in_combat := saved != FileAccess.get_sha256(save_path)
	print("BL-052 quadro de golpe: %.2f ms, escreveu durante o golpe=%s" % [attack_frame_ms, wrote_in_combat])
	if wrote_in_combat or not scene.sword_pending or not scene.enemies.has(enemy):
		return driver.fail("O disparo periódico precisa aguardar o contato e preservar o golpe em curso.")
	await driver.tap_key(KEY_ESCAPE)
	var paused_timer: float = scene.attack_timer
	if not scene.ui.modal:
		return driver.fail("Escape precisa abrir a pausa durante o golpe armado.")
	await driver.advance(0.35)
	if scene.attack_timer != paused_timer or not scene.sword_pending or saved != FileAccess.get_sha256(save_path):
		return driver.fail("Pausar precisa conservar temporizador, golpe e arquivo.")
	await driver.tap_key(KEY_ESCAPE)
	var save_frame_ms := -1.0
	for _frame in range(36):
		var was_due: bool = scene.autosave >= 60.0
		started = Time.get_ticks_usec()
		driver.step()
		if was_due and scene.autosave == 0.0:
			save_frame_ms = (Time.get_ticks_usec() - started) / 1000.0
	var piles: Array[Dictionary] = game.visible_ground_rewards()
	if scene.ui.modal or scene.enemies.has(enemy) or piles.size() != 1:
		return driver.fail("Retomar precisa aplicar o golpe uma vez e deixar um único saque.")
	if save_frame_ms < 0.0 or saved == FileAccess.get_sha256(save_path) or not game.last_save_result.success:
		return driver.fail("O automático pendente precisa gravar quando o combate termina.")
	print("BL-052 quadro seguro: %.2f ms com gravação após o combate." % save_frame_ms)
	var receipt: String = piles[0].id
	if not game.load_game() or game.visible_ground_rewards().size() != 1 or not game.reward_receipts.has(receipt):
		return driver.fail("A reabertura precisa restaurar o saque único e o recibo.")
	return true

func _guardian_checkpoint(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	scene.set_region("mine", Vector2.ZERO, true, 4)
	var guardian: Dictionary = {}
	for enemy: Dictionary in scene.enemies:
		if enemy.kind == "guardian":
			guardian = enemy
			break
	if guardian.is_empty():
		return driver.fail("O piso 4 precisa de guardião.")
	var lane := _find_lane(scene.world, guardian, guardian.pos)
	if lane.is_empty():
		return driver.fail("Área de golpe do guardião ausente.")
	var direction: Vector2 = lane.direction
	scene.hero = lane.start
	game.player_pos = scene.hero
	guardian.pos = scene.hero + direction * 38.0
	guardian.hp = 1.0
	guardian.cooldown = 100.0
	scene.enemies = [guardian]
	var save: String = game.save_override
	var before := FileAccess.get_sha256(save)
	scene.autosave = 0.0
	driver.steer(direction)
	driver.step()
	driver.release_all()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_SPACE)
	var found := false
	var unchanged := false
	for frame in range(45):
		var start := Time.get_ticks_usec()
		driver.step()
		if not found and game.flag("boss4"):
			found = true
			unchanged = before == FileAccess.get_sha256(save)
			print("BL-052 quadro de vitória: %.2f ms, escreveu durante o contato=%s." % [
				(Time.get_ticks_usec() - start) / 1000.0, not unchanged])
	if not found or not unchanged:
		return driver.fail("A derrota do guardião precisa concluir o golpe antes de gravar.")
	var receipt: String = "combat:" + game.current_dungeon_namespace() + ":" + str(guardian.id)
	if before == FileAccess.get_sha256(save) or not game.load_game() or not game.flag("boss4") \
			or not game.reward_receipts.has(receipt):
		return driver.fail("O checkpoint do guardião precisa preservar a vitória e o recibo após o gesto.")
	return true

func _hazard_and_travel(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	scene.set_region("mine", Vector2.ZERO, true, 9)
	var hazard: Dictionary = scene.world.aurora_hazard
	if hazard.is_empty():
		return driver.fail("O piso 9 precisa de uma área de risco.")
	scene.enemies.clear()
	scene.hero = hazard.position
	scene.autosave = scene.AUTOSAVE_INTERVAL
	var save: String = game.save_override
	var before := FileAccess.get_sha256(save)
	driver.step()
	if not is_finite(hazard.started) or before != FileAccess.get_sha256(save):
		return driver.fail("O aviso da armadilha precisa adiar o salvamento automático.")
	scene.set_region("stone", Vector2(1184, 312), true)
	driver.step()
	if before != FileAccess.get_sha256(save + ".bak") or before == FileAccess.get_sha256(save):
		return driver.fail("O checkpoint de saída precisa preservar o save anterior e consumir o automático vencido.")
	return true

func _find_lane(world: Node, enemy: Dictionary, origin: Vector2) -> Dictionary:
	for y in range(-96, 113, 16):
		for x in range(-96, 113, 16):
			var start := origin + Vector2(x, y)
			if not world.walkable(start) or not world.enemy_can_engage(enemy, start):
				continue
			for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
				var target := start + direction * 44.0
				if world.walkable(target) and world.has_line_of_sight(start, target):
					return {"start":start, "direction":direction}
	return {}
