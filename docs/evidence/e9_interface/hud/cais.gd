extends "vistas.gd"
## A filmagem percorre o cais da cena de campanha com comandos do viewport.
## A posição de início, o inventário e o dia são preparados no perfil descartável.
var touch:bool = "--touch" in OS.get_cmdline_user_args()
var prior:=""
var points:Array
var count_frames:=0
var begin:=0
var hazard:=0
const DELTA:=1.0/30.0

func run()->void:
	if not await initialize():
		quit(2)
		return
	seed(405050)
	game.rng.seed=405050
	game.set_flag("e2_tool_mask",127)
	game.set_flag("talk_rony")
	game.add("seed",4)
	game.quest_index=2
	game.money=580
	game.day=1
	game.minutes=565
	game.energy=58
	game.hunger=48
	game.hp=83
	app.set_region("lake",Vector2(1010,667),false)
	app.select_hotbar_position(2)
	await arrange(Vector2i(640,360) if touch else Vector2i(960,540),touch)
	alert_free()
	app.update_camera(0.0,true)
	await movie()
	var report={"entrada":"tátil" if touch else "teclado","começo":begin,"quadros":count_frames,"fases":points,
		"encobertos":hazard,"falhas":issues,"fps":30,"versão":Engine.get_version_info().string}
	var file:=FileAccess.open(output.path_join("filme.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	await finish()

func movie()->void:
	begin=Engine.get_frames_drawn()
	mark("margem")
	await advance(22)
	mark("caminho")
	joystick(true)
	for i in 180:
		if app.hero.x>=1251:break
		await advance(1)
	joystick(false)
	if app.hero.x<1251:
		issues.append("A caminhada terminou antes do cais, em "+str(app.hero))
		return
	await advance(15)
	if touch:
		var at:Vector2=ui.tools_row.get_child(5).get_global_rect().get_center()
		finger(0,at,true)
		finger(0,at,false)
	else:
		key(KEY_6,true)
		key(KEY_6,false)
	await advance(14)
	if app.tool!=5:
		issues.append("Não equipou a vara.")
		return
	var n:int=game.count("fish")
	mark("lançar")
	press(true)
	await advance(6)
	press(false)
	for i in 450:
		if app.fishing==null or app.fishing.state=="bite":break
		await advance(1)
	if app.fishing==null or app.fishing.state!="bite":
		issues.append("Não chegou à fisgada.")
		return
	await advance(16)
	await record("fisgada")
	mark("recolher")
	press(true)
	await advance(4)
	press(false)
	await advance(24)
	await record("recibo")
	if game.count("fish")<=n:issues.append("Sem peixe na mochila.")
	if hazard>0:issues.append("%d quadros com instrução sobre o arremesso." % hazard)
	await advance(38)

func mark(text:String)->void:
	points.append({"nome":text,"quadro":count_frames,"frame":Engine.get_frames_drawn(),"peixes":game.count("fish")})
	print(text," ",count_frames)

func advance(n:int)->void:
	for i in n:
		app._process(DELTA)
		if app.fishing!=null:
			if prior!=app.fishing.state:
				prior=app.fishing.state
				mark(prior)
			var focus:Rect2=app.get_global_transform_with_canvas()*app.fishing_frame_bounds()
			if ui.hint_label.get_global_rect().intersects(focus):hazard+=1
		count_frames+=1
		await process_frame
		await RenderingServer.frame_post_draw

func joystick(held:bool)->void:
	if touch:
		var r:Rect2=app.touch_controls.control_rect("joystick")
		finger(0,r.get_center()+Vector2(r.size.x*.39,0),held)
	elif held:
		Input.action_press("move_right")
	else:
		Input.action_release("move_right")

func press(held:bool)->void:
	if touch:finger(0,app.touch_controls.control_rect("use_tool").get_center(),held)
	else:key(KEY_SPACE,held)

func key(id:Key,held:bool)->void:
	var event:=InputEventKey.new()
	event.keycode=id
	event.physical_keycode=id
	event.pressed=held
	root.push_input(event,true)

func finger(id:int,at:Vector2,held:bool)->void:
	var event:=InputEventScreenTouch.new()
	event.position=at
	event.index=id
	event.pressed=held
	root.push_input(event,true)
