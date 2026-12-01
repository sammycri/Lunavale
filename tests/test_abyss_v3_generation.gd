extends SceneTree

const State := preload("res://scripts/generation/dungeon_exploration_state.gd")
const Codec := preload("res://scripts/generation/dungeon_layout_codec.gd")
const View := preload("res://scripts/generation/dungeon_floor_view.gd")
const Dispatch := preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Abyss := preload("res://scripts/generation/dungeon_generator_v3.gd")
const Content := preload("res://scripts/content.gd")
const STEP: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const SEEDS := 2048

var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var state_only := "--state-only" in OS.get_cmdline_user_args()
	if not state_only:
		_audit_layouts()
	_audit_expedition()
	for failure: String in failures:
		push_error(failure)
	if failures.is_empty() and state_only:
		print("PASS: envelopes, recompensas e transições de expedição V3.")
	elif failures.is_empty():
		print("PASS: %d sementes × %d pisos, topologia, saídas, recompensas, estado e reinício do Abismo V3." % [SEEDS, Abyss.MAX_FLOOR])
	quit(0 if failures.is_empty() else 1)

func _audit_layouts() -> void:
	var profiles := {}
	var samples := {}
	var shortest := 100000
	var longest := 0
	var shallow_occupants := 0
	var deep_occupants := 0
	for index in range(SEEDS):
		var seed := -3100045000411 + 104729 * index
		for level in range(1, Abyss.MAX_FLOOR + 1):
			var data := Abyss.generate(seed, level)
			if not Abyss.validate_floor(data):
				failures.append("Layout inválido V3 em s%d/f%d." % [seed, level])
				continue
			var routes := _audit_floor(data)
			if not routes.valid:
				failures.append("Trajetos ou objetos inválidos em s%d/f%d: %s." % [seed, level, routes.reason])
				continue
			shortest = mini(shortest, routes.descend_dist)
			longest = maxi(longest, routes.descend_dist)
			if level <= 6:
				shallow_occupants += data.enemies.size()
			elif level > Abyss.MAX_FLOOR - 6:
				deep_occupants += data.enemies.size()
			var biome: String = data.biome
			if not profiles.has(biome):
				profiles[biome] = {"floors": 0, "ores": {}, "enemies": {}, "prizes": {}}
			var profile: Dictionary = profiles[biome]
			profile.floors += 1
			for ore: Dictionary in data.ores:
				profile.ores[ore.kind] = profile.ores.get(ore.kind, 0) + 1
			for enemy: Dictionary in data.enemies:
				profile.enemies[enemy.kind] = profile.enemies.get(enemy.kind, 0) + 1
			for reward: Dictionary in data.chest_rewards:
				var signature := JSON.stringify(reward.items, "", true, true)
				profile.prizes[signature] = profile.prizes.get(signature, 0) + 1
			if level == 1:
				var signature := JSON.stringify(data.tiles).sha256_text()
				samples[signature] = true
				_check(Abyss.digest(data) == Abyss.digest(Abyss.generate(seed, level)), "Reconstrução determinística de s%d." % seed)
	for biome: String in Abyss.BIOMES:
		if not _check(profiles.has(biome), "Bioma %s aparece." % biome):
			continue
		var profile: Dictionary = profiles[biome]
		_check(profile.floors == SEEDS * 8 and profile.ores.size() == 3 and profile.enemies.size() == 4
			and profile.prizes.size() >= 4, "Distribuição de minérios, inimigos e conteúdo dos baús em " + biome)
		var main_ore: String = Abyss.ORE_WEIGHTS[biome][0]
		var main_enemy: String = Abyss.ENEMY_WEIGHTS[biome][0]
		for kind: String in profile.ores:
			if kind != main_ore:
				_check(profile.ores[main_ore] > profile.ores[kind], "Minério característico em " + biome)
		for kind: String in profile.enemies:
			if kind != main_enemy:
				_check(profile.enemies[main_enemy] > profile.enemies[kind], "Fauna característica em " + biome)
	_check(samples.size() >= SEEDS - 5 and shortest >= 12 and longest > shortest, "Topologias variam e oferecem travessia real.")
	_check(deep_occupants > shallow_occupants * 1.5, "A escala acrescenta encontros no espaço, preservando os limites de HP.")
	for boundary_seed: String in ["-9223372036854775808", "9223372036854775807"]:
		_check(Dispatch.generate(3, boundary_seed, 24, true).valid, "Aceita fronteira de semente inteira " + boundary_seed)
	print("ABYSS profiles=%s unique_first_floor=%d route_tiles_min=%d route_tiles_max=%d shallow_occupants=%d deep_occupants=%d" % [
		JSON.stringify(profiles), samples.size(), shortest, longest, shallow_occupants, deep_occupants])

func _audit_floor(data: Dictionary) -> Dictionary:
	var blocked := {}
	for group: String in ["ores", "chests", "enemies"]:
		for item: Variant in data[group]:
			var cell: Vector2i = item if group == "chests" else item.cell
			if blocked.has(cell) or cell in [data.spawn, data.exit, data.return_cell]:
				return {"valid": false, "reason": "entity_overlap"}
			blocked[cell] = true
			if item is Dictionary and group == "enemies" and item.hp > 104.0:
				return {"valid": false, "reason": "enemy_cap"}
	var guardians: Array = data.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")
	if guardians.size() != (1 if int(data.floor_index) % 4 == 0 else 0):
		return {"valid": false, "reason": "guardian_cadence"}
	var targets := _distance(data.tiles, data.spawn, blocked)
	if not targets.has(data.exit) or not targets.has(data.return_cell):
		return {"valid": false, "reason": "stair_unreachable"}
	var wall: Vector2i = data.return_cell + Vector2i.UP
	if data.tiles[wall.y][wall.x] != 0:
		return {"valid": false, "reason": "return_not_under_north_wall"}
	for cell: Vector2i in blocked:
		if not STEP.any(func(offset: Vector2i) -> bool: return targets.has(cell + offset)):
			return {"valid": false, "reason": "entity_unreachable"}
	for award: Dictionary in data.chest_rewards:
		if award.items.is_empty() or award.money < 20 or award.money > 120:
			return {"valid": false, "reason": "reward_cap"}
		for id: String in award.items:
			if not Content.ITEMS.has(id) or id in ["old_chip", "pet_token"] or award.items[id] not in range(1, 5):
				return {"valid": false, "reason": "unavailable_reward"}
	return {"valid": true, "descend_dist": targets[data.exit]}

func _distance(tiles: Array, spawn: Vector2i, blocked: Dictionary) -> Dictionary:
	var queue: Array[Vector2i] = [spawn]
	var seen := {spawn: 0}
	var cursor := 0
	while cursor < queue.size():
		var point: Vector2i = queue[cursor]
		cursor += 1
		for offset: Vector2i in STEP:
			var at := point + offset
			if not Rect2i(0, 0, Abyss.WIDTH, Abyss.HEIGHT).has_point(at) or tiles[at.y][at.x] != 1 or blocked.has(at) or seen.has(at):
				continue
			seen[at] = int(seen[point]) + 1
			queue.append(at)
	return seen

func _audit_expedition() -> void:
	const SEED := 81427
	const DAY := 12
	var new := State.empty(SEED, DAY)
	var old_story := State.resolve_floor(new, SEED, DAY, 4, false)
	var old_abyss := State.resolve_floor(new, SEED, DAY, 1, true)
	_check(old_story.valid and old_abyss.valid and old_abyss.spec.generator_version == 1, "Base legada V1 intacta.")
	var story := State.register_floor(new, SEED, DAY, 4, false, old_story.data)
	var existing := State.register_floor(story.state, SEED, DAY, 1, true, old_abyss.data)
	_check(existing.valid and not State.select_new(existing.state, SEED, DAY, true, 3).valid, "Seleção automática respeita V1 registrado.")
	var started := State.restart_abyss(existing.state, SEED, DAY)
	if not _check(started.valid, "Reinício deliberado abre V3 com histórico V1."):
		return
	var state: Dictionary = started.state
	_check(not state.instances.has(old_abyss.namespace) and state.instances.has(old_story.namespace),
		"Reinício libera espaço do Abismo antigo e mantém pisos da história.")
	_check(State.resolve_floor(state, SEED, DAY, 4, false).namespace == old_story.namespace, "A Aurora continua com a V1 original.")
	_check(State.floor_identity(state, SEED, DAY, 25, true).is_empty(), "Nenhuma identidade V3 acima do piso 24.")
	var floor := State.resolve_floor(state, SEED, DAY, 4, true)
	if not _check(floor.valid and floor.namespace.begins_with("g3:") and floor.spec.generator_version == 3, "Retomada prefere V3 no mapa do Abismo."):
		return
	var registered := State.register_floor(state, SEED, DAY, 4, true, floor.data)
	var chest_id := "chest:%d:4:true:0" % DAY
	var ore_id := "ore:%d:4:true:0" % DAY
	var decoded := Codec.decode(registered.envelope)
	var view := View.prepare(registered.envelope, registered.spec, DAY)
	if not _check(decoded.valid and view.valid, "Envelopes regeneram todos os dados V3."):
		return
	var chests: Array = view.resources.filter(func(entry: Dictionary) -> bool: return entry.id == chest_id)
	_check(chests.size() == 1 and chests[0].reward == floor.data.chest_rewards[0], "Projeção associa o baú ao prêmio daquele layout.")
	var forged: Dictionary = registered.envelope.duplicate(true)
	forged.layout.chest_rewards[0].money = 120
	forged.erase("payload_sha256")
	forged["payload_sha256"] = (Codec.HASH_PREFIX + JSON.stringify(forged, "", true, true)).sha256_text()
	_check(not Codec.decode(forged).valid, "Alterar a recompensa e refazer o checksum continua inválido.")
	var binding := State.prepare_delta_binding(registered)
	var applied := State.apply_verified_floor_deltas(binding.binding, {ore_id: 1}, {chest_id: true})
	if not _check(binding.valid and applied.valid and Codec.decode(applied.record).valid, "Atualização rápida mantém hash e deltas V3 válidos."):
		return
	state = registered.state
	state.instances[floor.namespace] = applied.record
	var advanced := State.advance_abyss_day(state, SEED, DAY)
	if not _check(advanced.valid, "Dormir abre nova Aurora diária sem trocar expedição."):
		return
	var roundtrip: Variant = JSON.parse_string(JSON.stringify(advanced.state, "", true, true))
	var resumed := State.resolve_floor(roundtrip, SEED, DAY + 1, 4, true)
	_check(resumed.valid and resumed.namespace == floor.namespace and resumed.context.day == DAY
		and resumed.record.resource_hp[ore_id] == 1 and resumed.record.removed[chest_id]
		and resumed.data.chest_rewards == floor.data.chest_rewards, "Descanso, JSON e recarga preservam identidade, dano, abertura e prêmio.")
	var second := State.restart_abyss(roundtrip, SEED, DAY + 1)
	var next := State.resolve_floor(second.state, SEED, DAY + 1, 4, true)
	_check(second.valid and next.valid and next.namespace != floor.namespace and next.data.tiles != floor.data.tiles
		and not second.state.instances.has(floor.namespace) and next.context.day == DAY, "Novo serial troca a semente e descarta só instâncias V3 antigas.")
	_check(not Dispatch.generate(3, "81427", 1, false).valid and not Dispatch.generate(3, "81427", 25, true).valid, "V3 permanece restrita a expedições válidas.")

func _check(ok: bool, label: String) -> bool:
	if not ok:
		failures.append(label)
	return ok
