extends RefCounted
## Additional dry-day shifts. Each station is within the resident's usual
## district. The profile owns work, overnight rest and shelter in rain.
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")

const BREAKS := {
	"iara": [780.0, 838.0, "lake", Vector2(1113, 671), "Fazendo uma pausa no começo do píer"],
	"lia": [770.0, 825.0, "forest", Vector2(665, 543), "Descansando à sombra da figueira"],
	"nara": [772.0, 827.0, "lake", Vector2(1037, 657), "Fazendo uma pausa antes do próximo turno"],
	"gaspar": [820.0, 878.0, "lake_tavern", Vector2(399, 404), "Parando para almoçar na taverna"],
	"davi": [745.0, 806.0, "marsh", Vector2(902, 704), "Pausa à sombra no Remanso"],
	"joana": [806.0, 870.0, "joana_post", Vector2(635, 342), "Fazendo uma pausa junto à janela"],
	"rui": [788.0, 845.0, "rui_depot", Vector2(539, 437), "Fazendo uma pausa entre as entregas"],
	"caio": [812.0, 869.0, "verdelume_apiary", Vector2(504, 435), "Fazendo uma pausa entre os quadros do apiário"],
	"ines": [785.0, 843.0, "grove", Vector2(965, 606), "Fazendo uma pausa à sombra da trilha"],
	"teo": [788.0, 836.0, "town", Vector2(930, 657), "Fazendo uma pausa junto à praça"],
	"sol": [800.0, 862.0, "forest", Vector2(749, 574), "Fazendo um lanche perto da encruzilhada"],
	"baltazar": [776.0, 835.0, "town", Vector2(1134, 650), "Fazendo uma pausa depois das entregas da praça"],
	"clovis": [794.0, 850.0, "clovis_workshop", Vector2(477, 469), "Fazendo uma pausa para esfriar os circuitos"],
}
const EVENINGS := {
	"iara": [1090.0, 1165.0, "lake", Vector2(802, 624), "Olhando o reflexo do céu na margem"],
	"nilo": [1080.0, 1140.0, "town", Vector2(878, 621), "Passeando pela praça depois do expediente"],
	"lia": [1080.0, 1150.0, "lia_field_room", Vector2(594, 439), "Desenhando asas no caderno pessoal"],
	"teo": [961.0, 1028.0, "dora_kitchen", Vector2(886, 534), "Brincando no quarto antes de guardar os brinquedos"],
	"otavio": [963.0, 1033.0, BoardingHouse.AREA, BoardingHouse.CARD_SEATS.otavio, "Jogando cartas com Rui na mesa da pensão"],
	"mara": [1030.0, 1148.0, "stone", Vector2(1180, 549), "Olhando o fim de tarde perto dos trilhos"],
	"rui": [963.0, 1033.0, BoardingHouse.AREA, BoardingHouse.CARD_SEATS.rui, "Jogando cartas com Otávio na mesa da pensão"],
	"nara": [1092.0, 1155.0, "lake_sisters_home", Vector2(554, 426), "Tomando chá na mesa de casa"],
	"davi": [1080.0, 1148.0, "marsh", Vector2(916, 681), "Ouvindo a água correr perto das passarelas"],
	"rony": [1090.0, 1158.0, "rony_shelter", Vector2(630, 430), "Relendo histórias de guardiões no abrigo"],
	"joana": [1081.0, 1158.0, "joana_post", Vector2(586, 430), "Arrumando um buquê para a janela do posto"],
	"flora": [1055.0, 1135.0, "grove", Vector2(710, 519), "Olhando as flores do caminho no fim do dia"],
	"caio": [1081.0, 1151.0, "grove", Vector2(897, 595), "Ouvindo os grilos junto ao apiário"],
	"sol": [1130.0, 1192.0, "sol_shelter", Vector2(352, 450), "Desenhando caminhos imaginários no abrigo"],
	"baltazar": [1150.0, 1213.0, "lunavale_post", Vector2(589, 435), "Escrevendo uma carta pessoal antes de dormir"],
	"clovis": [1078.0, 1150.0, "clovis_workshop", Vector2(517, 281), "Olhando a luz mudar pela janela"],
}

static func destination(id: String, minutes: float) -> Dictionary:
	if BREAKS.has(id):
		var pause: Array = BREAKS[id]
		if minutes >= pause[0] and minutes < pause[1]:
			return {"key": "break", "area": pause[2], "target": pause[3], "label": pause[4]}
	if EVENINGS.has(id):
		var evening: Array = EVENINGS[id]
		if minutes >= evening[0] and minutes < evening[1]:
			return {"key": "leisure", "area": evening[2], "target": evening[3], "label": evening[4]}
	return {}
