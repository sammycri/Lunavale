extends SceneTree

const Leaves := preload("res://scripts/e4_leaves_shrine.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game := root.get_node("Game")
	game.new_game()
	game.clovis = true
	game.region = Leaves.AREA
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	var router := NPCRoutine.new()
	var failures := 0
	for state in range(Leaves.ALL + 1):
		game.set_flag(Leaves.CONTROL_FLAG, state)
		world.configure(Leaves.AREA)
		router.configure(world, true)
		var expected := state == Leaves.ALL
		var north: bool = not router.route(Leaves.ENTRY, Leaves.ALTAR_POS).is_empty()
		var from_altar: bool = not router.route(Leaves.ALTAR_POS, Leaves.ENTRY).is_empty()
		var controls: bool = Leaves.CONTROL_POINTS.all(func(point: Vector2) -> bool:
			return not router.route(Leaves.ENTRY, point).is_empty())
		if north != expected or from_altar != expected or not controls or not world.walkable(Leaves.EXIT.get_center()):
			failures += 1
			print("FAIL estado %d | altar=%s retorno=%s registros=%s" % [state, north, from_altar, controls])
	# Saves completed under the older textual shrine restore the open room.
	game.set_flag(Leaves.SIGNAL)
	game.set_flag(Leaves.CONTROL_FLAG, 0)
	world.configure(Leaves.AREA)
	if not world.interior_data.restored or not world.walkable(Leaves.BRIDGE.get_center()):
		failures += 1
		print("FAIL compatibilidade do selo salvo.")
	world.free()
	print("%s: 16 combinações, acesso ao altar e retorno, selo anterior, %d falhas." % [
		"PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)

