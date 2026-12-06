extends "validar.gd"


## Validate each local route from the real landing of each road.
func run() -> void:
	if not await initialize():
		quit(2)
		return
	game.set_flag("home")
	game.set_flag("talk_rony")
	game.clovis = true
	game.quest_index = game.Content.QUESTS.size()
	seed(943)
	var checked: int
	var stops := 0
	var origins := 0
	var vacant := 0
	for region: String in LOCATIONS:
		app.set_region(region, Vector2(760, 640), false)
		for road: Dictionary in app.world.exits:
			origins += 1
			app.hero = road.pos
			var map1: Node = await local_sheet()
			var sheet: Control = map1.print_area
			for id: String in sheet.marks.targets:
				sheet.select(id)
				var vertices: PackedVector2Array = sheet.marks.ground.duplicate()
				var result := path_health(vertices, region + "/" + str(road.target) + "/" + id)
				checked += int(result[0]) + int(result[1])
				stops += int(result[1])
				if vertices.is_empty():
					vacant += 1
				check(result[1] == 0 and not vertices.is_empty(), region + "/" + str(road.target) + "/" + id)
			ui.close()
	print(
		origins,
		" origens, ",
		checks,
		" destinos, ",
		stops,
		" colisões em ",
		checked,
		" amostras, ",
		vacant,
		" traços vazios"
	)
	var fd := FileAccess.open(output.path_join("trilhas.json"), FileAccess.WRITE)
	fd.store_string(
		JSON.stringify(
			{
				"origens": origins,
				"verificacoes": checks,
				"amostras": checked,
				"colisoes": stops,
				"trechos": broken,
				"falhas": issues
			},
			"  "
		)
	)
	fd.close()
	await finish()
