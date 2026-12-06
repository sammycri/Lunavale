extends "../hud/vistas.gd"
## Ensaio da carta regional e da planta subterrânea na campanha.
const FORMATS = [
	[960, 540, false, false, Vector4.ZERO],
	[640, 360, true, false, Vector4.ZERO],
	[960, 540, false, true, Vector4.ZERO],
	[640, 360, true, true, Vector4(21, 10, 23, 12)],
	[480, 280, false, false, Vector4.ZERO],
	[1040, 420, true, false, Vector4(34, 6, 4, 10)],
	[540, 320, true, false, Vector4.ZERO],
	[1280, 720, false, false, Vector4.ZERO],
]
const CHARTS = [
	["inicio", "farm", "", 1, false, 1],
	["estradas", "town", "forest", 1, false, 8],
	["visita", "lake_sisters_home", "", 1, false, 11],
	["pedreira", "stone", "mine", 1, false, 9],
	["feira", "town", "", 1, false, 4],
	["aurora", "mine", "", 1, false, 1],
	["guardiao", "mine", "", 4, false, 1],
	["poço", "mine", "", 3, false, 5],
	["abismo", "mine", "", 1, true, 56],
]


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(834015)
	for place: Array in CHARTS:
		if brief and place[0] not in ["inicio", "estradas", "aurora", "abismo"]:
			continue
		game.new_game()
		app.set_up_new_progress()
		game.minutes = 675
		game.day = 1 if place[1] == "mine" else place[5]
		if place[0] != "inicio":
			for key: String in ["farm", "town", "lake", "stone", "forest"]:
				game.set_flag("visited_" + key)
			game.set_flag("talk_rony")
			game.set_flag("e2_tool_mask", 127)
		if place[4]:
			game.quest_index = game.Content.QUESTS.size()
			game.set_flag("home")
			game.region = "stone"
			game.prepare_abyss_expedition()
		var cave: bool = place[1] == "mine"
		var pos := Vector2.ZERO if cave else Vector2(760, 634)
		app.set_region(place[1], pos, place[4], place[3], place[4])
		if app.world.region != place[1]:
			issues.append("Lugar indisponível " + str(place[1]))
			continue
		for shape: Array in FORMATS.slice(0, 2) if brief else FORMATS:
			var dims := Vector2i(shape[0], shape[1])
			await arrange(dims, shape[2])
			app.touch_controls.configure({"safe_insets": shape[4]})
			app._refresh_touch_layout()
			ui.large_story_text = shape[3]
			app._process(1. / 60.)
			alert_free()
			app.show_map()
			await settle(4)
			if place[2] != "":
				var key: Button = ui.panel.find_child("Place_" + place[2], true, false)
				if not key:
					issues.append("Região sem marcador " + str(place[2]))
				else:
					key.grab_focus()
					key.pressed.emit()
					await settle()
			var tag := "%s-%d-%s" % [place[0], shape[0], "amplo" if shape[3] else "normal"]
			await record(tag, false)
			ui.close()
			await settle()
		print(place[0])
	await save_log()
	await finish()
