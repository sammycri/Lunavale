extends "vistas.gd"
## Verifies live atlas geometry, route traversability, disclosure and
## input from the campaign. Root belongs to the private test profile.
const LOCATIONS = ["farm", "town", "lake", "stone", "grove", "marsh", "forest"]
var checks := 0
var exams: Dictionary = {}
var broken := PackedStringArray()
var keyboard: RefCounted


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(16553)
	game.minutes = 631
	keyboard = preload("res://tests/real_input_driver.gd").new(app)
	await arrange(Vector2i(960, 540), false)
	await gates()
	await travel()
	await inspect_local()
	await below()
	await fairs()
	if not broken.is_empty():
		issues.append_array(broken)
	var fd := FileAccess.open(output.path_join("itinerarios.json"), FileAccess.WRITE)
	fd.store_string(
		JSON.stringify({"casos": exams, "verificacoes": checks, "falhas": issues, "trechos": broken}, "  ")
	)
	fd.close()
	print(checks, " verificações, ", issues.size(), " falhas e ", broken.size(), " trechos a examinar")
	await finish()


func check(good: bool, label1: String) -> bool:
	checks += 1
	if not good:
		issues.append(label1)
		print(label1)
	return good


func atlas() -> Node:
	app.show_map()
	await settle(4)
	return ui.panel.find_child("RegionalSurvey", true, false)


func local_sheet() -> Node:
	var chart: Node = await atlas()
	if not chart or not chart._location_bar:
		check(false, "Folha indisponível")
		return null
	chart._location_bar.pressed.emit()
	await settle(6)
	return chart._page


func gates() -> void:
	app.set_region("stone", Vector2(1136, 386), false)
	var folio: Node = await local_sheet()
	var entries: Dictionary = folio.print_area.marks.targets
	check(
		(
			not entries.has("enter_endless")
			and not entries.has("enter_clovis_workshop")
			and not entries.has("enter_echo_shrine")
		),
		"Revelações posteriores preservadas"
	)
	check(
		entries.mine.symbol == "locked" and "Rony" in entries.mine.reason,
		"Porta fechada informa pessoa de referência"
	)
	ui.close()
	game.set_flag("talk_rony")
	folio = await local_sheet()
	entries = folio.print_area.marks.targets
	check(entries.mine.symbol == "down" and entries.mine.reason.is_empty(), "Rony abre a Aurora")
	check(not entries.has("enter_endless"), "Aurora aberta não revela o Abismo")
	ui.close()
	app.set_region("farm_house", Vector2.ZERO, false)
	var chart: Node = await atlas()
	check(chart._location_bar == null, "Planta regional não posiciona marcas exteriores sobre um interior")
	ui.close()


func inspect_local() -> void:
	game.set_flag("home")
	game.quest_index = game.Content.QUESTS.size()
	game.clovis = true
	for region: String in LOCATIONS:
		app.set_region(region, Vector2(640, 576), false)
		var folio: Node = await local_sheet()
		if not folio:
			continue
		var surface: Control = folio.print_area
		var p: Dictionary = surface.marks.targets
		for entry: Dictionary in app.world.exits:
			check(
				p.has(entry.target) and p[entry.target].point == entry.contact,
				region + " → " + entry.target + " na borda real"
			)
		for entry: Dictionary in app.world.portals:
			var key: String = "mine" if entry.id == "enter_mine" else entry.id
			check(
				p.has(key) and p[key].point == entry.trigger.get_center(),
				region + " → " + key + " no limiar real"
			)
		check(surface.marks.actor == app.hero and surface.bounds == app.world.bounds, region + " posição")
		var paths: Dictionary = {}
		for id: String in p:
			folio._select(id)
			var route: PackedVector2Array = surface.marks.ground
			check(
				route.size() > 1 and route[0] == app.hero and route[-1] == p[id].point,
				region + " → " + id + " traçado"
			)
			paths[id] = path_health(route, region + "/" + id)
		exams[region] = {"lugares": paths, "arvore_us": surface.trails.usec}
		ui.close()


func path_health(route: PackedVector2Array, label1: String) -> Array:
	var ok := 0
	var errors := 0
	for j: int in range(1, route.size()):
		var first := route[j - 1]
		var last := route[j]
		var n := roundi(first.distance_to(last) / 4)
		for k: int in n + 1:
			var p := first.lerp(last, float(k) / maxi(1, n))
			# Final short leg leads into the door or the site.
			if j == route.size() - 1:
				continue
			if app.world.walkable(p):
				ok += 1
			else:
				if errors == 0:
					broken.append(label1 + " " + str(p))
				errors += 1
	return [ok, errors]


func below() -> void:
	game.new_game()
	app.set_up_new_progress()
	game.set_flag("talk_rony")
	var flags: Dictionary
	for floor_number: int in range(1, 9):
		app.set_region("mine", Vector2.ZERO, false, floor_number, false)
		if not check(app.world.region == "mine", "Entrada do piso " + str(floor_number)):
			continue
		app.show_map()
		await settle(4)
		var leaf: Node = ui.panel.find_child("SurveyFolio", true, false)
		var plan: Control = leaf.print_area
		var targets: Dictionary = plan.marks.targets
		for portal: Dictionary in app.world.portals:
			if not portal.id in ["mine_ascend", "mine_descend"]:
				continue
			var p: Vector2 = portal.trigger.get_center() / 32.0
			check(targets.has(portal.id) and targets[portal.id].point == p, "Limiar em célula real")
			check(targets[portal.id].reason == app.dungeon_gate_reason(portal), "Mesma condição da passagem")
		check(targets.has("pool") == bool(app.world.fishing_habitat() == "aurora_pool"), "Margem do poço")
		if targets.has("pool"):
			check(targets.pool.point == app.world.aurora_pool.bank / 32.0, "Coincidência da margem")
		var drawings: Dictionary = {}
		for key: String in targets:
			leaf._select(key)
			var points: PackedVector2Array = plan.marks.ground
			check(not points.is_empty(), "Piso %d tem caminho %s" % [floor_number, key])
			for i: int in points.size():
				points[i] = points[i] * 32.0
			drawings[key] = path_health(points, "piso %d %s" % [floor_number, key])
		flags[str(floor_number)] = drawings
		ui.close()
	exams["aurora"] = flags


func fairs() -> void:
	game.new_game()
	app.set_up_new_progress()
	var failures := 0
	var catalog := preload("res://scripts/festivals/catalog.gd")
	for id: String in catalog.ids():
		var fair: Dictionary = catalog.get_event(id)
		game.day = catalog.date_in_year(fair)
		game.minutes = fair.opens
		app.set_region(fair.region, Vector2(640, 512), false)
		var shelf: Node = await local_sheet()
		var marks: Dictionary = shelf.print_area.marks.targets
		if check(marks.has("festival_game") and marks.has("festival_stall"), id + " jogo e banca"):
			check(
				marks.festival_game.point == fair.game_pos and marks.festival_stall.point == fair.stall_pos,
				id + " posição real"
			)
			check(shelf._selected == "festival_game", id + " atividade destacada")
		ui.close()
		game.minutes = fair.closes
		shelf = await local_sheet()
		check(not shelf.print_area.marks.targets.has("festival_game"), id + " fora de hora")
		ui.close()


func press_pad(key: int) -> void:
	for active: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = key
		event.pressed = active
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await settle(3)


func tap(at: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventScreenTouch.new()
		event.index = 2
		event.position = root.get_final_transform() * at
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await settle(4)


func travel() -> void:
	app.set_region("town", Vector2(640, 540), false)
	var here: Vector2 = app.hero
	var chart: Node = await atlas()
	await press_pad(JOY_BUTTON_DPAD_UP)
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	check(chart._markers.mine.has_focus(), "Direcional chega à Aurora")
	await press_pad(JOY_BUTTON_A)
	await press_pad(JOY_BUTTON_DPAD_UP)
	check(chart._location_bar.has_focus(), "Direcional chega à troca de folha")
	await press_pad(JOY_BUTTON_A)
	if check(chart._local_mode, "A abre a planta da praça"):
		var folio: Node = chart._page
		check(folio._selected == "stone", "Rumo à mina, primeira perna para Pedra Clara")
		check(inside(folio.buttons.stone, folio.scroll), "Índice mostra seleção")
		await press_pad(JOY_BUTTON_DPAD_DOWN)
		check(folio._selected != "stone", "Direcional troca a trilha")
		await press_pad(JOY_BUTTON_B)
		check(
			not chart._local_mode and chart._markers.mine.has_focus(), "B volta e mantém a Aurora selecionada"
		)
		await keyboard.tap_key(KEY_UP)
		await keyboard.tap_key(KEY_ENTER)
		check(chart._local_mode, "Teclado troca a folha")
		await keyboard.tap_key(KEY_ESCAPE)
		check(not chart._local_mode, "Esc retorna à carta regional")
	ui.close()
	check(app.hero == here and app.world.region == "town", "Consultar a folha preserva a posição")
	await arrange(Vector2i(640, 360), true)
	chart = await atlas()
	await tap(chart._location_bar.get_global_rect().get_center())
	if check(chart._local_mode, "Toque abre a planta"):
		var folio: Node = chart._page
		var surface: Control = folio.print_area
		var key := "enter_celia_house"
		var at: Vector2 = surface.global_position + surface.marks.centres[key]
		await tap(at)
		check(folio._selected == key, "Toque no símbolo marca a casa de Célia")
		check(inside(folio.buttons[key], folio.scroll), "Casa selecionada aparece no índice")
		await tap(chart._close_button.get_global_rect().get_center())
		check(not chart._local_mode, "× retorna à carta regional")
	ui.close()


func inside(c: Control, mask: Control) -> bool:
	return mask.get_global_rect().grow(2).encloses(c.get_global_rect())
