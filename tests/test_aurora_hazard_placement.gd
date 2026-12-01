extends SceneTree

const Arena := preload("res://scripts/aurora_guardian_arena.gd")
const Explorations := preload("res://scripts/generation/dungeon_exploration_state.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Hazard := preload("res://scripts/aurora_hazard.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := root.get_node("Game")
	var world: Node2D = load("res://scripts/world_expansion.gd").new()
	var failures := 0
	var missing: Array[int] = []
	missing.resize(12)
	missing.fill(0)
	for sample: int in range(128):
		game.new_game()
		game.world_seed = sample * 104729 - 15485863
		game.dungeon_state = Explorations.empty(game.world_seed, game.day)
		for floor: int in range(1, 13):
			world.configure("mine", floor, false)
			var site: Dictionary = world.aurora_hazard
			if site.is_empty():
				missing[floor - 1] += 1
				continue
			var cell: Vector2i = site.cell
			var apron := Rect2i(cell + Hazard.APRON.position, Hazard.APRON.size)
			var nav: AStarGrid2D = world.navigation
			var valid: bool = not nav.get_id_path(world.data.spawn, cell).is_empty()
			var reserved := Arena.protected_story(world.blue_chamber, world.core_layout)
			for portal: Dictionary in world.portals:
				var index := Grid.cell_at(portal.trigger.get_center())
				valid = valid and not apron.has_point(index)
			for patch in reserved:
				valid = valid and not apron.intersects(patch)
			for at: Vector2i in world.guardian_arena.get("cells", {}):
				valid = valid and not apron.has_point(at)
			for item: Dictionary in world.dungeon_view.roster.values():
				valid = valid and not apron.intersects(Rect2i(item.tile_origin, item.tile_size))
			for y in range(apron.position.y, apron.end.y):
				for x in range(apron.position.x, apron.end.x):
					valid = valid and world.walkable(Grid.center(Vector2i(x, y)))
			if not valid:
				failures += 1
				print("Inadequado | semente %s piso %d célula %s" % [game.world_seed, floor, cell])
	world.free()
	print("AURORA_HAZARD_SAMPLE 1536 pisos; falhas=%d; faltas por piso=%s" % [failures, missing])
	quit(0 if failures == 0 and missing.max() == 0 else 1)

