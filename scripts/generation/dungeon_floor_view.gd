extends RefCounted
## Validated instance projection for a future World consumer. No live Game,
## generator selection, reward, save mutation, or artwork is owned here.
## Keep the canonical native layout untouched; adapt all entity families.
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const Grid = preload("res://scripts/world_grid.gd")

static func prepare(envelope: Variant, expected_spec: Dictionary, expected_day: int) -> Dictionary:
	var expected: Dictionary = Codec.encode(expected_spec, expected_day)
	if not expected.valid:
		return _error("expected_context:" + str(expected.reason_code))
	var decoded: Dictionary = Codec.decode(envelope)
	if not decoded.valid:
		return _error("layout:" + str(decoded.reason_code))
	var reference: Dictionary = Codec.decode(expected.envelope)
	# Same ordinal namespace does not imply the same seed/policy/capabilities.
	if decoded.spec != reference.spec or decoded.digest != reference.digest or decoded.identity != reference.identity or int(envelope.day) != expected_day:
		return _error("floor_context_mismatch")
	var data: Dictionary = decoded.data
	var version: int = int(decoded.spec.generator_version)
	var resources: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var roster: Dictionary = {}
	for group: String in ["ores", "chests", "enemies"]:
		var family: String = "ore" if group == "ores" else "chest" if group == "chests" else "enemy"
		for index: int in range(data[group].size()):
			var id := "%s:%d:%d:%s:%d" % [family, expected_day, int(data.floor_index), str(data.endless), index]
			var entry: Variant = data[group][index]
			var origin: Vector2i
			var size := Vector2i.ONE
			var position: Vector2
			var initial_hp: float
			var kind: String
			if version != 2:
				origin = entry if group == "chests" else entry.cell
				position = Grid.center(origin)
				kind = "chest" if group == "chests" else str(entry.kind)
				initial_hp = 1.0 if group == "chests" else float(entry.hp)
			else:
				origin = entry.tile_origin
				size = entry.tile_size
				position = entry.pos
				kind = str(entry.kind)
				initial_hp = float(entry.hp)
			var removed: bool = decoded.removed.get(id, false)
			var hp: float = 0.0 if removed else float(decoded.resource_hp.get(id, initial_hp))
			roster[id] = {"group": group, "ordinal": index, "kind": kind, "initial_hp": initial_hp, "hp": hp, "removed": removed, "tile_origin": origin, "tile_size": size}
			if removed:
				continue
			if group == "enemies":
				enemies.append({"id": id, "kind": kind, "pos": position, "hp": hp, "max_hp": initial_hp, "tile_origin": origin, "tile_size": size})
			else:
				var resource := {"id": id, "kind": kind, "pos": position, "hp": int(hp), "tile_origin": origin, "tile_size": size}
				if version == 3 and group == "chests":
					resource["reward"] = data.chest_rewards[index].duplicate(true)
				resources.append(resource)
	return {"valid": true, "reason_code": "", "data": data.duplicate(true), "resources": resources, "enemies": enemies, "roster": roster, "identity": decoded.identity, "digest": decoded.digest, "spawn": Grid.center(data.spawn), "exit": Grid.center(data.exit), "bounds": Vector2(data.width, data.height) * Grid.SIZE}

static func _error(code: String) -> Dictionary:
	return {"valid": false, "reason_code": code, "data": {}, "resources": [], "enemies": [], "roster": {}}
