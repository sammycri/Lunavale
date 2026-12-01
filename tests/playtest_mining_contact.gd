extends SceneTree
## Playable comparison of the revised mine with its own progress and settings.

const PREVIEW_SCENE := "res://tests/mining_combined10.tscn"
const MiningBundle = preload("res://tests/mining_bundle_combined10.gd")
const Exploration = preload("res://scripts/generation/dungeon_exploration_state.gd")
const FIXTURE := "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined10/preview_fixture.json"
const FIXTURE_SHA := "b31b8a7f98cde595623a294f2e13ea33c8373fff9d2a43d7aefa8beabf55f796"
const PREVIEW_SEED := 82424
const PREVIEW_START := Vector2(773.875, 468.9083557128906)

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	var game := root.get_node("Game")
	var directory := "user://playtests/e1_mining_contact"
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		_fail("Não foi possível criar o progresso separado.")
		return
	game.save_override = directory + "/state.json"
	if FileAccess.get_sha256(FIXTURE) != FIXTURE_SHA:
		_fail("O perfil da prévia está ausente ou difere da revisão.")
		return
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	if not raw is Dictionary:
		_fail("O perfil da prévia não pôde ser lido.")
		return

	var scene := load(PREVIEW_SCENE) as PackedScene
	if scene == null:
		_fail("A cena da prévia está indisponível.")
		return
	var main := scene.instantiate()
	root.title = "Lunavale · prévia jogável da mineração"
	root.add_child(main)
	var resolver := Callable(main.art, "motion_texture")
	var loaded := MiningBundle.load_fixture(raw, resolver)
	if not loaded.valid or not _configure_family(loaded.family, resolver):
		_fail("Não foi possível carregar a família de animações da prévia.")
		return
	var selection := {
		"valid": true, "enabled": true, "reason_code": "",
		"profile_path": FIXTURE, "profile_sha256": FIXTURE_SHA,
		"family_id": loaded.family_id, "family": loaded.family,
		"frame_bundle": {"variants": loaded.variants, "contact": loaded.contact},
	}
	if not main._install_mining_publication(selection):
		_fail("Não foi possível instalar o perfil no jogo.")
		return

	game.new_game()
	game.world_seed = PREVIEW_SEED
	game.rng.seed = PREVIEW_SEED
	game.dungeon_state = Exploration.empty(PREVIEW_SEED, int(game.day))
	var generation: Dictionary = game.select_dungeon_generation(
		2, ["copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	if not generation.valid:
		_fail("Não foi possível abrir o piso de cobre da prévia.")
		return
	main.started = true
	main.ui.close()
	main.ui.hud.show()
	main.set_region("mine", PREVIEW_START, false, 1)
	main.facing = Vector2.DOWN
	main.tool = 3
	if main.world.region != "mine" or main.hero != PREVIEW_START:
		_fail("A posição inicial da prévia mudou.")
		return

	if "--smoke-test" in OS.get_cmdline_user_args():
		var target: Dictionary = main.mining_preview()
		if target.get("cell") != Vector2i(24, 15):
			_fail("A célula inicial da prévia mudou.")
			return
		var id: String = target.get("resource_id", "")
		var ore: Dictionary = {}
		for resource: Dictionary in main.world.resources:
			if resource.id == id:
				ore = resource
				break
		if ore.is_empty():
			_fail("O depósito inicial não está disponível.")
			return
		var hp: int = game.get_resource_hp(id, ore.hp)
		var energy: float = game.energy
		main.use_tool()
		var point: Vector2 = main._frame_contact_point(ore)
		if not point.is_finite():
			_fail("A picareta deixou de tocar o cobre na posição inicial.")
			return
		for frame: int in 90:
			if main.pending_tool_action.is_empty():
				break
			await process_frame
		if (game.get_resource_hp(id, ore.hp) != hp - 1 or not is_equal_approx(energy - game.energy, 4.0)
			or main.contact_marks.size() != 1 or main.contact_marks[0].position != point):
			_fail("O golpe inicial mudou o dano, o custo ou a marca da prévia.")
			return
		print("MINING CONTACT PREVIEW PASS")
		main.queue_free()
		await process_frame
		quit()
		return

	main.ui.toast("A picareta está equipada. Use Espaço para golpear e as setas para experimentar outros ângulos.")

func _configure_family(family: RefCounted, resolver: Callable) -> bool:
	for method: String in [
		"configure_south_cuff", "configure_southeast_cuffs", "configure_north_follow",
		"configure_west_reach", "configure_northwest_front",
		"configure_northeast_windup", "configure_northeast_small_impact",
	]:
		var result: Dictionary = family.call(method, resolver)
		if not result.get("valid", false):
			push_error(method + ": " + str(result.get("reason_code", "")))
			return false
	return family.configure_northwest_w03(resolver, true).get("valid", false) \
		and family.configure_northeast_reach(resolver, true).get("valid", false)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
