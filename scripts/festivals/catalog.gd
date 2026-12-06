extends RefCounted

## Shared dates and physical anchors. 'day' in a definition is seasonal,
## while event_on() and invitation() receive absolute campaign days.
const Legacy = preload("res://scripts/e3_festival_calendar.gd")
const SEASON_DAYS := 14
const YEAR_DAYS := SEASON_DAYS * 4
const ABSENT := "absent"
const SETUP := "setup"
const OPEN := "open"
const CLOSED := "closed"

# Dates in the campaign, in the order of the year.
const AVAILABLE: Array[String] = ["post", "linen", "boats", "stones", "broth"]
# Override used only by a private scene trial. Ordinary games read AVAILABLE.
static var _trial: Array[String] = []
const EVENTS := {
	"post": {
		"id": "post", "name": "Correio de Volta", "season": 0, "day": 4,
		"region": "town", "location": "Entrada oeste da praça de Lunavale",
		"opens": 600, "closes": 960,
		"activity": "Separar cartas com Baltazar e carimbar seu próprio postal.",
		"game_pos": Vector2(128, 496), "stall_pos": Vector2(272, 512),
		"host": "baltazar", "vendor": "amelia",
		"keepsake": "Postal do coreto ao contrário",
		"market": {"piece": "Papel das andorinhas", "food": "post_food"},
	},
	"linen": {
		"id": "linen", "name": "Varal das Estampas", "season": 0, "day": 13,
		"region": "grove", "location": "Clareira do viveiro de Verdelume",
		"opens": 540, "closes": 900,
		"activity": "Imprimir folhas no linho e pendurar a estampa no varal.",
		"game_pos": Vector2(624, 704), "stall_pos": Vector2(880, 624),
		"host": "flora", "vendor": "ines",
		"keepsake": "Faixa de linho estampada",
		"market": {"piece": "Pregador de madeira de poda", "food": "linen_food"},
	},
	"boats": {
		"id": "boats", "name": "Barquinhos do Remanso", "season": 1, "day": 5,
		"region": "lake", "location": "Margem de Lago Sereno, perto do píer",
		"opens": 780, "closes": 1080,
		"activity": "Guiar um barquinho entre as boias com Nara e Iara.",
		"game_pos": Vector2(1160, 536), "stall_pos": Vector2(976, 608),
		"host": "nara", "vendor": "iara",
		"keepsake": "Casco de bolso",
		"market": {"piece": "Flâmula de duas pontas", "food": "boats_food"},
	},
	"stones": {
		"id": "stones", "name": "Cantoria da Pedreira", "season": 2, "day": 5,
		"region": "stone", "location": "Estrada da pensão em Pedra Clara",
		"opens": 900, "closes": 1200,
		"activity": "Responder ao canto das lajes e criar uma frase para a roda.",
		"game_pos": Vector2(872, 848), "stall_pos": Vector2(992, 832),
		"host": "mara", "vendor": "rui",
		"keepsake": "Lasca de canto",
		"market": {"piece": "Sino da oficina", "food": "stones_food"},
	},
	"broth": {
		"id": "broth", "name": "Noite dos Caldos", "season": 3, "day": 4,
		"region": "marsh", "location": "Curva da passarela do Brejo Manso",
		"opens": 960, "closes": 1260,
		"activity": "Servir o caldo dos vizinhos e guardar a última tigela para Joana.",
		"game_pos": Vector2(784, 608), "stall_pos": Vector2(640, 656),
		"host": "dora", "vendor": "ema",
		"keepsake": "Caneca com alça de vime",
		"market": {"piece": "Descanso trançado", "food": "broth_food"},
	},
}

const PIECE_PRICE := 48
const FOOD_PRICE := 24
const FOOD_STOCK := 3


static func ids() -> Array[String]:
	return AVAILABLE if _trial.is_empty() else _trial


static func get_event(id: String) -> Dictionary:
	return EVENTS.get(id, {})


static func year(day: int) -> int:
	@warning_ignore("integer_division")
	return 1 + (maxi(day, 1) - 1) / YEAR_DAYS


static func date_in_year(event: Dictionary) -> int:
	return int(event.season) * SEASON_DAYS + int(event.day)


static func event_on(day: int) -> Dictionary:
	if day > 0:
		var date := (day - 1) % YEAR_DAYS + 1
		for id in ids():
			var event: Dictionary = EVENTS[id]
			if date_in_year(event) == date:
				return event
	return {}


static func phase(day: int, minutes: float) -> String:
	var event := event_on(day)
	if event.is_empty() or not is_finite(minutes):
		return ABSENT
	if minutes < int(event.opens):
		return SETUP
	return OPEN if minutes < int(event.closes) else CLOSED


static func invitation(day: int, minutes: float) -> Dictionary:
	if day < 1 or not is_finite(minutes):
		return {}
	var today := event_on(day)
	if not today.is_empty() and minutes < int(today.closes):
		return today
	return event_on(day + 1)


static func hours(event: Dictionary) -> String:
	return "%s–%s" % [Legacy._format_hour(event.opens), Legacy._format_hour(event.closes)]


static func for_season(season: int, current_day: int, minutes: float) -> Array[Dictionary]:
	# As in E3, current_day is 1..14 for the present season or 0 for any other.
	if season < 0 or season >= 4:
		return []
	var events := Legacy.for_season(season, current_day, minutes)
	for id in ids():
		var def: Dictionary = EVENTS[id]
		if int(def.season) != season:
			continue
		var event := def.duplicate()
		event.hours = hours(def)
		event.status = ""
		if current_day == def.day:
			match phase(date_in_year(def), minutes):
				SETUP: event.status = "Hoje · Abertura mais tarde"
				OPEN: event.status = "Hoje · Em andamento"
				CLOSED: event.status = "Hoje · Encerrado"
		events.append(event)
	events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.day) < int(b.day))
	return events
