extends "res://docs/evidence/e9_interface/mochila/registrar.gd"
## Paired measurements on the same campaign and renderer. The stopwatch
## measures synchronous menu work; GPU counters are sampled after layout.
const WARM=4
const REPS=24
var timings:Dictionary={}
var lifetime:Dictionary={}
var name_:String
var stock_size:=0

func wait_frames(n:=2)->void:
	for i:int in n:await process_frame

func fill_stock()->void:
	ui.close()
	game.new_game()
	game.flags["e2_tool_progression"]=true
	game.flags["e2_tool_mask"]=127
	game.inventory={}
	game.inventory_order=[]
	for id:String in CONTENT.ITEMS:game.inventory[id]=35
	ui.inventory_state={}
	app.select_hotbar_position(3)
	stock_size=game.inventory_positions().size()
	game.save_game()

func counts()->Dictionary:
	var gpu_now:=DisplayServer.get_name()!="headless"
	return {"objects":Performance.get_monitor(Performance.OBJECT_COUNT),
		"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"orphans":Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),
		"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME) if gpu_now else 0,
		"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) if gpu_now else 0,
		"panel_nodes":ui.panel.find_children("*","Node",true,false).size() if ui.modal else 0}

func note(key:String,at:int)->void:
	var elapsed:=Time.get_ticks_usec()-at
	if not timings[name_].has(key):timings[name_][key]=[]
	timings[name_][key].push_back(elapsed)

func practice(round_:int)->void:
	for i:int in range(-WARM,REPS):
		ui.close()
		await wait_frames()
		var at:=Time.get_ticks_usec()
		app.show_inventory(false,"wood")
		if i>=0:note("abrir",at)
		await wait_frames(3)
	lifetime[name_].push_back({"round":round_,"open":counts()})
	for k:int in 8:
		var b:Array=ui.inventory_view.position_buttons
		for i:int in b.size():
			var pos:Button=b[i]
			if pos.has_focus():continue
			var at:=Time.get_ticks_usec()
			pos.grab_focus()
			if k>0:note("escolher",at)
			if i%4==0:await wait_frames(1)
	for j:int in range(-WARM,REPS):
		var at:=Time.get_ticks_usec()
		ui.inventory_view._move_stack(0,1)
		if j>=0:note("mover_e_salvar",at)
		await wait_frames(3)
	for title:String in ["cozinha","baú","caderno","balcão"]:
		for i:int in range(-WARM,12):
			ui.close()
			await wait_frames(1)
			var at:=Time.get_ticks_usec()
			match title:
				"cozinha":app.show_kitchen()
				"baú":app.show_storage()
				"caderno":app.show_collection()
				"balcão":app.show_shop({"id":"bento","name":"Bento"})
			if i>=0:note("abrir_"+title,at)
			await wait_frames(2)
	ui.close()
	await wait_frames(6)
	lifetime[name_][-1]["closed"]=counts()

func describe(samples:Array)->Dictionary:
	samples.sort()
	var n:=samples.size()
	return {"samples":n,"min_us":samples[0],"p50_us":samples[n/2],"p90_us":samples[ceili(n*.9)-1],"p95_us":samples[ceili(n*.95)-1],"p99_us":samples[ceili(n*.99)-1],"max_us":samples[-1]}

func run()->void:
	if not begin():return
	Engine.max_fps=120
	var from:=Time.get_ticks_msec()
	var tables:Dictionary={}
	await viewport(Vector2i(960,540),false,false)
	fill_stock()
	for species:Dictionary in CONTENT.SPECIES:game.collection[species.id]=1
	var round_:=0
	for modern:bool in [false,true,true,false]:
		round_+=1
		ui.crafted_ui=modern
		name_="estojo" if modern else "anterior"
		if not timings.has(name_):
			timings[name_]={}
			lifetime[name_]=[]
		print(round_," · ",name_)
		await practice(round_)
	for page:String in timings:
		tables[page]={}
		for id:String in timings[page]:
			tables[page][id]=describe(timings[page][id])
	if game.inventory.wood!=35:errors.push_back("Pilha alterada")
	var meta:={"godot":Engine.get_version_info().string,"device":RenderingServer.get_video_adapter_name(),
		"slots":stock_size,"elapsed_s":.001*(Time.get_ticks_msec()-from),"size":root.get_visible_rect(),
		"cpu_us":tables,"counts":lifetime}
	var file:=FileAccess.open(output.path_join("custo.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(meta,"\t"))
	file.close()
	for key:String in tables.anterior:
		print(key," ",tables.anterior[key].p95_us," → ",tables.estojo[key].p95_us," µs")
	await finish()
