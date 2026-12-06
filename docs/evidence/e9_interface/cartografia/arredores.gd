extends "vistas.gd"
const LOCAL = [
	["farm", "mine"],
	["town", "mine"],
	["stone", "mine"],
	["lake", "town"],
	["grove", "forest"],
	["forest", "marsh"],
	["marsh", "forest"],
	["town", "town", 4],
]


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(834015)
	game.new_game()
	app.set_up_new_progress()
	game.minutes = 675
	for pair: Array in LOCAL.slice(0, 3) if brief else LOCAL:
		var name1: String = pair[0]
		game.day = pair[2] if pair.size() > 2 else 1
		app.set_region(name1, Vector2(760, 634), false)
		for shape: Array in FORMATS.slice(0, 2) if brief else FORMATS:
			var dims := Vector2i(shape[0], shape[1])
			await arrange(dims, shape[2])
			app.touch_controls.configure({"safe_insets": shape[4]})
			app._refresh_touch_layout()
			ui.large_story_text = shape[3]
			app._process(1. / 60.)
			alert_free()
			app.show_map()
			await settle()
			var key: Button = ui.panel.find_child("Place_" + pair[1], true, false)
			key.grab_focus()
			key.pressed.emit()
			await settle()
			var turn: Button = ui.panel.find_child("TurnAtlas", true, false)
			if turn == null:
				issues.append("Folha ausente " + name1)
				ui.close()
				continue
			turn.pressed.emit()
			await settle(5)
			var tag := (
				"%s-%d-%s"
				% ["feira" if game.day == 4 else name1, shape[0], "amplo" if shape[3] else "normal"]
			)
			await record(tag, false)
			ui.close()
			await settle()
		print(name1)
	await save_log()
	await finish()
