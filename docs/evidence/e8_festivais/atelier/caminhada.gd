extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## A controlled walk through the first venue. No movement is interpolated
## by the recorder. The character follows ordinary action presses via
## _process() at 60Hz. Start and clock are set; the HUD is hidden to
## inspect shapes. Save files are isolated in the private profile.
const ScenePath := "res://tests/fixtures/festival_campaign.gd"
const DT := 1.0/60
var segment: String
var frames := 0
var tick := 0
var why: Array[String]
var trace := []
var pressed: Array[StringName] = []
var min_alpha := 1.0
var roof_samples := {}
var residents := {}
var out: FileAccess
var width:=576
var height:=324

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	out=FileAccess.open(output.path_join("rgb.bin"),FileAccess.WRITE)
	if not out:
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load(ScenePath))
	scene.save_directory="user://e8_walk_art"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	game.day=4
	game.minutes=599
	scene.set_region("town",Vector2(57,549),false)
	resize_to(Vector2i(576,324))
	for _i in 10:
		game.minutes=599
		scene._process(DT)
		await process_frame
		await RenderingServer.frame_post_draw
	await walk("rua",Vector2(126,540))
	await walk("abrindo",Vector2(126,511))
	await hold("lona",65)
	await walk("passagem",Vector2(216,519))
	await walk("bastidor",Vector2(216,464))
	await walk("por trás",Vector2(131,457))
	await hold("atrás da mala",27)
	await walk("caminho do coreto",Vector2(208,402))
	await walk("degraus",Vector2(196,340))
	await walk("palco",Vector2(195,314))
	await hold("respiro",44)
	await walk("descida",Vector2(211,386))
	await walk("passagem",Vector2(215,527))
	await walk("banca",Vector2(271,532))
	await hold("carrinho",33)
	await walk("travessia",Vector2(156,564))
	await walk("escrivaninha",Vector2(141,604))
	await hold("papel",45)
	set_motion([])
	out.close()
	if min_alpha>.45: why.append("Falta transparência ao passar por trás da lona")
	if roof_samples.size()<12: why.append("A lona abriu sem transição")
	var report := {"format":"RGB24","width":width,"height":height,"fps":30,
			"frames":frames,"art_only":true,"ticks":tick,"dt":DT,
			"min_opacity":min_alpha,"roof_steps":roof_samples.size(),"trace":trace,"failures":why}
	var f:=FileAccess.open(output.path_join("caminhada.json"),FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(report," ")+"\n")
	var shut:=await Shutdown.shutdown(self,scene)
	print(frames, " quadros em ", width, "×", height, " / ", why)
	quit(0 if shut.released and why.is_empty() else 1)

func walk(part:String,to:Vector2) -> void:
	segment=part
	for i in 180:
		if not why.is_empty(): return
		var diff:Vector2=to-scene.hero
		if diff.length()<3.5:
			set_motion([])
			return
		var acts:Array[StringName]=[]
		if absf(diff.x)>1.7:
			acts.append(&"move_right" if diff.x>0 else &"move_left")
		if absf(diff.y)>1.7:
			acts.append(&"move_down" if diff.y>0 else &"move_up")
		set_motion(acts)
		await step()
	set_motion([])
	why.append("Sem acesso em %s de %s até %s" % [part,scene.hero,to])

func hold(part:String,ticks:int) -> void:
	set_motion([])
	segment=part
	for _i in ticks:
		await step()

func set_motion(acts:Array) -> void:
	for key in pressed:
		if not key in acts:
			Input.action_release(key)
	for key in acts:
		if not key in pressed:
			Input.action_press(key)
	pressed.assign(acts)

func step() -> void:
	tick+=1
	# Let the real campaign clock run after the first approach.
	if tick<45:
		game.minutes=599
	scene._process(DT)
	await process_frame
	await RenderingServer.frame_post_draw
	if tick%2: return
	var opts:Dictionary=scene.world.festival_stage._opacity
	if segment=="atrás da mala":
		min_alpha=minf(min_alpha,opts.get("game",1.0))
	roof_samples[roundi(scene.world.festival_stage._roof*60)]=true
	var img:=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if frames==0:
		width=img.get_width()
		height=img.get_height()
	out.store_buffer(img.get_data())
	if frames%5==0:
		var hero:Vector2=scene.hero
		trace.append({"segment":segment,"frame":frames,"xy":[hero.x,hero.y],"time":game.minutes,
				"roof":scene.world.festival_stage._roof,"alpha":opts.duplicate(),
				"target":scene.nearest.get("role",scene.nearest.get("kind",""))})
	frames+=1
