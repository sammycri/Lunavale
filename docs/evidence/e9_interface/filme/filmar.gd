extends "res://tests/test_e3_community_garden.gd"
## Rodado exclusivamente pelo ambiente de filmagem em um perfil separado.
const PLACE := "res://docs/evidence/e9_interface/levantamento/candidata.gd"
const RATE := 30
const FRAME := Vector2i(960, 540)
var camera_driver: InputDriver
var stage: Node
var state: Node
var output: String
var stills := false
var period: String
var takes := {}
var failures := PackedStringArray()

func _start() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	output = OS.get_environment("LUNAVALE_E8_OUTPUT")
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").simplify_path().begins_with(profile+"/") or output.is_empty():
		push_error("Perfil de gravação obrigatório.")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	stills = "--stills" in args
	if "--study" in args:
		stage = load(PLACE).new()
		stage.name = "Lunavale"
		period = "estudo"
	else:
		stage = load("res://scenes/release.tscn").instantiate()
		period = "antes" if "--before" in args else "depois"
	stage.save_directory = "user://pelicula"
	root.add_child(stage)
	stage.set_process(false)
	var crafted:bool = "crafted_ui" in stage.ui and bool(stage.ui.crafted_ui)
	if (period != "antes") != crafted:
		push_error("A filmagem requer a edição indicada da interface.")
		quit(2)
		return
	state = root.get_node("Game")
	camera_driver = InputDriver.new(stage)
	AudioServer.set_bus_mute(0, false)
	stage.music_volume = 0.0
	stage.effects_volume = 1.0
	stage.music._in_focus = true
	stage.music._resumed = true
	stage.start_audio()
	var ok := await route(camera_driver)
	camera_driver.release_all()
	failures.append_array(PackedStringArray(camera_driver.failures))
	for error: String in failures:
		printerr(error)
	var origin := {"engine":Engine.get_version_info().string,"period":period,"fps":RATE,
		"size":[FRAME.x,FRAME.y],"stills":stills,"shots":takes,"errors":failures,
		"inputs":camera_driver.event_count,"day":state.day,"receipts":state.reward_receipts.keys(),
		"complete_garden":"s01" in state.completed_sides,"plant_day":state.flags.get(Garden.GARDEN_PLANTED_DAY,0)}
	var teardown := await Shutdown.shutdown(self,stage)
	ok = ok and teardown.released and failures.is_empty()
	origin.ok = ok
	var file := FileAccess.open(output.path_join("origem.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(origin,"\t"))
	file.close()
	print("PASS " if ok else "FAIL ", period)
	quit(0 if ok else 1)

func shot(name_id: String, seconds: float, schedule: Dictionary = {}) -> void:
	if takes.has(name_id):
		return
	var folder := output.path_join(name_id)
	var stream: FileAccess
	var record := period != "antes" or name_id in ["bau","vazia","pausa","mapa","vizinha","mochila","recibo"]
	if not stills and record:
		stream = FileAccess.open(folder+".rgb", FileAccess.WRITE)
		if not stream:
			failures.append("Gravação impossível: "+name_id)
			return
	var first := -1
	var elapsed := roundi(seconds*RATE)
	var origin: Vector2 = stage.hero
	var screen: String = stage.ui.screen_id
	var day: int = state.day
	var seek: String = ""
	var next_tab := 0
	var events: Array[Dictionary] = []
	for i in elapsed:
		var needs := record and (not stills or i in [0,roundi(elapsed*0.50),elapsed-1])
		if needs or i <= 2 or not seek.is_empty() or i in schedule:
			await process_frame
		var key := 0
		if i in schedule:
			if schedule[i] is Dictionary:
				var cmds: Dictionary = schedule[i]
				if cmds.has("up"):
					camera_driver.release_key(cmds.up)
					events.append({"release":OS.get_keycode_string(cmds.up),"frame":i})
				if cmds.has("down"):
					camera_driver.press_key(cmds.down)
					events.append({"press":OS.get_keycode_string(cmds.down),"frame":i})
			elif schedule[i] is Vector2:
				var at:Vector2=schedule[i]
				for value in [true,false]:
					var tap:=InputEventMouseButton.new()
					tap.button_index=MOUSE_BUTTON_LEFT
					tap.pressed=value
					tap.position=at
					tap.global_position=at
					Input.parse_input_event(tap)
					Input.flush_buffered_events()
					camera_driver.event_count+=1
				events.append({"click":[at.x,at.y],"frame":i})
			elif schedule[i] is String:
				seek = schedule[i]
				next_tab = i
			else:
				key = int(schedule[i])
		if not seek.is_empty() and i>=next_tab:
			var focus := root.gui_get_focus_owner()
			if is_instance_valid(focus) and focus is Button and focus.text.begins_with(seek):
				events.append({"choose":seek, "frame":i})
				seek = ""
				key = KEY_ENTER
			else:
				key = KEY_TAB
			next_tab=i+5
		if key != 0:
			events.append({"key":OS.get_keycode_string(key),"frame":i})
			camera_driver.press_key(key)
			camera_driver.release_key(key)
		camera_driver.step()
		camera_driver.step()
		if not needs:
			continue
		await RenderingServer.frame_post_draw
		var frame := Engine.get_frames_drawn()
		if i==0:
			first = frame
		if not stills and frame != first+i:
			failures.append("Interrupção: %s/%d (%d)" % [name_id,i,frame])
		var img := root.get_texture().get_image()
		if img.get_size()!=FRAME:
			failures.append("Resolução inesperada: "+str(img.get_size()))
			return
		img.convert(Image.FORMAT_RGB8)
		if stills:
			img.save_png("%s-%03d.png"%[folder,i])
		else:
			stream.store_buffer(img.get_data())
	if stream:
		stream.close()
	var dest: Vector2 = stage.hero
	if not seek.is_empty():
		failures.append("Botão fora de alcance: "+seek)
	takes[name_id] = {"events":events,"record":record,"final_screen":stage.ui.screen_id, "first":first,"duration":elapsed,"screen":screen,"day":day,
		"world":stage.world.region,"start":[round(origin.x),round(origin.y)],"end":[round(dest.x),round(dest.y)]}
	print(name_id," ",origin," -> ",dest," ",screen)

func _capture(frame: String) -> bool:
	match frame:
		"01_o_computador": await shot("lembranca",4.0)
	return true

func route(d: InputDriver) -> bool:
	if not await _opening_computer(d) or not await d.travel("town"):
		return false
	if not await garden_pass(d,"vazia"):
		return false
	await shot("placa",4.5,{4:KEY_E})
	if not await d.activate_button("Voltar à praça"):
		return false
	await shot("pausa",4.5,{4:KEY_ESCAPE})
	await shot("mapa",4.8,{3:"Mapa"})
	# Se houver uma vista local no mapa, o mesmo jogador a abrirá.
	for node: Button in stage.ui.panel.find_children("*","Button",true,false):
		if node.is_visible_in_tree() and node.text.begins_with("Arredores"):
			await shot("arredores",3.1,{9:node.get_global_rect().get_center()})
			for page: Control in stage.ui.panel.find_children("*","Control",true,false):
				if not "marks" in page or page.marks == null or not "centres" in page.marks:
					continue
				if not page.marks.centres.has("board"):
					continue
				await shot("trajeto",3.5,{6:page.global_position+page.marks.centres.board})
				if page.marks.chosen != "board" or page.marks.ground.is_empty():
					return d.fail("A carta deve traçar o caminho até o mural da praça.")
				break
			break
	for n in 3:
		if stage.ui.modal:
			await d.tap_key(KEY_ESCAPE)
	if not await d.approach_npc("celia"):
		return false
	await shot("vizinha",4.8,{4:KEY_E})
	await shot("conversa",4.6,{3:"Continuar"})
	await shot("convite",4.8,{3:"Responder"})
	await shot("sementes",3.3,{3:"Aceitar o pedido dos três nabos"})
	if not state.flag("e2_harvest_accepted"):
		return d.fail("O material precisa vir de Célia.")
	if not await _leave_celia_home(d) or not await d.walk_to(Vector2(640,570)):
		return false
	await shot("mural",4.6,{4:KEY_E})
	await shot("encomenda",4.3,{3:"Aceitar · Canteiro de lembranças"})
	if not await d.activate_button("Voltar ao mundo"):
		return false
	await shot("mochila",6.8,{4:KEY_I,62:KEY_RIGHT})
	await d.tap_key(KEY_ESCAPE)
	if not await field(d):
		return false
	if not await d.approach_npc("celia"):
		return false
	await d.tap_key(KEY_E)
	if not await d.activate_button("Entregar materiais"):
		return false
	await shot("entrega",4.4)
	await shot("recibo",5.4,{5:"Entregar a Célia"})
	if not state.completed_sides.has("s01") or not state.reward_receipts.has("side:s01"):
		return d.fail("Faltou a entrega presencial.")
	await shot("obrigada",4.4,{3:"Voltar"})
	if not await d.activate_button("Até logo") or not await _leave_celia_home(d):
		return false
	if not await garden_pass(d,"brotos"):
		return false
	for i in 2:
		if not await _sleep(d) or not await d.travel("town"):
			return false
	if not await garden_pass(d,"madura"):
		return false
	await shot("desfecho",5.5,{8:KEY_E})
	if not _garden_label(d,"Os nabos da horta cresceram") or not await d.activate_button("Voltar à praça"):
		return d.fail("A horta deve apresentar o terceiro estágio.")
	return true

func garden_pass(d:InputDriver, stage_name:String) -> bool:
	if not await d.walk_to(Garden.GARDEN_APPROACH-Vector2(250,0)):
		return false
	await shot(stage_name+"_inicio",1.45)
	d.press_key(KEY_D)
	await shot(stage_name,2.3)
	d.release_all()
	if not await d.walk_to(Garden.GARDEN_APPROACH):
		return false
	await shot(stage_name+"_parada",3.2)
	return true

func _stroke(driver:RefCounted, slot:int) -> void:
	var id:String = {KEY_1:"arar",KEY_2:"semear",KEY_3:"regar"}.get(slot)
	if takes.has(id):
		await super._stroke(driver,slot)
		return
	await shot(id,1.5,{1:slot,12:KEY_SPACE})

func _sleep(driver:RefCounted) -> bool:
	if takes.has("noite"):
		return await super._sleep(driver)
	if not await driver.travel("farm_house") or not await driver.walk_to_marker("bed",Vector2(3,20)):
		return false
	await shot("noite",4.6,{8:KEY_E})
	await shot("acordar",3.6,{5:"Descansar até amanhã"})
	return await driver.travel("farm")

func field(d:InputDriver) -> bool:
	if not await d.travel("farm"):
		return false
	for cell: Vector2i in DONATION_CELLS:
		if not await _face_plot(d,cell):
			return false
		await _stroke(d,KEY_1)
		await _stroke(d,KEY_2)
		if not state.plot_status(cell).planted:
			return d.fail("Faltou uma semente em "+str(cell))
	for night in 2:
		for cell: Vector2i in DONATION_CELLS:
			if not await _face_plot(d,cell):
				return false
			await _stroke(d,KEY_3)
		if night==0:
			await shot("diario",4.8,{6:KEY_J})
			await d.tap_key(KEY_ESCAPE)
		if not await _sleep(d):
			return false
	if not await _face_plot(d,DONATION_CELLS[0]):
		return false
	var actions:Dictionary={}
	for row in 5:
		var pick := 12+row*31
		actions[pick]=KEY_E
		if row<4:
			actions[pick+14]={"down":KEY_S}
			actions[pick+23]={"up":KEY_S,"down":KEY_A}
			actions[pick+24]={"up":KEY_A}
	await shot("colheita",5.45,actions)
	if state.count("turnip") != 5:
		return d.fail("Faltou um nabo após a colheita.")
	return await _report_to_celia(d)
func _take_hoe(driver:RefCounted) -> bool:
	if not await driver.walk_to_marker("storage",Vector2(0,18)):
		return false
	await driver.tap_key(KEY_E)
	await shot("bau",3.6)
	await shot("pegar",2.4,{5:"Pegar a enxada"})
	if driver.main.tool_access_mask()!=1 or not state.reward_receipts.has("story:e2:farm_chest"):
		return driver.fail("Faltou a enxada do baú.")
	return true
