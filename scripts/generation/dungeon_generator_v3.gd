extends RefCounted
## Abismo das Memórias. Pure data and a pinned integer replay stream.

const GENERATOR_VERSION := 3
const MAX_FLOOR := 24
const WIDTH := 40
const HEIGHT := 26
const ROOM_COLUMNS := 3
const ROOM_ROWS := 3
const ROOM_COUNT := ROOM_COLUMNS * ROOM_ROWS
const MODULUS := 2147483647
const MULTIPLIER := 48271
const STEPS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const BIOMES := ["fault", "cistern", "rootvault"]
const ORE_WEIGHTS := {
	"fault": ["copper", "copper", "copper", "iron", "iron", "crystal"],
	"cistern": ["iron", "iron", "iron", "copper", "copper", "crystal"],
	"rootvault": ["crystal", "crystal", "crystal", "iron", "iron", "copper"],
}
const ENEMY_WEIGHTS := {
	"fault": ["slime", "slime", "slime", "bat", "machine"],
	"cistern": ["bat", "bat", "bat", "slime", "machine"],
	"rootvault": ["machine", "machine", "machine", "bat", "slime"],
}
const ORE_HEALTH := {"copper": 2, "iron": 3, "crystal": 4}
const ENEMY_HEALTH := {"slime": 20, "bat": 24, "machine": 36, "guardian": 74}
const ENEMY_GAIN := {"slime": 2, "bat": 2, "machine": 3, "guardian": 6}
const SUPPLIES := {
	"fault": [{"copper": 3, "stew": 1}, {"iron": 2, "fiber": 3}],
	"cistern": [{"iron": 3, "herb": 2}, {"crystal": 1, "stew": 2}],
	"rootvault": [{"crystal": 2, "seed_moonberry": 2}, {"gear": 1, "crystal": 1}],
}

static func generate(input_seed: int, floor_index: int) -> Dictionary:
	if floor_index < 1 or floor_index > MAX_FLOOR:
		return {}
	var seed := posmod(posmod(input_seed, MODULUS - 1) + floor_index * 73856093 + 19349663, MODULUS - 1) + 1
	var stream := {"state": seed}
	var biome: String = BIOMES[posmod(floor_index - 1 + posmod(input_seed, BIOMES.size()), BIOMES.size())]
	var intensity := mini(6, 1 + floori(float(floor_index - 1) / 3.0))
	var tiles := _empty_tiles()
	var rooms := _make_rooms(tiles, biome, stream)
	var start_room := _next(stream, ROOM_COLUMNS)
	var finish_room := ROOM_COUNT - ROOM_COLUMNS + _next(stream, ROOM_COLUMNS)
	_connect_rooms(tiles, rooms, start_room, biome, stream)
	var spawn: Vector2i = _room_center(rooms[start_room])
	var exit: Vector2i = _room_center(rooms[finish_room])
	var return_cell := Vector2i(spawn.x, rooms[start_room].position.y)
	var reserved := _travel_reservations(tiles, rooms, spawn, exit, return_cell)
	var candidates := _placement_cells(tiles, rooms, reserved, spawn, exit, return_cell)
	_shuffle(candidates, stream)

	var ores: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var chests: Array[Vector2i] = []
	var rewards: Array[Dictionary] = []
	var occupied: Dictionary = {}
	# A guard leaves a wide staging space between itself and each staircase.
	if floor_index % 4 == 0:
		_place(enemies, candidates, occupied, "guardian", _enemy_health("guardian", intensity))
	var chest_count := 2 if floor_index % 4 == 0 else 1 + _next(stream, 2)
	for index in range(chest_count):
		var chest := _take_cell(candidates, occupied)
		if chest.x < 0:
			return {}
		chests.append(chest)
		rewards.append(_chest_reward(biome, intensity, floor_index, index, stream))
	var enemy_count := 3 + intensity + _next(stream, 3)
	for index in range(enemy_count):
		var kind: String = _weighted(ENEMY_WEIGHTS[biome], index, stream)
		_place(enemies, candidates, occupied, kind, _enemy_health(kind, intensity))
	var ore_count := 8 + intensity + _next(stream, 4)
	for index in range(ore_count):
		var kind: String = _weighted(ORE_WEIGHTS[biome], index, stream)
		_place(ores, candidates, occupied, kind, ORE_HEALTH[kind])
	return {
		"width": WIDTH, "height": HEIGHT, "tiles": tiles,
		"spawn": spawn, "exit": exit, "return_cell": return_cell,
		"ores": ores, "enemies": enemies, "chests": chests, "chest_rewards": rewards,
		"seed": seed, "floor_index": floor_index, "endless": true, "generator_version": GENERATOR_VERSION,
		"biome": biome, "intensity": intensity,
	}

static func validate_floor(data: Dictionary) -> bool:
	if data.size() != 16 or data.get("generator_version") != GENERATOR_VERSION or data.get("endless") != true:
		return false
	if data.get("biome") not in BIOMES or data.get("intensity") not in range(1, 7) or data.get("floor_index") not in range(1, MAX_FLOOR + 1):
		return false
	if data.get("width") != WIDTH or data.get("height") != HEIGHT or not data.get("tiles") is Array or data.tiles.size() != HEIGHT:
		return false
	var tiles: Array = data.tiles
	var floor_count := 0
	for y in range(HEIGHT):
		if not tiles[y] is Array or tiles[y].size() != WIDTH:
			return false
		for x in range(WIDTH):
			var tile: Variant = tiles[y][x]
			if not tile is int or tile not in [0, 1]:
				return false
			if tile == 1:
				if x == 0 or y == 0 or x == WIDTH - 1 or y == HEIGHT - 1:
					return false
				floor_count += 1
	for key: String in ["spawn", "exit", "return_cell"]:
		if not data.get(key) is Vector2i or not _floor_at(tiles, data[key]):
			return false
	for key: String in ["ores", "enemies", "chests", "chest_rewards"]:
		if not data.get(key) is Array:
			return false
	var landing: Vector2i = data.return_cell
	if data.spawn == landing or data.exit == landing or data.spawn == data.exit:
		return false
	if not _floor_at(tiles, landing) or _floor_at(tiles, landing + Vector2i.UP):
		return false
	if data.ores.size() < 9 or data.ores.size() > 17 or data.enemies.size() < 4 or data.enemies.size() > 12:
		return false
	if data.chests.is_empty() or data.chests.size() != data.chest_rewards.size() or data.chests.size() > 2:
		return false
	var blocked: Dictionary = {}
	for group: String in ["ores", "enemies", "chests"]:
		for record: Variant in data[group]:
			if group == "chests" and not record is Vector2i:
				return false
			if group != "chests" and (not record is Dictionary or not record.get("cell") is Vector2i):
				return false
			var cell: Vector2i = record if group == "chests" else record.cell
			if blocked.has(cell) or not _floor_at(tiles, cell) or cell in [data.spawn, data.exit, landing]:
				return false
			if cell.distance_squared_to(data.spawn) < 9 or cell.distance_squared_to(landing) < 9 or cell.distance_squared_to(data.exit) < 9:
				return false
			blocked[cell] = true
	var reachable := _flood(tiles, data.spawn, blocked)
	if not reachable.has(data.exit) or not reachable.has(landing) or reachable.size() != floor_count - blocked.size():
		return false
	for cell: Vector2i in blocked:
		if not STEPS.any(func(step: Vector2i) -> bool: return reachable.has(cell + step)):
			return false
	for award: Dictionary in data.chest_rewards:
		if award.items.is_empty() or award.money < 0 or award.money > 120:
			return false
	return true

static func digest(data: Dictionary) -> String:
	return ("lunavale:dungeon:v3:" + JSON.stringify(data, "", true, true)).sha256_text()

static func _empty_tiles() -> Array:
	var tiles: Array = []
	for _y in range(HEIGHT):
		var row: Array = []
		row.resize(WIDTH)
		row.fill(0)
		tiles.append(row)
	return tiles

static func _make_rooms(tiles: Array, biome: String, stream: Dictionary) -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	for row in range(ROOM_ROWS):
		for column in range(ROOM_COLUMNS):
			var origin := Vector2i(2 + column * 12, 2 + row * 8) + Vector2i(_next(stream, 3), _next(stream, 2))
			var size := Vector2i(6 + _next(stream, 4), 5 + _next(stream, 2))
			if biome == "cistern":
				size = Vector2i(9 + _next(stream, 2), 5)
			elif biome == "rootvault":
				size = Vector2i(6 + _next(stream, 3), 6)
			var room := Rect2i(origin, size)
			result.append(room)
			for y in range(room.position.y, room.end.y):
				for x in range(room.position.x, room.end.x):
					var corner := x in [room.position.x, room.end.x - 1] and y in [room.position.y, room.end.y - 1]
					if biome == "cistern" or not corner:
						tiles[y][x] = 1
	return result

static func _room_center(room: Rect2i) -> Vector2i:
	return room.position + Vector2i(Vector2(room.size) * 0.5)

static func _connect_rooms(tiles: Array, rooms: Array[Rect2i], first: int, biome: String, stream: Dictionary) -> void:
	var attached: Dictionary = {first: true}
	var used: Dictionary = {}
	var edges: Array[Vector2i] = []
	for room in range(ROOM_COUNT):
		if room % ROOM_COLUMNS < ROOM_COLUMNS - 1:
			edges.append(Vector2i(room, room + 1))
		if room < ROOM_COUNT - ROOM_COLUMNS:
			edges.append(Vector2i(room, room + ROOM_COLUMNS))
	_shuffle(edges, stream)
	while attached.size() < ROOM_COUNT:
		for edge: Vector2i in edges:
			if attached.has(edge.x) == attached.has(edge.y):
				continue
			_carve_corridor(tiles, _room_center(rooms[edge.x]), _room_center(rooms[edge.y]), _next(stream, 2) == 0)
			attached[edge.x] = true
			attached[edge.y] = true
			used[edge] = true
			break
	# Cisterns afford detours around the water. The root vault has a tighter spine.
	var loops := 3 if biome == "cistern" else 2 if biome == "fault" else 1
	for edge: Vector2i in edges:
		if used.has(edge) or loops == 0:
			continue
		_carve_corridor(tiles, _room_center(rooms[edge.x]), _room_center(rooms[edge.y]), _next(stream, 2) == 0)
		loops -= 1

static func _carve_corridor(tiles: Array, start: Vector2i, finish: Vector2i, horizontal_first: bool) -> void:
	var at := start
	while at != finish:
		_carve_lane(tiles, at)
		if (horizontal_first and at.x != finish.x) or at.y == finish.y:
			at.x += 1 if finish.x > at.x else -1
		else:
			at.y += 1 if finish.y > at.y else -1
	_carve_lane(tiles, finish)

static func _carve_lane(tiles: Array, at: Vector2i) -> void:
	for offset: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
		var cell := at + offset
		if cell.x < WIDTH - 1 and cell.y < HEIGHT - 1:
			tiles[cell.y][cell.x] = 1

static func _travel_reservations(tiles: Array, rooms: Array[Rect2i], spawn: Vector2i, exit: Vector2i, landing: Vector2i) -> Dictionary:
	var parents := _flood(tiles, spawn, {})
	var reserved := {spawn: true, exit: true, landing: true}
	var destinations: Array[Vector2i] = [exit, landing]
	for room: Rect2i in rooms:
		destinations.append(_room_center(room))
	for target: Vector2i in destinations:
		var at := target
		while not reserved.has(at) or at == target:
			reserved[at] = true
			if at == spawn:
				break
			at = parents[at]
	return reserved

static func _placement_cells(tiles: Array, rooms: Array[Rect2i], reserved: Dictionary, spawn: Vector2i, exit: Vector2i, landing: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for room: Rect2i in rooms:
		for y in range(room.position.y, room.end.y):
			for x in range(room.position.x, room.end.x):
				# Alternate rows and columns remain an interconnected walking
				# lattice. Every prop has entrance from at least one clear lane,
				# even in a corner where two diagonal props could trap a tile.
				if (x - room.position.x) % 2 == 0 or (y - room.position.y) % 2 == 0:
					continue
				var at := Vector2i(x, y)
				if reserved.has(at) or not _floor_at(tiles, at):
					continue
				if at.distance_squared_to(spawn) >= 9 and at.distance_squared_to(exit) >= 9 and at.distance_squared_to(landing) >= 9:
					result.append(at)
	return result

static func _take_cell(candidates: Array[Vector2i], occupied: Dictionary) -> Vector2i:
	while not candidates.is_empty():
		var at: Vector2i = candidates.pop_back()
		if occupied.has(at):
			continue
		occupied[at] = true
		for step: Vector2i in STEPS:
			occupied[at + step] = true
		return at
	return Vector2i(-1, -1)

static func _place(output: Array[Dictionary], candidates: Array[Vector2i], occupied: Dictionary, kind: String, hp: Variant) -> void:
	var at := _take_cell(candidates, occupied)
	if at.x >= 0:
		output.append({"cell": at, "kind": kind, "hp": hp})

static func _chest_reward(biome: String, intensity: int, level: int, ordinal: int, stream: Dictionary) -> Dictionary:
	var pool: Array = SUPPLIES[biome]
	var items: Dictionary = pool[_next(stream, pool.size())].duplicate()
	if ordinal == 0 and level % 4 == 0:
		items["relic"] = 1
	return {"items": items, "money": 20 + intensity * 7 + _next(stream, 16)}

static func _enemy_health(kind: String, intensity: int) -> float:
	return float(ENEMY_HEALTH[kind] + (intensity - 1) * ENEMY_GAIN[kind])

static func _weighted(weights: Array, ordinal: int, stream: Dictionary) -> String:
	# The first entry establishes local ecology. Others vary with this floor's stream.
	return weights[0] if ordinal == 0 else weights[_next(stream, weights.size())]

static func _flood(tiles: Array, start: Vector2i, blocked: Dictionary) -> Dictionary:
	var parents: Dictionary = {start: start}
	var queue: Array[Vector2i] = [start]
	var cursor := 0
	while cursor < queue.size():
		var at: Vector2i = queue[cursor]
		cursor += 1
		for step: Vector2i in STEPS:
			var next := at + step
			if parents.has(next) or blocked.has(next) or not _floor_at(tiles, next):
				continue
			parents[next] = at
			queue.append(next)
	return parents

static func _floor_at(tiles: Array, cell: Vector2i) -> bool:
	return cell.x > 0 and cell.y > 0 and cell.x < WIDTH - 1 and cell.y < HEIGHT - 1 and tiles[cell.y][cell.x] == 1

static func _shuffle(values: Array, stream: Dictionary) -> void:
	for index in range(values.size() - 1, 0, -1):
		var other := _next(stream, index + 1)
		var previous: Variant = values[index]
		values[index] = values[other]
		values[other] = previous

static func _next(stream: Dictionary, count: int) -> int:
	stream.state = (int(stream.state) * MULTIPLIER) % MODULUS
	return int(stream.state) % count
