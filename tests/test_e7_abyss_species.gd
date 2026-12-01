extends SceneTree
## Covers the new committed attacks and their projection onto an existing Save5 floor.

const Foe := preload("res://scripts/aurora_foe_attack.gd")
const Art := preload("res://scripts/aurora_foe_art.gd")
const Content := preload("res://scripts/content.gd")

class OpenFloor:
	extends Node
	var floor_index := 6
	var wall := INF

	func walkable(point: Vector2) -> bool:
		return point.x < wall

	func enemy_can_engage(_enemy: Dictionary, point: Vector2) -> bool:
		return walkable(point)

	func has_line_of_sight(_from: Vector2, to: Vector2) -> bool:
		return walkable(to)

class CombatSample:
	extends Node
	var world := OpenFloor.new()
	var hero := Vector2(52, 0)
	var contacts: Array[float] = []
	var sounds: Array[String] = []

	func hurt(amount: float) -> void:
		contacts.append(amount)

	func sfx(kind: String) -> void:
		sounds.append(kind)

var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for hz: int in [30, 60, 144]:
		_check_attack("quartz_borer", "machine", Vector2(62, 0), INF, hz, true)
		_check_attack("quartz_borer", "machine", Vector2(30, 31), INF, hz, false)
		_check_attack("quartz_borer", "machine", Vector2(62, 0), 56, hz, false)
		_check_attack("spore_moth", "bat", Vector2(48, 0), INF, hz, true)
		_check_attack("spore_moth", "bat", Vector2(18, 0), INF, hz, false)
		_check_attack("spore_moth", "bat", Vector2(82, 0), INF, hz, false)
	await _check_runtime_and_save()
	for failure: String in failures:
		push_error(failure)
	print("%s: %d verificações de Furaquartzo, Mariposa de Esporos e Save5." %
		["PASS" if failures.is_empty() else "FAIL", checks])
	quit(0 if failures.is_empty() else 1)

func _check_attack(species: String, base: String, target: Vector2, wall: float, hz: int, expected_hit: bool) -> void:
	var owner := CombatSample.new()
	owner.world.wall = wall
	var enemy := {"kind": base, "abyss_species": species, "id": "fixture", "pos": Vector2.ZERO,
		"cooldown": 0.0, "hurt": 0.0, "motion_facing": Vector2.LEFT}
	var delta := 1.0 / float(hz)
	var label := "%s/%s/%d Hz" % [species, str(target), hz]
	if not _check(Foe.step(owner, enemy, delta) and enemy.has("aurora_attack"), label + " abre a antecipação."):
		owner.world.free()
		owner.free()
		return
	var action: Dictionary = enemy.aurora_attack
	var profile: Dictionary = action.profile
	_check(Art.sample(enemy, 0.0, species).frame == 3, label + " começa na pose de preparo.")
	_check(action.heading == Vector2.RIGHT and action.area.size() > 3 and owner.contacts.is_empty(),
		label + " anuncia a direção e a área antes do dano.")
	if is_finite(wall):
		_check(Array(action.area).all(func(point: Vector2) -> bool: return point.x < wall),
			label + " desenha o limite antes da parede.")
	_check(action.has("hole") == (species == "spore_moth"), label + " anuncia corretamente a zona segura.")
	_check(Foe.is_braced(enemy) == (species == "quartz_borer"), label + " ancora só a broca.")
	if species == "quartz_borer":
		Foe.recoil(enemy)
		_check(enemy.aurora_attack == action, label + " conserva a estocada durante a ancoragem.")
	owner.hero = target
	var warning_area: PackedVector2Array = action.area.duplicate()
	var frames := 0
	while action.phase == "windup" and frames < hz * 2:
		frames += 1
		Foe.step(owner, enemy, delta)
	_check(action.phase == "attack" and action.area == warning_area and owner.sounds == [profile.sound],
		label + " usa a área registrada e anuncia uma única execução.")
	_check(Art.sample(enemy, 0.0, species).frame == 5, label + " solta a pose de impacto.")
	var followed_through := false
	while action.phase == "attack" and frames < hz * 3:
		frames += 1
		Foe.step(owner, enemy, delta)
		followed_through = followed_through or Art.sample(enemy, 0.0, species).frame == 11
	_check(followed_through, label + " exibe o seguimento antes de recuperar.")
	_check(action.phase == "recover" and Art.sample(enemy, 0.0, species).frame == 6,
		label + " abre a janela de recuperação com pose distinta.")
	_check(owner.contacts == ([profile.damage] if expected_hit else []),
		label + " só causa dano na área de perigo anunciada.")
	Foe.recoil(enemy)
	_check(enemy.aurora_attack.phase == "hurt" and not Foe.is_braced(enemy),
		label + " sofre recuo na recuperação.")
	owner.world.free()
	owner.free()

func _check_runtime_and_save() -> void:
	var game := root.get_node("Game")
	var directory := "user://abyss_species_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(DirAccess.make_dir_recursive_absolute(directory) == OK, "Cria um perfil isolado."):
		return
	game.save_override = directory.path_join("state.json")
	game.new_game()
	var campaign: Node = load("res://scripts/e3_resident_campaign.gd").new()
	if not _check(campaign != null, "A campanha integrada abre."):
		return
	campaign.expanded_exteriors = true
	root.add_child(campaign)
	campaign.set_process(false)
	campaign.set_physics_process(false)
	var level := 0
	campaign.set_region("mine", Vector2.ZERO, false, 2, false)
	_check(campaign.world.region == "mine" and not campaign.world.is_abyss_expedition()
		and campaign.enemies.all(func(enemy: Dictionary) -> bool: return not enemy.has("abyss_species")),
		"A Aurora narrativa conserva o elenco original.")
	campaign.set_region("stone", Vector2(1184, 312), false)
	game.quest_index = Content.QUESTS.size()
	game.set_flag("home")
	if _check(game.prepare_abyss_expedition().get("valid", false), "Seleciona a expedição V3 após a campanha."):
		for floor: int in range(1, 25):
			campaign.set_region("mine", Vector2.ZERO, false, floor, true)
			var projected: Array = campaign.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.has("abyss_species"))
			if floor < 3:
				_check(projected.is_empty(), "Os dois primeiros pisos conservam o elenco de abertura.")
			var machines: Array = campaign.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind == "machine")
			if projected.size() == 2 and machines.size() >= 2:
				level = floor
				break
		if _check(level >= 5, "Um piso profundo apresenta as duas espécies."):
			_check_save_identity(game, campaign, level)
	campaign.free()
	await process_frame

func _check_save_identity(game: Node, campaign: Node, level: int) -> void:
	var variants: Array = campaign.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.has("abyss_species"))
	var original_digest: String = campaign.world.dungeon_view.digest
	var source: Dictionary = campaign.world.dungeon_view.roster
	for enemy: Dictionary in variants:
		var sample: Dictionary = campaign.enemy_draw_sample(enemy, str(enemy.kind), 36.0)
		var texture := load(sample.path) as Texture2D
		_check(enemy.kind == source[enemy.id].kind and enemy.hp == source[enemy.id].initial_hp
			and texture != null and texture.get_size() == Vector2(240, 320),
			"A pose carrega o atlas próprio e conserva ID, espécie-base e HP do piso.")
	var downed: Dictionary = variants[0] if variants[0].kind == "machine" else variants[1]
	var survivor: Dictionary = variants[1] if variants[0].kind == "machine" else variants[0]
	var floor_identity: String = game.current_dungeon_namespace()
	var receipt := "combat:" + floor_identity + ":" + str(downed.id)
	var reward := {"source": "combat", "items": {"copper": 1}, "money": 5,
		"removed_id": downed.id, "xp": {"combat": 10}, "flags": {}}
	var commit: Dictionary = game.grant_ground_reward(receipt, reward, downed.pos)
	if not _check(commit.success and game.save_game(), "Abate, drop e posição aceitos no Save5."):
		return
	game.new_game()
	if not _check(game.load_game(), "Reabre o Save5 da expedição."):
		return
	campaign.set_region("mine", game.player_pos, false, level, true)
	var resumed: Array = campaign.enemies.filter(func(enemy: Dictionary) -> bool: return enemy.has("abyss_species"))
	_check(game.current_dungeon_namespace() == floor_identity and campaign.world.dungeon_view.digest == original_digest
		and resumed.size() == 1 and resumed[0].id == survivor.id and resumed[0].abyss_species == survivor.abyss_species,
		"Retoma a mesma espécie sobrevivente no layout original sem repor a abatida.")
	_check(game.pending_rewards.has(receipt) and game.ground_reward_locations.has(receipt),
		"Mantém uma única recompensa física de combate após a retomada.")

func _check(condition: bool, message: String) -> bool:
	checks += 1
	if not condition:
		failures.append(message)
	return condition
