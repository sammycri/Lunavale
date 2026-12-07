extends "res://tests/test_e7_farm_feedback.gd"
## Campaign audio dispatch. Grow a crop using actual inputs, then fish with the
## phase controller. Use simulation fixtures only to establish mineral contact.
const CueBook := preload("res://scripts/audio/gameplay_cues.gd")

func _cultivate() -> void:
	await super()
	_expect(main.music.uses_gameplay_cues(),"A campanha usa as tomadas materiais.")
	for cue in ["field_till","field_seed","field_water","field_harvest","field_untill"]:
		_expect(_played(cue), "A ação rural acionou " + cue)
	await _test_fishing()
	await _test_mining()
	await _test_combat()


func _played(cue: String) -> bool:
	return main.music._cue_index.has(cue)


func _test_fishing() -> void:
	var bank := Vector2(1256, 668)
	game.day = 9
	game.minutes = 720
	game.energy = 100
	game.set_flag("e2_tool_mask",0b1111111)
	main.set_region("lake",bank,false)
	await driver.advance(.5)
	await driver.tap_key(KEY_6)
	await driver.mouse_click_world(bank + Vector2.RIGHT * 64)
	var session: ValeFishingSession = main.fishing
	_expect(session != null, "O lançamento da vara iniciou a sessão.")
	if session == null:
		return
	_expect(_played("fishing_line") and not _played("fishing_float"), "Linha e boia ficam em momentos separados.")
	var first_waiting := false
	for tick in range(1000):
		if session.state == "bite" or main.fishing == null:
			break
		driver.step()
		if session.state == "waiting" and not first_waiting:
			first_waiting = true
			_expect(_played("fishing_float"), "A boia toca a água na saída do lançamento.")
	_expect(first_waiting and main.music._cue_index.get("fishing_float", 0) == 1,
		"A entrada da boia toca uma vez, sem repetir entre beliscos.")
	_expect(session.state == "bite" and _played("fishing_small") and _played("fishing_hook"),
		"O belisco e a mordida que permite recolher usam sons diferentes.")
	if session.state != "bite":
		return
	var token: String = main.fishing_session_id
	await driver.tap_key(KEY_K)
	_expect(game.reward_receipts.has("fishing:" + token) and _played("fishing_success"),
		"Recolher na mordida credita o peixe e toca a captura.")
	_expect(not _played("net_catch"), "A pescaria não usa o som de captura com rede.")


func _test_mining() -> void:
	game.energy = 100
	main.set_region("mine",Vector2.ZERO,false,2)
	await driver.advance(.3)
	var rock: Dictionary = {}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind == "copper" and not game.removed.has(candidate.id):
			rock = candidate
			break
	_expect(not rock.is_empty(), "Piso de teste contém cobre.")
	if rock.is_empty():
		return
	# Deterministic fixture isolates the already resolved material contact.
	rock.hp = 2
	game.player_pos = rock.pos
	main.hero = rock.pos
	var hit: bool = main.resolve_resource_hit(rock,1,4.0,rock.pos)
	_expect(hit and rock.hp == 1 and _played("mine_strike_copper") and not _played("mine_break_copper"),
		"O primeiro acerto lasca o cobre sem áudio prematuro de quebra.")
	var broken: bool = main.resolve_resource_hit(rock,1,4.0,rock.pos)
	_expect(broken and game.removed.has(rock.id) and _played("mine_break_copper"),
		"A rocha se parte e libera a tomada de quebra após concluir a ação.")
	_expect(not _played("pick_item"), "Quebrar e recolher permanecem eventos distintos.")
	for kind: String in CueBook.TAKES:
		for path: String in CueBook.cue(kind):
			_expect(ResourceLoader.exists(path, "AudioStream"), "Recursos exportáveis " + path)


func _test_combat() -> void:
	game.energy = 100
	main.set_region("mine",Vector2.ZERO,false,2)
	await driver.advance(.25)
	var opening := _sword_opening()
	_expect(opening != Vector2.INF, "Identificada área transitável para o golpe.")
	if not opening.is_finite():
		return
	main.hero = opening
	game.player_pos = opening
	main.facing = Vector2.RIGHT
	main.pointer_work_point = Vector2.INF
	main.enemies.clear()
	await driver.tap_key(KEY_5)
	await driver.tap_key(KEY_K)
	_expect(_played("blade_air"), "A espada em movimento gera o ar do corte antes de atingir algo.")
	await driver.advance(.65)
	_expect(not _played("blade_hit"), "Errar o alvo não fabrica um som de contato.")
	var foe := {"id":"e10_audio_slime", "kind":"slime","pos":opening+Vector2.RIGHT*40.0,
		"hp":300.0,"max_hp":300.0,"attack_phase":"recover","attack_left":6.0,
		"cooldown":10.0,"hurt":0.0,"windup":0.0,"path":PackedVector2Array()}
	main.enemies.assign([foe])
	await driver.tap_key(KEY_K)
	await driver.advance(.6)
	_expect(float(foe.hp) < 300.0 and _played("blade_hit") and not _played("foe_fall"),
		"O contato que causa dano toca a pancada. O oponente sobrevive e a queda permanece em silêncio.")
	main.hurt_timer = 0.0
	main.hurt(7.0)
	_expect(_played("hero_hurt"), "A vida diminuída tem sinal próprio, separado da espada.")


func _sword_opening() -> Vector2:
	var world: Node = main.world
	for y in range(48, int(world.bounds.y) - 48, 16):
		for x in range(48, int(world.bounds.x) - 80, 16):
			var feet := Vector2(x, y)
			var target := feet + Vector2.RIGHT * 40.0
			if world.walkable(feet) and world.walkable(target) and world.has_line_of_sight(feet, target):
				if main._sword_crescent.evaluate(feet,Vector2.RIGHT,"slime",target).hit:
					return feet
	return Vector2.INF
