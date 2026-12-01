extends SceneTree
## Exercita calendário, estado E4 e os limites de recuperação em arquivos isolados.
const State := preload("res://scripts/game_state.gd")
const NEXT_YEAR := 57
const LAST_DAY := 61

var game: Node
var directory: String
var checks := 0
var failures := 0
var notices: Array[String] = []
var save_milliseconds: Array[float] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E5_RESILIENCE_APPDATA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/"):
		push_error("Use uma pasta temporária isolada para os testes de resistência.")
		quit(2)
		return
	directory = "user://e5_resilience_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(2)
		return
	var started := Time.get_ticks_msec()
	_open_slot("longa")
	_long_journey()
	_open_slot("recuperacao")
	_interrupted_writes()
	_open_slot("backup")
	_interrupted_backup_rotation()
	game.free()
	save_milliseconds.sort()
	var maximum := 0.0 if save_milliseconds.is_empty() else save_milliseconds.back() as float
	var elapsed := (Time.get_ticks_msec() - started) / 1000.0
	print("%s: %d verificações BL-052, %d falhas, %.2fs de execução, %d gravações observadas de fim de dia, maior tempo %.2fms." % [
		"PASS" if failures == 0 else "FAIL", checks, failures, elapsed, save_milliseconds.size(), maximum,
	])
	quit(0 if failures == 0 else 1)

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _open_slot(name: String) -> void:
	if game != null:
		game.free()
	game = State.new()
	game.save_override = directory.path_join(name + ".json")
	game.new_game()
	notices.clear()
	game.notice.connect(func(message: String) -> void: notices.append(message))

func _snapshot() -> String:
	return JSON.stringify(game.pack(), "", true, true)

func _same_snapshot(before: String, after: String) -> bool:
	var expected: Dictionary = JSON.parse_string(before)
	var actual: Dictionary = JSON.parse_string(after)
	if expected == actual:
		return true
	for key: String in expected:
		if expected[key] != actual.get(key):
			print("Campo alterado ao reabrir: ", key)
	return false

func _checkpoint_and_reload(label: String) -> bool:
	var before := _snapshot()
	if not _check(game.checkpoint("e5_resilience").success, "Falha de gravação em " + label):
		return false
	var reopened := State.new()
	reopened.save_override = game.save_override
	var ok := _check(reopened.load_game(), "Falha de reabertura em " + label)
	if ok:
		ok = _check(_same_snapshot(before, JSON.stringify(reopened.pack(), "", true, true)), "Estado mudou após reabrir em " + label)
	game.free()
	game = reopened
	return ok

func _fill_and_decorate() -> bool:
	game.money = 4000
	for item: String in State.Content.ITEMS:
		if not game.add(item, 127):
			return _check(false, "Não foi possível preparar a pilha de " + item)
	if not _check(game.inventory.size() == State.Content.ITEMS.size(), "A mochila contém todos os tipos cadastrados."):
		return false
	var wood := int(game.count("wood"))
	if not _check(game.add("wood", game.MAX_COUNT - wood) and not game.add("wood", 1)
			and game.transfer_storage("farm_house", "wood", 1, true)
			and game.transfer_storage("farm_house", "wood", 1, false)
			and game.count("wood") == game.MAX_COUNT, "A pilha no limite mantém a quantidade na tentativa recusada e nas transferências."):
		return false
	if not _check(game.transfer_storage("farm_house", "stone", 40, true)
			and game.upgrade_house() and game.upgrade_gear("pickaxe") and game.upgrade_gear("sword")
			and game.craft("wood_bench", 2) and game.craft("sprinkler_cross"), "Transferência, reformas, equipamentos e fabricação compõem o mesmo progresso."):
		return false
	game.region = "farm_house"
	if not _check(game.place_house_item("west_wall", "wood_bench").success
			and game.place_house_item("east_room", "copper_lamp").success, "A casa recebe duas peças, inclusive no módulo expandido."):
		return false
	game.region = "amelia_archive"
	if not _check(game.archive_exhibit("memory").success and not game.archive_exhibit("memory").success, "A exposição de memória entrega uma recompensa única."):
		return false
	game.region = "farm"
	var field := Vector2i(24, 20)
	var field_ready: bool = game.farm_action_result(field, State.ToolRules.HOE).success
	if not _check(field_ready and game.apply_farm_supply(field, "compost").success
			and game.apply_farm_supply(field + Vector2i.RIGHT, "sprinkler_cross").success
			and game.farm_action_result(field, State.ToolRules.SEEDS, "seed").success, "Composto, aspersor e semeadura usam células vizinhas."):
		return false
	var slots: Array = game.inventory_positions()
	var craft_index: int = slots.find("copper_fitting")
	return _check(craft_index >= 0 and game.move_inventory_stack(craft_index, 1)
		and game.shortcut_ids()[1] == "copper_fitting" and game.buy_chicken_result().success,
		"O atalho segue a escolha do jogador e a galinha fica na fazenda.")

func _create_expedition() -> Dictionary:
	game.region = "stone"
	game.quest_index = State.Content.QUESTS.size()
	game.set_flag("home")
	if not _check(game.prepare_abyss_expedition().valid, "A expedição parte do estado de epílogo."):
		return {}
	var floors := {}
	for index in range(1, 13):
		game.region = "mine"
		game.flags["current_floor"] = index
		game.flags["endless_run"] = true
		var floor: Dictionary = game.prepare_dungeon_floor(index, true)
		if not _check(floor.valid, "Não foi possível preparar o piso %d do Abismo." % index):
			return {}
		floors[floor.namespace] = floor.view.digest
	game.region = "farm"
	game.flags["current_floor"] = 1
	game.flags["endless_run"] = false
	return floors

func _long_journey() -> void:
	if not _fill_and_decorate():
		return
	var floors := _create_expedition()
	if floors.is_empty():
		return
	var departure: Dictionary = game.abyss_expedition().duplicate(true)
	var seasons: Array[String] = [game.season_name()]
	var end_of_day_piles := [2, 4, 6, 8, 10]
	if not _checkpoint_and_reload("primeiro dia"):
		return
	for next_day in range(2, LAST_DAY + 1):
		for _tick in range(780):
			game.tick(1.0)
		if next_day <= 6 and not _check(game.feed_chicken_result(true).success
				and game.care_for_chicken().success, "Alimentação e carinho no dia %d." % game.day):
			return
		var started := Time.get_ticks_usec()
		game.sleep_day()
		save_milliseconds.append((Time.get_ticks_usec() - started) / 1000.0)
		if not _check(game.day == next_day and game.last_save_result.success,
				"O fim do dia %d avançou o calendário e gravou o progresso." % (next_day - 1)):
			return
		if next_day <= 6 and not _check(game.eggs_in_nest() == end_of_day_piles[next_day - 2], "O ninho recebe dois ovos por alimentação."):
			return
		if game.season_name() != seasons.back():
			seasons.append(game.season_name())
		if next_day in [15, 29, 43, NEXT_YEAR, LAST_DAY] and not _checkpoint_and_reload("dia %d" % next_day):
			return
	if not _check(seasons == ["Primavera", "Verão", "Outono", "Inverno", "Primavera"]
			and game.day > NEXT_YEAR and is_equal_approx(game.play_seconds, 46800.0),
			"A jornada cruza as quatro estações, retorna à primavera e preserva 13 horas simuladas."):
		return
	_check(game.inventory.size() == State.Content.ITEMS.size() and game.count("wood") == game.MAX_COUNT - 21
		and game.storage.farm_house.stone == 40 and game.shortcut_ids()[1] == "copper_fitting"
		and game.home_decor.farm_house.west_wall == "wood_bench" and game.home_decor.farm_house.east_room == "copper_lamp"
		and game.archive_exhibit_status("memory").reason_code == "exhibited" and game.gear_tier("pickaxe") == 1
		and game.gear_tier("sword") == 1 and game.count("seed") == 165 and game.eggs_in_nest() == 10
		and game.plots["24,20"].fertilized and game.farm_sprinklers["25,20"] == "sprinkler_cross",
		"Pilhas, armazenamento, equipamentos, atalho, cultivo, decoração, recibo e ninho mantêm os valores esperados.")
	_check(_same_snapshot(JSON.stringify(departure), JSON.stringify(game.abyss_expedition())),
		"A mesma expedição continua ativa após a virada do ano.")
	for index in range(1, 13):
		game.region = "mine"
		game.flags["current_floor"] = index
		game.flags["endless_run"] = true
		var floor: Dictionary = game.prepare_dungeon_floor(index, true)
		_check(floor.valid and floors.get(floor.namespace) == floor.view.digest, "O piso %d conserva identidade e layout." % index)

func _write_text(path: String, value: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(value)
	file.close()
	return FileAccess.get_file_as_string(path) == value

func _interrupted_writes() -> void:
	var path: String = game.save_override
	if not _check(_fill_and_decorate() and game.save_game(), "O primeiro progresso foi persistido."):
		return
	var first := _snapshot()
	game.money += 29
	if not _check(game.save_game() and FileAccess.get_file_as_string(path + ".bak") == first, "A segunda gravação preserva a primeira na cópia de segurança."):
		return
	var second := _snapshot()
	if not _check(_write_text(path + ".tmp", '{"version":5,"day":') and game.load_game()
		and game.last_load_result.reason_code == "loaded" and _same_snapshot(second, _snapshot()),
			"Após escrita temporária incompleta, a abertura usa a versão principal confirmada."):
		return
	var malformed := game.pack().duplicate(true) as Dictionary
	malformed.farm_sprinklers["24,20"] = "sprinkler_cross"
	if not _check(_write_text(path, JSON.stringify(malformed)) and game.load_game()
			and game.last_load_result.reason_code == "backup_recovered" and _same_snapshot(first, _snapshot())
			and not notices.is_empty() and notices.back() == game.last_load_result.message,
			"A recuperação avisa que abriu o backup quando o progresso novo possui um aspersor sobre cultivo."):
		return
	if not _check(DirAccess.remove_absolute(path + ".tmp") == OK and DirAccess.make_dir_absolute(path + ".tmp") == OK,
			"O teste obstrui a abertura do temporário no próprio diretório isolado."):
		return
	var malformed_hash := FileAccess.get_sha256(path)
	var first_hash := FileAccess.get_sha256(path + ".bak")
	game.money += 71
	var next := _snapshot()
	var result: Dictionary = game.checkpoint("e5_interrupted_write")
	if not _check(not result.success and notices.back() == result.message and _snapshot() == next
			and FileAccess.get_sha256(path) == malformed_hash and FileAccess.get_sha256(path + ".bak") == first_hash,
			"A falha informa o erro e preserva a sessão, o principal e a última cópia válida byte a byte."):
		return
	if not _check(DirAccess.remove_absolute(path + ".tmp") == OK and game.save_game()
			and FileAccess.get_sha256(path + ".bak") == first_hash, "A repetição salva e preserva o backup válido enquanto substitui o principal inválido."):
		return
	if not _check(game.load_game() and game.last_load_result.reason_code == "loaded" and _same_snapshot(next, _snapshot()),
			"O progresso salvo após a repetição abre no principal sem alterar itens ou flags."):
		return
	var moved_primary := path + ".confirmed"
	if not _check(DirAccess.rename_absolute(path, moved_primary) == OK and DirAccess.make_dir_absolute(path) == OK
			and _write_text(path.path_join("obstrucao"), "fixture"), "O teste reserva um destino incompatível com a publicação final."):
		return
	game.money += 13
	result = game.checkpoint("e5_publish_failure")
	if not _check(not result.success and notices.back().contains("Falha ao concluir salvamento")
			and FileAccess.get_sha256(path + ".bak") == first_hash
			and FileAccess.get_file_as_string(path + ".tmp") == _snapshot(),
			"A falha na publicação sinaliza o erro e conserva o backup e o temporário integro."):
		return
	_check(game.load_game() and game.last_load_result.reason_code == "backup_recovered" and _same_snapshot(first, _snapshot()),
		"A reabertura após falha na publicação recupera a versão confirmada do backup.")

func _interrupted_backup_rotation() -> void:
	var path: String = game.save_override
	if not _check(game.save_game(), "A primeira confirmação prepara a cópia anterior."):
		return
	game.money += 11
	if not _check(game.save_game(), "A segunda confirmação prepara o principal."):
		return
	var primary_hash := FileAccess.get_sha256(path)
	var backup_hash := FileAccess.get_sha256(path + ".bak")
	var stage := path + ".bak.tmp"
	if not _check(DirAccess.make_dir_absolute(stage) == OK and _write_text(stage.path_join("obstrucao"), "fixture"),
			"O estágio da rotação recebe uma obstrução isolada."):
		return
	game.money += 13
	var result: Dictionary = game.checkpoint("e5_interrupted_backup")
	if not _check(not result.success and notices.back().contains("cópia de segurança")
			and FileAccess.get_sha256(path) == primary_hash and FileAccess.get_sha256(path + ".bak") == backup_hash,
			"Falha antes da publicação do backup precisa conservar as duas versões confirmadas e avisar o jogador."):
		return
	if not _check(DirAccess.remove_absolute(stage.path_join("obstrucao")) == OK
			and DirAccess.remove_absolute(stage) == OK and game.save_game(), "A rotação funciona após liberar o estágio."):
		return
	_check(FileAccess.get_sha256(path + ".bak") == primary_hash
		and FileAccess.get_sha256(path) != primary_hash and not FileAccess.file_exists(stage),
		"A rotação confirmada move somente a versão anterior ao novo backup.")
