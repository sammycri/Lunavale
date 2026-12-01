extends SceneTree
## Creates a disposable Save5 and a straight, measured route through the Aurora.

const Exploration := preload("res://scripts/generation/dungeon_exploration_state.gd")
const Grid := preload("res://scripts/world_grid.gd")
const SURFACE_START := Vector2(1184, 338)

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	var directory := OS.get_environment("LUNAVALE_E6_DESKTOP_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if directory.is_empty() or not actual.begins_with(directory + "/") or FileAccess.file_exists(directory.path_join("aurora.json")):
		push_error("Use um perfil novo e separado para preparar a matriz desktop.")
		quit(2)
		return
	var game := root.get_node("Game")
	var world: Node = load("res://scripts/world_expansion.gd").new()
	world.navigation_only = true
	root.add_child(world)
	var route := {}
	for seed in range(81427, 81827):
		game.new_game()
		game.world_seed = seed
		game.rng.seed = seed
		game.dungeon_state = Exploration.empty(seed, 1)
		game.region = "mine"
		world.configure("mine", 1, false)
		if not world.configuration_error.is_empty():
			continue
		var spawn := Grid.center(world.data.spawn)
		var stair := _portal(world, "mine_ascend")
		var destination: Vector2 = Rect2(stair.trigger).get_center()
		if not is_equal_approx(spawn.x, destination.x) or spawn.y - destination.y < 45.0 or spawn.y - destination.y > 145.0:
			continue
		if not _clear_north(world, spawn, destination.y):
			continue
		route = {"seed": seed, "mine_spawn": [spawn.x, spawn.y], "mine_return": [destination.x, destination.y],
			"return_distance": spawn.y - destination.y}
		break
	if route.is_empty():
		world.free()
		push_error("A bancada não encontrou uma rota vertical livre até a escadaria.")
		quit(1)
		return
	var seed: int = route.seed
	game.new_game()
	game.world_seed = seed
	game.rng.seed = seed
	game.dungeon_state = Exploration.empty(seed, 1)
	game.region = "stone"
	game.player_pos = SURFACE_START
	game.quest_index = 4
	game.set_flag("talk_rony")
	game.set_flag("visited_stone")
	game.set_flag("e2_tool_mask", 127)
	world.configure("stone")
	var entrance := _portal(world, "enter_mine")
	var trigger: Rect2 = entrance.trigger
	var well_aligned := trigger.position.x < SURFACE_START.x and SURFACE_START.x < trigger.end.x
	var clear := well_aligned and _clear_north(world, SURFACE_START, trigger.get_center().y)
	route["surface_start"] = [SURFACE_START.x, SURFACE_START.y]
	route["entrance_distance"] = SURFACE_START.y - trigger.end.y
	world.free()
	if not clear or not game.save_game(directory.path_join("aurora.json")):
		push_error("A aproximação de Pedra Clara ou o Save5 da bancada falhou.")
		quit(1)
		return
	game.new_game()
	game.region = "bento_workshop"
	game.preview_save_regions = PackedStringArray(["bento_workshop"])
	game.save_override = directory.path_join("bento.json")
	game.player_pos = Vector2(461, 399)
	game.minutes = 580.0
	game.quest_index = 5
	game.set_flag("talk_rony")
	game.set_flag("visited_bento_workshop")
	game.set_flag("e2_tool_mask", 127)
	if not game.save_game():
		push_error("O Save5 de bancada da ferraria falhou.")
		quit(1)
		return
	var report := FileAccess.open(directory.path_join("route.json"), FileAccess.WRITE)
	if report == null:
		quit(1)
		return
	report.store_string(JSON.stringify(route) + "\n")
	report.close()
	print("PASS: Save5 isolado e rota da Aurora " + JSON.stringify(route))
	quit(0)

func _portal(world: Node, id: String) -> Dictionary:
	for portal: Dictionary in world.portals:
		if portal.id == id:
			return portal
	return {}

func _clear_north(world: Node, start: Vector2, finish_y: float) -> bool:
	for y in range(roundi(start.y), roundi(finish_y) - 1, -2):
		if not world.walkable(Vector2(start.x, y)):
			return false
	return true
