extends RefCounted

## Durable festival records. Validate both native (int) and JSON (float)
## representations before installation. Dates identify occurrences across years.
const Catalog = preload("res://scripts/festivals/catalog.gd")
const VERSION := 1
const MAX_EDITIONS := 100000
const RESULT_KEYS := ["score", "distinction", "work"]
const EDITION_KEYS := ["first", "shown", "best", "piece", "food_sold", "letter", "echoes"]
const LETTERS := ["arrived", "coffee", "kept"]
const PUBLIC_ECHO := {
	"post": "teo_postcard", "linen": "flora_linen", "boats": "iara_boat",
	"stones": "mara_song", "broth": "joana_broth",
}
const PRIVATE_ECHO := "celia_letter"


static func whole(value: Variant, low: int, high: int) -> bool:
	if not (value is int or value is float):
		return false
	var number := float(value)
	return is_finite(number) and low <= number and number <= high and floorf(number) == number


static func _exact(data: Dictionary, keys: Array) -> bool:
	if data.size() != keys.size():
		return false
	for key in data:
		if not key is String or key not in keys:
			return false
	return true


static func _sequence(v: Variant, length: int, low: int, high: int) -> bool:
	if not v is Array or v.size()!=length:
		return false
	for element in v:
		if not whole(element, low, high):
			return false
	return true


static func valid_result(id: String, edition: int, value: Variant) -> bool:
	if not value is Dictionary or not _exact(value, RESULT_KEYS):
		return false
	if not whole(value.score, 0, 100) or not value.distinction is bool or not value.work is Dictionary:
		return false
	if Catalog.event_on(edition).get("id") != id:
		return false
	var work: Dictionary = value.work
	match id:
		"post":
			if not _exact(work, ["stamp", "clean", "returned"]):
				return false
			if not work.stamp is String or work.stamp not in ["roof", "leaf", "boat"]:
				return false
			if not whole(work.clean, 0, 6) or not work.returned is bool:
				return false
			return (int(value.score) == roundi(100.0 * float(work.clean) / 6.0)
				and value.distinction == (int(work.clean) == 6)
				and work.returned == (Catalog.year(edition) > 1))
		"linen":
			if not _exact(work, ["motifs", "cells"]):
				return false
			var final_motif:=2 if Catalog.year(edition)==1 else 3
			if not _sequence(work.motifs,2,0,final_motif) or not _sequence(work.cells,2,0,8):
				return false
			return (work.cells[0]!=work.cells[1] and int(value.score)==100
				and value.distinction==(work.motifs[0]!=work.motifs[1]))
		"boats":
			if not _exact(work,["course","gates","grounded","wake"]):
				return false
			if not whole(work.course,0,1) or not whole(work.gates,0,15) or not whole(work.grounded,0,31):
				return false
			if int(work.course)!=(Catalog.year(edition)-1)%2:
				return false
			if not _sequence(work.wake,4,-100,100):
				return false
			var passages := 0
			for gate in 4:
				passages+=(int(work.gates)>>gate)&1
			return int(value.score)==25*passages and value.distinction==(passages==4 and int(work.grounded)==0)
		"stones":
			if not _exact(work,["notes","echo"]) or not whole(work.echo,0,4):
				return false
			if not _sequence(work.notes,4,0,3):
				return false
			# JSON may carry 0.0, so avoid Array.count()'s strict match.
			var rests:=0
			for note in work.notes:
				if int(note)==0:
					rests+=1
			return rests==1 and int(value.score)==25*int(work.echo) and value.distinction==(int(work.echo)==4)
		"broth":
			if not _exact(work,["exact","vessel","level","topping"]):
				return false
			return (whole(work.exact,0,3) and whole(work.vessel,0,2)
				and whole(work.level,1,4) and whole(work.topping,0,2)
				and int(value.score)==roundi(100.0*float(work.exact)/3.0)
				and value.distinction==(int(work.exact)==3))
	return false


static func better(candidate: Dictionary, previous: Dictionary) -> bool:
	if candidate.score > previous.score:
		return true
	return candidate.score == previous.score and candidate.distinction and not previous.distinction


static func echo_allowed(id: String, record: Dictionary, key: String) -> bool:
	if key == PRIVATE_ECHO:
		return id == "post" and record.get("letter", "") in ["arrived", "coffee"]
	return PUBLIC_ECHO.get(id) == key and record.has("first")


static func valid_edition(id: String, day: int, today: int, record: Variant) -> bool:
	if not record is Dictionary or record.is_empty() or record.size() > EDITION_KEYS.size():
		return false
	if day <= 0 or day > today or Catalog.event_on(day).get("id") != id:
		return false
	for key in record:
		if not key is String or key not in EDITION_KEYS:
			return false
	if record.has("first") or record.has("shown") or record.has("best"):
		for key in ["first", "shown", "best"]:
			if not valid_result(id, day, record.get(key)):
				return false
		if better(record.shown, record.best) or better(record.first, record.best):
			return false
	if record.has("piece") and (not record.piece is bool or not record.piece):
		return false
	if record.has("food_sold") and not whole(record.food_sold, 1, Catalog.FOOD_STOCK):
		return false
	if record.has("letter") and (id != "post" or not record.letter is String or record.letter not in LETTERS):
		return false
	if record.has("echoes"):
		var echoes: Variant = record.echoes
		if day >= today or not echoes is Dictionary or echoes.is_empty() or echoes.size() > 2:
			return false
		for key in echoes:
			if not key is String or not echo_allowed(id, record, key):
				return false
			if not echoes[key] is bool or not echoes[key]:
				return false
	return true


static func valid(book: Variant, saved_day: int) -> bool:
	if not book is Dictionary or not _exact(book, ["version", "editions"]):
		return false
	if not whole(book.version, VERSION, VERSION) or not book.editions is Dictionary:
		return false
	if book.editions.size() > MAX_EDITIONS:
		return false
	var pieces := {}
	for date in book.editions:
		if not date is String or date.is_empty() or date.length() > 8:
			return false
		var day := int(date)
		if day < 1 or day > saved_day or str(day) != date:
			return false
		var id: String = Catalog.event_on(day).get("id", "")
		var record: Variant = book.editions[date]
		if id.is_empty() or not valid_edition(id, day, saved_day, record):
			return false
		if record.has("piece"):
			if pieces.has(id):
				return false
			pieces[id] = true
	return true


# Only called for validated data. JSON has no integer type and the public
# game and album interfaces expect integral quantities after a round trip.
static func normalized(value: Variant) -> Variant:
	if value is Dictionary:
		var dict := {}
		for key in value:
			dict[key] = normalized(value[key])
		return dict
	if value is Array:
		var array: Array = []
		for element in value:
			array.append(normalized(element))
		return array
	if value is float:
		return int(value)
	return value


static func freeze(value: Variant) -> void:
	if value is Dictionary:
		for key in value:
			freeze(value[key])
		value.make_read_only()
	elif value is Array:
		for element in value:
			freeze(element)
		value.make_read_only()
