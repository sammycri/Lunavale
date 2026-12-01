extends SceneTree
## Independent V1/V2 removal/ordinal witness for all three entity families.
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const View = preload("res://scripts/generation/dungeon_floor_view.gd")
var checks := 0
var failures: Array[String] = []
var output_root := ""
var cases: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			push_error("One fresh --evidence-root required")
			quit(2)
			return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use new bounded test-results evidence directory")
		quit(2)
		return
	var before := _hashes()
	for version: int in [1, 2]:
		_case(version)
	var after := _hashes()
	_check(before == after, "All projection, codec, test and normal production sources remain exact")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report := {"schema": "lv_floor_roster_independent_1", "passed": failures.is_empty(), "checks": checks, "failures": failures, "cases": cases, "hashes_before": before, "hashes_after": after, "scope": "Pure independent V1/V2 ore/chest/enemy adapter projection only; no live Game damage, combat, rewards, file migration or visual approval."}
	var file := FileAccess.open(output_root + "/report.json", FileAccess.WRITE)
	if file == null:
		push_error("Cannot write test receipt")
		quit(2)
		return
	file.store_string(JSON.stringify(report, "\t", true, true) + "\n")
	file.close()
	print("Floor roster witness: %d checks, %d failures" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _case(version: int) -> void:
	var generated: Dictionary = Dispatch.generate(version, "82424", 1, false, [] if version == 1 else ["copper/1x1", "copper/2x2"], [] if version == 1 else [Vector2i.ONE, Vector2i(2, 2)])
	if not _check(generated.valid, "Generate canonical version " + str(version)):
		return
	var data: Dictionary = generated.data
	if not _check(data.ores.size() > 1 and not data.chests.is_empty() and not data.enemies.is_empty(), "Witness contains multiple ores, chest and enemy for version " + str(version)):
		return
	var day := 5
	var removed := {"ore:5:1:false:1": true, "chest:5:1:false:0": true, "enemy:5:1:false:0": true}
	var hp := {"ore:5:1:false:0": 1}
	var encoded: Dictionary = Codec.encode(generated.spec, day, hp, removed)
	if not _check(encoded.valid, "Encode independent shared-day ordinal deltas for all families"):
		return
	var serialized := JSON.stringify(encoded.envelope, "", true, true)
	var view: Dictionary = View.prepare(JSON.parse_string(serialized), generated.spec, day)
	if not _check(view.valid, "Version-specific view accepts complete context and three-family deltas"):
		return
	_check(view.data == data and view.digest == generated.digest, "Projection retains complete native canonical layout and digest")
	_check(view.roster.size() == data.ores.size() + data.chests.size() + data.enemies.size(), "Roster retains all original ordinals, including removed entries")
	_check(view.resources.size() == data.ores.size() + data.chests.size() - 2 and view.enemies.size() == data.enemies.size() - 1, "Exactly one ore, one chest and one enemy are excluded from active arrays")
	for id: String in removed:
		_check(view.roster[id].removed and view.roster[id].hp == 0.0, "Removed ordinal remains recorded with HP zero: " + id)
		_check(not _has_id(view.resources, id) and not _has_id(view.enemies, id), "Removed ordinal does not survive as an active entity: " + id)
	_check(view.roster["ore:5:1:false:0"].hp == 1.0 and not view.roster["ore:5:1:false:0"].removed, "Partial ore zero remains distinct from removed chest/enemy zero")
	_check(_has_id(view.resources, "ore:5:1:false:0") and not _has_id(view.enemies, "ore:5:1:false:0"), "Ore zero keeps family-qualified identity")
	for entity: Dictionary in view.resources:
		_check(entity.hp == 1 if entity.id == "ore:5:1:false:0" else entity.hp == int(view.roster[entity.id].initial_hp), "Unrelated resource initial HP is not remapped by same ordinal removal")
	for entity: Dictionary in view.enemies:
		_check(typeof(entity.hp) == TYPE_FLOAT and entity.hp == entity.max_hp and entity.max_hp == view.roster[entity.id].initial_hp, "Remaining enemies preserve their own native floating HP authority")
	var partial_enemy: Dictionary = Codec.encode(generated.spec, day, {"enemy:5:1:false:0": 1}, {})
	_check(not partial_enemy.valid, "Codec refuses to invent unsupported partial combat HP")
	view.enemies.clear()
	view.resources.clear()
	view.data.enemies.clear()
	view.roster.clear()
	_check(JSON.stringify(encoded.envelope, "", true, true) == serialized and data.enemies.size() > 0, "Mutating every projected family cannot mutate serialized input or generated layout")
	cases.append({"generator_version": version, "day": day, "digest": generated.digest, "initial_ores": data.ores.size(), "initial_chests": data.chests.size(), "initial_enemies": data.enemies.size(), "partial_ore": "ore:5:1:false:0", "removed": removed.keys()})

func _has_id(values: Array, id: String) -> bool:
	for value: Dictionary in values:
		if value.id == id:
			return true
	return false

func _hashes() -> Dictionary:
	var result := {}
	for path: String in ["res://tests/test_dungeon_floor_view_roster.gd", "res://scripts/generation/dungeon_floor_view.gd", "res://scripts/generation/dungeon_layout_codec.gd", "res://scripts/generation/dungeon_generator_dispatch.gd", "res://scripts/generation/dungeon_generator_v1.gd", "res://scripts/generation/dungeon_generator_v2.gd", "res://scripts/main.gd", "res://scripts/world.gd", "res://scripts/game_state.gd", "res://scripts/dungeon_persistence.gd", "res://assets/art/action_v6/mining_publication.json", "res://project.godot"]:
		result[path] = FileAccess.get_sha256(path)
	return result
