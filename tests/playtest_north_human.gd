extends SceneTree
## Local interactive visual review. No Main/catalog configuration or save calls.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Source=preload("res://tests/north_human_review_source.gd")
const PREFIX="res://assets/art/action_v6/mining_north_human_pilot02/"
const FIXTURE=PREFIX+"fixture_pending01.json"
const FIXTURE_SHA="8cd00919eb4ecde850a3d6587af11ca6d65dc33735cfef9c1e7cbeadb2d67df2"
const STARTS: Array[float]=[0.0,0.1,0.14,0.18,0.4]
const DURATION:=0.475

class Actor extends Node2D:
	var review: Node2D
	func _draw() -> void:
		var index: int=review.frame_index()
		if index<0:
			draw_texture_rect(review.textures[review.idle_path],Rect2(-27,-50,54,54),false)
		else:
			var sample: Dictionary=review.samples[index].duplicate(true)
			sample.tool.visible=review.show_tool
			if not review.renderer.draw(self,sample,review.equipment[index],Vector2.ZERO,47.0,Color.WHITE,review.resolve):
				push_error("A revisão não conseguiu compor a pose.");get_tree().quit(1)

class Review extends Node2D:
	var renderer: Script
	var actor_layout: Array=[[Vector2(230,365),1],[Vector2(700,415),4]]
	var key_starts: Array[float]=STARTS.duplicate()
	var view_name:="norte"
	var fixture_path:=FIXTURE
	var fixture_sha:=FIXTURE_SHA
	var loader_path:="res://tests/north_human_review_source.gd"
	var review_path:="res://tests/playtest_north_human.gd"
	var durations_ms: Array[int]=[100,40,40,220,75]
	var textures: Dictionary={}
	var idle_path: String
	var samples: Array[Dictionary]=[]
	var equipment: Array[Dictionary]=[]
	var actors: Array[Actor]=[]
	var active:=false
	var elapsed:=0.0
	var gap:=0.55
	var paused:=false
	var repeating:=true
	var show_tool:=true
	var speeds: Array[float]=[1.0,0.5,0.25]
	var speed_index:=0
	var buttons: Dictionary={}
	var initialized:=false
	func resolve(path: String) -> Texture2D: return textures.get(path)
	func frame_index() -> int:
		if not active:return -1
		var result:=0
		for i: int in range(1,5):
			if elapsed+0.000000001>=key_starts[i]:result=i
		return result
	func refresh() -> void:
		if initialized:
			buttons.pause.text="Continuar (P)" if paused else "Pausar (P)"
			buttons.repeat.text="Repetir: sim (R)" if repeating else "Repetir: não (R)"
			buttons.speed.text="Velocidade: %s×"%str(speeds[speed_index])
			buttons.tool.text="Ferramenta: visível" if show_tool else "Ferramenta: oculta"
		queue_redraw()
		for actor: Actor in actors:actor.queue_redraw()
	func strike() -> void:
		active=true;elapsed=0.0;paused=false;refresh()
	func toggle_pause() -> void:paused=not paused;refresh()
	func toggle_repeat() -> void:repeating=not repeating;gap=0.55;refresh()
	func toggle_tool() -> void:show_tool=not show_tool;refresh()
	func change_speed() -> void:speed_index=(speed_index+1)%speeds.size();refresh()
	func step_key(direction: int) -> void:
		var index:=frame_index()
		index=(0 if direction>0 else 4) if index<0 else posmod(index+direction,5)
		active=true;paused=true;elapsed=key_starts[index];refresh()
	func _process(delta: float) -> void:
		if paused:return
		var scaled:=delta*speeds[speed_index]
		if active:
			elapsed=minf(elapsed+scaled,DURATION)
			if elapsed>=DURATION:active=false;gap=0.65
		elif repeating:
			gap-=scaled
			if gap<=0:strike()
		refresh()
	func _input(event: InputEvent) -> void:
		if not event is InputEventKey or not event.pressed or event.echo:return
		match event.keycode:
			KEY_SPACE:strike()
			KEY_P:toggle_pause()
			KEY_R:toggle_repeat()
			KEY_LEFT:step_key(-1)
			KEY_RIGHT:step_key(1)
			KEY_ESCAPE:get_tree().quit()
			_:return
		get_viewport().set_input_as_handled()
	func label(value: String,at: Vector2,size: int=16,color: Color=Color("ded5ba")) -> void:
		draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1a2d28"))
		label("Lunavale · revisão da picareta ao "+view_name,Vector2(24,36),25)
		label("Picareta própria de Lunavale · candidata "+view_name+" em revisão.",Vector2(24,67),16)
		label("Tamanho no jogo",Vector2(170,138),18)
		label("Ampliação 4×",Vector2(615,138),18)
		for pair: Array in actor_layout:
			var feet: Vector2=pair[0];var zoom: int=pair[1]
			draw_line(feet-Vector2(30*zoom,0),feet+Vector2(30*zoom,0),Color("61776b"),1)
		var names: Array[String]=["Preparo","Descida","Impacto","Compressão","Recolhimento"]
		var index:=frame_index()
		label(("%s · quadro %d/5 · %d ms"%[names[index],index+1,roundi(elapsed*1000)]) if index>=0 else "Repouso",Vector2(25,430),17)
		label("Espaço: golpe    P: pausa    ← / →: quadros    R: repetir    Esc: sair",Vector2(24,462),15)
		label("Revisão visual: "+view_name+" / picareta inicial. Não é uma sessão de mineração na vila.",Vector2(24,525),14)
	func add_button(id: String,text: String,x: float,width: float,action: Callable) -> void:
		var button:=Button.new();button.text=text;button.position=Vector2(x,478);button.size=Vector2(width,31)
		button.focus_mode=Control.FOCUS_NONE;button.pressed.connect(action);add_child(button);buttons[id]=button
	func _ready() -> void:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for pair: Array in actor_layout:
			var actor:=Actor.new();actor.review=self;actor.position=pair[0];actor.scale=Vector2.ONE*int(pair[1]);add_child(actor);actors.append(actor)
		add_button("strike","Golpear (Espaço)",24,162,strike)
		add_button("pause","Pausar (P)",194,140,toggle_pause)
		add_button("repeat","Repetir: sim (R)",342,175,toggle_repeat)
		add_button("speed","Velocidade: 1×",525,160,change_speed)
		add_button("tool","Ferramenta: visível",693,241,toggle_tool)
		initialized=true;refresh()

func _initialize() -> void:call_deferred("run")

func run() -> void:
	var smoke:=false
	var capture:=false
	var evidence_root:=""
	for option: String in OS.get_cmdline_user_args():
		if option=="--smoke-test":smoke=true
		elif option=="--capture-cycle":capture=true
		elif option.begins_with("--evidence-root="):evidence_root=option.trim_prefix("--evidence-root=")
		else:push_error("Opção desconhecida:"+option);quit(1);return
	if smoke and capture:push_error("Choose smoke or cycle capture");quit(1);return
	if not evidence_root.is_empty() and not smoke and not capture:push_error("Evidence root requires a capture or smoke run");quit(1);return
	if evidence_root.is_empty():evidence_root="res://test-results/north_lunavale_cycle01" if capture else "res://test-results/north_human_interactive_smoke02"
	if DisplayServer.get_name()=="headless":push_error("Abra esta revisão com renderização gráfica.");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	DisplayServer.window_set_title("Lunavale · revisão experimental da mineração norte")
	var loaded: Dictionary=Source.read(FIXTURE,FIXTURE_SHA)
	if not loaded.get("valid",false):push_error("Fonte da revisão:"+str(loaded.get("reason_code")));quit(1);return
	var review:=Review.new();review.renderer=Renderer;review.idle_path=loaded.idle_path
	review.textures=loaded.textures;review.samples.assign(loaded.samples);review.equipment.assign(loaded.equipment_by_key)
	root.add_child(review)
	if capture:
		for frame: int in 5:await process_frame
		await capture_cycle(review,loaded,evidence_root)
	if smoke:
		for frame: int in 5:await process_frame
		await run_smoke(review,evidence_root)

func send_key(code: Key) -> void:
	for pressed: bool in [true,false]:
		var event:=InputEventKey.new();event.keycode=code;event.physical_keycode=code;event.pressed=pressed
		Input.parse_input_event(event);Input.flush_buffered_events()
	await process_frame

func run_smoke(review: Review,folder: String) -> void:
	if not folder.begins_with("res://test-results/") or ".." in folder or "\\" in folder or DirAccess.dir_exists_absolute(folder):push_error("Use a fresh bounded smoke output");quit(1);return
	review.set_process(false);review.repeating=false
	await send_key(KEY_SPACE)
	if not review.active or review.frame_index()!=0:push_error("Space did not start strike");quit(1);return
	var observed: Array[int]=[review.frame_index()]
	for key: int in range(1,5):review._process(review.key_starts[key]-review.key_starts[key-1]);observed.append(review.frame_index())
	if observed!=[0,1,2,3,4]:push_error("Wrong ordered keys:"+str(observed));quit(1);return
	await send_key(KEY_P);var frozen:=review.elapsed;review._process(0.2)
	if not review.paused or review.elapsed!=frozen:push_error("Pause changed pose");quit(1);return
	await send_key(KEY_RIGHT)
	if review.frame_index()!=0 or not review.paused:push_error("Step next failed");quit(1);return
	await send_key(KEY_LEFT)
	if review.frame_index()!=4:push_error("Step previous failed");quit(1);return
	await send_key(KEY_P);review._process(0.075)
	if review.active or review.frame_index()!=-1:push_error("Did not return to idle");quit(1);return
	await send_key(KEY_R);review._process(0.7)
	if not review.active:push_error("Repeat did not restart");quit(1);return
	review.buttons.speed.emit_signal("pressed")
	if review.speeds[review.speed_index]!=0.5:push_error("Speed button failed");quit(1);return
	review.buttons.tool.emit_signal("pressed")
	if review.show_tool:push_error("Tool comparison button failed");quit(1);return
	review.buttons.tool.emit_signal("pressed");review.strike();review.toggle_pause()
	for frame: int in 3:await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(folder)
	if root.get_texture().get_image().save_png(folder+"/review01.png")!=OK:push_error("Capture failed");quit(1);return
	print("PASS "+review.view_name+" review: real input, five keys, pause, stepping, idle, repeat, speed and tool comparison. No publication or save calls.")
	quit()

func capture_cycle(review: Review,loaded: Dictionary,folder: String) -> void:
	if not folder.begins_with("res://test-results/") or ".." in folder or "\\" in folder or DirAccess.dir_exists_absolute(folder):
		push_error("New bounded cycle output required");quit(1);return
	DirAccess.make_dir_recursive_absolute(folder)
	review.set_process(false);review.repeating=false;review.paused=false;review.speed_index=0
	var timing: Array[Dictionary]=[]
	for rate: int in [30,60,144]:
		review.strike();var entries: Array[Dictionary]=[];var ticks:=ceili(DURATION*rate)
		entries.append({"tick":0,"elapsed":review.elapsed,"key":review.frame_index()})
		for tick: int in range(1,ticks+1):
			review._process(1.0/rate);entries.append({"tick":tick,"elapsed":review.elapsed,"key":review.frame_index()})
		timing.append({"rate":rate,"samples":entries,"ended_idle":not review.active})
	var frames: Array[Dictionary]=[]
	review.active=false;review.elapsed=0;review.refresh()
	await capture_frame(review,folder,frames,-1,-1)
	for cycle: int in 2:
		await send_key(KEY_SPACE)
		await capture_frame(review,folder,frames,cycle,0)
		for tick: int in range(1,ceili(DURATION*60)+1):
			review._process(1.0/60)
			await capture_frame(review,folder,frames,cycle,tick)
		for tick: int in range(1,7):
			review._process(1.0/60)
			await capture_frame(review,folder,frames,cycle,30+tick)
	var report: Dictionary={"scope":"Two deterministic60Hz visual cycles through actual interactive review input/rendering and30/60/144 timeline samples. No Main, HP/mining effects or human playback acceptance.","fixture":review.fixture_path,"fixture_sha256":review.fixture_sha,"source_hashes":loaded.source_hashes,"review_sha256":FileAccess.get_sha256(review.review_path),"loader_sha256":FileAccess.get_sha256(review.loader_path),"shared_review_sha256":FileAccess.get_sha256("res://tests/playtest_north_human.gd"),"durations_ms":review.durations_ms,"timing":timing,"frames":frames,"artistic_approval":false,"publication":false}
	var file:=FileAccess.open(folder+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  ")+"\n");file.close()
	print(JSON.stringify({"capture_frames":frames.size(),"rates":3,"publication":false}));quit()

func capture_frame(review: Review,folder: String,frames: Array[Dictionary],cycle: int,tick: int) -> void:
	for frame: int in 2:await process_frame
	await RenderingServer.frame_post_draw
	var path:=folder+"/frame_%03d.png"%frames.size()
	if root.get_texture().get_image().save_png(path)!=OK:push_error("Cycle capture failed");quit(1);return
	frames.append({"path":path,"sha256":FileAccess.get_sha256(path),"cycle":cycle,"tick":tick,"elapsed":review.elapsed,"key":review.frame_index(),"paused":review.paused,"show_tool":review.show_tool})
