extends SceneTree
## Actual isolated proof files and externally pinned context; no Game gameplay,
## migration, renderer, personal save, production distribution, or art approval.
const Proof = preload("res://scripts/generation/dungeon_proof_session.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
var checks := 0
var failures: Array[String] = []
var output_root := ""
var owned_root := ""
var observations: Array[Dictionary] = []
var retained_files: Array[String] = []
var source_before: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
	return condition

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="):
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only --evidence-root is supported")
			quit(1)
			return
	var token: String = "%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if output_root.is_empty():
		output_root = "res://test-results/dungeon_v2_proof_" + token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a NEW bounded test-results directory")
		quit(1)
		return
	owned_root = Proof.OWNED_PREFIX + token
	if DirAccess.dir_exists_absolute(owned_root):
		push_error("Proof namespace must be fresh")
		quit(1)
		return
	source_before = _hashes()
	var generated: Dictionary = Dispatch.generate(2, "82424", 1, false, ["copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	if not _check(generated.valid, "Canonical seeded V2 floor generated with explicit capacities"):
		_finish()
		return
	var spec: Dictionary = generated.spec
	var original = Proof.new()
	if not _check(original.create(spec, 1).valid, "Create isolated proof session"):
		_finish()
		return
	var initial: Dictionary = original.snapshot()
	_check(initial.data == generated.data and initial.spec == spec, "Native canonical floor and full spec preserved")
	_check(initial.resource_hp.is_empty() and initial.removed.is_empty(), "Fresh proof has no deltas")
	_check(initial.context.native_layout_digest == generated.digest and initial.context.day == 1, "External context pins immutable digest and day")
	var large_index := -1
	for index: int in range(initial.data.ores.size()):
		if initial.data.ores[index].tile_size == Vector2i(2, 2):
			large_index = index
			break
	if not _check(large_index >= 0, "Canonical floor contains a real generated 2x2 reservation"):
		_finish()
		return
	var large: Dictionary = initial.data.ores[large_index]
	var id: String = _ore_id(initial, large_index)
	var first_cell: Vector2i = large.tile_origin
	var opposite_cell: Vector2i = first_cell + Vector2i.ONE
	_check(large.hp == 2 and large.kind == "copper", "Generated large copper initially has HP2; not inserted stone art")
	_check(_id_at(initial, first_cell) == id and _id_at(initial, opposite_cell) == id, "Opposite cells resolve to one canonical ordinal")
	_check(_live_cells(initial, id).size() == 4, "Single entity reserves four cells")
	var partial: Dictionary = {id: 1}
	_check(original.replace_deltas(initial.context, partial, {}).valid, "Caller supplies valid shared HP2-to-1 delta")
	var in_memory: Dictionary = original.snapshot()
	_check(in_memory.resource_hp == partial and in_memory.removed.is_empty(), "Only one shared partial HP record exists")
	_check(in_memory.data == initial.data, "Applying deltas does not rewrite canonical floor or initial HP")
	var path: String = owned_root + "/session.json"
	if not _check(original.save_file(path).valid, "Write proof envelope to actual owned user file"):
		_finish()
		return
	retained_files.append(path)
	var partial_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var partial_sha: String = FileAccess.get_sha256(path)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	_check(parsed is Dictionary and parsed.proof_schema == Proof.SCHEMA and parsed.layout_envelope.codec_schema == Codec.SCHEMA, "Disk file contains explicit proof envelope plus real layout codec")
	var reopened = Proof.new()
	if not _check(reopened.load_file(path, spec, 1).valid, "New proof instance actually reopens existing JSON file"):
		_finish()
		return
	var after_load: Dictionary = reopened.snapshot()
	_check(after_load == in_memory, "Actual file roundtrip preserves native vectors, context and exact shared deltas")
	_check(_id_at(after_load, opposite_cell) == id and after_load.resource_hp[id] == 1, "Opposite cell retains the same shared HP1 after reopen")
	_check(FileAccess.get_sha256(path) == partial_sha, "Load is read-only")
	_check(reopened.replace_deltas(after_load.context, {}, {id: true}).valid, "Caller supplies HP1-to-removed at same ID via another cell")
	var removed: Dictionary = reopened.snapshot()
	_check(removed.resource_hp.is_empty() and removed.removed == {id: true}, "Removal eliminates partial HP and occurs once per entity")
	_check(_live_cells(removed, id).is_empty(), "All four cells released by removal")
	var untouched_index: int = 0 if large_index != 0 else 2
	var untouched: String = _ore_id(removed, untouched_index)
	_check(not removed.resource_hp.has(untouched) and not removed.removed.has(untouched) and _live_cells(removed, untouched).size() > 0, "Neighbor entity remains intact")
	_check(reopened.save_file(path).valid, "Verified load acquires exact-byte ownership for atomic second save")
	var third = Proof.new()
	_check(third.load_file(path, spec, 1).valid and third.snapshot() == removed, "Second disk roundtrip preserves complete removal")
	_check(not FileAccess.file_exists(path + ".pending") and not FileAccess.file_exists(path + ".previous"), "Successful rename transaction leaves no sidecars")
	_check(original.save_file(path).get("reason_code") == "existing_file_changed", "Stale original instance cannot overwrite newer progress")
	var pristine_file: String = owned_root + "/partial_snapshot.json"
	_write_bytes(pristine_file, partial_bytes)
	_guard_deltas(third, spec, initial, id)
	_guard_files(third, spec, pristine_file, path, initial)
	observations.append({"identity": initial.context.identity, "digest": generated.digest, "large_id": id, "origin": [first_cell.x, first_cell.y], "size": [2, 2], "first_cell": [first_cell.x, first_cell.y], "opposite_cell": [opposite_cell.x, opposite_cell.y], "initial_hp": 2, "partial_hp": 1, "removed": true, "file": path, "partial_file_sha256": partial_sha, "removed_file_sha256": FileAccess.get_sha256(path), "scope": "Proof delta persistence only. No real tool strike, navigation, reward or visual contact is claimed by this test."})
	_finish()

func _guard_deltas(session: RefCounted, spec: Dictionary, initial: Dictionary, id: String) -> void:
	var before: Dictionary = session.snapshot()
	var wrong: Dictionary = initial.context.duplicate(true)
	wrong.day = 2
	_check(not session.replace_deltas(wrong, {id: 1}, {}).valid and session.snapshot() == before, "Wrong external context rejects without partial mutation")
	for bad_hp: Variant in [0, 2, -1, 1.5, true, "1"]:
		_check(not session.replace_deltas(initial.context, {id: bad_hp}, {}).valid and session.snapshot() == before, "Invalid partial HP refuses atomically: " + str(bad_hp))
	_check(not session.replace_deltas(initial.context, {id: 1}, {id: true}).valid and session.snapshot() == before, "Conflicting HP/removal refuses atomically")
	_check(not session.replace_deltas(initial.context, {"ore:2:1:false:0": 1}, {}).valid and session.snapshot() == before, "Alien day ordinal cannot attach")
	_check(not session.replace_deltas(initial.context, {}, {"ore:1:1:false:999": true}).valid and session.snapshot() == before, "Unknown ordinal cannot attach")
	_check(not session.create({"generator_version": 3}, 1).valid and session.snapshot() == before, "Unsupported generator does not replace existing session")
	var detached: Dictionary = session.snapshot()
	detached.resource_hp["alien"] = 5
	detached.data.ores.clear()
	_check(session.snapshot() == before, "Snapshot is deep detached; caller cannot mutate canonical session")
	var empty = Proof.new()
	_check(not empty.save_file(owned_root + "/empty.json").valid and not empty.replace_deltas({}, {}, {}).valid, "Uninitialized session cannot save or accept deltas")
	var future: Dictionary = spec.duplicate(true)
	future.generator_version = 9
	_check(not Proof.make_context(future, 1).valid, "Unknown generation has no inferred default")

func _guard_files(session: RefCounted, spec: Dictionary, partial_path: String, active_path: String, initial: Dictionary) -> void:
	var before: Dictionary = session.snapshot()
	var original_sha: String = FileAccess.get_sha256(active_path)
	var foreign_generated: Dictionary = Dispatch.generate(2, "82424", 1, false, ["stone/1x1", "copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	if _check(foreign_generated.valid, "Foreign coherent floor supports extra unused capacity"):
		var foreign = Proof.new()
		_check(foreign.create(foreign_generated.spec, 1).valid, "Foreign session is independently valid")
		var foreign_snapshot: Dictionary = foreign.snapshot()
		_check(foreign_snapshot.context.identity == initial.context.identity and foreign_snapshot.context.native_layout_digest != initial.context.native_layout_digest, "Same textual identity still has distinct full spec/digest")
		var foreign_path: String = owned_root + "/foreign_coherent.json"
		_check(foreign.save_file(foreign_path).valid, "Foreign coherent envelope written through same real codec")
		retained_files.append(foreign_path)
		var foreign_sha: String = FileAccess.get_sha256(foreign_path)
		_check(not session.load_file(foreign_path, spec, 1).valid and session.snapshot() == before, "Load rejects same-identity foreign capacities before applying deltas")
		_check(FileAccess.get_sha256(foreign_path) == foreign_sha and FileAccess.get_sha256(active_path) == original_sha, "Refused foreign load changes neither source nor existing owned file")
		_check(not session.replace_deltas(foreign_snapshot.context, {}, {}).valid and session.snapshot() == before, "Foreign context cannot associate even an empty delta set")
		_check(not session.save_file(foreign_path).valid and FileAccess.get_sha256(foreign_path) == foreign_sha, "Valid foreign existing file cannot be overwritten without explicit load")
	for day: int in [0, 2]:
		_check(not session.load_file(partial_path, spec, day).valid and session.snapshot() == before, "Wrong expected day load refuses atomically: " + str(day))
	var wrong_seed: Dictionary = spec.duplicate(true)
	wrong_seed.effective_seed = "82425"
	_check(not session.load_file(partial_path, wrong_seed, 1).valid and session.snapshot() == before, "Wrong expected seed cannot remap ordinal HP")
	var document: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(partial_path))
	var bad: Dictionary = document.duplicate(true)
	bad.proof_schema = "future_proof"
	_mutant(session, spec, before, bad, "unknown_proof")
	bad = document.duplicate(true)
	bad.proof_schema = 123
	_mutant(session, spec, before, bad, "nonnumeric_proof_schema_type")
	bad = document.duplicate(true)
	bad.layout_envelope.spec.generator_version = 3
	_mutant(session, spec, before, bad, "unknown_generator")
	bad = document.duplicate(true)
	bad.layout_envelope.resource_hp = {"ore:1:1:false:999": 1}
	_mutant(session, spec, before, bad, "alien_delta")
	bad = document.duplicate(true)
	bad.context.spec.capability_keys.append("stone/1x1")
	_mutant(session, spec, before, bad, "outer_context_changed")
	var other_day: Dictionary = Codec.encode(spec, 2)
	_check(other_day.valid, "Foreign inner-day codec is valid before transplant")
	bad = document.duplicate(true)
	bad.layout_envelope = other_day.envelope
	_mutant(session, spec, before, bad, "inner_day_changed")
	bad = document.duplicate(true)
	bad.extra = true
	_mutant(session, spec, before, bad, "unknown_field")
	var broken_path: String = owned_root + "/broken.json"
	_write_bytes(broken_path, "{not json".to_utf8_buffer())
	var broken_sha: String = FileAccess.get_sha256(broken_path)
	_check(not session.load_file(broken_path, spec, 1).valid and session.snapshot() == before and FileAccess.get_sha256(broken_path) == broken_sha, "Malformed JSON refuses without repair or live mutation")
	_check(not session.load_file(owned_root + "/missing.json", spec, 1).valid and session.snapshot() == before, "Missing file refuses without creating it")
	for path: String in ["user://save.json", "res://project.godot", Proof.OWNED_PREFIX + "../escape.json", Proof.OWNED_PREFIX + "bad\\escape.json"]:
		_check(not session.save_file(path).valid and not session.load_file(path, spec, 1).valid and session.snapshot() == before, "Proof path guard refuses: " + path)
	# Preserve bytes for failed transaction controls; do not simulate an OS
	# disk-full error by claiming a deterministic application guard is one.
	var blocker: String = active_path + ".pending"
	_write_bytes(blocker, "preexisting sidecar; not ours".to_utf8_buffer())
	var blocker_sha: String = FileAccess.get_sha256(blocker)
	_check(not session.save_file(active_path).valid and session.snapshot() == before and FileAccess.get_sha256(active_path) == original_sha and FileAccess.get_sha256(blocker) == blocker_sha, "Existing transaction sidecar is preserved and save refuses before writing")
	var directory_target: String = owned_root + "/directory.json"
	_check(DirAccess.make_dir_recursive_absolute(directory_target) == OK, "Create controlled directory-as-target failure fixture")
	_check(not session.save_file(directory_target).valid and session.snapshot() == before and DirAccess.dir_exists_absolute(directory_target), "Directory-as-target write refuses without mutating session or target")
	# Existing file acquired by load, then changed by another writer.
	var changed = Proof.new()
	_check(changed.load_file(partial_path, spec, 1).valid, "Independent instance acquires exact existing bytes")
	var changed_before: Dictionary = changed.snapshot()
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(partial_path)
	bytes.append(32)
	_write_bytes(partial_path, bytes)
	var changed_sha: String = FileAccess.get_sha256(partial_path)
	_check(not changed.save_file(partial_path).valid and changed.snapshot() == changed_before and FileAccess.get_sha256(partial_path) == changed_sha, "Compare-and-swap detects valid JSON changed by another writer and preserves it")
	_check(FileAccess.get_sha256(active_path) == original_sha and session.snapshot() == before, "All failed file controls preserve active progress exactly")

func _mutant(session: RefCounted, spec: Dictionary, before: Dictionary, document: Dictionary, label: String) -> void:
	# Re-hash mutations so validation cannot succeed merely because the test
	# forgot an outer checksum. Inner malformed deltas/context still must refuse.
	if document.get("layout_envelope") is Dictionary:
		var inner: Dictionary = document.layout_envelope
		inner.erase("payload_sha256")
		inner["payload_sha256"] = ("lunavale:dungeon:layout-envelope:1:" + JSON.stringify(inner, "", true, true)).sha256_text()
	document.erase("payload_sha256")
	document["payload_sha256"] = (Proof.HASH_PREFIX + JSON.stringify(document, "", true, true)).sha256_text()
	var path: String = owned_root + "/mutant_" + label + ".json"
	_write_bytes(path, JSON.stringify(document, "", true, true).to_utf8_buffer())
	var before_sha: String = FileAccess.get_sha256(path)
	_check(not session.load_file(path, spec, 1).valid and session.snapshot() == before and FileAccess.get_sha256(path) == before_sha, "Re-hashed invalid proof refuses atomically: " + label)

func _write_bytes(path: String, bytes: PackedByteArray) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _check(file != null, "Write controlled proof fixture: " + path):
		return
	file.store_buffer(bytes)
	file.close()
	if path not in retained_files:
		retained_files.append(path)

func _ore_id(state: Dictionary, index: int) -> String:
	return "ore:%d:%d:%s:%d" % [state.day, state.data.floor_index, str(state.data.endless), index]

func _id_at(state: Dictionary, cell: Vector2i) -> String:
	for index: int in range(state.data.ores.size()):
		var ore: Dictionary = state.data.ores[index]
		if Rect2i(ore.tile_origin, ore.tile_size).has_point(cell):
			return _ore_id(state, index)
	return ""

func _live_cells(state: Dictionary, id: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if state.removed.has(id):
		return result
	for index: int in range(state.data.ores.size()):
		if _ore_id(state, index) != id:
			continue
		var ore: Dictionary = state.data.ores[index]
		for y: int in range(ore.tile_origin.y, ore.tile_origin.y + ore.tile_size.y):
			for x: int in range(ore.tile_origin.x, ore.tile_origin.x + ore.tile_size.x):
				result.append(Vector2i(x, y))
	return result

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in ["res://scripts/generation/dungeon_proof_session.gd", "res://tests/test_dungeon_proof_session.gd", "res://scripts/generation/dungeon_generator_dispatch.gd", "res://scripts/generation/dungeon_layout_codec.gd", "res://scripts/generation/dungeon_generator_v1.gd", "res://scripts/generation/dungeon_generator_v2.gd", "res://scripts/game_state.gd", "res://scripts/world.gd", "res://scripts/dungeon_persistence.gd", "res://scripts/main.gd", "res://scripts/dungeon_generator.gd", "res://assets/art/action_v6/mining_publication.json", "res://project.godot"]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _finish() -> void:
	var after: Dictionary = _hashes()
	_check(after == source_before, "All proof and existing production sources unchanged during execution")
	var files: Array[Dictionary] = []
	for path: String in retained_files:
		files.append({"path": path, "absolute_path": ProjectSettings.globalize_path(path), "sha256": FileAccess.get_sha256(path)})
	var report: Dictionary = {"checks": checks, "failures": failures, "passed": failures.is_empty(), "observations": observations, "owned_root": owned_root, "retained_files": files, "source_before": source_before, "source_after": after, "sources_stable": after == source_before, "scope": "Actual files for isolated V2 proof-session persistence only. Canonical generated copper2x2 and shared ordinal HP/removal deltas roundtrip through real JSON files and a new instance with complete external expected context. No Game/World tool stroke, navigation, rewards, personal save, Save4/5 migration, production generator/capability activation, mineral art, GPU, or E1 completion is asserted. Controlled read/ownership/sidecar/directory errors do not simulate power loss, concurrent filesystem atomicity, disk full, or OS rename failure."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file := FileAccess.open(output_root + "/report.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(report, "\t"))
		file.close()
	else:
		_check(false, "Write proof report")
	print("%s: %d checks; %d failures" % ["PASS_DUNGEON_PROOF_SESSION" if failures.is_empty() else "FAIL_DUNGEON_PROOF_SESSION", checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
