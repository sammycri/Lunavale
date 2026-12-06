extends "validar.gd"


## Audit the actual tiles in consecutive expeditions.
func run() -> void:
	if not await initialize():
		quit(2)
		return
	game.minutes = 631
	game.quest_index = game.Content.QUESTS.size()
	game.set_flag("home")
	var jobs: Array
	var empty := PackedStringArray()
	var biomes: Dictionary
	var shapes: Dictionary
	await arrange(Vector2i(640, 360), true)
	for ix: int in 3:
		app.set_region("stone", Vector2(1400, 360), false)
		if ix == 0:
			game.prepare_abyss_expedition()
		else:
			game.restart_abyss_expedition()
		for level: int in range(1, 13):
			app.set_region("mine", Vector2.ZERO, true, level, true)
			var tag := "%d/%d" % [ix, level]
			if not check(app.world.is_abyss_expedition(), "Abismo válido " + tag):
				continue
			app.show_map()
			await settle()
			var leaf: Node = ui.panel.find_child("SurveyFolio", true, false)
			if not check(leaf != null, "Planta aberta " + tag):
				continue
			var plan: Control = leaf.print_area
			check(plan.tiles == app.world.data.tiles, "Piso idêntico à expedição " + tag)
			check(plan.marks.actor * 32.0 == app.hero, "Pés na posição de chegada " + tag)
			var exits: Dictionary = {}
			for portal: Dictionary in app.world.portals:
				if portal.id not in ["mine_ascend", "mine_descend"]:
					continue
				var mark: Dictionary = plan.marks.targets[portal.id]
				check(mark.point * 32.0 == portal.trigger.get_center(), "Posição de " + str(portal.id))
				check(mark.reason == app.dungeon_gate_reason(portal), "Condição de " + str(portal.id))
				leaf._select(portal.id)
				var trace: PackedVector2Array = plan.marks.ground.duplicate()
				for j: int in trace.size():
					trace[j] = trace[j] * 32.
				if trace.is_empty():
					empty.append(tag + " " + str(portal.id))
				exits[portal.id] = path_health(trace, tag + " " + str(portal.id))
			var hash1 := str(plan.tiles).sha256_text()
			var biome: String = app.world.data.biome
			biomes[biome] = true
			shapes[hash1] = true
			jobs.append(
				{"expedicao": ix + 1, "piso": level, "bioma": biome, "sha256": hash1, "saidas": exits}
			)
			ui.close()
	check(biomes.size() == 3, "Três biomas")
	check(shapes.size() >= 24, "Plantas de expedições distintas " + str(shapes.size()))
	if not broken.is_empty():
		issues.append_array(broken)
	var file := FileAccess.open(output.path_join("abismo.json"), FileAccess.WRITE)
	file.store_string(
		JSON.stringify({"casos": jobs, "verificacoes": checks, "falhas": issues, "ausencias": empty}, "  ")
	)
	file.close()
	print(checks, " verificações, ", jobs.size(), " pisos, ", empty.size(), " rotas sem traço")
	await finish()
