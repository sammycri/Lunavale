extends SceneTree
## One-time native capture BEFORE Game5 exists. Never recapture under Game5.
const State = preload("res://scripts/game_state.gd")
const Generator = preload("res://scripts/dungeon_generator.gd")
const Social = preload("res://scripts/social_catalog.gd")
const OLD_GAME_SHA := "f3ae4117b12502cb34421ffa9ef5c382bde867a1522af61a801b9f7a79890d88"
const OLD_GENERATOR_SHA := "505e0b88757d8fada44c646f3dcce376c6a6ce1073f9fdef2ce40416efc07b0e"
var output_root := "res://docs/evidence/e1_save5_20261029/legacy_v4_fixture01"
var checks := 0
var failures: Array[String] = []
var floors: Array[Dictionary] = []
var slot := ""
var state: Node
var before: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func _equal(a: Variant, b: Variant) -> bool:
	return JSON.parse_string(JSON.stringify(a, "", true, true)) == JSON.parse_string(JSON.stringify(b, "", true, true))

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output_root = arg.trim_prefix("--evidence-root=")
		else:
			push_error("Only explicit fresh evidence-root is supported")
			quit(2)
			return
	if not output_root.begins_with("res://docs/evidence/e1_save5_20261029/legacy_v4_fixture") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Capture requires a fresh bounded legacy fixture directory")
		quit(2)
		return
	if State.SAVE_VERSION != 4 or FileAccess.get_sha256("res://scripts/game_state.gd") != OLD_GAME_SHA or FileAccess.get_sha256("res://scripts/dungeon_generator.gd") != OLD_GENERATOR_SHA:
		push_error("Capture refused: the historical Game4/generator bytes are no longer current. Do not regenerate a baseline under Game5.")
		quit(2)
		return
	before = _hashes()
	var global_before := JSON.stringify(root.get_node("Game").pack(), "", true, true)
	slot = "user://tests/save5_compat_capture/%d_%d/legacy.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(slot.get_base_dir()) != OK:
		push_error("Cannot create capture-owned slot")
		quit(2)
		return
	state = State.new()
	state.new_game()
	state.save_override = slot
	state.world_seed = 81427
	state.day = 1
	state.minutes = 733.5
	state.quest_index = 2
	state.money = 345
	state.inventory.merge({"turnip": 9, "seed_carrot": 3, "old_chip": 1, "pet_token": 1}, true)
	state.selected_seed = "seed_carrot"
	state.storage = {"farm_house": {"wood": 7}, "marsh_house": {}}
	state.plots = {"2,3": {"tilled": true, "planted": true, "watered": true, "age": 1, "crop_id": "carrot", "regrowing": false}}
	state.relations = {"celia": 64}
	state.talked_today = {"celia": true}
	state.gifted_today = {"celia": true}
	state.social_events = {str(Social.events("celia")[0].id): 1}
	state.flags = {"talk_celia": true, "harvests": 5, "current_floor": 1, "endless_run": false, "deepest": 2}
	state.outdoor_resource_hp = {"capture_outdoor_wood": 1}
	for level: int in [1, 2]:
		if not _capture_floor(level):
			_finish(global_before)
			return
	# Real pending reward: wallet cannot fit this enemy's money. XP/removal and
	# receipt are committed once by Game, while tangible rewards remain owed.
	state.money = 1000000000
	var enemy_id := "enemy:1:2:false:1"
	var receipt_id: String = "combat:" + state.current_dungeon_namespace() + ":" + enemy_id
	var pending: Dictionary = state.grant_reward(receipt_id, {"source": "combat", "items": {"copper": 2}, "money": 25, "removed_id": enemy_id, "xp": {"combat": 11}}, true)
	_check(pending.success and pending.pending and state.pending_rewards.has(receipt_id) and state.reward_receipts.get(receipt_id, false), "Native Game commits genuine pending reward and receipt")
	_check(state.removed.get(enemy_id, false) and state.skills.combat == 25, "Pending death commits removal and XP once alongside two earlier paid kills")
	var checkpoint: Dictionary = state.pack().duplicate(true)
	state.grant_reward(receipt_id, {"source": "combat", "items": {"copper": 2}, "money": 25, "removed_id": enemy_id, "xp": {"combat": 11}}, true)
	_check(_equal(state.pack(), checkpoint), "Duplicate reward cannot change fixture progress")
	state.rng.state = -1234567890123456789
	state.player_pos = Vector2(624, 432)
	state.play_seconds = 321.25
	state.food_buff = 12.5
	_check(state._validate_save_data(state.pack()) and int(state.pack().version) == 4, "Complete fixture is valid under actual unmodified Game4")
	if not _check(state.save_game(), "Actual Game4 save writes isolated legacy slot"):
		_finish(global_before)
		return
	var raw := FileAccess.get_file_as_string(slot)
	var parsed: Dictionary = JSON.parse_string(raw)
	var expected_pack: Dictionary = state.pack().duplicate(true)
	var reopened := State.new()
	reopened.new_game()
	reopened.save_override = slot
	_check(reopened.load_game() and reopened.last_load_result.reason_code == "loaded" and _equal(reopened.pack(), expected_pack), "Independent Game4 instance loads exact file without recovery or progress loss")
	_check(reopened.rng.state == -1234567890123456789, "Actual JSON roundtrip preserves exact signed RNG string")
	reopened.free()
	_check(FileAccess.get_file_as_string(slot) == raw, "Capturing load is read-only")
	if failures.is_empty():
		DirAccess.make_dir_recursive_absolute(output_root)
		_write(output_root + "/legacy_v4.json", raw)
		var next_floor: Dictionary = Generator.generate(82424, 3, false)
		var expectation := {"schema": "lv_pre_game5_v4_fixture_1", "captured_engine": Engine.get_version_info().string, "source_game_sha256": OLD_GAME_SHA, "source_generator_sha256": OLD_GENERATOR_SHA, "fixture_sha256": raw.sha256_text(), "expected_pack": parsed, "floor_expectations": floors, "unvisited_floor3": {"effective_seed": "82424", "generator_version": 1, "floor": 3, "endless": false, "layout_digest": JSON.stringify(next_floor, "", true, true).sha256_text(), "canonical_layout_json": JSON.stringify(next_floor, "", true, true)}, "fixture_kind": "Actual unmodified Game4 native save, not a post-migration projection. Dungeon damage/removal/reward transactions are real; other authored valid campaign/social/economy fields are explicitly seeded.", "capture_owned_slot": slot}
		_write(output_root + "/expected_progress.json", JSON.stringify(expectation, "\t", true, true) + "\n")
	_finish(global_before)

func _capture_floor(level: int) -> bool:
	state.region = "mine"
	state.flags.current_floor = level
	state.flags.endless_run = false
	var data: Dictionary = Generator.generate(82424, level, false)
	var registration: Dictionary = state.register_dungeon_floor(data, level, false)
	if not _check(registration.valid, "Native Game4 registers generated floor " + str(level)):
		return false
	var prefix := "1:%d:false:" % level
	var partial_id := "ore:" + prefix + "0"
	var removed_id := "ore:" + prefix + "1"
	var target := {"id": partial_id, "kind": str(data.ores[0].kind), "hp": int(data.ores[0].hp)}
	var partial: Dictionary = state.resource_action_result(target, 1, 4.0)
	_check(partial.success and partial.remaining_hp == 1 and not partial.depleted, "Real resource action leaves shared HP1 on floor " + str(level))
	var depleted: Dictionary = state.resource_action_result({"id": removed_id, "kind": str(data.ores[1].kind), "hp": int(data.ores[1].hp)}, 2, 4.0)
	_check(depleted.success and depleted.depleted and state.removed.get(removed_id, false), "Real resource action depletes a different ordinal on floor " + str(level))
	var chest_id := "chest:" + prefix + "0"
	var chest: Dictionary = state.resource_action_result({"id": chest_id, "kind": "chest", "hp": 1}, 1, 0.0)
	_check(chest.success and chest.depleted and state.removed.get(chest_id, false), "Real chest action commits loot/removal on floor " + str(level))
	var enemy_id := "enemy:" + prefix + "0"
	var receipt: String = "combat:" + registration.namespace + ":" + enemy_id
	var reward: Dictionary = state.grant_reward(receipt, {"source": "combat", "items": {"copper": 1}, "money": 5, "removed_id": enemy_id, "xp": {"combat": 7}}, false)
	_check(reward.success and not reward.pending and state.removed.get(enemy_id, false) and state.reward_receipts.get(receipt, false), "Real paid enemy transaction commits receipt/removal on floor " + str(level))
	floors.append({"floor": level, "namespace": registration.namespace, "layout_digest": JSON.stringify(data, "", true, true).sha256_text(), "canonical_layout_json": JSON.stringify(data, "", true, true), "resource_hp": {partial_id: 1}, "removed": {removed_id: true, chest_id: true, enemy_id: true}, "paid_combat_receipt": receipt})
	return failures.is_empty()

func _write(path: String, value: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not _check(file != null, "Create fresh capture artifact " + path):
		return
	file.store_string(value)
	file.close()

func _hashes() -> Dictionary:
	var result := {}
	for path: String in ["res://tests/capture_save_v4_compatibility.gd", "res://scripts/game_state.gd", "res://scripts/dungeon_generator.gd", "res://scripts/dungeon_persistence.gd", "res://scripts/main.gd", "res://scripts/world.gd", "res://project.godot"]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _finish(global_before: String) -> void:
	var after := _hashes()
	_check(before == after, "Historical capture sources remain unchanged")
	_check(global_before == JSON.stringify(root.get_node("Game").pack(), "", true, true), "Autoload Game is not used or mutated for fixture transactions")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report := {"schema": "lv_pre_game5_v4_capture_receipt_1", "passed": failures.is_empty(), "checks": checks, "failures": failures, "engine": Engine.get_version_info().string, "hashes_before": before, "hashes_after": after, "original_slot": slot, "scope": "Actual detached unmodified Game4 save/load before Game5 editing. No personal slot, graphics, combat input or dungeon navigation."}
	_write(output_root + "/capture_report.json", JSON.stringify(report, "\t", true, true) + "\n")
	if state != null:
		state.free()
	print("Legacy V4 capture: %d checks, %d failures" % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
