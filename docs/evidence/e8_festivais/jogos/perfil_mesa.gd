extends SceneTree
## Isolated production table only. Useful to compare the art, weather and
## active correspondence without charging map routing to the minigame.
const View = preload("res://scripts/festivals/game_view.gd")
const Table = preload("res://scripts/festivals/post_table.gd")
const Controls = preload("res://scripts/control_bindings.gd")
const WARM := 60
const SAMPLES := 360
var view: View
var _rows: Array[Dictionary] = []
var _profile: Dictionary


func _initialize() -> void:
	run.call_deferred()


func mount(wet:bool) -> void:
	view=View.new()
	root.add_child(view)
	view.size=View.PREFERRED
	view.position=(root.get_visible_rect().size-view.size)*.5
	view.begin("post",4,{},{"weather":"rain" if wet else "clear"})
	view.activity.set_process(false)


func retire() -> void:
	view.queue_free()
	await process_frame
	await process_frame
	view=null


func activate(index:int) -> void:
	var location:Vector2
	if index==3:
		var b:=view.activity.get_node("DeskAction0") as Button
		location=b.get_global_rect().get_center()
	else:
		location=(view.activity.stage as Table).screen_at(Vector2(Table.bag_x(index),101))
	for pressed:bool in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=pressed
		e.position=location
		root.push_input(e,true)


func measure(which: String) -> void:
	var draw := PackedFloat64Array()
	var cpu := PackedFloat64Array()
	var gpu := PackedFloat64Array()
	var frames := PackedFloat64Array()
	var ticks := PackedFloat64Array()
	var viewport:=root.get_viewport_rid()
	for i in WARM+SAMPLES:
		var start := Time.get_ticks_usec()
		if view:
			view.activity.advance_time(1.0/60)
			if which=="moving" and i%50==0:
				var state:=view.snapshot()
				if state.phase=="welcome":activate(3)
				elif state.phase=="sort":activate(int(state.card.y))
				elif state.phase=="sign":activate(2)
		var tick:=Time.get_ticks_usec()-start
		await process_frame
		await RenderingServer.frame_post_draw
		if i>=WARM:
			ticks.append(tick/1000.0)
			frames.append((Time.get_ticks_usec()-start)/1000.0)
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
			draw.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	_rows.append({"mode":which,"frame_ms":stats(frames),"cpu_render_ms":stats(cpu),
		"gpu_ms":stats(gpu),"tick_ms":stats(ticks),"draw_calls":stats(draw),
		"texture_memory_bytes":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))})


func stats(values:PackedFloat64Array) -> Dictionary:
	values.sort()
	var result:Dictionary={}
	for p:int in [50,95,99,100]:
		result["p%d"%p]=snappedf(values[mini(values.size()-1,ceili(float(p)*values.size()/100)-1)],.001)
	return result


func counts() -> Dictionary:
	return {"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphans":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"textures":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))}


func run() -> void:
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if output.is_empty():
		quit(2)
		return
	Engine.max_fps=0
	Controls.apply({})
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	await measure("empty")
	mount(false)
	await measure("clear")
	await retire()
	mount(true)
	await measure("wet")
	await measure("moving")
	await retire()
	var baseline:=counts()
	for cycle in 20:
		mount(true)
		activate(3)
		activate(1)
		view.activity.advance_time(.16)
		await RenderingServer.frame_post_draw
		await retire()
	var final:=counts()
	var ok:=int(final.nodes)==int(baseline.nodes) and int(final.orphans)==int(baseline.orphans)
	_profile={
		"engine":Engine.get_version_info().string, "gpu":RenderingServer.get_video_adapter_name(),
		"window":[root.size.x,root.size.y],"view_size":[View.PREFERRED.x,View.PREFERRED.y],
		"warmup":WARM,"samples":SAMPLES,"rows":_rows,
		"cycles":20,"baseline":baseline,"after":final,"ok":ok,
	}
	var file:=FileAccess.open(output.path_join("perfil.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(_profile,"  "))
	print("Profile %d cases and 20 reopen cycles. OK=%s"%[_rows.size(),ok])
	quit(0 if ok else 1)
