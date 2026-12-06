extends "validar.gd"
## Follow only the ink shown by the candidate as waypoints, with gameplay
## input. No route from the test driver's pathfinder is used.
var steps: Array


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(16553)
	game.minutes = 631
	game.set_flag("talk_rony")
	keyboard = preload("res://tests/real_input_driver.gd").new(app)
	await arrange(Vector2i(960, 540), false)
	app.set_region("farm", Vector2(795, 624), false)
	for phase: String in ["town", "stone", "mine"]:
		await keyboard.tap_key(KEY_M)
		await settle()
		if not check(ui.screen_id == "vale_map", "M abre a carta em " + app.world.region):
			break
		var chart: Node = ui.panel.find_child("RegionalSurvey", true, false)
		await keyboard.mouse_click(
			root.get_final_transform() * chart._markers.mine.get_global_rect().get_center()
		)
		await keyboard.mouse_click(
			root.get_final_transform() * chart._location_bar.get_global_rect().get_center()
		)
		if not check(chart._local_mode, "Folha abre em " + app.world.region):
			break
		var plan: Node = chart._page.print_area
		check(plan.marks.chosen == phase, "Seleção automática da perna " + phase)
		var ink: PackedVector2Array = plan.marks.ground.duplicate()
		var outward := Vector2.ZERO
		for exit1: Dictionary in app.world.exits:
			if exit1.target == phase:
				outward = exit1.outward
		await record(app.world.region, false)
		if outward.length() > 0:
			ink.append(ink[-1] + outward * 35.)
		await keyboard.tap_key(KEY_ESCAPE)
		await keyboard.tap_key(KEY_ESCAPE)
		await follow(ink)
		if not check(app.world.region == phase, "Perna jogada chega a " + phase):
			break
	if app.world.region == "mine":
		await keyboard.tap_key(KEY_M)
		await settle()
		var leaf: Node = ui.panel.find_child("SurveyFolio", true, false)
		await keyboard.mouse_click(
			root.get_final_transform() * leaf.buttons.mine_ascend.get_global_rect().get_center()
		)
		var exit_path: PackedVector2Array = leaf.print_area.marks.ground.duplicate()
		for i: int in exit_path.size():
			exit_path[i] = exit_path[i] * 32
		await record("escada", false)
		await keyboard.tap_key(KEY_ESCAPE)
		await keyboard.advance(.40)
		await follow(exit_path)
		if check(ui.screen_id == "aurora_exit", "Escada exige confirmação ao atingir o limiar"):
			await keyboard.activate_button("Subir para Pedra Clara")
			check(app.world.region == "stone", "Confirmação leva para Pedra Clara")
	var fd := FileAccess.open(output.path_join("jornada.json"), FileAccess.WRITE)
	fd.store_string(JSON.stringify({"percurso": steps, "falhas": issues, "verificacoes": checks}, "  "))
	fd.close()
	await finish()


func follow(ink: PackedVector2Array) -> void:
	var name1: String = app.world.region
	var start_time: float = keyboard.simulated_seconds
	var segments := PackedVector2Array([app.hero])
	var trail := PackedVector2Array()
	for i: int in range(1, ink.size()):
		var total := ceili(ink[i].distance_to(ink[i - 1]) / 6.)
		for j: int in range(1, total + 1):
			trail.append(ink[i - 1].lerp(ink[i], float(j) / total))
	print(name1, " ", ink, " ", path_health(ink, name1))
	for p: Vector2 in trail:
		var no_move := 0
		for tick: int in 650:
			var old: Vector2 = app.hero
			var dir := old.direction_to(p)
			if old.distance_to(p) < 2:
				break
			keyboard.steer(dir)
			keyboard.step()
			if tick % 120 == 119:
				await process_frame
			if old == app.hero:
				no_move += 1
			else:
				no_move = 0
			if no_move >= 30:
				check(false, "Parado em %s para %s, em %s" % [old, p, name1])
				keyboard.release_all()
				return
			if ui.modal or app.world.region != name1:
				break
		if keyboard.frame_count % 15 == 0 or ui.modal or name1 != app.world.region:
			segments.append(app.hero)
		if ui.modal or app.world.region != name1:
			break
	keyboard.release_all()
	steps.append(
		{
			"de": name1,
			"a": app.world.region,
			"visor": ui.screen_id,
			"segundos": keyboard.simulated_seconds - start_time,
			"linha": str(ink),
			"pés": str(segments)
		}
	)
	await settle()
