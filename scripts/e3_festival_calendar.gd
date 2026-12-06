extends RefCounted

const EVENTS := [
	{
		"id": "return_fair", "name": "Feira do Retorno", "day": 7,
		"region": "town", "location": "Praça de Lunavale", "opens": 570, "closes": 780,
		"activity": "Montagem da banca de colheitas da praça.",
	},
	{
		"id": "light_night", "name": "Noite das Luzes", "day": 9,
		"region": "lake", "location": "Píer de Lago Sereno", "opens": 1020, "closes": 1320,
		"activity": "Lanternas no cais e pescaria junto ao reflexo das luzes.",
	},
	{
		"id": "marsh_vigil", "name": "Vigília do Brejo", "day": 11,
		"region": "marsh", "location": "Passarela do Brejo Manso", "opens": 960, "closes": 1260,
		"activity": "Observação de insetos e registros no caderno da passarela.",
	},
	{
		"id": "root_celebration", "name": "Celebração das Raízes", "day": 13,
		"region": "town", "location": "Poço da praça de Lunavale", "opens": 540, "closes": 810,
		"activity": "Distribuição de mudas da praça aos canteiros da vila.",
	},
]

static func for_season(season: int, current_day: int, minutes: float) -> Array[Dictionary]:
	var event: Dictionary = EVENTS[season].duplicate()
	event.hours = "%s–%s" % [_format_hour(event.opens), _format_hour(event.closes)]
	event.status = ""
	if current_day == event.day:
		if minutes < event.opens:
			event.status = "Hoje · Abertura mais tarde"
		elif minutes < event.closes:
			event.status = "Hoje · Em andamento"
		else:
			event.status = "Hoje · Encerrado"
	return [event]

static func active_event(season: int, day: int, minutes: float) -> Dictionary:
	var event: Dictionary = EVENTS[season]
	if posmod(day - 1, 14) + 1 != event.day or minutes < event.opens or minutes >= event.closes:
		return {}
	return event

static func _format_hour(minutes: int) -> String:
	@warning_ignore("integer_division")
	return "%02d:%02d" % [minutes / 60, minutes % 60]
