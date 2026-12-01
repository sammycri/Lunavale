extends SceneTree
## Validate authored content, not Game's relationship transactions (social_state).
const Social := preload("res://scripts/social_catalog.gd")
const Content := preload("res://scripts/content.gd")
const PROTECTED := ["pet_token", "old_chip"]
const GRADES := ["love", "like", "neutral", "dislike"]
var checks := 0
var failures: Array[String] = []
var event_ids: Dictionary = {}
var titles: Dictionary = {}
var reactions: Dictionary = {}
var responses: Dictionary = {}
var dates: Dictionary = {}
var season_counts := [0, 0, 0, 0]

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)

func _run() -> void:
	# The project autoload initializes a new in-memory Game. It is never saved here;
	# an isolated path also protects the player's slot if a future signal saves it.
	var isolated_path := "user://social_catalog_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	var game := root.get_node_or_null("Game")
	if game != null:
		game.save_override = isolated_path
	var ids: Array[String] = Social.ids()
	_check(ids.size() == Content.NPCS.size() and ids.size() == 24, "The full current cast must have social content")
	var seen: Dictionary = {}
	for npc: Dictionary in Content.NPCS:
		var id: String = npc.id
		_check(ids.has(id) and not seen.has(id), "Missing or duplicate resident: " + id)
		seen[id] = true
		_profile(id)
		_events(id)
	for id: String in ids:
		_check(seen.has(id), "Social catalog invented an NPC outside Content: " + id)
	for count: int in season_counts:
		_check(count == 6, "Birthdays should be spread evenly across the four seasons")
	_check(event_ids.size() == 48 and titles.size() == 48, "All 48 scenes need their own persistent ID and title")
	_check(reactions.size() == 96 and responses.size() == 96, "Gift reactions and scene endings must not reuse stock sentences")
	for unknown: String in ["", "missing_npc", "CELIA", "../celia"]:
		_check(Social.profile(unknown).is_empty() and Social.events(unknown).is_empty(), "Unknown actor must not become another resident: " + unknown)
		_check(Social.gift_grade(unknown, "flower") == "neutral", "Unknown actor grade must be safely neutral")
	ids.clear()
	_check(Social.ids().size() == 24, "Mutating the returned IDs must not change the catalog")
	_check(not FileAccess.file_exists(isolated_path), "A content-only check must not write a save")
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(isolated_path + suffix):
			DirAccess.remove_absolute(isolated_path + suffix)
	for failure: String in failures:
		push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL") + ": %d social catalog checks; %d failures; 24 profiles, 48 scenes, 96 distinct choices. Player save untouched." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)

func _profile(id: String) -> void:
	var profile: Dictionary = Social.profile(id)
	_check(not profile.is_empty() and profile.get("id", "") == id, "Profile identity mismatch: " + id)
	if profile.is_empty():
		return
	var season: Variant = profile.get("birthday_season")
	var day: Variant = profile.get("birthday_day")
	_check(season is int and season >= 0 and season <= 3, "Invalid birthday season: " + id)
	_check(day is int and day >= 1 and day <= 14, "Invalid birthday day: " + id)
	if season is int and season >= 0 and season <= 3:
		season_counts[season] += 1
	var date := "%s/%s" % [season, day]
	_check(not dates.has(date), "A resident's birthday should have room in the calendar: " + id)
	dates[date] = id
	var preferences: Dictionary = {}
	for field: String in ["loved", "liked", "disliked"]:
		var items: Variant = profile.get(field)
		_check(items is Array and items.is_typed() and items.get_typed_builtin() == TYPE_STRING, "Preferences must expose Array[String]: " + id + "/" + field)
		_check(not items.is_empty(), "Every gift grade needs authored preferences: " + id + "/" + field)
		for item: String in items:
			_check(Content.ITEMS.has(item), "Preference references a nonexistent inventory item: " + id + "/" + item)
			_check(item not in PROTECTED, "Narrative item must never be encouraged as a gift: " + id + "/" + item)
			_check(not preferences.has(item), "Gift categories overlap or repeat an item: " + id + "/" + item)
			preferences[item] = {"loved":"love", "liked":"like", "disliked":"dislike"}[field]
	for item: String in Content.ITEMS:
		var expected: String = preferences.get(item, "neutral")
		_check(Social.gift_grade(id, item) == expected, "Gift grading disagrees with the public profile: " + id + "/" + item)
	for unknown: String in ["", "not_an_item", "sword"]:
		_check(Social.gift_grade(id, unknown) == "neutral", "Unknown/noninventory item must not inherit a special preference: " + id)
	var reaction_set: Dictionary = profile.get("reactions", {})
	_check(reaction_set.size() == 4, "Exactly four gift reactions are required: " + id)
	for grade: String in GRADES:
		var text: String = str(reaction_set.get(grade, ""))
		_check(text.length() >= 15 and text.length() <= 210, "Gift reaction must be complete and fit dialogue: " + id + "/" + grade)
		_check(not reactions.has(text), "Repeated gift reaction: " + id + "/" + grade)
		reactions[text] = id
	# UI may freely decorate a profile without poisoning later gifts or birthdays.
	var expected_love: String = profile.loved[0]
	profile.loved.clear()
	profile.reactions.love = "Changed externally"
	profile.birthday_day = 0
	var fresh := Social.profile(id)
	_check(fresh.loved.has(expected_love) and Social.gift_grade(id, expected_love) == "love", "Returned gift lists share mutable catalog storage: " + id)
	_check(fresh.birthday_day >= 1 and fresh.reactions.love != "Changed externally", "Returned nested profile shares storage: " + id)

func _events(id: String) -> void:
	var scenes: Array = Social.events(id)
	_check(scenes.size() == 2, "Resident needs both friendship scenes: " + id)
	for index in range(scenes.size()):
		var scene: Dictionary = scenes[index]
		_check(scene.size() == 5 and scene.has_all(["id", "title", "friendship", "lines", "choices"]), "Scene schema must not include secret rewards or conditions: " + id)
		var event_id: String = scene.get("id", "")
		_check(event_id.begins_with(id + "_") and not event_ids.has(event_id), "Scene ID must be globally unique and owned by its NPC: " + event_id)
		event_ids[event_id] = id
		var title: String = scene.get("title", "")
		_check(title.length() >= 5 and title.length() <= 50 and not titles.has(title), "Scene needs a distinct readable title: " + event_id)
		titles[title] = event_id
		_check(scene.get("friendship") is int and scene.friendship == [40, 80][index], "Events must be ordered at friendship 40 then 80: " + event_id)
		var lines: Array = scene.get("lines", [])
		_check(lines.size() >= 2 and lines.size() <= 4, "Scene should be a short conversation: " + event_id)
		for line: Variant in lines:
			_check(line is String and line.length() >= 15 and line.length() <= 230, "Empty/oversized scene line: " + event_id)
			# These revelations belong to campaign scenes, not early friendship.
			for spoiler: String in ["Raiz-Mãe", "Núcleo Azul", "linhagem", "selos abriram"]:
				_check(spoiler not in str(line), "Friendship revealed campaign information without a gate: " + event_id)
		var choices: Array = scene.get("choices", [])
		_check(choices.size() == 2, "Scene must offer exactly two authored choices: " + event_id)
		if choices.size() != 2:
			continue
		_check(choices[0].label != choices[1].label and choices[0].response != choices[1].response, "Both answers must have distinct text and consequences in dialogue: " + event_id)
		for choice: Dictionary in choices:
			_check(choice.size() == 2 and choice.has_all(["label", "response"]), "A scene choice may not grant hidden rewards: " + event_id)
			_check(choice.label is String and choice.label.length() >= 8 and choice.label.length() <= 70, "Choice needs an actionable concise sentence: " + event_id)
			var response: String = choice.get("response", "")
			_check(response.length() >= 20 and response.length() <= 230, "Choice response needs a full, readable ending: " + event_id)
			_check(not responses.has(response), "Scene endings must not be name-swapped stock dialogue: " + event_id)
			responses[response] = event_id
	if not scenes.is_empty():
		var original_line: String = scenes[0].lines[0]
		var original_response: String = scenes[0].choices[0].response
		scenes[0].lines[0] = "Changed externally"
		scenes[0].choices[0].response = "Changed externally"
		scenes.remove_at(scenes.size() - 1)
		var fresh: Array = Social.events(id)
		_check(fresh.size() == 2 and fresh[0].lines[0] == original_line and fresh[0].choices[0].response == original_response, "Returned scenes share nested catalog data: " + id)
