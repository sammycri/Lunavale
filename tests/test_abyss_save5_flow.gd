extends SceneTree
## Exercita o contrato entre Game, gerador, arquivo Save5 e recompensas.
## A navegação e o gesto das ferramentas são exercitados na prévia separada.

const GameState := preload("res://scripts/game_state.gd")
const Content := preload("res://scripts/content.gd")
const AbyssGenerator := preload("res://scripts/generation/dungeon_generator_v3.gd")

var checks := 0
var failures: Array[String] = []
var game: Node
var directory := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	directory = "user://abyss_save5_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("Não foi possível criar a pasta isolada do teste.")
		quit(1)
		return
	game = GameState.new()
	if _check(game.has_method("prepare_abyss_expedition") and game.has_method("restart_abyss_expedition")
		and game.has_method("abyss_expedition"), "Game expõe preparação, retomada e reinício do Abismo."):
		_legacy_save()
		_persistent_run()
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações de Save5 e expedição do Abismo, %d falhas." %
		["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	game.free()
	quit(0 if failures.is_empty() else 1)

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failures.append(message)
	return condition

func _fresh(slot: String) -> void:
	game.save_override = directory.path_join(slot + ".json")
	game.new_game()
	_surface()

func _surface() -> void:
	game.region = "stone"
	game.player_pos = Vector2(1184, 312)
	game.flags["current_floor"] = 1
	game.flags["endless_run"] = false
	game.action_rest = 0.0

func _epilogue() -> void:
	game.quest_index = Content.QUESTS.size()
	game.set_flag("home")

func _floor(index: int, endless: bool = true) -> Dictionary:
	game.region = "mine"
	game.flags["current_floor"] = index
	game.flags["endless_run"] = endless
	return game.prepare_dungeon_floor(index, endless)

func _reload() -> bool:
	if not _check(game.save_game(), "O estado é gravável como Save5."):
		return false
	var signature := FileAccess.get_sha256(game.save_override)
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(raw is Dictionary and int(raw.get("version", 0)) == 5,
			"O arquivo em disco mantém a versão 5."):
		return false
	game.new_game()
	return _check(game.load_game() and game.last_load_result.reason_code == "loaded"
		and FileAccess.get_sha256(game.save_override) == signature,
		"Carregar lê o arquivo primário e preserva seus bytes.")

func _same_snapshot(left: Dictionary, right: Dictionary) -> bool:
	return JSON.parse_string(JSON.stringify(left)) == JSON.parse_string(JSON.stringify(right))

func _legacy_save() -> void:
	_fresh("legado")
	_epilogue()
	var old := _floor(1)
	if not _check(old.valid and str(old.namespace).begins_with("g1:"), "O fixture reproduz o Abismo V1 legado."):
		return
	var ore: Dictionary = _first_ore(old.view.resources, 2)
	if not _check(not ore.is_empty(), "O piso V1 possui minério com HP parcial observável."):
		return
	var hit: Dictionary = game.resource_action_result(ore, 1, 0.0)
	if not _check(hit.success and not hit.depleted, "O legado registra dano no minério real.") or not _reload():
		return
	var reopened := _floor(1)
	if not _check(reopened.valid and reopened.namespace == old.namespace and reopened.view.digest == old.view.digest
			and game.get_resource_hp(ore.id, ore.hp) == ore.hp - 1,
			"Reabrir o Save5 legado conserva versão, layout, ID e HP."):
		return
	_surface()
	game.prepare_abyss_expedition()
	var legacy_return := _floor(1)
	_check(legacy_return.valid and legacy_return.namespace == old.namespace
		and game.get_resource_hp(ore.id, ore.hp) == ore.hp - 1,
		"A primeira seleção nova respeita um piso legado já registrado no dia.")

func _persistent_run() -> void:
	_fresh("abismo")
	var old_story := _floor(1, false)
	_surface()
	if not _check(old_story.valid and str(old_story.namespace).begins_with("g1:")
		and not game.prepare_abyss_expedition().get("valid", false)
		and not game.restart_abyss_expedition().get("valid", false),
		"A Mina usa V1 e o Abismo segue bloqueado antes do epílogo."):
		return
	_epilogue()
	if not _check(game.prepare_abyss_expedition().get("valid", false), "O epílogo permite preparar a primeira expedição."):
		return
	var descriptor: Dictionary = game.abyss_expedition()
	if not _check(int(descriptor.get("generator_version", 0)) == 3 and int(descriptor.get("run_index", 0)) == 1,
			"A primeira expedição usa V3 e serial 1."):
		return
	var story := _floor(1, false)
	if not _check(story.valid and story.namespace == old_story.namespace and story.view.digest == old_story.view.digest,
			"Selecionar o Abismo conserva o piso da Mina da Aurora."):
		return
	var floor := _floor_with_loot()
	if floor.is_empty():
		return
	var index: int = floor.data.floor_index
	if not _refuse_foreign_layout(floor, index):
		return
	var ore: Dictionary = _first_ore(floor.view.resources, 2)
	var other: Dictionary = _first_ore(floor.view.resources, 1, ore.id)
	var chest: Dictionary = floor.view.resources.filter(func(resource: Dictionary) -> bool:
		return resource.kind == "chest")[0]
	var enemy: Dictionary = floor.view.enemies[0]
	var home_point: Vector2 = floor.view.spawn
	game.player_pos = home_point
	var hit: Dictionary = game.resource_action_result(ore, 1, 0.0)
	var broken: Dictionary = game.resource_action_result(other, other.hp, 0.0, home_point)
	var mineral_id := _drop_for_item(str(other.kind))
	var gold_before: int = game.money
	var opened: Dictionary = game.resource_action_result(chest, 1, 0.0, home_point)
	if not _check(hit.success and not hit.depleted and broken.success and broken.get("ground", false)
			and opened.success and opened.get("ground", false) and opened.rewards.items == chest.get("reward", {}).get("items")
			and opened.rewards.money == chest.get("reward", {}).get("money") and game.money == gold_before,
			"Golpe parcial, minério físico e conteúdo do baú seguem o piso gerado."):
		return
	var chest_receipt := "ground-resource:%s:%s" % [floor.namespace, chest.id]
	var combat_id := "combat:%s:%s" % [floor.namespace, enemy.id]
	var reward: Dictionary = {"source": "combat", "items": {"crystal": 1}, "money": 5, "removed_id": enemy.id}
	var defeated: Dictionary = game.grant_ground_reward(combat_id, reward, home_point)
	if not _check(not mineral_id.is_empty() and defeated.success and game.visible_ground_rewards().size() == 3
			and game.ground_reward_locations.has(chest_receipt)
			and not game.restart_abyss_expedition().get("valid", false),
			"O piso segura os três montes e impede reinício na própria dungeon."):
		return
	var next := _floor(index + 1)
	if not _check(next.valid and next.namespace != floor.namespace and game.visible_ground_rewards().is_empty()
			and not game.collect_ground_reward(mineral_id).success,
			"Pisos diferentes isolam montes e impedem coleta à distância."):
		return
	_surface()
	game.sleep_day()
	if not _check(game.last_save_result.success and game.day == 2 and _same_snapshot(game.abyss_expedition(), descriptor),
			"Dormir salva o dia civil seguinte e conserva a âncora da expedição.") or not _reload():
		return
	if not _check(game.prepare_abyss_expedition().get("valid", false) and game.abyss_entry_floor() == index + 1,
			"A superfície retoma o último piso da expedição salva."):
		return
	var receipts := {"mineral": mineral_id, "chest": chest_receipt, "combat": combat_id}
	if not _verify_restored_floors(floor, next, ore, chest, enemy, receipts):
		return
	var tomorrow_story := _floor(1, false)
	if not _check(tomorrow_story.valid and str(tomorrow_story.namespace).begins_with("g1:")
			and tomorrow_story.namespace != old_story.namespace and game.visible_ground_rewards().is_empty(),
			"A Aurora mantém a renovação diária e fica separada dos montes do Abismo."):
		return
	_surface()
	if not _restart_write_failure():
		return
	var renewed: Dictionary = game.restart_abyss_expedition()
	var next_run: Dictionary = game.abyss_expedition()
	if not _check(renewed.get("valid", false) and int(next_run.get("run_index", 0)) == 2
			and game.pending_rewards.has(combat_id) and not game.ground_reward_locations.has(combat_id)
			and not game.dungeon_state.instances.has(floor.namespace) and game.abyss_entry_floor() == 1,
			"Reinício explícito aposenta o piso e reserva o saque abandonado."):
		return
	var crystals: int = game.count("crystal")
	var coins: int = game.money
	if not _check(game.claim_pending_rewards().success and game.count("crystal") == crystals + 1
		and game.money == coins + 5 and not game.pending_rewards.has(combat_id),
		"O saque da expedição encerrada continua resgatável pela mochila."):
		return
	_same_day_restart(next_run)
	print("ABYSS_SAVE5 anchor=%s run=%s loot_floor=%d legacy=%s" % [descriptor.get("day"), next_run.get("run_index"), index, old_story.namespace])

func _refuse_foreign_layout(floor: Dictionary, index: int) -> bool:
	var before := JSON.stringify(game.dungeon_state)
	var foreign: Dictionary = floor.data.duplicate(true)
	foreign["biome"] = "rootvault" if foreign.biome != "rootvault" else "fault"
	var rejected: Dictionary = game.register_dungeon_floor(foreign, index, true)
	return _check(not rejected.valid and JSON.stringify(game.dungeon_state) == before
		and game.current_dungeon_namespace() == floor.namespace,
		"O registro público recusa um layout alheio e não instala deltas.")

func _restart_write_failure() -> bool:
	var original_path: String = game.save_override
	var before := JSON.stringify(game.pack())
	game.save_override = directory.path_join("pasta_ausente/state.json")
	var rejected: Dictionary = game.restart_abyss_expedition()
	game.save_override = original_path
	return _check(not rejected.valid and JSON.stringify(game.pack()) == before,
		"Uma falha de gravação no reinício preserva a expedição, seus montes e seus recibos.")

func _verify_restored_floors(floor: Dictionary, next: Dictionary, ore: Dictionary, chest: Dictionary, enemy: Dictionary, receipts: Dictionary) -> bool:
	var current := _floor(int(next.data.floor_index))
	if not _check(current.valid and current.namespace == next.namespace and current.view.digest == next.view.digest,
			"Salvar, dormir e retomar conserva também o segundo piso."):
		return false
	current = _floor(int(floor.data.floor_index))
	if not _check(current.valid and current.namespace == floor.namespace and current.view.digest == floor.view.digest
			and game.get_resource_hp(ore.id, ore.hp) == ore.hp - 1
			and current.view.roster[chest.id].removed and current.view.roster[enemy.id].removed
			and game.ground_reward_locations.has(receipts.mineral) and game.ground_reward_locations.has(receipts.combat)
			and game.ground_reward_locations.has(receipts.chest) and game.visible_ground_rewards().size() == 3,
			"A recarga preserva HP parcial, baú aberto, inimigo derrotado e montes na origem."):
		return false
	var mineral_id: String = receipts.mineral
	var mineral: String = game.pending_rewards[mineral_id].items.keys()[0]
	var previous: int = game.count(mineral)
	var amount: int = game.pending_rewards[mineral_id].items[mineral]
	game.player_pos = floor.view.spawn + Vector2(100, 0)
	if not _check(not game.collect_ground_reward(mineral_id).success and game.count(mineral) == previous,
			"O monte exige proximidade mesmo quando o piso está correto."):
		return false
	game.player_pos = floor.view.spawn
	if not _check(game.collect_ground_reward(mineral_id).success and game.count(mineral) == previous + amount
			and not game.collect_ground_reward(mineral_id).success, "A coleta de minério paga uma vez."):
		return false
	var chest_gold: int = game.money
	var loot: Dictionary = game.collect_ground_reward(receipts.chest)
	if not _check(loot.success and loot.items == chest.reward.items and game.money == chest_gold + int(chest.reward.money)
			and not game.collect_ground_reward(receipts.chest).success and not game.resource_action_result(chest, 1, 0.0).success,
			"O conteúdo do baú mantém o prêmio gerado e paga uma vez após carregar."):
		return false
	return _check(game.quest_index == Content.QUESTS.size() and game.flag("home") and not game.flag("boss1")
		and not game.flag("boss2"), "A exploração preserva o desfecho e os marcos da Aurora.")

func _same_day_restart(previous_run: Dictionary) -> void:
	var before := _floor(1)
	if not _check(before.valid and not before.view.resources.is_empty(), "A expedição renovada possui recursos."):
		return
	var ore := _first_ore(before.view.resources)
	if not _check(not ore.is_empty(), "A renovação mantém minério disponível."):
		return
	var broken: Dictionary = game.resource_action_result(ore, ore.hp, 0.0, before.view.spawn)
	var old_receipt := _drop_for_item(ore.kind)
	if not _check(broken.success and broken.get("ground", false) and not old_receipt.is_empty(),
			"O minério da expedição renovada gera um recibo."):
		return
	_surface()
	if not _check(game.restart_abyss_expedition().get("valid", false), "Uma segunda renovação no mesmo dia é explícita."):
		return
	var descriptor: Dictionary = game.abyss_expedition()
	var after := _floor(1)
	if not _check(after.valid and before.namespace != after.namespace and before.view.digest != after.view.digest
			and int(descriptor.get("run_index", 0)) == int(previous_run.get("run_index", 0)) + 1,
			"Serial separa layout e identidade quando o calendário não mudou."):
		return
	ore = _first_ore(after.view.resources)
	if not _check(not ore.is_empty(), "O piso seguinte mantém minério disponível."):
		return
	broken = game.resource_action_result(ore, ore.hp, 0.0, after.view.spawn)
	if not _check(broken.success and broken.get("ground", false) and _drop_for_item(ore.kind) != old_receipt,
			"Uma quebra no mesmo ordinal não colide com o recibo anterior.") or not _reload():
		return
	var loaded := _floor(1)
	if _check(loaded.valid and loaded.namespace == after.namespace and _same_snapshot(game.abyss_expedition(), descriptor),
			"Save5 carrega o serial explícito e o layout da expedição mais recente."):
		_check_floor_limit()
		_refuse_changed_digest(loaded.namespace)

func _check_floor_limit() -> void:
	var terminal := _floor(AbyssGenerator.MAX_FLOOR)
	if not _check(terminal.valid and terminal.data.floor_index == AbyssGenerator.MAX_FLOOR,
			"A preparação aceita o último piso documentado da expedição."):
		return
	var before := JSON.stringify(game.dungeon_state)
	var overflow: Dictionary = game.prepare_dungeon_floor(AbyssGenerator.MAX_FLOOR + 1, true)
	_check(not overflow.valid and game.current_dungeon_namespace() == terminal.namespace
		and JSON.stringify(game.dungeon_state) == before,
		"O piso fora da faixa é recusado sem alterar a identidade ou o progresso.")

func _refuse_changed_digest(floor_id: String) -> void:
	var payload: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	payload.dungeon_state.instances[floor_id]["native_layout_digest"] = "0".repeat(64)
	var fixture := directory.path_join("digest_incorreto.json")
	var output := FileAccess.open(fixture, FileAccess.WRITE)
	if not _check(output != null, "O teste abre um arquivo separado para o contexto adulterado."):
		return
	output.store_string(JSON.stringify(payload))
	output.close()
	var checksum := FileAccess.get_sha256(fixture)
	var unchanged := JSON.stringify(game.pack())
	game.save_override = fixture
	_check(not game.load_game() and FileAccess.get_sha256(fixture) == checksum and JSON.stringify(game.pack()) == unchanged,
		"Um digest V3 incompatível é recusado sem migrar dados ou alterar o arquivo.")

func _first_ore(resources: Array, required_hp := 1, excluded_id := "") -> Dictionary:
	for entry: Dictionary in resources:
		if entry.kind != "chest" and int(entry.hp) >= required_hp and entry.id != excluded_id:
			return entry
	return {}

func _floor_with_loot() -> Dictionary:
	for index in range(1, 7):
		var floor := _floor(index)
		if not _check(floor.valid and str(floor.namespace).begins_with("g3:"), "O piso da expedição usa o layout V3."):
			return {}
		var part := _first_ore(floor.view.resources, 2)
		if not part.is_empty() and not _first_ore(floor.view.resources, 1, part.id).is_empty() and not floor.view.enemies.is_empty() \
			and floor.view.resources.any(func(resource: Dictionary) -> bool: return resource.kind == "chest"):
			return floor
	_check(false, "A amostra precisa oferecer um piso com baú, minérios e inimigo.")
	return {}

func _drop_for_item(item: String) -> String:
	for drop: Dictionary in game.visible_ground_rewards():
		if drop.items.has(item):
			return str(drop.id)
	return ""
