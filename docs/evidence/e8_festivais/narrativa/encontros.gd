extends SceneTree
## Probes actual release NPCs without changing production code or writing a player's profile.
## Pass --case=<index> to replay just one case. See encontros.md for commands and caveats.
const Fair := preload("res://scripts/e3_return_fair.gd")
const Seasonal := preload("res://scripts/e3_seasonal_festivals.gd")
var routines: Script
const Story := preload("res://scripts/vertical_slice_story.gd")
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SAMPLES := [
	[7, "inicio"], [23, "inicio"], [39, "inicio"], [55, "inicio"],
	[7, "aurora"], [23, "aurora"], [39, "aurora"], [55, "aurora"],
	[55, "refeicao"], [7, "retorno"], [63, "aurora"], [79, "aurora"],
	[95, "aurora"], [111, "aurora"], [63, "memoria"], [79, "memoria"],
	[95, "memoria"], [111, "memoria"], [7,"pedido"], [23,"pedido"],
	[39,"pedido"], [55,"pedido"]
]
const RELEASE := "res://scenes/release.tscn"
var step_seconds := 0.1
var walk_from_board := false
var include_zones := false
var scene: Node
var game: Node
var driver: Driver
var issues := PackedStringArray()
var results: Array = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var out := OS.get_environment("LUNAVALE_E8_OUTPUT")
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or out.is_empty():
		push_error("Forneça um perfil isolado e um diretório de saída.")
		quit(2)
		return
	var which := -1
	var first := 0
	var last := SAMPLES.size()-1
	for arg in OS.get_cmdline_user_args():
		if arg=="--walk": walk_from_board=true
		if arg=="--zones": include_zones=true
		if arg.begins_with("--to="): last=int(arg.trim_prefix("--to="))
		if arg.begins_with("--from="): first=int(arg.trim_prefix("--from="))
		if arg.begins_with("--case="): which = int(arg.trim_prefix("--case="))
		if arg.begins_with("--step="): step_seconds = float(arg.trim_prefix("--step="))
	if step_seconds <= 0.0 or step_seconds > 0.25 or which < -1 or which >= SAMPLES.size() or first < 0 or first >= SAMPLES.size():
		quit(2)
		return
	scene = load(RELEASE).instantiate()
	scene.save_directory = "user://e8_encontros"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	routines = load("res://scripts/vertical_slice_routines.gd")
	driver = Driver.new(scene)
	if last<first or last>=SAMPLES.size():
		quit(2)
		return
	for index in range(first,last+1):
		if which >= 0 and index != which:
			continue
		print("Perfil ", index, " · ", SAMPLES[index])
		var data: Dictionary = await study(int(SAMPLES[index][0]), str(SAMPLES[index][1]))
		if data.is_empty(): issues.append("Série sem dados %s" % index)
		results.append(data)
		save_report(out)
	driver.release_all()
	var teardown: Dictionary = await Shutdown.shutdown(self,scene)
	if not teardown.released:
		issues.append("Cena retida na saída.")
	save_report(out)
	print("Séries concluídas ", results.size(), " · erros ", issues.size())
	quit(0 if issues.is_empty() else 1)

func save_report(out: String) -> void:
	var file := FileAccess.open(out.path_join("encontros.json"),FileAccess.WRITE)
	if file == null:
		issues.append("Falha de escrita.")
		return
	file.store_string(JSON.stringify({"scene":RELEASE,"godot":Engine.get_version_info().string,"step_seconds":step_seconds, "walk_from_board":walk_from_board,
		"issues":issues, "cases":results}, "\t")+"\n")

func setup(day: int, progress: String) -> void:
	game.new_game()
	scene.set_up_new_progress()
	scene.started = true
	scene.ui.close()
	game.day = day
	game.minutes = 360
	if progress != "inicio":
		game.quest_index = 6
		game.flags[Story.TOOL_MASK] = 127
		for flag in ["boss4","talk_celia","talk_bento","talk_iara","talk_rony"]:
			game.set_flag(flag)
	if progress == "refeicao":
		game.quest_index = 14
		game.set_flag("lineage")
		assert(game.community_meal_pending())
	elif progress == "retorno":
		game.quest_index = 17
		game.set_flag("restored")
	elif progress == "pedido":
		for id in ["s01","s02","s06","s07","s08","s09"]:
			game.set_flag(Story.request_flag(id))
		for item in ["turnip","copper","fish","fiber","wood","stew"]:
			game.inventory[item] = 10
	elif progress == "memoria":
		game.day = day-56
		var previous_event: String = {63:Fair.ID,79:Seasonal.LIGHTS,95:Seasonal.VIGIL,111:Seasonal.ROOTS}[day]
		if not finish_activity(previous_event):
			issues.append("Falha na preparação do histórico anterior.")
		game.day = day
	scene.npc_states.clear()

func study(day: int, progress: String) -> Dictionary:
	setup(day,progress)
	var event: Dictionary
	for candidate: Dictionary in scene.social_calendar_festivals(game.season_index()):
		if candidate.day == (day-1)%14+1 and (candidate.id == Fair.ID or Seasonal.SITES.has(candidate.id)):
			event=candidate
	if event.is_empty():
		issues.append("Festa ausente no dia %s"%day)
		return {}
	var hosts: Dictionary
	var board: Vector2
	if event.id == Fair.ID:
		hosts = {"celia":routines.WORK_POINTS.celia[2].target,"bento":routines.WORK_POINTS.celia[0].target}
		board = Fair.BOARD
	else:
		hosts = Seasonal.SITES[event.id].hosts
		board = Seasonal.SITES[event.id].board
	var observer := board + Vector2(0,110)
	scene.set_region(event.region,observer,false)
	scene.hero=scene.world.nearest_walkable(observer)
	scene.update_npcs(0.001)
	var data := {"day":day,"profile":progress,"quest":game.quest_index,"event":event.id,"opens":event.opens,"closes":event.closes,
		"region":event.region,"weather":game.weather_kind(),"observer":coords(scene.hero),"host":{}}
	var points := {"before":event.opens-10.0,"first":float(event.opens),"during":(event.opens+event.closes)*0.5,"after":event.closes+20.0}
	var snaps := {}
	for id: String in hosts:
		data.host[id]={"target":coords(hosts[id]),"walkable":scene.world.walkable(hosts[id]), "distance_board":rounded(board.distance_to(hosts[id])),
			"arrived":null,"seconds_at_target":0.0,"closest":null, "samples":{}, "first_minute_in_region":null}
	while not snaps.has("after"):
		game.tick(step_seconds)
		scene.update_npcs(step_seconds)
		if game.minutes >= event.opens and game.minutes < event.closes:
			for id: String in hosts:
				var resident: Dictionary = scene.npc_states[id]
				if resident.area != event.region:
					continue
				var h: Dictionary = data.host[id]
				if h.first_minute_in_region == null:
					h.first_minute_in_region = rounded(game.minutes)
				var distance: float = resident.pos.distance_to(hosts[id])
				if h.closest == null or distance < float(h.closest):
					h.closest = rounded(distance)
				if distance <= 1.0:
					if h.arrived == null:
						h.arrived=rounded(game.minutes)
					h.seconds_at_target += step_seconds
		for stage: String in points:
			if not snaps.has(stage) and game.minutes >= float(points[stage]):
				snaps[stage]={"states":scene.npc_states.duplicate(true),"minute":game.minutes}
				for id: String in hosts:
					var actor: Dictionary = scene._person(id)
					var state: Dictionary = scene.npc_states[id]
					data.host[id].samples[stage] = {"minute":rounded(game.minutes),"npc_area":state.area,"npc_pos":coords(state.pos),
						"goal":scene._resident_goal(actor, game.is_raining()).key,"routine":state.routine_key,"activity":scene.npc_presence(actor).activity,
						"moving":state.moving,"listed":scene.available_npcs().has(actor)}
	# The second pass restores each saved trajectory sample in memory. Conversation
	# effects are isolated per speaker and stage. An absent host is interviewed in
	# their actual location, while the sample still records their absence at the party.
	for id: String in hosts:
		var h: Dictionary = data.host[id]
		h.seconds_at_target=rounded(h.seconds_at_target)
		for stage: String in ["before","during","done","after"]:
			var origin := "during" if stage=="done" else stage
			var approach: Vector2 = board if walk_from_board and origin=="during" and h.samples[origin].listed else Vector2.INF
			h.samples[origin]["after_activity" if stage=="done" else "dialogue"]=await read_talk(day,progress,snaps[origin],id,str(event.id),stage=="done",approach)
	return data

func finish_activity(event: String) -> bool:
	if event==Fair.ID:
		for i in 3:
			if not Fair.pick_up(game,i) or not Fair.place(game,i).success:
				return false
		return Fair.completed(game)
	Seasonal.join(game,event)
	for i in (1 if event == Seasonal.LIGHTS else 3):
		if not Seasonal.record(game,event,i).success:
			return false
	return Seasonal.complete(game,event)

func read_talk(day: int, progress: String, snap: Dictionary, id: String, event: String, done: bool, from_board: Vector2) -> Dictionary:
	setup(day,progress)
	game.minutes=snap.minute
	if done and not finish_activity(event):
		issues.append("Conclusão indisponível %s"%event)
	var state: Dictionary=snap.states[id]
	if scene.world.region!=state.area:
		scene.set_region(state.area,state.pos,false)
	scene.npc_states=snap.states.duplicate(true)
	var at := Vector2(state.pos)
	var found := false
	for distance in [20,16,24,12,8]:
		for direction in [Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.ONE.normalized(),-Vector2.ONE.normalized(),Vector2(1,-1).normalized(),Vector2(-1,1).normalized()]:
			var pos: Vector2 = at+direction*distance
			if not scene.world.walkable(pos):
				continue
			scene.hero=pos
			scene.find_nearest()
			if scene.nearest.get("kind")=="npc" and scene.nearest.data.id==id:
				found=true
				break
		if found: break
	if not found:
		return {"input":"unreachable"}
	var result: Dictionary = {"area":scene.world.region,"player":coords(scene.hero),"input":"E","beats":[]}
	if from_board.is_finite():
		var goal := Vector2(scene.hero)
		if include_zones and not done:
			result.merge(interaction_zone(at,id))
		scene.hero = scene.world.nearest_walkable(from_board)
		var start_pos := Vector2(scene.hero)
		var elapsed: float = driver.simulated_seconds
		var movements := driver.event_count
		var crossed: bool = await driver.walk_to(goal)
		driver.release_all()
		scene.find_nearest()
		var target: bool = scene.nearest.get("kind") == "npc" and scene.nearest.data.id == id
		result["walk"]={"start":coords(start_pos), "goal":coords(goal), "end":coords(scene.hero),
			"seconds":rounded(driver.simulated_seconds-elapsed), "key_events":driver.event_count-movements, "success":crossed and target}
		if not crossed or not target:
			result.input = "missed"
			if not driver.failures.is_empty():
				result.walk["reason"]=driver.failures.back()
			return result
		result.player = coords(scene.hero)
	await driver.tap_key(KEY_E)
	if not scene.ui.modal:
		issues.append("E não abriu o painel %s %s"%[id,day])
		return result
	for beat in 7:
		var page := capture_page()
		result.beats.append(page)
		var opts: Array = page.options
		var next := ""
		for label in ["Continuar","Responder"]:
			if label in opts:
				next=label
		if next.is_empty(): break
		if not await driver.activate_button(next):
			issues.append("Não foi possível ler %s"%next)
			break
	scene.ui.close()
	if include_zones and not done and id=="celia" and event==Fair.ID and from_board.is_finite():
		var south := at+Vector2.DOWN*20.0
		if scene.world.walkable(south):
			scene.hero=south
			scene.find_nearest()
			var label: String = scene.nearest.get("label","")
			await driver.tap_key(KEY_E)
			result["south_20px"]={"position":coords(south),"label":label,
				"response":capture_page() if scene.ui.modal else {"toast":scene.ui.toast_label.text}}
			scene.ui.close()
	return result

func interaction_zone(origin: Vector2,id: String) -> Dictionary:
	var grid: Array[String] = []
	var labels := {}
	for y in range(-40,41,4):
		var row := ""
		for x in range(-40,41,4):
			scene.hero = origin + Vector2(x,y)
			if not scene.world.walkable(scene.hero):
				row += "#"
				continue
			scene.find_nearest()
			if x*x+y*y<=24*24:
				var label: String = scene.nearest.get("label","—")
				labels[label]=int(labels.get(label,0))+1
			if scene.nearest.is_empty():
				row += "."
			elif scene.nearest.get("id") == id and scene.nearest.get("kind") == "npc":
				row += "H"
			elif scene.nearest.get("kind") == "festival":
				row += "F"
			else:
				row += "o"
		grid.append(row)
	return {"grid_4px":grid, "labels_in_24px":labels}

func capture_page() -> Dictionary:
	var text: Array[String] = []
	var options: Array[String] = []
	for child: Control in scene.ui.panel.find_children("*","Control",true,false):
		if not child.is_visible_in_tree(): continue
		if child is Button and not child.text.is_empty():
			options.append(child.text)
		elif child is Label and not child.text.is_empty() and child != scene.ui.screen_footer:
			text.append(child.text)
		elif child is RichTextLabel and not child.text.is_empty():
			text.append(child.get_parsed_text())
	return {"page":scene.ui.screen_id,"speaker":scene.ui.conversation_speaker,"labels":text,"options":options}

func coords(pos: Vector2) -> Array:
	return [rounded(pos.x),rounded(pos.y)]

func rounded(value: float) -> float:
	return snappedf(value,0.01)
