extends SceneTree
## Playback through the same Viewport used by the campaign, at 30 Hz.
## Every choice is a real touch or drag. Never writes model state.
const View=preload("res://scripts/festivals/game_view.gd")
const Bindings=preload("res://scripts/control_bindings.gd")
const DAYS:={"linen":13,"boats":19,"stones":33,"broth":46}
var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var args:=OS.get_cmdline_user_args()
var clip:="--clip" in args
var proofs:=[]
var cues:=[]
var result:Dictionary
var frame:=0
var failed:=0
var id:=""
var view:View

func _initialize() -> void:run.call_deferred()

func run() -> void:
	for arg in args:
		if DAYS.has(arg):id=arg
	if out.is_empty() or id.is_empty():quit(2);return
	if clip:DirAccess.make_dir_recursive_absolute(out.path_join("clip"))
	Bindings.apply({})
	view=View.new()
	root.add_child(view)
	view.position=Vector2(90,27)
	view.size=View.PREFERRED
	view.finished.connect(func(receipt:Dictionary):result=receipt)
	view.cue_requested.connect(func(n:String):cues.append([frame,n]))
	setup(DAYS[id],{"weather":"snow" if id=="broth" else "clear"})
	await process_frame
	await sequence(call("_"+id))
	if result.is_empty():
		push_error("No receipt %s"%view.snapshot())
		failed+=1
	clip=false
	view.size=Vector2(480,304)
	setup(DAYS[id]+56,{"reduced_effects":true,"large_story_text":true},result.get("work",{}))
	await shot("ano2")
	await sequence(call("_small_"+id))
	await shot("compacto")
	var report=FileAccess.open(out.path_join("cenas.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"id":id,"fps":30,"frames":frame,"cues":cues,"result":result,"proofs":proofs,"failed":failed}," "))
	report.close()
	print("%s: %d frames / %s"%[id,frame,result])
	quit(failed)

func setup(day:int,settings:Dictionary={},old:Dictionary={}) -> void:
	settings["device"]=Bindings.TOUCH
	view.begin(id,day,old,settings)
	view.activity.set_process(false)

func point(name_:String) -> Vector2:
	var b:=view.activity.get_node_or_null(("DeskChoice" if name_.begins_with("o") else "DeskAction")+name_.substr(1)) as Button
	if not b or not b.visible:
		push_error("Missing "+name_+" "+str(view.snapshot()))
		failed+=1
		return Vector2.ZERO
	return b.get_global_transform_with_canvas()*(b.size*.5)

func touch(p:Vector2,on:bool) -> void:
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.pressed=on
	e.position=p
	root.push_input(e,true)

func sequence(stream:Array) -> void:
	for cmd:Variant in stream:
		if cmd is float or cmd is int:
			await delay(cmd)
		elif cmd is Array:
			var a:=point(cmd[0])
			var b:Vector2=view.activity.surface.screen_at(cmd[1])
			touch(a,true)
			for i in 20:
				var d:=InputEventScreenDrag.new()
				d.index=0
				d.position=a.lerp(b,smoothstep(0,1,(i+1)/20.0))
				root.push_input(d,true)
				await delay(1.0/30)
			touch(b,false)
		elif String(cmd).begins_with("#"):await shot(String(cmd).substr(1))
		elif cmd=="auto":await call("_sail")
		else:
			var p:=point(cmd)
			touch(p,true)
			touch(p,false)

func delay(t:float) -> void:
	for i in roundi(t*30):
		view.activity.advance_time(1.0/30)
		if clip:
			await shot("clip/%04d"%frame,false)
			frame+=1

func shot(name_:String,log_it:=true) -> void:
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image().get_region(Rect2i(view.get_global_rect()))
	if image.save_png(out.path_join(name_+".png"))!=OK:
		failed+=1
	if log_it:proofs.append({"name":name_,"frame":frame,"state":view.snapshot()})

func _linen() -> Array:
	return ["#mesa",1.9,"a1",3.4,"a0",1.3,["o0",Vector2(390,99)],1.5,"o1",.9,"o2","#ocupado",1.4,"o7",1.3,"#matrizes","a0",.74,"#rolo",1.6,"a0",.62,"#dobra",1.7,"#prova","a0",2.3,"#varal","a0"]

func _small_linen() -> Array:return ["a0","o3"]

func _boats() -> Array:
	return ["#largada",1.5,"a0",.7,"o1","o1",1.7,"#encalhe",1.0,"a0",.47,"auto",1.7,"#chegada","a0"]

func _small_boats() -> Array:return ["a1",.8,"o0","a0",.6]

func _sail() -> void:
	for i in 950:
		var s:=view.snapshot()
		if s.phase=="review":return
		if s.phase=="grounded":
			var p:=point("a0")
			touch(p,true)
			touch(p,false)
		elif i%17==0 and s.phase=="afloat":
			var n:=clampi(roundi(((s.target-s.lateral)*.84-.26*s.wind-.35*s.speed)/.33),-2,2)
			if n!=s.trim:
				var p:=point("o0" if n<s.trim else "o1")
				touch(p,true)
				touch(p,false)
		if i in [57,177,333,505]:await shot("canal%d"%i)
		await delay(1.0/30)

func _stones() -> Array:
	return ["#roda",1.6,"a0",.53,"#ataque",.60,"#silencio",1.9,"#eco","o0",.62,"a0",3.0,"a1",1,"o3",.60,"o2",.59,"o0",.9,"#confronto",1.4,"a0",1.2,"o3",.7,"o2",.57,"o2",.56,"o1",.9,"o3",.6,"o1",1,"#frase","a0",3.7,"#lasca","a0"]
func _small_stones() -> Array:return ["a0",1.65]

func _broth() -> Array:
	var stream:=["#banco",1.35,"a0","#pedido",1.3,"o1",.91,"o0",.29,"#concha",.37,"o0",.75,"o0",.77,"#passou","o1",.70,"a0","#coberturas",1.13,"o1",.84,"a0",1.63,"#ema","a0",.93,"o2",.70]
	for i in 4:stream.append_array(["o0",.64])
	stream.append_array(["a0",.82,"o2",.94,"a0",1.66,"a0",.98,"o0",.99])
	for i in 3:stream.append_array(["o0",.66])
	stream.append_array(["a0",.94,"o0",1.19,"#ultima","a0",.6,"#sentando",2.26,"#joana","a0",2.36,"#mesa","a0"])
	return stream
func _small_broth() -> Array:return ["a0","o2",.4,"o0",.3,"o0",.3]
