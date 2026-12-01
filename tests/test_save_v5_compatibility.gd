extends SceneTree
## Independent compatibility gate against a native Game4 file captured BEFORE
## implementation of Game5. Never regenerates its fixture or expected progress.
const State = preload("res://scripts/game_state.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Frozen = preload("res://scripts/generation/dungeon_generator_v1.gd")
const FIXTURE := "res://docs/evidence/e1_save5_20261029/legacy_v4_fixture01/legacy_v4.json"
const EXPECTED := "res://docs/evidence/e1_save5_20261029/legacy_v4_fixture01/expected_progress.json"
const FIXTURE_SHA := "2cbb57671989af116be389883ab76fa45deb84b668a237a516b05259f6efef54"
const EXPECTED_SHA := "ada0df6d6bc49e4602fbc8f739a8f530d1c954363c6b9120c7ef0c4bed97096a"
const CORPUS := "res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const CORPUS_SHA := "9b34ff5114bd5a48284c35d6a5cfae3d48942bcb54326d10e5652e1521a8177b"
const OLD_SPEC_SHA := "d6231b0e0e1466afbc9cba886262ce052f2fc5133ecc43913e34fef13af256dd"
var checks := 0
var failures: Array[String] = []
var output_root := ""
var directory := ""
var state: Node
var changed_count := 0
var cases: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func _on_changed() -> void:
	changed_count += 1

func _equal(a: Variant, b: Variant) -> bool:
	return JSON.parse_string(JSON.stringify(a, "", true, true)) == JSON.parse_string(JSON.stringify(b, "", true, true))

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			push_error("One fresh --evidence-root is required")
			quit(2)
			return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use fresh bounded test-results evidence")
		quit(2)
		return
	var before := _hashes()
	if not _check(State.SAVE_VERSION == 5 and before[FIXTURE] == FIXTURE_SHA and before[EXPECTED] == EXPECTED_SHA and before[CORPUS] == CORPUS_SHA and before["res://tests/test_save_v4.gd"] == OLD_SPEC_SHA, "Actual Game5 and immutable historical fixture, expectations, corpus and original Save4 test"):
		_finish(before)
		return
	directory = "user://tests/save5_compatibility/%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		_check(false, "Create isolated compatibility directory")
		_finish(before)
		return
	state = State.new()
	state.new_game()
	state.changed.connect(_on_changed)
	_test_fixture()
	_test_corpus()
	_test_unknown_context()
	_finish(before)

func _test_fixture() -> void:
	var raw := FileAccess.get_file_as_string(FIXTURE)
	var legacy: Dictionary = JSON.parse_string(raw)
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXPECTED))
	_check(_equal(legacy, expected.expected_pack) and int(legacy.version) == 4, "Captured native V4 bytes equal the preimplementation expected whole pack")
	var path := directory + "/migration.json"
	_write(path, raw)
	state.save_override = path
	if not _check(state.has_save() and state.load_game(), "Actual unmodified V4 file offers Continue and loads through Game5"):
		return
	_check(state.last_load_result.reason_code == "loaded", "Supported legacy load does not use generator-recovery or backup fallback")
	_check(int(state.pack().version) == 5 and int(state.dungeon_state.schema_version) == 2, "Migration produces schema5 with explicit dungeon schema2")
	_check(FileAccess.get_sha256(path) == FIXTURE_SHA, "Load never rewrites original V4 slot")
	_compare_progress(legacy, "Initial legacy load")
	for row: Dictionary in expected.floor_expectations:
		var level := int(row.floor)
		state.flags.current_floor = level
		var data: Dictionary = Frozen.generate(82424, level, false)
		_check(JSON.stringify(data, "", true, true) == row.canonical_layout_json and JSON.stringify(data, "", true, true).sha256_text() == row.layout_digest, "Legacy floor remains exact immutable canonical layout " + str(level))
		var registration: Dictionary = state.register_dungeon_floor(data, level, false)
		if not _check(registration.valid and registration.namespace == row.namespace and state.current_dungeon_namespace() == row.namespace, "Game5 registers same V1 namespace for a migrated floor " + str(level)):
			continue
		var old_record: Dictionary = legacy.dungeon_state.instances[row.namespace]
		for id: String in old_record.resource_hp:
			_check(state.get_resource_hp(id, 2) == int(old_record.resource_hp[id]), "Exact partial HP follows its original registered ordinal " + id)
		for id: String in old_record.removed:
			_check(state.removed.get(id, false), "Exact removed ore/chest/enemy ordinal is projected again " + id)
		var expected_flat: Dictionary = old_record.removed.duplicate(true)
		for id: String in legacy.removed:
			if not id.begins_with("ore:") and not id.begins_with("chest:") and not id.begins_with("enemy:"):
				expected_flat[id] = legacy.removed[id]
		_check(_equal(state.removed, expected_flat), "Flat projection contains only current floor plus exterior removals")
	_compare_progress(legacy, "Revisited legacy floors")
	var before_write: Dictionary = state.pack().duplicate(true)
	if not _check(state.save_game(), "First actual Game5 save rewrites only the owned copy"):
		return
	_check(FileAccess.get_sha256(path + ".bak") == FIXTURE_SHA, "First rewrite preserves exact V4 backup bytes")
	var native5: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(int(native5.version) == 5 and int(native5.dungeon_state.schema_version) == 2, "On-disk primary really uses version5/schema2")
	var reopened := State.new()
	reopened.new_game()
	reopened.save_override = path
	_check(reopened.load_game() and reopened.last_load_result.reason_code == "loaded" and _equal(reopened.pack(), before_write), "A separate Game5 instance reopens whole migrated progress without loss")
	_check(reopened.rng.state == -1234567890123456789 and _equal(reopened.pending_rewards, legacy.pending_rewards) and _equal(reopened.reward_receipts, legacy.reward_receipts), "RNG signed64 and both pending/paid reward ledgers retain exact meaning")
	# The preimplementation expectation includes a floor not yet visited in V4.
	# Opening it must remain V1 for this exploration, even under newer code.
	reopened.flags.current_floor = 3
	var next_data: Dictionary = Frozen.generate(82424, 3, false)
	_check(JSON.stringify(next_data, "", true, true) == expected.unvisited_floor3.canonical_layout_json and JSON.stringify(next_data, "", true, true).sha256_text() == expected.unvisited_floor3.layout_digest, "Unvisited legacy floor3 remains the pre-captured V1 layout")
	var future_registration: Dictionary = reopened.register_dungeon_floor(next_data, 3, false)
	_check(future_registration.valid and str(future_registration.namespace).begins_with("g1:"), "Newly visited floor of migrated exploration remains generator1")
	reopened.free()
	cases.append({"case": "native_v4_to_v5_no_loss", "fixture_sha256": FIXTURE_SHA, "floors_registered": [1, 2], "unvisited_floor_proved": 3, "generator": 1, "original_file_preserved_by_load": true, "v4_backup_preserved_by_first_save": true})

func _compare_progress(legacy: Dictionary, label: String) -> void:
	var actual: Dictionary = state.pack().duplicate(true)
	for key: String in legacy:
		if key not in ["version", "dungeon_state"]:
			_check(actual.has(key) and _equal(actual[key], legacy[key]), label + " preserves entire field " + key)
	_check(state.rng.state == -1234567890123456789, label + " retains exact signed RNG type/value")

func _test_corpus() -> void:
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CORPUS))
	_check(reference.cases.size() == 18, "Preserved corpus has eighteen literal V1 layouts")
	for row: Dictionary in reference.cases:
		var result: Dictionary = Dispatch.generate(1, row.effective_seed, int(row.effective_floor), row.endless)
		_check(result.valid and JSON.stringify(result.data, "", true, true) == row.canonical_layout_json and result.digest == row.layout_digest, "Version dispatcher preserves exact V1 layout/digest " + str(row.case_id))
	cases.append({"case": "preserved_v1_corpus", "count": reference.cases.size(), "scope": "Frozen V1/dispatcher data corpus; not eighteen live Game migrations under out-of-range world seeds."})

func _test_unknown_context() -> void:
	var live: Dictionary = state.pack().duplicate(true)
	var bad: Dictionary = live.duplicate(true)
	bad.dungeon_state.schema_version = 999
	_reject_unpack(bad, "Unknown dungeon schema refuses without mutation")
	bad = live.duplicate(true)
	_check(_change_generator(bad.dungeon_state), "Current schema2 carries explicit generator version")
	_reject_unpack(bad, "Unknown schema2 generator version refuses instead of discarding exploration")
	var path := directory + "/unknown_context.json"
	_write(path, JSON.stringify(bad, "", true, true))
	var raw_sha := FileAccess.get_sha256(path)
	var other := State.new()
	other.new_game()
	other.save_override = path
	var untouched: Dictionary = other.pack().duplicate(true)
	_check(not other.has_save() and not other.load_game() and _equal(other.pack(), untouched), "Unknown schema2 context neither offers Continue nor loads/recover-rerolls a floor")
	var recovery_found := false
	for name: String in DirAccess.get_files_at(directory):
		if "generator-recovery" in name:
			recovery_found = true
	_check(FileAccess.get_sha256(path) == raw_sha and not recovery_found, "Unknown schema2 load preserves source and never creates lossy recovery")
	other.free()
	var future: Dictionary = live.duplicate(true)
	future.version = 6
	path = directory + "/future6.json"
	_write(path, JSON.stringify(future, "", true, true))
	_write(path + ".bak", JSON.stringify(live, "", true, true))
	var future_sha := FileAccess.get_sha256(path)
	state.save_override = path
	changed_count = 0
	_check(not state.has_save() and not state.load_game() and not state.save_game(), "Future6 primary is neither loaded, rolled back to supported backup nor overwritten")
	_check(_equal(state.pack(), live) and changed_count == 0 and FileAccess.get_sha256(path) == future_sha, "Future rejection preserves live progress, signals and original file bytes")
	cases.append({"case": "unknown_context_and_future6", "policy": "Schema2 context is strict: no current-generator fallback, delta erasure or lossy recovery. Future primary cannot silently load older backup."})

func _change_generator(value: Variant) -> bool:
	if value is Dictionary:
		if value.has("generator_version"):
			value.generator_version = 999
			return true
		for key: Variant in value:
			if _change_generator(value[key]):
				return true
	elif value is Array:
		for entry: Variant in value:
			if _change_generator(entry):
				return true
	return false

func _reject_unpack(data: Dictionary, label: String) -> void:
	var before: Dictionary = state.pack().duplicate(true)
	changed_count = 0
	_check(not state.unpack(data) and _equal(state.pack(), before) and changed_count == 0, label)

func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _check(file != null, "Create owned compatibility file " + path):
		return
	file.store_string(text)
	file.close()

func _hashes() -> Dictionary:
	var hashes := {}
	for path: String in [FIXTURE, EXPECTED, CORPUS, "res://tests/test_save_v4.gd", "res://tests/test_save_v5_compatibility.gd", "res://scripts/game_state.gd", "res://scripts/dungeon_persistence.gd", "res://scripts/generation/dungeon_generator_v1.gd", "res://scripts/generation/dungeon_generator_dispatch.gd", "res://scripts/main.gd", "res://scripts/world.gd", "res://project.godot"]:
		hashes[path] = FileAccess.get_sha256(path)
	return hashes

func _finish(before: Dictionary) -> void:
	var after := _hashes()
	_check(before == after, "Fixture, expected corpus, runtime and tests stay byte-identical throughout execution")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report := {"schema": "lv_game5_historical_v4_compatibility_1", "passed": failures.is_empty(), "checks": checks, "failures": failures, "cases": cases, "hashes_before": before, "hashes_after": after, "owned_directory": directory, "scope": "Actual preimplementation Game4 file loads/resaves/reopens through normal Game5 APIs. No personal progress, visual art, platform export or full E1 approval."}
	var file := FileAccess.open(output_root + "/report.json", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t", true, true) + "\n")
		file.close()
	else:
		push_error("Cannot write compatibility receipt")
		quit(2)
		return
	if state != null:
		state.free()
	print("Save5 historical compatibility: %d checks, %d failures" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
