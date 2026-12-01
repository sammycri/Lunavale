extends SceneTree

const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const ORDERS := [[0,1,2], [0,2,1], [1,0,2], [1,2,0], [2,0,1], [2,1,0]]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := root.get_node("Game")
	game.new_game()
	game.clovis = true
	game.region = Echoes.AREA
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	var router := NPCRoutine.new()
	var failures: Array[String] = []
	for read in range(Echoes.ALL_READ + 1):
		game.set_flag(Echoes.READ_FLAG, read)
		for progress in range(Echoes.GLYPHS.size() + 1):
			game.set_flag(Echoes.CHORD_FLAG, progress)
			world.configure(Echoes.AREA)
			router.configure(world, true)
			var opened := read == Echoes.ALL_READ and progress == Echoes.GLYPHS.size()
			if opened != world.walkable(Echoes.DOOR.get_center()):
				failures.append("A porta não respeitou o estado %d, %d." % [read, progress])
			var to_archive := not router.route(Echoes.ENTRY, Echoes.ALTAR).is_empty()
			var from_archive := not router.route(Echoes.ALTAR, Echoes.ENTRY).is_empty()
			if to_archive != opened or from_archive != opened:
				failures.append("Acesso ao arquivo ou volta divergem no estado %d, %d." % [read, progress])
			for point: Vector2 in Echoes.READINGS + Echoes.CONTROLS + [Echoes.INSCRIPTION]:
				if router.route(Echoes.ENTRY, point).is_empty():
					failures.append("Pedra, ressonador ou inscrição inacessível: %s." % point)
			if not world.has_line_of_sight(Echoes.ENTRY, Echoes.EXIT.get_center()):
				failures.append("Saída inacessível no estado %d, %d." % [read, progress])
	game.set_flag(Echoes.CHORD_FLAG, 0)
	var accepted_orders := 0
	for order: Array in ORDERS:
		game.set_flag(Echoes.CHORD_FLAG, 0)
		for index: int in order:
			var result: int = game.answer_echo(index)
			if result < 0:
				failures.append("O ressonador não aceitou uma tentativa válida.")
		if Echoes.chord(game.flags) == Echoes.GLYPHS.size():
			accepted_orders += 1
			if order != [2, 0, 1]:
				failures.append("Uma ordem divergente abriu a porta.")
	if accepted_orders != 1 or Echoes.recorded(game.flags) != Echoes.ALL_READ:
		failures.append("A ordem ou a retenção das leituras divergiu.")
	game.set_flag(Echoes.SIGNAL)
	game.set_flag(Echoes.READ_FLAG, 0)
	game.set_flag(Echoes.CHORD_FLAG, 0)
	world.configure(Echoes.AREA)
	if not world.interior_data.restored or not world.walkable(Echoes.DOOR.get_center()):
		failures.append("Selo legado não abre o arquivo.")
	world.free()
	for item: String in failures:
		print("FAIL " + item)
	print("%s: 32 combinações, seis ordens, acesso às pedras, travessia e selo legado, %d falhas." % [
		"PASS" if failures.is_empty() else "FAIL", failures.size()])
	quit(0 if failures.is_empty() else 1)
