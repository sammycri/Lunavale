extends SceneTree
## Release combat, with controlled positions on walkable ground in the actual mine.

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Story := preload("res://scripts/content.gd")
const Archive := "res://docs/evidence/e7_comparativo_20_dias/lunavale/partida-validada.zip"
const DaySix := "2c89549b2d27203207f3f39162b4149e823c654c50a61d1b65d0d17c8cfe693a"
const Introduction := {"seam_digger": 2, "shard_spitter": 5, "slate_warden": 9}
const Cardinal := [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

var scene: Node
var game: Node
var driver: Driver
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var profile := OS.get_environment("LUNAVALE_AURORA_ROSTER_PROFILE").replace("\\", "/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(profile + "/"):
		push_error("Use um perfil de dados isolado para a rodada da Aurora.")
		quit(2)
		return
	scene = load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://aurora_elenco"
	if not _install_morning():
		scene.free()
		quit(2)
		return
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	driver = Driver.new(scene)
	var ok: bool = await driver.activate_button("Continuar") and game.day == 6
	if ok:
		ok = _rosters()
	if ok:
		for species: String in Introduction:
			for frequency: int in [30, 60, 144]:
				_encounter(species, frequency, false)
				_encounter(species, frequency, true)
		_cover()
		_digger_at_wall()
		await _released_shot()
		await _recovery_opening("seam_digger")
		await _recovery_opening("slate_warden")
		await _shield_and_rewards()
		_abyss_roster()
	if not ok:
		failures.append("A campanha precisa carregar a manhã de origem e apresentar as três espécies.")
	driver.release_all()
	failures.append_array(driver.failures)
	for failure: String in failures:
		push_error(failure)
	var teardown := await Shutdown.shutdown(self, scene)
	print("%s: %d verificações do elenco da Aurora; %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() and teardown.released else 1)

func _install_morning() -> bool:
	var zip := ZIPReader.new()
	var save: String = scene.save_directory.path_join("state.json")
	if FileAccess.file_exists(save) or zip.open(Archive) != OK or DirAccess.make_dir_recursive_absolute(scene.save_directory) != OK:
		push_error("Use a manhã arquivada e um perfil vazio.")
		return false
	var file := FileAccess.open(save, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(zip.read_file("manha-06.save"))
	file.close()
	zip.close()
	return FileAccess.get_sha256(save) == DaySix

func _rosters() -> bool:
	var first_seen := {}
	for floor_number in range(1, 13):
		scene.set_region("mine", Vector2.ZERO, false, floor_number, false)
		var variants := PackedStringArray()
		var source: Dictionary = scene.world.dungeon_view.roster
		for foe: Dictionary in scene.enemies:
			var species: String = foe.get("aurora_species", "")
			if species.is_empty():
				continue
			_check(Introduction.has(species) and not variants.has(species), "Cada projeção da Aurora é única no piso %d." % floor_number)
			variants.append(species)
			if not first_seen.has(species):
				first_seen[species] = floor_number
			_check(source.has(foe.id) and source[foe.id].kind == foe.kind and source[foe.id].initial_hp == foe.hp,
				"O piso preserva a identidade, o tipo-base e a vida de " + species)
		if floor_number == 1 or floor_number % 4 == 0:
			_check(variants.is_empty(), "Entrada e arenas preservam o elenco: piso %d." % floor_number)
		if floor_number % 4 == 0:
			_check(scene.enemies.filter(func(e: Dictionary) -> bool: return e.kind == "guardian").size() == 1,
				"Um guardião no piso %d." % floor_number)
		print("ELENCO piso=%d especies=%s" % [floor_number, ",".join(variants)])
	return _check(first_seen == Introduction, "Primeira aparição no save anterior à expansão: " + str(first_seen))

func _foe(species: String) -> Dictionary:
	scene.set_region("mine", Vector2.ZERO, false, Introduction[species], false)
	for foe: Dictionary in scene.enemies:
		if foe.get("aurora_species", "") == species:
			# Isolate contacts and damage from the other residents of the floor.
			scene.enemies.assign([foe])
			foe.cooldown = 0.0
			scene.hurt_timer = 0.0
			game.hp = game.max_hp()
			return foe
	return {}

func _lane(foe: Dictionary, cover := false) -> Dictionary:
	var world: Node = scene.world
	for y in range(1, int(world.data.height) - 1):
		for x in range(1, int(world.data.width) - 1):
			var origin := Vector2(x * 32 + 16, y * 32 + 16)
			if not world.walkable(origin):
				continue
			for direction: Vector2 in Cardinal:
				var aim := origin + direction * 40
				if not world.has_line_of_sight(origin, aim):
					continue
				if cover:
					for distance in range(72, 145, 8):
						var behind := origin + direction * distance
						if world.walkable(behind) and not world.has_line_of_sight(origin, behind):
							return {"start":origin, "aim":aim, "safe":behind, "direction":direction}
				else:
					var side := aim + direction.orthogonal() * 62
					if world.has_line_of_sight(origin, aim + direction * 48) and world.has_line_of_sight(aim, side) \
							and world.enemy_can_engage(foe, side) and world.walkable(origin - direction * 26):
						return {"start":origin, "aim":aim, "safe":side, "direction":direction}
	return {}

func _encounter(species: String, hz: int, evade: bool) -> void:
	var foe := _foe(species)
	if not _check(not foe.is_empty(), species + " precisa estar vivo ao entrar no piso."):
		return
	var lane := _lane(foe)
	if not _check(not lane.is_empty(), "Faixa transitável para a prova de " + species):
		return
	var dt := 1.0 / float(hz)
	foe.pos = lane.start
	foe.motion_facing = lane.direction
	scene.hero = lane.aim if species != "slate_warden" else lane.start + lane.direction * 30
	scene.update_enemies(dt)
	var action: Dictionary = foe.get("aurora_attack", {})
	if not _check(action.get("phase") == "windup", species + " deve anunciar antes de ferir ou mover."):
		return
	var origin: Vector2 = foe.pos
	var heading: Vector2 = action.heading
	var hp: float = game.hp
	_check(is_equal_approx(hp, game.max_hp()), species + " preserva a vida durante o aviso.")
	var saw_attack := false
	var recovered := false
	var projectile_moved := false
	var last_shard := Vector2.INF
	var contacts := 0
	for frame in range(3 * hz):
		var phase: String = action.phase
		if evade and phase == "windup":
			# Walk at the player's normal pace and use the mine's body collision.
			scene.hero = scene.world.move_actor(scene.hero, Vector2(scene.hero).direction_to(lane.safe) * minf(98.0 * dt, Vector2(scene.hero).distance_to(lane.safe)))
		scene.hurt_timer = 0.0 # Expose duplicate contacts even inside the normal invulnerability window.
		scene.update_enemies(dt)
		if game.hp < hp:
			contacts += 1
			_check(phase in ["windup", "attack", "recover"], "O contato tem uma ação de origem.")
		hp = game.hp
		saw_attack = saw_attack or action.phase == "attack"
		if species == "shard_spitter":
			for shot: Dictionary in scene.aurora_shards:
				var position: Vector2 = shot.position
				projectile_moved = projectile_moved or last_shard.is_finite() and position.distance_to(last_shard) > 0.1
				last_shard = position
		if action.phase == "recover":
			recovered = true
			if species != "shard_spitter" or scene.aurora_shards.is_empty():
				break
	var label := "%s/%d Hz/%s" % [species, hz, "esquiva" if evade else "contato"]
	_check(saw_attack and recovered and action.heading == heading, label + " mantém a mira e passa por ataque e recuperação.")
	_check(contacts == (0 if evade else 1), label + " contatos de dano: " + str(contacts))
	if species == "seam_digger":
		_check(Vector2(foe.pos).distance_to(origin) > 24 and scene.world.walkable(foe.pos), label + " avança sobre o rastro.")
	if species == "shard_spitter":
		_check(Vector2(foe.pos).distance_to(origin) < 1 and projectile_moved, label + " separa o projétil do corpo.")
	print("DUELO %s contatos=%d vida=%.1f" % [label, contacts, game.hp])

func _cover() -> void:
	var foe := _foe("shard_spitter")
	var lane := _lane(foe, true)
	if not _check(not lane.is_empty(), "O piso do atirador oferece uma cobertura com chão dos dois lados."):
		return
	foe.pos = lane.start
	scene.hero = lane.aim
	scene.update_enemies(1.0 / 60)
	if not _check(foe.get("aurora_attack", {}).get("phase") == "windup", "O atirador avista o jogador antes da cobertura."):
		return
	var hp: float = game.hp
	scene.hero = lane.safe
	var fired := false
	for frame in range(130):
		scene.update_enemies(1.0 / 60)
		for shot: Dictionary in scene.aurora_shards:
			fired = true
			_check(scene.world.has_line_of_sight(lane.start, shot.position), "O estilhaço permanece antes do obstáculo.")
		if fired and scene.aurora_shards.is_empty():
			break
	_check(fired and scene.aurora_shards.is_empty() and game.hp == hp, "A cobertura real intercepta o tiro e conserva a vida.")

func _released_shot() -> void:
	var foe := _foe("shard_spitter")
	var lane := _lane(foe)
	if not _check(not lane.is_empty(), "Há uma faixa longa para observar o tiro após o abate."):
		return
	var direction: Vector2 = lane.direction
	foe.pos = lane.start
	foe.hp = game.damage() # Injured fixture; the kill, reward and projectile use the live combat path.
	scene.hero = foe.pos + direction * 80
	await driver.tap_key(KEY_5)
	for frame in range(100):
		scene.update_enemies(1.0 / 60)
		if not scene.aurora_shards.is_empty():
			break
	if not _check(scene.aurora_shards.size() == 1, "O atirador solta um único projétil."):
		return
	scene.hero = foe.pos - direction * 26
	scene.facing = direction
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.16)
	var receipt := "combat:" + str(game.current_dungeon_namespace()) + ":" + str(foe.id)
	if not _check(not scene.enemies.has(foe) and game.reward_receipts.has(receipt) and scene.aurora_shards.size() == 1,
			"A espada abate o atirador enquanto o estilhaço ainda viaja."):
		return
	var hp: float = game.hp
	scene.hero = lane.start + direction * 76
	await driver.advance(0.56)
	_check(game.hp < hp and scene.aurora_shards.is_empty(), "O projétil já lançado causa dano após o abate do atirador.")

func _digger_at_wall() -> void:
	var foe := _foe("seam_digger")
	var lane := _lane(foe, true)
	if not _check(not lane.is_empty(), "O escavador tem um trecho de chão bloqueado à frente."):
		return
	foe.pos = lane.start
	scene.hero = lane.aim
	scene.update_enemies(1.0 / 60)
	var action: Dictionary = foe.get("aurora_attack", {})
	if not _check(action.has("end") and Vector2(action.from).distance_to(action.end) < float(action.profile.travel) - 1.0,
			"A parede encurta o traçado em relação a uma investida livre."):
		return
	var hp: float = game.hp
	scene.hero = lane.safe
	for frame in range(100):
		scene.update_enemies(1.0 / 60)
		if not _check(scene.world.walkable(foe.pos) and scene.world.has_line_of_sight(lane.start, foe.pos),
			"O corpo do escavador para antes da obstrução da mina."):
			return
		if action.phase == "recover":
			break
	_check(action.phase == "recover" and game.hp == hp and Vector2(foe.pos).distance_to(action.end) <= 5.0,
		"O escavador termina no limite marcado e não atinge quem está atrás da cobertura.")

func _recovery_opening(species: String) -> void:
	var foe := _foe(species)
	var lane := _lane(foe)
	if not _check(not lane.is_empty(), "Há espaço para contra-atacar " + species):
		return
	var direction: Vector2 = lane.direction
	foe.pos = lane.start
	foe.motion_facing = direction
	scene.hero = foe.pos + direction * 30
	await driver.tap_key(KEY_5)
	scene.update_enemies(1.0 / 60)
	var action: Dictionary = foe.get("aurora_attack", {})
	if not _check(action.get("phase") == "windup", species + " deve preparar seu golpe."):
		return
	scene.hero = lane.safe
	for frame in range(120):
		scene.update_enemies(1.0 / 60)
		if action.phase == "recover":
			break
	if not _check(action.phase == "recover", species + " oferece a abertura após errar."):
		return
	var front: Vector2 = foe.pos + direction * 26
	if not scene.world.walkable(front) and species == "seam_digger":
		direction = -direction
		front = foe.pos + direction * 26
	if not _check(scene.world.has_line_of_sight(front, foe.pos), "Há chão para o contra-ataque."):
		return
	scene.hero = front
	var before: float = foe.hp
	await _sword(-direction)
	_check(foe.hp < before, species + " recebe o golpe durante a recuperação.")
	print("CONTRA especie=%s vida_antes=%.1f vida_depois=%.1f" % [species, before, foe.hp])

func _shield_and_rewards() -> void:
	var foe := _foe("slate_warden")
	var lane := _lane(foe)
	if not _check(not lane.is_empty(), "Há um flanco transitável para a sentinela."):
		return
	foe.pos = lane.start
	foe.motion_facing = lane.direction
	scene.hero = foe.pos + lane.direction * 26
	scene.update_enemies(1.0 / 60)
	if not _check(foe.get("aurora_attack", {}).get("phase") == "windup", "A sentinela firma o escudo na direção do jogador."):
		return
	await driver.tap_key(KEY_5)
	var initial: float = foe.hp
	await _sword(-Vector2(lane.direction))
	var shield_feedback: bool = scene.particles.any(func(p: Dictionary) -> bool: return p.get("text") == "Bloqueio")
	_check(foe.hp == initial and shield_feedback, "A espada acerta o escudo, exibe Bloqueio e conserva a vida da sentinela.")
	var flank: Vector2 = lane.direction.orthogonal()
	scene.hero = foe.pos + flank * 26
	if not _check(scene.world.has_line_of_sight(scene.hero, foe.pos), "O flanco da sentinela oferece contato da espada."):
		return
	await _sword(-flank)
	_check(foe.hp > 0 and foe.hp < initial, "Uma espadada pela lateral reduz a vida da sentinela.")
	var samples: Array = []
	while scene.enemies.has(foe) and samples.size() < 8:
		var heading: Vector2 = foe.get("aurora_attack", {}).get("heading", foe.get("motion_facing", lane.direction))
		scene.hero = foe.pos - heading * 26
		samples.append(foe.hp)
		await _sword(heading)
	var receipt := "combat:" + str(game.current_dungeon_namespace()) + ":" + str(foe.id)
	if not _check(not scene.enemies.has(foe) and game.removed.has(foe.id) and game.reward_receipts.has(receipt),
			"O abate pela espada cria um único recibo e remove o ID original."):
		return
	_check(game.pending_rewards.has(receipt) and game.ground_reward_locations.has(receipt), "A recompensa fica no chão.")
	scene.set_region("mine", Vector2.ZERO, true, Introduction.slate_warden, false)
	var roster_before := _identities()
	game.new_game()
	scene.continue_game()
	_check(scene.world.floor_index == Introduction.slate_warden and _identities() == roster_before and not game.removed.is_empty(),
		"Continuar preserva o piso, as espécies dos sobreviventes e o abate.")
	_check(game.reward_receipts.has(receipt) and game.ground_reward_locations.has(receipt), "O drop permanece após recarga.")

func _abyss_roster() -> void:
	scene.set_region("stone", Vector2(1184, 312), false)
	game.quest_index = Story.QUESTS.size()
	game.set_flag("home")
	if not _check(game.prepare_abyss_expedition().get("valid", false), "A expedição V3 abre no perfil de controle."):
		return
	var abyss_species := {}
	for floor_number in range(1, 25):
		scene.set_region("mine", Vector2.ZERO, false, floor_number, true)
		_check(scene.world.is_abyss_expedition() and scene.enemies.all(func(foe: Dictionary) -> bool: return not foe.has("aurora_species")),
			"O Abismo mantém seu próprio elenco no piso %d." % floor_number)
		for foe: Dictionary in scene.enemies:
			if foe.has("abyss_species"):
				abyss_species[foe.abyss_species] = true
	_check(abyss_species.size() == 2 and abyss_species.has("quartz_borer") and abyss_species.has("spore_moth"),
		"Os dois especialistas do Abismo continuam disponíveis nos pisos procedurais.")

func _sword(heading: Vector2) -> void:
	scene.facing = heading
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.46)

func _identities() -> Dictionary:
	var result := {}
	for foe: Dictionary in scene.enemies:
		result[foe.id] = foe.get("aurora_species", foe.kind)
	return result

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failures.append(message)
	return condition
