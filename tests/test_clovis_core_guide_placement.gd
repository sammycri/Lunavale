extends SceneTree

const Guide := preload("res://scripts/e3_clovis_core_guide.gd")
const Explorations := preload("res://scripts/generation/dungeon_exploration_state.gd")
const Core := preload("res://scripts/aurora_core.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := root.get_node("Game")
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	var guide := Guide.new()
	var failures := 0
	var readings := 0
	for index in range(256):
		game.new_game()
		game.world_seed = index * 104729 - 15485863
		game.dungeon_state = Explorations.empty(game.world_seed, game.day)
		world.configure("mine", Core.FLOOR, false)
		if world.core_layout.is_empty():
			failures += 1
			continue
		guide.clear()
		guide.deploy(world)
		var start: Vector2 = guide.actor.pos
		if not world.walkable(start) or start == world.core_layout.approach:
			failures += 1
		for selection in [3, 1, 2]:
			var station: Vector2 = world.core_layout.stations[selection - 1].pos
			for frame in 160:
				guide.update(world, 0.1, selection, Vector2.INF)
				if guide.socket_ready(selection):
					break
			var position: Vector2 = guide.actor.pos
			if not guide.socket_ready(selection) or position == station or position.distance_to(station) > 32.1 \
				or not world.walkable(position) or not world.has_line_of_sight(position, station):
				failures += 1
				print("FAIL semente=%d conduto=%d guia=%s posto=%s" % [game.world_seed, selection, position, station])
			else:
				readings += 1
	world.free()
	print("%s: 256 layouts do Núcleo, %d leituras ao lado dos encaixes, %d falhas." %
		["PASS" if failures == 0 else "FAIL", readings, failures])
	quit(0 if failures == 0 else 1)
