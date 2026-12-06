extends SceneTree

## Checks the public calendar, the durable book, its private correspondence,
## real sales and disk recovery. All local files use a per-process test path.
const State = preload("res://scripts/game_state.gd")
const Catalog = preload("res://scripts/festivals/catalog.gd")
const Records = preload("res://scripts/festivals/records.gd")
const Items = preload("res://scripts/item_catalog.gd")

var checks := 0
var failures: Array[String] = []
var files: Array[String] = []
var game: State
var changed := 0


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)


func _fresh(edition: int = 4) -> void:
	if is_instance_valid(game):
		game.free()
	game = State.new()
	game.save_override = "user://festival-test-%s-%s.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	files.append(game.save_override)
	game.new_game()
	while game.day < edition:
		var previous := game.day
		game.sleep_day()
		if game.day != previous + 1:
			expect(false, "calendar failed to advance")
			break
	game.region = "town"
	game.minutes = 610.0
	game.money = 120
	changed = 0
	game.changed.connect(func(): changed += 1)


func result(stamp: String, clean: int, returned := false) -> Dictionary:
	return {"score": roundi(100.0 * clean / 6), "distinction": clean == 6,
		"work": {"stamp": stamp, "clean": clean, "returned": returned}}


func record(stamp: String, clean: int, exhibit := false) -> Dictionary:
	return game.festival_record("post", game.day, result(stamp, clean, game.day > 56), exhibit)


func _calendar() -> void:
	for season in range(4):
		var rows := Catalog.for_season(season, 0, 630)
		var prev := 0
		var old_id: String = Catalog.Legacy.EVENTS[season].id
		var old := false
		for entry in rows:
			expect(int(entry.day) > prev and int(entry.day) <= 14, "calendar ordered by seasonal date")
			prev = entry.day
			old = old or entry.id == old_id
		expect(old, "E3 event retained")
	for year in [1, 2, 6]:
		for id: String in Catalog.ids():
			var def := Catalog.get_event(id)
			var day: int = (int(year) - 1) * 56 + Catalog.date_in_year(def)
			expect(Catalog.year(day) == int(year), "year")
			expect(Catalog.event_on(day) == def, "calendar day")
			expect(Catalog.invitation(day - 1, 999) == def, "invitation previous evening")
			expect(Catalog.invitation(day, def.opens) == def, "invitation during festival")
			expect(Catalog.phase(day, def.opens - 0.01) == Catalog.SETUP, "assembly")
			expect(Catalog.phase(day, def.opens) == Catalog.OPEN, "opening")
			expect(Catalog.phase(day, def.closes - 0.01) == Catalog.OPEN, "last moment")
			expect(Catalog.phase(day, def.closes) == Catalog.CLOSED, "closed")
			expect(Catalog.invitation(day, def.closes) != def, "invite taken down")
	expect(Catalog.event_on(7).is_empty(), "new handler leaves E3 alone")
	expect(Catalog.phase(4, NAN) == Catalog.ABSENT and Catalog.invitation(0, 600).is_empty(), "invalid calendar query")


func _absence_and_conflicts() -> void:
	_fresh()
	var before := FileAccess.get_sha256(game.save_override)
	expect(not game.pack().has("festival_book"), "empty state optional")
	for id in Catalog.ids():
		var view := game.festival_display(id)
		expect(not view.piece and not view.participated and not view.has_keepsake, "no inferred progress")
	expect(game.festival_display("absent").is_empty(), "no fictitious display")
	for time: float in [599, 960, 960.1, 1440]:
		game.minutes = time
		expect(not record("roof", 6).success, "outside hours")
		expect(not game.festival_buy("post", 4, "food").success, "closed market")
		expect(not game.festival_write_letter(4, "coffee").success, "closed desk")
	game.minutes = 602
	game.region = "farm"
	expect(not record("leaf", 2).success, "wrong region")
	game.region = "town"
	expect(not game.festival_record("post", 60, result("roof", 6, true)).success, "future date")
	expect(not game.festival_record("unknown", 4, result("roof", 6)).success, "wrong id")
	expect(changed == 0 and not game.pack().has("festival_book"), "rejected actions preserve state")
	expect(FileAccess.get_sha256(game.save_override) == before, "no writes on refusal")


func _works() -> void:
	_fresh()
	var first_view := game.festival_display("post")
	var old_quest: int = game.quest_index
	var author := result("boat", 0)
	var reply := game.festival_record("post", 4, author)
	expect(reply.success and reply.first, "award on completion with zero")
	expect(changed == 1, "one notification after first completion")
	author.work.stamp = "leaf"
	var view := game.festival_display("post")
	expect(not first_view.participated and view.participated, "cached view replaced")
	expect(view.work.stamp == "boat" and view.score == 0 and not view.distinction, "author's stamp copied")
	expect(view.has_keepsake and view.award_day == 4 and view.edition == 4, "public receipt")
	expect(view.is_read_only() and view.work.is_read_only(), "immutable render view")
	expect(is_same(view, game.festival_display("post")), "public view reused across frames")
	expect(game.quest_index == old_quest and game.money == 120, "no chapter or currency reward")
	reply = record("boat", 0)
	expect(reply.success and not reply.first and reply.reason_code == "unchanged", "same completion idempotent")
	expect(changed == 1, "no duplicate notification")
	expect(record("roof", 6).success, "new best")
	view = game.festival_display("post")
	expect(view.work.stamp == "boat" and not view.distinction and view.best_score == 100 and view.best_distinction, "best separate from displayed")
	expect(record("leaf", 3, true).success, "player elects different piece")
	var snap := game.pack()
	var row: Dictionary = snap.festival_book.editions["4"]
	expect(row.first.work.stamp == "boat" and row.best.work.stamp == "roof" and row.shown.work.stamp == "leaf", "first, best and choice survive")
	row.shown.work.stamp = "roof"
	expect(game.festival_display("post").work.stamp == "leaf", "save snapshot is independent")
	expect(game.load_game(), "load real file")
	view = game.festival_display("post")
	expect(view.work.clean is int and view.work.clean == 3, "JSON types normalized")
	var h := game.festival_history("post")
	expect(h.size() == 1 and h[0].work.stamp == "leaf", "one entry per year")
	h[0].work.stamp = "boat"
	expect(game.festival_history("post")[0].work.stamp == "leaf", "history copy independent")
	expect(not game.festival_display("post", 3).has_keepsake, "retrospective view")
	expect(game.festival_display("post", 4).current_work == view.work, "current edition")
	expect(game.festival_display("post", 4).previous_work.is_empty(), "no prior work")


func _market() -> void:
	_fresh()
	game.money = 0
	expect(not game.festival_buy("post", 4, "piece").success, "no money")
	expect(not game.festival_buy("post", 4, "other").success, "unknown offer")
	game.money = Catalog.PIECE_PRICE
	game.inventory["post_food"] = State.MAX_COUNT
	expect(not game.festival_buy("post", 4, "food").success, "capacity checked")
	expect(game.money == Catalog.PIECE_PRICE and game.festival_display("post").food_left == 3, "full stack no charge")
	expect(game.festival_buy("post", 4, "piece").success, "piece with full stack and exact price")
	var view := game.festival_display("post")
	expect(view.piece and view.piece_day == 4 and not view.participated and game.money == 0, "piece independent")
	expect(game.load_game() and game.festival_display("post").piece, "piece on disk")
	expect(record("roof", 1).success, "award ignores pack capacity")
	game.money = 3 * Catalog.FOOD_PRICE
	game.inventory.erase("post_food")
	expect(not game.festival_buy("post", 4, "piece").success, "permanent piece sold once")
	expect(game.festival_buy("post", 4, "food", 3).success, "buy one")
	expect(not game.festival_buy("post", 4, "food", 3).success, "stale confirmation")
	expect(game.festival_display("post").food_left == 2, "stock changed once")
	expect(game.festival_buy("post", 4, "food", 2).success, "buy second")
	expect(game.festival_buy("post", 4, "food", 1).success, "buy third")
	expect(game.money == 0 and game.count("post_food") == 3, "exact change")
	expect(game.load_game(), "reload purchases")
	game.money = 72
	expect(not game.festival_buy("post", 4, "food").success, "empty stock remains empty after load")
	var item := Items.metadata("post_food")
	expect(item.consumable and item.icon != null and item.price < Catalog.FOOD_PRICE, "item presentation, no arbitrage")
	game.energy = 20
	game.hp = 20
	game.hunger = 20
	expect(game.eat("post_food"), "consume treat")
	expect(game.energy == 38 and game.hp == 38 and game.hunger == 38 and game.count("post_food") == 2, "food effect")
	expect(game.transfer_storage("farm_house", "post_food", 1, true), "ordinary storage")
	expect(game.count("post_food") == 1, "one stored")
	expect(game.transfer_storage("farm_house", "post_food", 1, false), "ordinary withdrawal")


func _privacy() -> void:
	for choice: String in ["arrived", "coffee", "kept"]:
		_fresh()
		expect(not game.festival_write_letter(4, "bad").success, "invalid intent")
		expect(game.festival_letters().is_empty(), "no implicit letter")
		expect(game.festival_write_letter(4, choice).success, "voluntary choice")
		expect(game.festival_write_letter(4, choice).reason_code == "unchanged", "same intent repeated")
		var other := "coffee" if choice == "arrived" else "arrived"
		expect(not game.festival_write_letter(4, other).success, "intent locked for this edition")
		expect(game.festival_letter(4).intent == choice, "author can read")
		expect(game.festival_letter(4, "teo").is_empty() and game.festival_letters("amelia").is_empty(), "guests excluded")
		expect(game.festival_letter(4, "celia").is_empty() == (choice == "kept"), "only sent mail reaches recipient")
		expect(game.festival_last_letter(4).is_empty(), "strict date")
		expect(not game.festival_display("post").participated, "deciding alone does not award public piece")
		expect(not game.festival_read_echo("post", 4, "celia_letter").success, "reply not same day")
		game.sleep_day()
		expect(not game.festival_read_echo("post", 4, "teo_postcard").success, "public echo needs work")
		expect(not game.festival_read_echo("post", 4, "unknown").success, "unknown echo")
		expect(game.festival_read_echo("post", 4, "celia_letter").success == (choice != "kept"), "reply only for sent letter")
		expect(game.festival_letter(4).echo_seen == (choice != "kept"), "reply state")
		expect(game.festival_last_letter(5).intent == choice, "latest private choice")
		# Public projections are invariant for all private intentions.
		var pub := JSON.stringify([game.festival_display("post"), game.festival_history("post")])
		expect(not pub.contains("letter") and not pub.contains(choice), "no private payload in public view")
		expect(game.save_game() and game.load_game(), "private choice survives")
		expect(game.festival_letter(4).intent == choice, "private record reloaded")


func _next_year() -> void:
	_fresh()
	expect(record("leaf", 5).success, "first year")
	expect(game.festival_buy("post", 4, "piece").success, "piece first year")
	expect(game.festival_buy("post", 4, "food").success, "food first year")
	expect(game.festival_write_letter(4, "coffee").success, "sent")
	for _i in range(56):
		game.sleep_day()
	game.minutes = 600
	game.region = "town"
	expect(game.day == 60, "year two arrived")
	var view := game.festival_display("post")
	expect(view.year == 2 and view.edition == 60 and view.award_day == 4, "old memory remains")
	expect(view.had_previous and view.previous_work.stamp == "leaf" and not view.participated, "no automatic entry")
	expect(view.food_left == 3 and view.piece and view.piece_day == 4, "annual stock and ownership")
	expect(not game.festival_buy("post", 60, "piece").success, "no duplication next year")
	expect(game.festival_buy("post", 60, "food", 3).success, "stock renewed")
	expect(not game.festival_record("post", 60, result("leaf", 6)).success, "incorrect seasonal variant")
	expect(record("boat", 6).first, "fresh award")
	expect(game.festival_write_letter(60, "kept").success, "second private decision")
	expect(game.festival_read_echo("post", 4, "teo_postcard").success, "deferred public echo")
	expect(game.load_game(), "disk round trip")
	view = game.festival_display("post")
	expect(view.current_work.stamp == "boat" and view.previous_work.stamp == "leaf", "two authored works")
	expect(game.festival_echo_seen("post", 4, "teo_postcard") and not game.festival_echo_seen("post", 60, "teo_postcard"), "echo per edition")
	var h := game.festival_history("post")
	expect(h.size() == 2 and h[0].day == 60 and h[1].day == 4, "ordered history")
	expect(game.festival_letters().size() == 2 and game.festival_letters("celia").size() == 1, "two entries without leak")
	expect(game.festival_last_letter(61, "celia").day == 4, "unsent new does not replace delivered mail")
	expect(game.festival_last_letter(61, "player").intent == "kept", "latest author's choice")
	expect(game.festival_display("post", 59).award_day == 4, "historical view excludes future")
	game.new_game()
	expect(not game.pack().has("festival_book") and game.festival_history("post").is_empty(), "reset cleared data and caches")


func _invalid() -> void:
	_fresh()
	var old := game.pack()
	expect(record("roof", 6).success, "prepare existing state")
	for wrong: Variant in [null, [], {}, {"version":true,"editions":{}}, {"version":2,"editions":{}}, {"version":1, "editions":[]}, {"version":1,"editions":{},"other":7}]:
		var snap := old.duplicate(true)
		snap["festival_book"] = wrong
		expect(not game.unpack(snap), "invalid book")
	for date: Variant in [4, "04", "4.0", "-4", "0", "", "3", "60", "4294967300", "x4", "4 "]:
		expect(not Records.valid({"version":1,"editions":{date:{"piece":true}}}, 4), "invalid date %s" % str(date))
	for row: Variant in [{}, [], {"first":result("roof",1)}, {"piece":false}, {"piece":1}, {"food_sold":-1},
			{"food_sold":4}, {"food_sold":1.1}, {"food_sold":false}, {"letter":"secret"},
			{"echoes":{"celia_letter":true}}, {"letter":"kept","echoes":{"celia_letter":true}}, {"extra":false}]:
		expect(not Records.valid({"version":1,"editions":{"4":row}}, 5), "invalid edition")
	expect(not Records.valid({"version":1,"editions":{"4":{"piece":true},"60":{"piece":true}}}, 60), "duplicate piece")
	var good := result("roof",6)
	for pair in [["score",99], ["score",99.5], ["score","100"], ["score", NAN], ["score",INF], ["distinction",false], ["distinction",1], ["work",42], ["intent","coffee"]]:
		var r := good.duplicate(true)
		r[pair[0]] = pair[1]
		expect(not Records.valid_result("post",4,r), "invalid result")
	for pair in [["clean",-1], ["clean",7], ["clean",false], ["clean",1.5], ["stamp","unknown"], ["returned",true], ["returned",1], ["letter","secret"]]:
		var r := good.duplicate(true)
		r.work[pair[0]] = pair[1]
		expect(not Records.valid_result("post",4,r), "invalid public work")
	var worse := {"first":good, "shown":good, "best":result("roof",3)}
	expect(not Records.valid({"version":1,"editions":{"4":worse}}, 4), "impossible best")
	expect(game.festival_display("post").has_keepsake, "failed install preserves memory")
	expect(game.unpack(old) and not game.festival_display("post").has_keepsake, "old format clears records")


func _recovery() -> void:
	_fresh()
	expect(record("boat",3).success, "create backup source")
	expect(game.festival_buy("post",4,"piece").success, "create newer primary")
	var bad := game.pack()
	bad.festival_book.editions["4"]["letter"] = "invalid"
	var f := FileAccess.open(game.save_override, FileAccess.WRITE)
	f.store_string(JSON.stringify(bad))
	f.close()
	expect(game.load_game(), "invalid primary recovers backup")
	var restored := game.festival_display("post")
	expect(restored.has_keepsake and not restored.piece and game.money == 120, "backup restores coherent transaction")
	var path: String = game.save_override
	game.save_override = path + ".absent/save.json"
	var original := game.pack().duplicate(true)
	var count := changed
	for action in [func():return game.festival_buy("post",4,"piece"), func():return game.festival_buy("post",4,"food"),
			func():return game.festival_write_letter(4,"coffee"), func():return record("leaf",6,true)]:
		var res: Dictionary = action.call()
		expect(not res.success and res.reason_code == "save_failed", "write error reported")
		expect(original == game.pack(), "write error rolled back")
		expect(count == changed, "no change announced on failure")
	expect(game.festival_display("post") == restored, "cache restored")
	game.save_override = path
	expect(game.festival_buy("post",4,"food").success, "retry after failure")


func _run() -> void:
	_calendar()
	_absence_and_conflicts()
	_works()
	_market()
	_privacy()
	_next_year()
	_invalid()
	_recovery()
	if is_instance_valid(game):
		game.free()
	for path in files:
		for suffix: String in ["", ".bak", ".bak.tmp", ".tmp"]:
			if FileAccess.file_exists(path + suffix):
				DirAccess.remove_absolute(path + suffix)
	for label in failures:
		push_error(label)
	print("Festival book: %d checks, %d failures." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)
