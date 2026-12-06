extends SceneTree
## Interleaved pairs at the same station; just the art selection changes.
## Both variants update and render the complete scene. No save or readback.
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Calendar = preload("res://scripts/festivals/catalog.gd")
const Actors = preload("res://scripts/festivals/residents.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")

const NEIGHBOR := {"post":"farm","linen":"forest","boats":"town","stones":"town","broth":"forest"}
const ORDER = [true,false,false,true,false,true,true,false]
var app: Node
var game: Node
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var minute:=0
var samples:Dictionary={}

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or DisplayServer.get_name()=="headless" or not Trial.from_args():
		quit(2)
		return
	app=load("res://scenes/release.tscn").instantiate()
	app.set_script(load("res://docs/evidence/e8_festivais/desempenho/cinco/campanha_alternada.gd"))
	root.add_child(app)
	app.set_process(false)
	app.new_game()
	app.start_audio()
	app.started=true
	app.ui.close()
	game=root.get_node("Game")
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for id:String in NEIGHBOR:
		var e:Dictionary=Calendar.get_event(id)
		var at:Vector2=e.game_pos+Vector2(0,34)
		game.day=Calendar.date_in_year(e)
		minute=int(e.closes)-25
		game.minutes=minute
		app.set_region(e.region,at,false)
		app.npc_states.clear()
		await frame()
		var expecting:=PackedStringArray()
		for i:String in Actors.cast_members(id):
			var goal:Dictionary=app._resident_goal(app._person(i),game.is_raining())
			if str(goal.get("key","")).begins_with("festival:"):expecting.append(i)
		for i in 600:
			if ready_cast(expecting):break
			app.update_npcs(.25)
		if not ready_cast(expecting):
			push_error("Elenco incompleto em "+id)
			quit(1)
			return
		var snapshot:Dictionary=app.npc_states.duplicate(true)
		# Precondition both sides without counting the initial cold visit.
		var results:=Array()
		for step in range(-2,ORDER.size()):
			app.old_prepare=false
			app.set_region(NEIGHBOR[id],Vector2(750,420),false)
			for i in 6:await frame()
			app.npc_states=snapshot.duplicate(true)
			app.old_prepare=ORDER[step]
			var t:=Time.get_ticks_usec()
			app.set_region(e.region,at,false)
			var configured:float=(Time.get_ticks_usec()-t)/1000.
			var first:float=await frame()
			var max_later:float=0.
			for i in 30:max_later=maxf(max_later,await frame())
			if step>=0:
				results.append({"old":app.old_prepare,"configure_ms":configured,"first_ms":first,
					"entry_ms":configured+first,"later_max_ms":max_later,
					"texture_mib":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.})
		samples[id]={"expected":expecting,"runs":results}
	var file:=FileAccess.open(output.path_join("entradas.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(samples," "))
	file.close()
	var clean:=await Shutdown.shutdown(self,app)
	quit(0 if clean.released else 1)

func ready_cast(ids:PackedStringArray)->bool:
	if ids.is_empty():return false
	for id in ids:
		if not app._resident_at_festival(id):return false
	return true

func frame()->float:
	var t:=Time.get_ticks_usec()
	game.minutes=minute
	app._process(1.0/60)
	await process_frame
	await RenderingServer.frame_post_draw
	return (Time.get_ticks_usec()-t)/1000.
