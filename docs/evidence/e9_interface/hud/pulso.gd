extends "vistas.gd"
## Mede o custo de informar aos instrumentos e o custo do quadro inteiro.
## As comparações usam a mesma cena, horário e inventário.
var runs:Array
var quick:Array
var _head:int
var _goal:String
var display:RID
var memory_before:int
const FRAMES:=210
const WARM:=40

func run()->void:
	if not await initialize():quit(2);return
	seed(397455)
	Engine.max_fps=60
	display=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(display,true)
	game.set_flag("e2_tool_mask",127)
	game.set_flag("talk_rony")
	game.add("seed",4)
	game.day=4
	game.quest_index=2
	game.minutes=620
	app.set_region("town",Vector2(300,490),false)
	_goal=game.current_quest().objective
	quick=app.hotbar_snapshot()
	for profile in [[960,540,false],[640,360,true]]:
		await arrange(Vector2i(profile[0],profile[1]),profile[2])
		var before:int=app.get_child_count()
		for path in ["regular","intenso","sem_hud"]:
			if path=="sem_hud":ui.hud.hide();app.touch_controls.hide()
			else:ui.hud.show()
			var stats:Dictionary=await measure(path)
			stats.id=path
			stats.res=profile
			stats.nodes=app.get_child_count()
			stats.child_delta=int(stats.nodes)-before
			runs.append(stats)
		ui.hud.show()
		alert_free()
	var file:=FileAccess.open(output.path_join("pulso.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"sets":runs,"failures":issues,"frames":FRAMES,"warmup":WARM,
		"engine":Engine.get_version_info().string,"gpu":RenderingServer.get_video_adapter_name(),
		"cpu":OS.get_processor_name(),"temp":OS.get_environment("LUNAVALE_E8_PROFILE").length()>0}, "  "))
	file.close()
	await finish()

func measure(state:String)->Dictionary:
	var report_time:Array[float]=[]
	var cpu:Array[float]=[]
	var gpu:Array[float]=[]
	var calls:Array[float]=[]
	var memory:Array[float]=[]
	var total_nodes:Array[float]=[]
	var rig=ui.get("field_instruments")
	var layouts:int=rig.layout_count if rig else 0
	var enabled:=state!="sem_hud"
	var stress:=state=="intenso"
	game.money=841
	var rid:=display
	for ix in FRAMES+WARM:
		var slot:=((ix/13)%7) if stress else 0
		game.minutes=620.0+float(ix)/18.0
		game.hunger=69-float(ix)*.001
		game.hp=100-(ix%100/20)*20 if stress else 80
		game.energy=90-ix%33 if stress else 73
		if ix%65==1 and stress:game.money+=3
		var hint:="E • Conversar com Célia" if stress and ix%46>22 else ""
		var rect:=Rect2(Vector2(22+ix*2,70+ix%22),33*Vector2(1,1.4))
		var u:=Time.get_ticks_usec()
		if enabled:
			if stress and ix%72==11:ui.toast("Recebeu uma carta da fazenda.")
			ui.update_hud(app.world,slot,hint,_goal,127,quick,slot)
			ui.keep_actor_visible(rect,1.0/60.0)
		var elapsed:=Time.get_ticks_usec()-u
		await process_frame
		await RenderingServer.frame_post_draw
		if ix<WARM:continue
		report_time.append(float(elapsed))
		cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		memory.append(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0)
		total_nodes.append(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var out:={"envio_us":summary(report_time),"cpu_ms_viewport":summary(cpu),"gpu_ms_viewport":summary(gpu),
		"drawcalls":summary(calls),"texture_mib":summary(memory),"nodes_total":summary(total_nodes)}
	if rig:out.layouts=int(rig.layout_count)-layouts
	alert_free()
	print(state," ",int(out.envio_us.p95)," μs")
	return out

func summary(values:Array[float])->Dictionary:
	var v:=values.duplicate()
	v.sort()
	var mid:=floori(.50*(v.size()-1))
	var last:=floori(.95*(v.size()-1))
	return {"p50":v[mid],"p95":v[last],"max":v.back()}
