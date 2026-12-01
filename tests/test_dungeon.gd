extends SceneTree
## Run: godot --headless --path . --script tests/test_dungeon.gd

const Generator = preload("res://scripts/dungeon_generator.gd")


func _initialize() -> void:
	var started: int = Time.get_ticks_msec()
	var memory_before: int = OS.get_static_memory_usage()
	var generated: int = 0
	var fingerprints: Dictionary = {}
	for seed_index in range(200):
		var world_seed: int = seed_index * 104729 - 99991
		for floor_index in range(1, 13):
			var floor_data: Dictionary = Generator.generate(world_seed, floor_index)
			if not _check(Generator.validate_floor(floor_data), "Invalid floor: seed=%d floor=%d" % [world_seed, floor_index]):
				return
			var repeated: Dictionary = Generator.generate(world_seed, floor_index)
			if not _check(var_to_str(floor_data) == var_to_str(repeated), "Generation is not deterministic"):
				return
			if not _check(not floor_data["ores"].is_empty() and floor_data["chests"].size() == 2, "Missing guaranteed resources"):
				return
			var expected_ore: String = "copper" if floor_index < 5 else ("iron" if floor_index < 8 else "crystal")
			var found_ore: bool = false
			for ore: Dictionary in floor_data["ores"]:
				found_ore = found_ore or ore["kind"] == expected_ore
			if not _check(found_ore, "Missing resource appropriate to depth"):
				return
			if floor_index == 1:
				fingerprints[var_to_str(floor_data["tiles"])] = true
			generated += 1
	if not _check(fingerprints.size() >= 190, "Insufficient layout diversity"):
		return
	for world_seed: int in [-9223372036854775807, -1, 0, 9223372036854775807]:
		for floor_index: int in [1, 4, 12, 100, 1000, 2147483647]:
			var endless_floor: Dictionary = Generator.generate(world_seed, floor_index, true)
			if not _check(Generator.validate_floor(endless_floor), "Invalid endless floor at %d" % floor_index):
				return
			generated += 1
	var sample: Dictionary = Generator.generate(42, 4)
	var malformed: Dictionary = sample.duplicate(true)
	malformed["exit"] = malformed["spawn"]
	if not _check(not Generator.validate_floor(malformed), "Validator accepted overlapping staircase"):
		return
	malformed = sample.duplicate(true)
	malformed["tiles"][0][0] = 1
	if not _check(not Generator.validate_floor(malformed), "Validator accepted open border"):
		return
	malformed = sample.duplicate(true)
	malformed["enemies"].clear()
	if not _check(not Generator.validate_floor(malformed), "Validator accepted missing guardian"):
		return
	malformed = sample.duplicate(true)
	malformed["ores"][0]["cell"] = malformed["spawn"]
	if not _check(not Generator.validate_floor(malformed), "Validator accepted overlapping content"):
		return
	if not _check(not Generator.validate_floor({}), "Validator accepted empty data"):
		return
	if not _check(Generator.generate(1, -7)["floor_index"] == 1 and Generator.generate(1, 99)["floor_index"] == 12, "Campaign floor normalization failed"):
		return
	print("PASS: %d floors, 2400 deterministic repeats, %d distinct layouts, malformed data checks; %d ms; static-memory delta %d KiB" % [generated, fingerprints.size(), Time.get_ticks_msec() - started, (OS.get_static_memory_usage() - memory_before) / 1024])
	quit(0)


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true
