extends "validar.gd"
## Geometry after reflow, actual scroll input and allocation pressure.
const FORM = [
	Vector2i(480, 280),
	Vector2i(540, 320),
	Vector2i(640, 360),
	Vector2i(740, 320),
	Vector2i(800, 600),
	Vector2i(900, 506),
	Vector2i(1040, 420),
	Vector2i(1280, 720)
]
var effort := PackedInt64Array()
var select_cost := PackedInt64Array()
var regions := PackedInt64Array()
var stress: Dictionary = {}


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(16553)
	game.minutes = 631
	game.day = 4
	game.set_flag("talk_rony")
	await arrange(Vector2i(960, 540), false)
	await review()
	await gesture()
	await churn()
	effort.sort()
	regions.sort()
	select_cost.sort()
	var data := {
		"verificacoes": checks,
		"falhas": issues,
		"ciclos": stress,
		"regiao_us": stats(regions),
		"folha_us": stats(effort),
		"selecao_us": stats(select_cost)
	}
	var file := FileAccess.open(output.path_join("escala.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "  "))
	file.close()
	print(data)
	await finish()


func stats(values: PackedInt64Array) -> Dictionary:
	return (
		{
			"n": values.size(),
			"p50": values[values.size() / 2],
			"p95": values[ceili((values.size() - 1) * .95)],
			"max": values[-1]
		}
		if values.size()
		else {}
	)


func review() -> void:
	app.set_region("town", Vector2(740, 560), false)
	for large: bool in [false, true]:
		await arrange(Vector2i(960, 540), false)
		ui.large_story_text = large
		var region: Node = await atlas()
		for size1: Vector2i in FORM:
			for cut: bool in [false, true]:
				await shape(size1, cut)
				var name1 := (
					"%s %s %s" % [size1, "margens" if cut else "inteiro", "amplo" if large else "normal"]
				)
				check(inside(region._location_bar, ui.panel), name1 + " comando de arredores")
				check(inside(region._close_button, ui.panel), name1 + " fechar")
				check(
					not region._location_bar.get_global_rect().intersects(
						region._close_button.get_global_rect()
					),
					name1 + " ações independentes"
				)
				var areas: Array[Rect2] = []
				for mark: Button in region._markers.values():
					var px := mark.get_global_rect()
					check(inside(mark, region._chart), name1 + " nome " + mark.text)
					check(
						not areas.any(func(a: Rect2): return a.intersects(px)),
						name1 + " nome independente " + mark.text
					)
					check(px.size.y >= 32, name1 + " área do marcador " + mark.text)
					areas.append(px)
				region._location_bar.pressed.emit()
				await settle(6)
				verify(region._page, name1)
				region._location_bar.pressed.emit()
				await settle(3)
		ui.close()

	game.new_game()
	app.set_up_new_progress()
	game.set_flag("talk_rony")
	app.set_region("mine", Vector2.ZERO, false, 3)
	ui.large_story_text = true
	app.show_map()
	await settle(5)
	var leaf: Node = ui.panel.find_child("SurveyFolio", true, false)
	for dim: Vector2i in FORM:
		await shape(dim, true)
		verify(leaf, "Aurora " + str(dim))
	ui.close()


func verify(leaf: Node, name1: String) -> void:
	var image: Control = leaf.print_area
	check(inside(image, ui.panel), name1 + " gravura")
	check(inside(leaf.page, ui.panel), name1 + " índice")
	check(
		not image.get_global_rect().intersects(leaf.page.get_global_rect()), name1 + " leitura independente"
	)
	var spots: Dictionary = image.marks.centres
	var icons: Dictionary = image.marks.spots
	var panel: Rect2 = image.marks.sheet
	var shift: Vector2 = image.marks.offset
	var scale1: Vector2 = image.marks.factor
	for key: String in spots:
		var p: Vector2 = spots[key]
		check(panel.has_point(p), name1 + " símbolo na planta " + key)
		var source: Vector2 = image.marks.actor if key == "actor" else image.marks.targets[key].point
		check(icons[key].distance_to(shift + source * scale1) <= .71, name1 + " posição precisa " + key)
		if key != "actor":
			check(image.marks.find(p) == key, name1 + " símbolo selecionável " + key)
	var mark: Button = leaf.buttons[leaf._selected]
	if leaf.scroll.size.y > mark.size.y:
		check(inside(mark, leaf.scroll), name1 + " seleção à vista")
	check(leaf.scroll.size.y >= 36, name1 + " altura de leitura " + str(leaf.scroll.size.y))


func shape(dim: Vector2i, cut: bool) -> void:
	await arrange(dim, true)
	app.touch_controls.configure({"safe_insets": Vector4(16, 6, 12, 4) if cut else Vector4.ZERO})
	app._refresh_touch_layout()
	await settle(3)


func gesture() -> void:
	app.set_region("town", Vector2(740, 560), false)
	Input.emulate_mouse_from_touch = true
	Input.emulate_touch_from_mouse = true
	await shape(Vector2i(640, 360), true)
	ui.large_story_text = true
	var leaf: Node = await local_sheet()
	var paper: ScrollContainer = leaf.scroll
	paper.scroll_vertical = 0
	var r := paper.get_global_rect()
	var from := Vector2(r.get_center().x, r.end.y - 24)
	var first := InputEventScreenTouch.new()
	first.index = 1
	first.position = root.get_final_transform() * from
	first.pressed = true
	Input.parse_input_event(first)
	Input.flush_buffered_events()
	var height1 := r.size.y - 30
	var old: Vector2 = first.position
	for j in range(1, 9):
		await settle(2)
		var next := InputEventScreenDrag.new()
		next.index = 1
		next.position = root.get_final_transform() * (from - Vector2(0, height1 * j / 8.))
		next.relative = next.position - old
		old = next.position
		Input.parse_input_event(next)
		Input.flush_buffered_events()
	var last := InputEventScreenTouch.new()
	last.index = 1
	last.position = old
	last.pressed = false
	Input.parse_input_event(last)
	Input.flush_buffered_events()
	await settle(8)
	check(paper.scroll_vertical > 0, "Gesto arrasta o índice de portas")
	check(ui.screen_id == "vale_map" and app.world.region == "town", "Gesto mantém página e lugar")
	ui.close()


func churn() -> void:
	await arrange(Vector2i(960, 540), false)
	ui.large_story_text = false
	app.set_region("town", Vector2(720, 596), false)
	var before: float
	var orphans: float
	for i: int in 76:
		var t := Time.get_ticks_usec()
		app.show_map()
		var end := Time.get_ticks_usec()
		await settle(2)
		var flip := Time.get_ticks_usec()
		var region: Node = ui.panel.find_child("RegionalSurvey", true, false)
		region._location_bar.pressed.emit()
		var edge := Time.get_ticks_usec()
		await settle(2)
		for id: String in region._page.buttons:
			var t1 := Time.get_ticks_usec()
			region._page._select(id)
			if i > 5:
				select_cost.append(Time.get_ticks_usec() - t1)
		if i > 5:
			regions.append(end - t)
			effort.append(edge - flip)
		ui.close()
		await settle(2)
		if i == 5:
			before = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
			orphans = Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var count_now := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var orphans_now := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	check(count_now <= before, "Estabilidade da contagem de nós")
	check(orphans_now <= orphans, "Estabilidade dos nós órfãos")
	stress = {
		"repeticoes": 70,
		"nos_antes": before,
		"nos_depois": count_now,
		"orfaos_antes": orphans,
		"orfaos_depois": orphans_now
	}
