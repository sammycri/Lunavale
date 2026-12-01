extends SceneTree

const V1 := preload("res://scripts/generation/dungeon_generator_v1.gd")
const Terrain := preload("res://scripts/vertical_slice_mine_terrain.gd")
const Grid := preload("res://scripts/world_grid.gd")
const STEP := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const CORNERS := [Vector2(-9, -5), Vector2(9, -5), Vector2(-9, 5), Vector2(9, 5)]

func _initialize() -> void:
	var failures := 0
	for floor: int in [1, 5, 8, 12]:
		var mins := {"copper": 1000, "iron": 1000, "crystal": 1000}
		for sample in range(512):
			var data := V1.generate(sample * 104729 - 15485863, floor)
			var roster := {}
			var ore_cells := {}
			for ore: Dictionary in data.ores:
				roster[roster.size()] = {"group": "ores", "tile_origin": ore.cell, "tile_size": Vector2i.ONE}
				ore_cells[ore.cell] = ore.kind
			for chest: Vector2i in data.chests:
				roster[roster.size()] = {"group": "chests", "tile_origin": chest, "tile_size": Vector2i.ONE}
			for enemy: Dictionary in data.enemies:
				roster[roster.size()] = {"group": "enemies", "tile_origin": enemy.cell, "tile_size": Vector2i.ONE}
			var stairs := Terrain.north_return_cell(data, roster)
			var recoverable := _survey(data, ore_cells, stairs)
			for kind: String in mins:
				mins[kind] = mini(mins[kind], recoverable[kind])
			if floor == 8 and (recoverable.iron < 7 or recoverable.crystal < 6):
				failures += 1
				print("Insuficiente | piso 08 | amostra %d | %s" % [sample, recoverable])
		print("Piso %02d | menor suprimento recuperável | %s" % [floor, mins])
	print("%s: 2048 layouts V1 avaliados. %d casos sem reserva de ferro/cristal no piso 8." %
		["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)

func _survey(data: Dictionary, ore_cells: Dictionary, stair: Vector2i) -> Dictionary:
	var near := {data.spawn: true}
	var blocked := {data.exit: true, stair: true}
	var queue: Array[Vector2i] = [data.spawn]
	var remaining := ore_cells.duplicate()
	var counts := {"copper": 0, "iron": 0, "crystal": 0}
	var index := 0
	# Stable reachable cells grow as deposits can be mined from an adjacent
	# walkable stance. Moving through a still-solid vein is never required.
	while true:
		while index < queue.size():
			var from := queue[index]
			index += 1
			for step: Vector2i in STEP:
				var to := from + step
				if near.has(to) or blocked.has(to) or remaining.has(to) or not _floor(data, to):
					continue
				near[to] = true
				queue.append(to)
		var found := false
		for ore: Vector2i in remaining.keys():
			for side: Vector2i in STEP:
				if not near.has(ore + side):
					continue
				var stance := Grid.center(ore) + Vector2(side) * 38.0
				if not _body_fits(data, stance, remaining, blocked):
					continue
				counts[remaining[ore]] += 1
				remaining.erase(ore)
				near[ore] = true
				queue.append(ore)
				found = true
				break
		if not found:
			return counts
	return counts

func _floor(data: Dictionary, at: Vector2i) -> bool:
	return at.x >= 0 and at.y >= 0 and at.x < data.width and at.y < data.height and data.tiles[at.y][at.x] == 1

func _body_fits(data: Dictionary, at: Vector2, ores: Dictionary, blocked: Dictionary) -> bool:
	for corner: Vector2 in CORNERS:
		var cell := Grid.cell_at(at + corner)
		if ores.has(cell) or blocked.has(cell) or not _floor(data, cell):
			return false
	return true
