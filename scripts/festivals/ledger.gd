extends RefCounted

## One durable entry per visited edition. No interaction, timer or partial
## round is serialized. Public projections contain no private correspondence.
const Catalog = preload("res://scripts/festivals/catalog.gd")
const Records = preload("res://scripts/festivals/records.gd")
const EMPTY := {}
const EXPIRED := "A banca já fechou. Consulte o calendário para a próxima edição."
const SAVING := "Aguarde a gravação da festa."
const PIECE_OWNED := "A peça já está na sua estante."
const FOOD_GONE := "A última porção desta edição já foi vendida."
const STOCK_CHANGED := "A quantidade da banca mudou. Confira a oferta novamente."

var _editions: Dictionary = {}
var _dates: Dictionary = {}  # id → ascending absolute dates
var _pieces: Dictionary = {}  # id → purchase date
var _cache: Dictionary = {}   # id → at most two (day, public projection) entries
var _writing := false


func pack() -> Dictionary:
	if _editions.is_empty():
		return {}
	return {"version": Records.VERSION, "editions": _editions.duplicate(true)}


func install(validated: Dictionary) -> void:
	_editions = Records.normalized(validated.get("editions", {}))
	_dates.clear()
	_pieces.clear()
	_cache.clear()
	for key in _editions:
		var day := int(key)
		var id: String = Catalog.event_on(day).id
		if not _dates.has(id):
			_dates[id] = []
		_dates[id].append(day)
		if _editions[key].get("piece", false):
			_pieces[id] = day
	for dates: Array in _dates.values():
		dates.sort()


func _entry(day: int) -> Dictionary:
	return _editions.get(str(day), EMPTY)


func _update(id: String, day: int, entry: Dictionary) -> void:
	if not _dates.has(id):
		_dates[id] = []
	var days: Array = _dates[id]
	var key := str(day)
	if entry.is_empty():
		days.erase(day)
		_editions.erase(key)
	else:
		if not _editions.has(key):
			days.insert(days.bsearch(day), day)
		_editions[key] = entry
	if entry.has("piece"):
		_pieces[id] = day
	elif _pieces.get(id) == day:
		_pieces.erase(id)
	_cache.erase(id)


func display(id: String, day: int) -> Dictionary:
	if id not in Catalog.ids():
		return EMPTY
	var history: Dictionary = _cache.get(id, {})
	if history.has(day):
		return history[day]
	if history.size() >= 2:
		history.clear()
	var year := Catalog.year(day)
	var edition := (year - 1) * Catalog.YEAR_DAYS + Catalog.date_in_year(Catalog.get_event(id))
	var current: Dictionary = _entry(edition) if edition <= day else EMPTY
	var shown: Dictionary = current.get("shown", EMPTY)
	var award_day := edition if current.has("shown") else 0
	var best: Dictionary = current.get("best", EMPTY)
	var prior_day := 0
	var prior: Dictionary = EMPTY
	var days: Array = _dates.get(id, [])
	for index in range(days.bsearch(edition) - 1, -1, -1):
		var date: int = days[index]
		if date > day:
			continue
		var old := _entry(date)
		if old.has("shown"):
			prior_day = date
			prior = old.shown
			if award_day == 0:
				award_day = date
				shown = old.shown
				best = old.best
			break
	var piece_day: int = _pieces.get(id, 0)
	if piece_day > day:
		piece_day = 0
	var result := {
		"id": id, "year": year, "edition": edition,
		"participated": current.has("first"),
		"current_work": current.shown.work.duplicate(true) if current.has("shown") else {},
		"had_previous": prior_day > 0, "previous_day": prior_day,
		"previous_work": prior.work.duplicate(true) if not prior.is_empty() else {},
		"has_keepsake": award_day > 0, "award_day": award_day,
		"work": shown.work.duplicate(true) if not shown.is_empty() else {},
		"score": int(shown.get("score", 0)), "distinction": bool(shown.get("distinction", false)),
		"best_score": int(best.get("score", 0)), "best_distinction": bool(best.get("distinction", false)),
		"piece": piece_day > 0, "piece_day": piece_day,
		"food_left": Catalog.FOOD_STOCK - int(current.get("food_sold", 0)),
	}
	Records.freeze(result)
	history[day] = result
	_cache[id] = history
	return result


func history(id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var days: Array = _dates.get(id, [])
	for index in range(days.size() - 1, -1, -1):
		var day: int = days[index]
		var entry := _entry(day)
		if entry.has("shown"):
			result.append({
				"day": day, "year": Catalog.year(day), "work": entry.shown.work.duplicate(true),
				"score": int(entry.shown.score), "distinction": bool(entry.shown.distinction),
				"best_score": int(entry.best.score), "best_distinction": bool(entry.best.distinction),
			})
	return result


func letter(edition: int, viewer: String) -> Dictionary:
	if viewer not in ["player", "celia"]:
		return EMPTY
	var row := _entry(edition)
	var intent: String = row.get("letter", "")
	if intent.is_empty() or (viewer == "celia" and intent == "kept"):
		return EMPTY
	return {"day": edition, "intent": intent, "echo_seen": echo_seen("post", edition, Records.PRIVATE_ECHO)}


func last_letter(before_day: int, viewer: String) -> Dictionary:
	if viewer not in ["player", "celia"]:
		return EMPTY
	var days: Array = _dates.get("post", [])
	for index in range(days.bsearch(before_day) - 1, -1, -1):
		var card := letter(days[index], viewer)
		if not card.is_empty():
			return card
	return EMPTY


func letters(viewer: String) -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	if viewer in ["player", "celia"]:
		var days: Array = _dates.get("post", [])
		for index in range(days.size() - 1, -1, -1):
			var card := letter(days[index], viewer)
			if not card.is_empty():
				cards.append(card)
	return cards


func echo_seen(id: String, edition: int, key: String) -> bool:
	return (Catalog.event_on(edition).get("id") == id
		and _entry(edition).get("echoes", {}).has(key))


static func _response(ok: bool, code: String, message: String) -> Dictionary:
	return {"success": ok, "reason_code": code, "message": message}


func _blocked(game: Node, id: String, day: int) -> String:
	if _writing:
		return SAVING
	if day != game.day or Catalog.event_on(day).get("id") != id:
		return EXPIRED
	if Catalog.phase(day, game.minutes) != Catalog.OPEN:
		return EXPIRED
	if game.region != Catalog.get_event(id).region:
		return "Volte ao local da festa para continuar."
	return ""


# Save after staging only the fields affected by this purchase or receipt.
# Publish the change once when the save succeeds. A failed atomic file
# replacement leaves the previous state authoritative on disk and in memory.
func _commit(game: Node, id: String, day: int, next: Dictionary, message: String, price: int = 0, item: String = "") -> Dictionary:
	if _writing:
		return _response(false, "busy", SAVING)
	var old := _entry(day)
	if old == next:
		return _response(true, "unchanged", message)
	if (old.is_empty() and _editions.size() >= Records.MAX_EDITIONS) or not Records.valid_edition(id, day, game.day, next):
		return _response(false, "invalid_record", "Não foi possível registrar esta edição.")
	var balance: int = game.money
	var old_count: Variant = game.inventory.get(item)
	_writing = true
	_update(id, day, next)
	game.money -= price
	if not item.is_empty():
		game._add_unchecked(item, 1)
	if not game.save_game():
		if not item.is_empty():
			if old_count == null:
				game.inventory.erase(item)
			else:
				game.inventory[item] = old_count
		game.money = balance
		_update(id, day, old)
		_writing = false
		return _response(false, "save_failed", str(game.last_save_result.get("message", "Não foi possível salvar a festa.")))
	_writing = false
	game.changed.emit()
	return _response(true, "recorded", message)


func record(game: Node, id: String, day: int, result: Dictionary, exhibit: bool = false) -> Dictionary:
	var reason := _blocked(game, id, day)
	if not reason.is_empty():
		return _response(false, "unavailable", reason)
	if not Records.valid_result(id, day, result):
		return _response(false, "invalid_result", "A peça ainda está incompleta.")
	var row := _entry(day).duplicate(true)
	var clean: Dictionary = Records.normalized(result)
	var first := not row.has("first")
	if first:
		row["first"] = clean
	if first or exhibit:
		row["shown"] = clean
	if first or Records.better(clean, row.best):
		row["best"] = clean
	var note: String = "%s está na estante da Casa do Recomeço." % Catalog.get_event(id).keepsake
	var reply := _commit(game, id, day, row, note)
	reply["first"] = first and reply.success
	return reply


func purchase_reason(game: Node, id: String, day: int, kind: String) -> String:
	var reason := _blocked(game, id, day)
	if not reason.is_empty():
		return reason
	match kind:
		"piece":
			if _pieces.has(id):
				return PIECE_OWNED
			if game.money < Catalog.PIECE_PRICE:
				var diff: int = Catalog.PIECE_PRICE - game.money
				return "Falta 1 ouro." if diff == 1 else "Faltam %d ouros." % diff
		"food":
			if int(_entry(day).get("food_sold", 0)) >= Catalog.FOOD_STOCK:
				return FOOD_GONE
			return game.purchase_block_reason(Catalog.get_event(id).market.food, 1, Catalog.FOOD_PRICE)
		_:
			return "Esta oferta está indisponível."
	return ""


func buy(game: Node, id: String, day: int, kind: String, expected_left: int = -1) -> Dictionary:
	var blocked := purchase_reason(game, id, day, kind)
	if not blocked.is_empty():
		return _response(false, "unavailable", blocked)
	var row := _entry(day).duplicate(true)
	var offer: Dictionary = Catalog.get_event(id).market
	if kind == "piece":
		row["piece"] = true
		return _commit(game, id, day, row, "%s está na sua estante." % offer.piece, Catalog.PIECE_PRICE)
	var sold := int(row.get("food_sold", 0))
	if expected_left >= 0 and expected_left != Catalog.FOOD_STOCK - sold:
		return _response(false, "changed_stock", STOCK_CHANGED)
	row["food_sold"] = sold + 1
	return _commit(game, id, day, row, "%s está na mochila." % game.item_name(offer.food), Catalog.FOOD_PRICE, offer.food)


func write_letter(game: Node, day: int, intent: String) -> Dictionary:
	var reason := _blocked(game, "post", day)
	if not reason.is_empty():
		return _response(false, "unavailable", reason)
	if intent not in Records.LETTERS:
		return _response(false, "unknown_intent", "Escolha o que fazer com a folha.")
	var row := _entry(day).duplicate(true)
	if row.has("letter") and row.letter != intent:
		return _response(false, "letter_exists", "O bilhete desta edição já foi guardado no diário.")
	row["letter"] = intent
	return _commit(game, "post", day, row, "Você dobrou e guardou a folha." if intent == "kept" else "Seu bilhete está a caminho de Célia.")


func read_echo(game: Node, id: String, edition: int, key: String) -> Dictionary:
	var record := _entry(edition)
	if (edition >= game.day or Catalog.event_on(edition).get("id") != id
			or not Records.echo_allowed(id, record, key)):
		return _response(false, "unknown_echo", "Essa lembrança ainda não está disponível.")
	var row := record.duplicate(true)
	var listed: Dictionary = row.get("echoes", {})
	listed[key] = true
	row["echoes"] = listed
	return _commit(game, id, edition, row, "Conversa registrada.")
