extends RefCounted

const Calendar = preload("res://scripts/festivals/catalog.gd")
const Fair = preload("res://scripts/e3_return_fair.gd")
const Seasonal = preload("res://scripts/e3_seasonal_festivals.gd")
const SEASONS = ["Primavera", "Verão", "Outono", "Inverno"]


static func cards() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for id in Calendar.ids():
		entries.append(Calendar.get_event(id).duplicate())
	for ix in range(Calendar.Legacy.EVENTS.size()):
		var entry: Dictionary = Calendar.Legacy.EVENTS[ix].duplicate()
		entry.season = ix
		entry.game_pos = Fair.BOARD if ix == 0 else Seasonal.SITES[entry.id].board
		entries.append(entry)
	entries.sort_custom(func(a,b): return Calendar.date_in_year(a) < Calendar.date_in_year(b))
	return entries


static func entry(id: String) -> Dictionary:
	for card in cards():
		if card.id == id:
			return card
	return {}


static func upcoming(entry_data: Dictionary, after_day: int) -> int:
	var date := Calendar.date_in_year(entry_data)+(Calendar.year(after_day)-1)*Calendar.YEAR_DAYS
	return date+Calendar.YEAR_DAYS if date<=after_day else date


static func hours(data: Dictionary) -> String:
	return Calendar.Legacy._format_hour(data.opens)+"–"+Calendar.Legacy._format_hour(data.closes)
