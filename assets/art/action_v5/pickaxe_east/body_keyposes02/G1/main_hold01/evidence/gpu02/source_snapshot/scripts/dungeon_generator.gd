class_name DungeonGenerator
extends RefCounted
## Deterministic data-only cave generation. No scene or autoload dependencies.

const WIDTH: int = 40
const HEIGHT: int = 26
const GENERATOR_VERSION: int = 1
const DIRECTIONS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


static func generate(world_seed: int, floor_index: int, endless: bool = false) -> Dictionary:
	var level: int = maxi(1, floor_index)
	if not endless:
		level = mini(level, 12)
	var rng := RandomNumberGenerator.new()
	# Bounded arithmetic also accepts negative and very large user seeds.
	var local_seed: int = posmod(world_seed, 2147483647) ^ (posmod(level, 104729) * 73856093)
	if endless:
		local_seed = local_seed ^ 19349663
	rng.seed = local_seed
	var tiles: Array = []
	for y in range(HEIGHT):
		var row: Array = []
		row.resize(WIDTH)
		row.fill(0)
		tiles.append(row)
	var centers: Array[Vector2i] = []
	for room_index in range(9):
		var room_width: int = rng.randi_range(5, 9)
		var room_height: int = rng.randi_range(4, 7)
		var room_x: int = rng.randi_range(2, WIDTH - room_width - 2)
		var room_y: int = rng.randi_range(2, HEIGHT - room_height - 2)
		for y in range(room_y, room_y + room_height):
			for x in range(room_x, room_x + room_width):
				tiles[y][x] = 1
		var center := Vector2i(room_x + room_width / 2, room_y + room_height / 2)
		if not centers.is_empty():
			_carve_corridor(tiles, centers.back(), center, rng.randf() < 0.5)
		centers.append(center)
	var spawn: Vector2i = centers[0]
	var traversal: Dictionary = _flood(tiles, spawn)
	var ordered: Array = traversal["ordered"]
	var exit_cell: Vector2i = ordered.back()
	var parents: Dictionary = traversal["parents"]
	# Reserve a complete walkable route, including the entry and staircase.
	var reserved: Dictionary = {spawn: true, exit_cell: true}
	var cursor: Vector2i = exit_cell
	while cursor != spawn:
		cursor = parents[cursor]
		reserved[cursor] = true
	var candidates: Array[Vector2i] = []
	for cell: Vector2i in ordered:
		if not reserved.has(cell) and cell.distance_squared_to(spawn) >= 16:
			candidates.append(cell)
	_shuffle(candidates, rng)
	var ores: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var chests: Array[Vector2i] = []
	var scaling: int = mini(level, 100)
	var ore_count: int = mini(14 + scaling, 32)
	# A room always offers many candidates. Limits keep all pops safe regardless.
	ore_count = mini(ore_count, maxi(0, candidates.size() - 12))
	for ore_index in range(ore_count):
		var kind: String = "copper"
		if level >= 5:
			kind = "iron" if ore_index % 3 != 0 else "copper"
		if level >= 8 and ore_index % 3 == 0:
			kind = "crystal"
		ores.append({"cell": candidates.pop_back(), "kind": kind, "hp": 2 if kind == "copper" else 3})
	var boss_floor: bool = level % 4 == 0
	if boss_floor and not candidates.is_empty():
		enemies.append({"cell": candidates.pop_back(), "kind": "guardian", "hp": float(60 + scaling * 12)})
	var enemy_count: int = mini(3 + scaling / 3, 12)
	for enemy_index in range(mini(enemy_count, maxi(0, candidates.size() - 2))):
		var kind: String = "slime"
		if level >= 3 and enemy_index % 2 == 0:
			kind = "bat"
		if level >= 7 and enemy_index % 3 == 0:
			kind = "machine"
		enemies.append({"cell": candidates.pop_back(), "kind": kind, "hp": float(14 + scaling * 3)})
	for chest_index in range(mini(2, candidates.size())):
		chests.append(candidates.pop_back())
	return {
		"width": WIDTH, "height": HEIGHT, "tiles": tiles,
		"spawn": spawn, "exit": exit_cell, "ores": ores,
		"enemies": enemies, "chests": chests,
		"seed": local_seed, "floor_index": level, "endless": endless,
		"generator_version": GENERATOR_VERSION,
	}


static func _carve_corridor(tiles: Array, start: Vector2i, finish: Vector2i, horizontal_first: bool) -> void:
	var cell: Vector2i = start
	_carve_wide(tiles, cell)
	while cell != finish:
		if (horizontal_first and cell.x != finish.x) or cell.y == finish.y:
			cell.x += 1 if finish.x > cell.x else -1
		else:
			cell.y += 1 if finish.y > cell.y else -1
		_carve_wide(tiles, cell)


static func _carve_wide(tiles: Array, cell: Vector2i) -> void:
	for offset in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN]:
		var target: Vector2i = cell + offset
		if target.x > 0 and target.x < WIDTH - 1 and target.y > 0 and target.y < HEIGHT - 1:
			tiles[target.y][target.x] = 1


static func _shuffle(cells: Array[Vector2i], rng: RandomNumberGenerator) -> void:
	for index in range(cells.size() - 1, 0, -1):
		var other: int = rng.randi_range(0, index)
		var temporary: Vector2i = cells[index]
		cells[index] = cells[other]
		cells[other] = temporary


static func _flood(tiles: Array, start: Vector2i, blocked: Dictionary = {}) -> Dictionary:
	var ordered: Array[Vector2i] = [start]
	var parents: Dictionary = {start: start}
	var index: int = 0
	while index < ordered.size():
		var cell: Vector2i = ordered[index]
		index += 1
		for direction: Vector2i in DIRECTIONS:
			var next: Vector2i = cell + direction
			if next.x < 0 or next.x >= WIDTH or next.y < 0 or next.y >= HEIGHT:
				continue
			if tiles[next.y][next.x] != 1 or parents.has(next) or blocked.has(next):
				continue
			parents[next] = cell
			ordered.append(next)
	return {"parents": parents, "ordered": ordered}


static func _valid_cell(value: Variant, tiles: Array) -> bool:
	if not value is Vector2i:
		return false
	var cell: Vector2i = value
	return cell.x > 0 and cell.x < WIDTH - 1 and cell.y > 0 and cell.y < HEIGHT - 1 and tiles[cell.y][cell.x] == 1


static func validate_floor(data: Dictionary) -> bool:
	if data.get("width") != WIDTH or data.get("height") != HEIGHT:
		return false
	if not data.get("tiles") is Array:
		return false
	var tiles: Array = data["tiles"]
	if tiles.size() != HEIGHT:
		return false
	var floor_count: int = 0
	for y in range(HEIGHT):
		if not tiles[y] is Array or tiles[y].size() != WIDTH:
			return false
		for x in range(WIDTH):
			if typeof(tiles[y][x]) != TYPE_INT or tiles[y][x] not in [0, 1]:
				return false
			if (x == 0 or y == 0 or x == WIDTH - 1 or y == HEIGHT - 1) and tiles[y][x] != 0:
				return false
			if tiles[y][x] == 1:
				floor_count += 1
	if not _valid_cell(data.get("spawn"), tiles) or not _valid_cell(data.get("exit"), tiles):
		return false
	var spawn: Vector2i = data["spawn"]
	var exit_cell: Vector2i = data["exit"]
	if spawn == exit_cell:
		return false
	var used: Dictionary = {spawn: true, exit_cell: true}
	var blockers: Dictionary = {}
	var guardians: int = 0
	for group: String in ["ores", "enemies", "chests"]:
		if not data.get(group) is Array:
			return false
		for entry: Variant in data[group]:
			var cell_value: Variant = entry
			if group != "chests":
				if not entry is Dictionary:
					return false
				cell_value = entry.get("cell")
				if typeof(entry.get("hp")) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(entry["hp"])) or entry["hp"] <= 0:
					return false
				if group == "ores" and entry.get("kind") not in ["copper", "iron", "crystal"]:
					return false
				if group == "enemies":
					if entry.get("kind") not in ["slime", "bat", "machine", "guardian"]:
						return false
					if entry["kind"] == "guardian":
						guardians += 1
			if not _valid_cell(cell_value, tiles) or used.has(cell_value):
				return false
			used[cell_value] = true
			blockers[cell_value] = true
	if data.has("floor_index"):
		if typeof(data["floor_index"]) != TYPE_INT or data["floor_index"] < 1:
			return false
		var expected_guardians: int = 1 if data["floor_index"] % 4 == 0 else 0
		if guardians != expected_guardians:
			return false
	var reachable: Dictionary = _flood(tiles, spawn)
	if reachable["ordered"].size() != floor_count:
		return false
	var unobstructed: Dictionary = _flood(tiles, spawn, blockers)
	return unobstructed["parents"].has(exit_cell)
