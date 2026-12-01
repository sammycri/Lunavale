extends SceneTree
## Simulation integration tests; do not claim these replace a played UI campaign.
## All save writes are redirected to a unique test directory, never the real slot.

const Content = preload("res://scripts/content.gd")

class IsolatedState:
	extends "res://scripts/game_state.gd"
	var test_path: String = ""
	func save_game(path: String = SAVE_PATH) -> bool:
		return super.save_game(test_path if path == SAVE_PATH else path)

var state: IsolatedState
var checks: int = 0
var failures: Array[String] = []
var test_directory: String


func _initialize() -> void:
	test_directory = "user://tests_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(test_directory)
	state = IsolatedState.new()
	state.test_path = test_directory + "/state.json"
	state.new_game()
	_test_farming()
	_test_economy()
	_test_campaign()
	_test_save()
	state.free()
	for filename: String in ["state.json", "state.json.bak", "state.json.tmp"]:
		if FileAccess.file_exists(test_directory + "/" + filename):
			DirAccess.remove_absolute(test_directory + "/" + filename)
	DirAccess.remove_absolute(test_directory)
	if failures.is_empty():
		print("PASS: %d state checks; farming, economy, all 18 quest conditions, persistence and backup recovery. Save sandbox isolated." % checks)
		quit(0)
	else:
		for failure: String in failures:
			push_error(failure)
		print("FAIL: %d failures / %d checks" % [failures.size(), checks])
		quit(1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)


func _test_farming() -> void:
	state.new_game()
	var initial_seeds: int = state.count("seed")
	state.farm_action(Vector2i(1, 1), 0)
	state.farm_action(Vector2i(1, 1), 1)
	state.farm_action(Vector2i(1, 1), 1)
	_check(state.count("seed") == initial_seeds - 1, "Duplicate planting consumed another seed")
	state.sleep_day()
	_check(state.plots["1,1"]["age"] == 0, "Dry crop grew on a sunny day")
	state.farm_action(Vector2i(1, 1), 2)
	state.sleep_day()
	_check(state.plots["1,1"]["age"] == 1, "Watered crop failed to grow")
	state.farm_action(Vector2i(1, 1), 2)
	state.sleep_day()
	_check(state.plots["1,1"]["age"] == 2, "Crop did not mature after two watered days")
	state.farm_action(Vector2i(1, 1), 0)
	_check(state.count("turnip") >= 1 and not state.plots["1,1"]["planted"], "Harvest did not transfer crop exactly once")
	var harvested: int = state.count("turnip")
	state.farm_action(Vector2i(1, 1), 0)
	_check(state.count("turnip") == harvested, "Harvest duplicated crop")
	_check(state.skills["farming"] > 0, "Harvest did not award farming XP")
	state.energy = 0
	state.action_rest = 0
	state.hunger = 0
	state.hp = 40
	state.tick(10)
	_check(state.energy > 0 and state.hp == 40, "Hunger prevented energy regeneration or damaged health")
	state.animal = true
	state.animal_fed = true
	state.sleep_day()
	_check(state.count("egg") == 2 and not state.animal_fed, "Fed animal production incorrect")
	state.sleep_day()
	_check(state.count("egg") == 2, "Unfed animal duplicated production")


func _test_economy() -> void:
	state.new_game()
	var initial_money: int = state.money
	var inventory_before: Dictionary = state.inventory.duplicate(true)
	_check(not state.buy("seed", 1, initial_money + 1), "Purchase allowed without enough money")
	_check(state.money == initial_money and state.inventory == inventory_before, "Failed purchase changed resources")
	_check(not state.buy("seed", 1, -100), "Negative-price purchase creates money")
	_check(not state.consume({"seed": -1}), "Negative ingredient cost creates items")
	state.new_game()
	inventory_before = state.inventory.duplicate(true)
	_check(not state.consume({"seed": 1, "iron": 999}), "Partial ingredient availability accepted")
	_check(state.inventory == inventory_before, "Failed consumption deducted partial ingredients")
	_check(not state.craft("gear"), "Craft succeeded without ingredients")
	state.add("iron", 3)
	state.add("wood", 2)
	_check(state.craft("gear") and state.count("gear") == 1 and state.count("iron") == 0, "Craft transaction failed")
	state.add("old_chip")
	state.add("pet_token")
	_check(not state.sell("old_chip") and not state.sell("pet_token"), "Narrative item was sold")
	state.money = 5000
	for item: String in ["wood", "copper", "iron", "crystal", "gear", "stone"]:
		state.add(item, 100)
	_check(state.upgrade() and state.upgrade() and state.upgrade(), "Equipment progression failed")
	initial_money = state.money
	_check(not state.upgrade() and state.equipment == 3 and state.money == initial_money, "Equipment cap charged a failed upgrade")
	var side: Dictionary = {"id":"test_delivery", "item":"wood", "amount":2, "reward":30, "npc":"bento", "xp_skill":"mining"}
	_check(state.deliver_side(side), "Valid side quest failed")
	initial_money = state.money
	var remaining_wood: int = state.count("wood")
	_check(not state.deliver_side(side) and state.money == initial_money and state.count("wood") == remaining_wood, "Side quest reward was repeatable")
	state.talk("celia")
	var relation: int = state.relations["celia"]
	state.talk("celia")
	_check(state.relations["celia"] == relation, "Repeated daily talk farmed relation")


func _test_campaign() -> void:
	state.new_game()
	var conditions: Array[String] = ["return", "harvest", "rumors", "rony", "mine1", "mine4", "pet", "mine8", "parts", "clovis", "leaves", "water", "echoes", "lineage", "meals", "mine12", "restore", "home"]
	_check(Content.QUESTS.size() == conditions.size(), "Content count differs from 18 expected campaign conditions")
	for index in range(mini(conditions.size(), Content.QUESTS.size())):
		var condition: String = conditions[index]
		_check(state.current_quest().get("condition") == condition, "Quest order mismatch at %d" % index)
		_check(not state.quest_ready(), "Quest %s completed before its triggering action" % condition)
		var progress_before: int = state.quest_index
		_check(not state.complete_quest() and state.quest_index == progress_before, "Incomplete quest advanced")
		match condition:
			"return": state.talk("celia")
			"harvest":
				for x in range(3):
					state.farm_action(Vector2i(x, 2), 0)
					state.farm_action(Vector2i(x, 2), 1)
					state.farm_action(Vector2i(x, 2), 2)
				state.sleep_day()
				for x in range(3): state.farm_action(Vector2i(x, 2), 2)
				state.sleep_day()
				for x in range(3): state.farm_action(Vector2i(x, 2), 0)
			"rumors":
				state.talk("iara")
				state.talk("bento")
			"rony": state.talk("rony")
			"mine1": state.set_flag("deepest", 1)
			"mine4": state.set_flag("boss4")
			"pet":
				state.add("wood", 6)
				state.add("fish")
				_check(state.adopt_pet() and not state.adopt_pet(), "Pet adoption not idempotent")
			"mine8": state.set_flag("boss8")
			"parts":
				for item: String in ["crystal", "iron", "fiber", "gear", "old_chip"]: state.add(item, 6)
				_check(state.repair_clovis() and not state.repair_clovis(), "Clovis repair not idempotent")
			"clovis": state.talk("clovis")
			"leaves":
				state.add("flower", 2)
				state.add("turnip", 3)
				_check(state.shrine("leaves") and not state.shrine("leaves"), "Leaf shrine duplicated")
			"water":
				state.add("fish", 2)
				_check(state.shrine("water"), "Water shrine failed")
			"echoes": _check(state.shrine("echoes"), "Echo shrine failed")
			"lineage": state.talk("clovis")
			"meals": _check(state.donate_meals() and not state.donate_meals(), "Community donation duplicated")
			"mine12": state.set_flag("deepest", 12)
			"restore": state.set_flag("restored")
			"home": state.talk("celia")
		_check(state.quest_ready(), "Quest %s remains blocked after action" % condition)
		_check(state.complete_quest() and state.quest_index == index + 1, "Quest %s did not advance exactly once" % condition)
	_check(state.current_quest().get("condition") == "done", "Endgame was not reached")
	var final_money: int = state.money
	_check(not state.complete_quest() and state.money == final_money, "Final reward can be duplicated")
	_check(state.pet and state.clovis and state.flag("restored"), "Campaign lost required companion/restoration state")


func _test_save() -> void:
	state.new_game()
	state.money = 271
	state.add("fish", 3)
	state.player_pos = Vector2(400, 500)
	state.rng.randf()
	var saved_rng_state: int = state.rng.state
	_check(state.save_game(), "Save write failed")
	state.money = 501
	_check(state.save_game(), "Second save write failed")
	state.new_game()
	_check(state.load_game(state.test_path), "Save reload failed")
	_check(state.money == 501 and state.count("fish") == 3 and state.player_pos == Vector2(400, 500), "Roundtrip changed state")
	_check(state.rng.state == saved_rng_state, "Roundtrip did not preserve RNG state")
	var file := FileAccess.open(state.test_path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	_check(state.load_game(state.test_path) and state.money == 271, "Corrupted primary did not restore valid backup")
	var snapshot: Dictionary = state.pack().duplicate(true)
	var future: Dictionary = snapshot.duplicate(true)
	future["version"] = 999
	_check(not state.unpack(future) and state.pack() == snapshot, "Unknown save schema was accepted or mutated state")
	var malformed: Dictionary = snapshot.duplicate(true)
	malformed["inventory"] = []
	_check(not state.unpack(malformed) and state.pack() == snapshot, "Wrong inventory container was accepted")
	malformed = snapshot.duplicate(true)
	malformed["player_pos"] = ["invalid", 1]
	_check(not state.unpack(malformed) and state.pack() == snapshot, "Invalid position coordinate was accepted or partially applied")
	malformed = snapshot.duplicate(true)
	malformed["inventory"] = {"seed": -10}
	_check(not state.unpack(malformed) and state.pack() == snapshot, "Negative inventory loaded")
	for invalid_field: Dictionary in [
		{"key":"hp", "value":"invalid"},
		{"key":"hunger", "value":NAN},
		{"key":"region", "value":{}},
		{"key":"pet", "value":1},
		{"key":"flags", "value":{"bad":{}}},
		{"key":"plots", "value":{"0,0":{"tilled":true,"planted":true,"watered":false,"age":-1}}},
		{"key":"inventory", "value":{"seed":1.5}},
		{"key":"relations", "value":{"celia":101}},
		{"key":"rng_state", "value":"9999999999999999999999999"},
	]:
		malformed = snapshot.duplicate(true)
		malformed[invalid_field.key] = invalid_field.value
		_check(not state.unpack(malformed) and state.pack() == snapshot, "Malformed %s accepted or partially applied" % invalid_field.key)
	_check(not state.unpack({"version":1}) and state.pack() == snapshot, "Incomplete save schema was accepted")
	_check(not state.save_game(test_directory + "/missing_directory/save.json"), "Save to missing directory incorrectly succeeded")
	_check(state.load_game(state.test_path) and state.money == 271, "Failed write damaged existing backup")
	state.money = 808
	_check(state.save_game(), "Save after backup recovery failed")
	file = FileAccess.open(state.test_path, FileAccess.WRITE)
	file.store_string("{broken_again")
	file.close()
	_check(state.load_game(state.test_path) and state.money == 271, "Saving after corruption destroyed the valid backup")
