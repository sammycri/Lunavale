extends SceneTree

const Waters := preload("res://scripts/e4_water_shrine.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := root.get_node("Game")
	game.new_game()
	game.clovis = true
	game.region = Waters.AREA
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	var router := NPCRoutine.new()
	var failures := 0
	for state in range(Waters.ALL + 1):
		game.set_flag(Waters.CONTROL_FLAG, state)
		world.configure(Waters.AREA)
		router.configure(world, true)
		var return_gate := not router.route(Waters.ENTRY, Waters.GATE).is_empty()
		var to_viveiro := not router.route(Waters.ENTRY, Waters.ALTAR).is_empty()
		var from_viveiro := not router.route(Waters.ALTAR, Waters.ENTRY).is_empty()
		var float_open := state == Waters.RETURN
		if return_gate != (state != 0) or to_viveiro != float_open or from_viveiro != float_open:
			failures += 1
			print("FAIL acessos no estado %d." % state)
		for point: Vector2 in [Waters.METER, Waters.LEVEL]:
			if router.route(Waters.ENTRY, point).is_empty():
				failures += 1
				print("FAIL comando ou saída inacessível no estado %d: %s." % [state, point])
		if not world.walkable(Waters.EXIT.get_center()) or not world.has_line_of_sight(Waters.ENTRY, Waters.EXIT.get_center()):
			failures += 1
			print("FAIL saída bloqueada no estado %d." % state)
		var expected_speed: float = [0.0, 31.0, 0.0, 12.0][state]
		var flow: Vector2 = world.surface_current(Waters.CURRENT.get_center())
		if flow != Vector2.DOWN * expected_speed or world.surface_current(Waters.LEVEL) != Vector2.ZERO:
			failures += 1
			print("FAIL corrente no estado %d." % state)
		if expected_speed > 0.0:
			var edge: Vector2 = world.move_actor(Waters.CURRENT.get_center(), flow * 10.0)
			if not world.walkable(edge) or edge.y >= Waters.FORD.end.y:
				failures += 1
				print("FAIL borda sul do leito no estado %d." % state)
		var low := bool(state & Waters.LOW)
		if game.alter_water_shrine_control(Waters.RETURN) != low or Waters.mask(game.flags) != (state ^ Waters.RETURN if low else state):
			failures += 1
			print("FAIL trava de pressão no estado %d." % state)
	game.set_flag(Waters.SIGNAL)
	game.set_flag(Waters.CONTROL_FLAG, 0)
	world.configure(Waters.AREA)
	if not world.interior_data.restored or not world.walkable(Waters.FLOAT.get_center()):
		failures += 1
		print("FAIL compatibilidade com o selo salvo.")
	world.free()
	print("%s: quatro estados, controles, saída, corrente, pressão e selo legado, %d falhas." % [
		"PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)
