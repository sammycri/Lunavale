extends SceneTree
## Source/runtime adapter proof. Uses actual World collision/navigation/movement,
## not Main input, damage, rewards, art, Save4 migration or normal publication.
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec = preload("res://scripts/generation/dungeon_layout_codec.gd")
const Proof = preload("res://scripts/generation/dungeon_proof_session.gd")
const View = preload("res://scripts/generation/dungeon_floor_view.gd")
const WORLD_PATH := "res://scripts/world.gd"
const Grid = preload("res://scripts/world_grid.gd")
const REFERENCE := "res://docs/evidence/e1_tile_alignment_20261022/dungeon_v1_reference01.json"
const REFERENCE_SHA := "9b34ff5114bd5a48284c35d6a5cfae3d48942bcb54326d10e5652e1521a8177b"
var checks := 0
var failures: Array[String] = []
var output_root := ""
var file_receipts: Array[Dictionary] = []
var v1_count := 0
var route_steps := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func _hashes() -> Dictionary:
	var result := {}
	for path: String in ["res://project.godot", "res://scripts/game_state.gd", "res://scripts/main.gd", "res://scripts/world.gd", "res://scripts/dungeon_persistence.gd", "res://scripts/dungeon_generator.gd", "res://scripts/generation/dungeon_generator_dispatch.gd", "res://scripts/generation/dungeon_generator_v1.gd", "res://scripts/generation/dungeon_generator_v2.gd", "res://scripts/generation/dungeon_layout_codec.gd", "res://scripts/generation/dungeon_proof_session.gd", "res://scripts/generation/dungeon_floor_view.gd", "res://assets/art/action_v6/mining_publication.json", "res://assets/art/kit_v1/manifest.json", "res://tests/test_dungeon_floor_view.gd", REFERENCE]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("One explicit fresh --evidence-root required")
			quit(2)
			return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or output_root.length() < 20 or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use fresh bounded project evidence")
		quit(2)
		return
	var before := _hashes()
	var game: Node = root.get_node("Game")
	var game_before: String = JSON.stringify(game.pack(), "", true, true)
	_test_v1()
	_test_v2()
	_check(game_before == JSON.stringify(game.pack(), "", true, true), "Game pack/RNG/progress unchanged by adapter and proof file operations")
	var after := _hashes()
	_check(before == after, "All protected and executed sources stable")
	if DirAccess.make_dir_recursive_absolute(output_root) != OK:
		push_error("Evidence creation failed")
		quit(2)
		return
	var report := {"schema": "lv_dungeon_floor_view_gate_1", "passed": failures.is_empty(), "checks": checks, "failures": failures, "v1_reference_cases": v1_count, "world_move_actor_route_steps": route_steps, "file_receipts": file_receipts, "hashes_before": before, "hashes_after": after, "scope": "Canonical layout projection and isolated disk roundtrip through actual World collision/AStar/move_actor. HP deltas are supplied by test, not Main mining or Game rewards. No InputEvents, graphics, Save4 migration, normal consumers, art or V2 distribution publication."}
	var output := FileAccess.open(output_root + "/report.json", FileAccess.WRITE)
	if output == null:
		push_error("Evidence write failed")
		quit(2)
		return
	output.store_string(JSON.stringify(report, "\t", true, true) + "\n")
	output.close()
	print("Dungeon floor view: %d checks, %d failures" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _test_v1() -> void:
	if not _check(FileAccess.get_sha256(REFERENCE) == REFERENCE_SHA, "Preserved V1 corpus hash"):
		return
	var reference: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	for row: Dictionary in reference.cases:
		var generated: Dictionary = Dispatch.generate(1, row.effective_seed, int(row.effective_floor), row.endless)
		var encoded: Dictionary = Codec.encode(generated.spec, int(row.day), row.example_record.resource_hp, row.example_record.removed)
		if not _check(encoded.valid, "V1 source encodes " + str(row.case_id)):
			continue
		var view: Dictionary = View.prepare(_json(encoded.envelope), generated.spec, int(row.day))
		if not _check(view.valid, "V1 view accepts exact external context " + str(row.case_id)):
			continue
		v1_count += 1
		_check(JSON.stringify(view.data, "", true, true) == row.canonical_layout_json and view.digest == row.layout_digest, "V1 native canonical bytes and digest untouched")
		_check(view.roster.size() == row.entities.size(), "Every V1 ore/chest/enemy keeps ordinal roster")
		for entry: Dictionary in view.resources:
			_check(entry.tile_size == Vector2i.ONE and entry.pos == Grid.center(entry.tile_origin), "V1 resource retains one-cell placement")
			_check(not row.example_record.removed.has(entry.id), "Removed V1 resource excluded before World projection")
			_check(entry.hp == int(row.example_record.resource_hp.get(entry.id, view.roster[entry.id].initial_hp)), "V1 partial HP retains its exact ID")
		for enemy: Dictionary in view.enemies:
			_check(enemy.tile_size == Vector2i.ONE and enemy.pos == Grid.center(enemy.tile_origin) and not row.example_record.removed.has(enemy.id), "V1 enemy adapter preserves position and removal")
		_check(view.spawn == Grid.center(view.data.spawn) and view.exit == Grid.center(view.data.exit), "V1 spawn and exit preserve native cells")

func _test_v2() -> void:
	var generated: Dictionary = Dispatch.generate(2, "82424", 1, false, ["copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	if not _check(generated.valid, "Canonical proof floor generates with symbolic copper capabilities"):
		return
	var proof := Proof.new()
	if not _check(proof.create(generated.spec, 3).valid, "Proof session creates with exact external spec/day"):
		return
	var state: Dictionary = proof.snapshot()
	var initial: Dictionary = _view(state)
	if not _check(initial.valid, "V2 envelope projects every entity family"):
		return
	_check(initial.data == generated.data and initial.digest == generated.digest, "Projection does not insert .cell or alter canonical layout")
	var target := {}
	for entry: Dictionary in initial.resources:
		if entry.kind == "copper" and entry.tile_size == Vector2i(2, 2):
			target = entry
			break
	if not _check(not target.is_empty() and target.hp == 2, "Generated copper2x2 exists without inserting or moving entities"):
		return
	var id: String = target.id
	var origin: Vector2i = target.tile_origin
	for entry: Dictionary in initial.resources:
		_check(entry.pos == Vector2(entry.tile_origin) * 32.0 + Vector2(entry.tile_size) * 16.0, "V2 full footprint center, including chest")
		_check(initial.roster[entry.id].hp == entry.hp, "One projected HP authority per ordinal")
	for enemy: Dictionary in initial.enemies:
		_check(enemy.pos == Vector2(enemy.tile_origin) * 32.0 + Vector2(enemy.tile_size) * 16.0 and enemy.max_hp == initial.roster[enemy.id].initial_hp, "Enemy projection uses V2 pos rather than nonexistent .cell")
	var world: Node = _world(initial)
	_assert_cells(world, initial.resources, origin, id, 2)
	var actor: Vector2 = initial.spawn
	for cell: Vector2i in generated.data.protected_route:
		var destination := Grid.center(cell)
		_check(world.walkable(destination), "Protected route supports actual continuous-body collision")
		actor = world.move_actor(actor, destination - actor)
		_check(actor.distance_to(destination) < 0.0001, "Actual World.move_actor traverses canonical protected route")
		route_steps += 1
	_check(actor == initial.exit, "Continuous-body route reaches canonical exit")
	world.free()
	_check(proof.replace_deltas(state.context, {id: 1}, {}).valid, "Test supplies one partial HP delta under complete context")
	var path := Proof.OWNED_PREFIX + "world_%d_%d/floor.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not _check(proof.save_file(path).valid, "Partial damage writes real owned file"):
		return
	file_receipts.append({"stage": "partial", "path": path, "sha256": FileAccess.get_sha256(path)})
	var reopened := Proof.new()
	if not _check(reopened.load_file(path, generated.spec, 3).valid, "Fresh session reopens actual partial file"):
		return
	var partial: Dictionary = _view(reopened.snapshot())
	world = _world(partial)
	_assert_cells(world, partial.resources, origin, id, 1)
	world.free()
	var snapshot: Dictionary = reopened.snapshot()
	_check(reopened.replace_deltas(snapshot.context, {}, {id: true}).valid, "Another cell's same entity is removed under the same full context")
	if not _check(reopened.save_file(path).valid, "Depletion replaces its owned file transactionally"):
		return
	file_receipts.append({"stage": "removed", "path": path, "sha256": FileAccess.get_sha256(path)})
	var final_session := Proof.new()
	if not _check(final_session.load_file(path, generated.spec, 3).valid, "Fresh session reopens removed state"):
		return
	var final: Dictionary = _view(final_session.snapshot())
	world = _world(final)
	for y: int in range(2):
		for x: int in range(2):
			var cell := origin + Vector2i(x, y)
			_check(Grid.resource_at(final.resources, cell).status == "empty" and not world.navigation.is_point_solid(cell) and world.walkable(Grid.center(cell)), "Reload frees each of the four cells without a ghost owner")
			var position := Grid.center(cell)
			_check(world.move_actor(position, Vector2(1, 0)) == position + Vector2(1, 0), "Actual body can move within the released footprint")
	world.free()
	_check(final.roster[id].removed and final.roster[id].hp == 0 and final.resources.size() == initial.resources.size() - 1, "Removal projects one roster ID and removes exactly one instance")
	for other: String in initial.roster:
		if other != id:
			_check(initial.roster[other] == final.roster[other], "Neighbors/chests/enemies retain exact state")
	var foreign: Dictionary = Dispatch.generate(2, "82424", 1, false, ["stone/1x1", "copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	var foreign_envelope: Dictionary = Codec.encode(foreign.spec, 3)
	_check(Codec.decode(foreign_envelope.envelope).valid, "Foreign specification is internally canonical")
	var rejected: Dictionary = View.prepare(foreign_envelope.envelope, generated.spec, 3)
	_check(not rejected.valid and rejected.reason_code == "floor_context_mismatch" and rejected.resources.is_empty() and rejected.roster.is_empty(), "Same-identity foreign capacities refuse before any partial view")
	var encoded: Dictionary = Codec.encode(generated.spec, 3)
	_check(not View.prepare(encoded.envelope, generated.spec, 4).valid, "Wrong external day cannot reuse ordinal view")
	var malformed: Dictionary = encoded.envelope.duplicate(true)
	malformed.layout.enemies[0].pos = [0, 0]
	_check(not View.prepare(malformed, generated.spec, 3).valid, "Corrupted enemy placement rejects entire floor")
	var frozen: String = JSON.stringify(encoded.envelope, "", true, true)
	var detached: Dictionary = View.prepare(encoded.envelope, generated.spec, 3)
	detached.resources[0].hp = 999
	detached.data.ores[0].hp = 999
	_check(JSON.stringify(encoded.envelope, "", true, true) == frozen and View.prepare(encoded.envelope, generated.spec, 3).resources[0].hp == 2, "Mutable World view does not alias persisted canonical data")

func _json(value: Dictionary) -> Variant:
	return JSON.parse_string(JSON.stringify(value, "", true, true))

func _view(state: Dictionary) -> Dictionary:
	var encoded: Dictionary = Codec.encode(state.spec, int(state.day), state.resource_hp, state.removed)
	return View.prepare(_json(encoded.envelope), state.spec, int(state.day))

func _world(view: Dictionary) -> Node:
	# Load after SceneTree autoload initialization; a --script static preload of
	# World resolves its Game global too early on this Godot startup path.
	var world: Node = load(WORLD_PATH).new()
	world.region = "mine"
	world.data = view.data.duplicate(true)
	world.bounds = view.bounds
	world.resources = view.resources.duplicate(true)
	world.navigation.region = Rect2i(0, 0, int(view.data.width), int(view.data.height))
	world.navigation.cell_size = Vector2(32, 32)
	world.navigation.offset = Vector2(16, 16)
	world.navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	world.navigation.update()
	world.refresh_resource_navigation()
	return world

func _assert_cells(world: Node, resources: Array, origin: Vector2i, id: String, hp: int) -> void:
	for y: int in range(2):
		for x: int in range(2):
			var cell := origin + Vector2i(x, y)
			var selected: Dictionary = Grid.resource_at(resources, cell)
			_check(selected.valid and selected.status == "found" and selected.resource.id == id and selected.resource.hp == hp, "All four cells select the same persisted HP pool")
			_check(world.navigation.is_point_solid(cell) and not world.walkable(Grid.center(cell)), "World AStar and actual body collision reserve the full footprint")
