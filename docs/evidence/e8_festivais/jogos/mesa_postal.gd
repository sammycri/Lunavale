extends SceneTree
## Uses the production Control and viewport input. Optional --clip outputs the
## demonstration, a rejected paper, a delivery and the stamped card in motion.
const View = preload("res://scripts/festivals/game_view.gd")
const Table = preload("res://scripts/festivals/post_table.gd")
const Controls = preload("res://scripts/control_bindings.gd")
var view: View
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var clip := "--clip" in OS.get_cmdline_user_args()
var frame := 0
var marks: Array[Dictionary] = []
var sounds: Array[String] = []
var result: Dictionary
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _setup(day: int, options := {}, previous := {}) -> void:
	view.begin("post",day,previous,options)
	view.activity.set_process(false)


func _action(index: int) -> void:
	var b := view.activity.get_node("DeskAction%d" % index) as Button
	_tap(b.get_global_transform_with_canvas()* (b.size*0.5))


func _object(index: int) -> void:
	_tap((view.activity.stage as Table).screen_at(Vector2(Table.bag_x(index),102)))


func _tap(p: Vector2) -> void:
	for down: bool in [true,false]:
		var e := InputEventScreenTouch.new()
		e.index=0
		e.pressed=down
		e.position=p
		root.push_input(e,true)


func _delay(seconds: float, motion := false) -> void:
	if not motion or not clip:
		view.activity.advance_time(seconds)
		return
	var ticks := roundi(seconds*30)
	for i in ticks:
		view.activity.advance_time(1.0/30)
		await _shot("clip/%04d" % frame,false)
		frame += 1


func _shot(name: String, log_it:=true) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var rect := Rect2i(view.get_global_rect())
	image = image.get_region(rect)
	if image.save_png(output.path_join(name+".png"))!=OK:
		failures += 1
		push_error("Cannot save "+name)
	if log_it:
		var table := view.activity.stage as Table
		var bounds := table.fitted()
		var origin := table.position+bounds.position
		marks.append({"name":name,"frame":frame,"state":view.snapshot(),
			"surface":[origin.x,origin.y,bounds.size.x,bounds.size.y]})


func _check(expr:bool, msg:String) -> void:
	if not expr:
		failures += 1
		push_error(msg)


func _to_sign() -> void:
	for n in range(int(view.snapshot().index),6):
		var c: Vector3i = view.snapshot().card
		await _delay(.85,true)
		_object(c.x if c.z else c.y)
		await _delay(.62,true)


func _run() -> void:
	if output.is_empty():
		push_error("Set LUNAVALE_E8_OUTPUT to an isolated directory")
		quit(2)
		return
	if clip: DirAccess.make_dir_recursive_absolute(output.path_join("clip"))
	Controls.apply({})
	view=View.new()
	root.add_child(view)
	view.position=Vector2(90,27)
	view.size=View.PREFERRED
	view.cue_requested.connect(func(k:String):sounds.append(k))
	view.finished.connect(func(receipt:Dictionary):result=receipt)
	_setup(4,{"weather":"rain"})
	await process_frame
	await _shot("01_mesa")
	await _delay(1.5,true)
	_action(1)
	await _delay(.81,true)
	await _shot("02_exemplo")
	await _delay(1.5,true)
	_action(0)
	await _delay(.82,true)
	await _shot("03_triagem")
	_tap((view.activity.stage as Table).screen_at(Table.PAPER))
	await _shot("04_leitura")
	await _delay(1.3,true)
	_object(2)
	await _delay(.24,true)
	await _shot("05_engano")
	await _delay(.50,true)
	await _shot("06_recuperacao")
	await _delay(.70,true)
	_object(0)
	await _delay(.20,true)
	await _shot("07_voo")
	await _delay(.15,true)
	await _shot("08_boca")
	await _delay(.0667,true)
	await _shot("09_insercao")
	await _delay(.42,true)
	_check(int(view.snapshot().index)==1,"First envelope was not delivered.")
	await _to_sign()
	await _delay(1.4,true)
	await _shot("10_carimbos")
	_object(1)
	await _delay(.30,true)
	await _shot("11_impressao")
	await _delay(1.6,true)
	await _shot("12_postal")
	_action(0)
	_check(int(result.get("score",-1))==83 and result.get("work",{}).get("stamp")=="leaf","Unexpected receipt")
	var first_sounds := sounds.duplicate()
	clip=false
	_setup(60,{"weather":"clear","large_story_text":true},{"stamp":"leaf","clean":5,"returned":false})
	await _shot("13_reencontro")
	_action(0)
	_object(0)
	await _delay(.65)
	await _delay(.30)
	await _shot("14_devolvida")
	view.request_back()
	await _shot("15_saida")
	_setup(4,{"weather":"rain","large_story_text":true,"reduced_effects":true})
	view.size=Vector2(480,304)
	await process_frame
	await _shot("16_compacta")
	_action(0)
	await _shot("17_compacta_carta")
	_setup(4,{"weather":"clear","device":Controls.CONTROLLER})
	view.size=View.PREFERRED
	await process_frame
	var evt:=InputEventJoypadButton.new()
	evt.button_index=JOY_BUTTON_A
	evt.pressed=true
	root.push_input(evt,true)
	await _shot("18_controle")
	await _to_sign()
	await _delay(.45)
	await _shot("19_sem_marca")
	for i in 3:
		_object(i)
		await _delay(.6)
		await _shot("marca%d"%i)
		_action(1)
	for mode in ["wet","reduced","clear"]:
		_setup(4,{"weather":"clear" if mode=="clear" else "rain","reduced_effects":mode=="reduced"})
		await _shot("tempo_"+mode+"_a")
		await _delay(.51)
		await _shot("tempo_"+mode+"_b")
	var f := FileAccess.open(output.path_join("captura.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"marks":marks,"sounds":first_sounds,"receipt":result,"frames":frame,"failures":failures},"  "))
	print("Postal table: %d stills, %d frames, %d failures." % [marks.size(),frame,failures])
	quit(1 if failures else 0)
