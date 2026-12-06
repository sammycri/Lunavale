extends "mapas.gd"
const Driver:=preload("res://tests/real_input_driver.gd")
const DIRECTIONS:=[Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]
const NAMES:=["frame_ms","update_ms","render_cpu_ms","render_gpu_ms","batches"]
var actor:Driver

func run()->void:
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	if DisplayServer.get_name()=="headless" or not await populate():
		quit(2)
		return
	var large:="--wide" in OS.get_cmdline_user_args()
	resize_to(Vector2i(1600,900) if large else PLAYER_VIEW)
	actor=Driver.new(scene)
	game.set_flag("talk_rony")
	game.set_flag("home")
	game.quest_index=Content.QUESTS.size()
	var t:Dictionary={}
	samples=240
	warmup=30
	for abysmal:bool in [false,true]:
		scene.set_region("stone",Vector2(1184,312),false)
		for i in 18:await process_frame
		if abysmal and not game.prepare_abyss_expedition().get("valid",false):
			errors.append("Expedition failed")
			break
		for n:int in ([1,8,24] if abysmal else [1,8,12]):
			var tag:String=("abismo" if abysmal else "aurora")+"-%02d"%n
			t[tag]=await read(tag,n,abysmal)
	actor.release_all()
	actor=null
	var sink:=FileAccess.open(output.path_join("times.json"),FileAccess.WRITE)
	sink.store_string(JSON.stringify({"gpu":RenderingServer.get_video_adapter_name(),
		"resolution":encode(root.size),"warmup":warmup,"samples":samples,"rows":t},"  "))
	if errors:printerr(errors)
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func read(tag:String,n:int,abysmal:bool)->Dictionary:
	seed(81427)
	var loading:=Time.get_ticks_usec()
	scene.set_region("mine",Vector2.ZERO,false,n,abysmal)
	var open_ms:=(Time.get_ticks_usec()-loading)*.001
	var rows:=[PackedFloat64Array(),PackedFloat64Array(),PackedFloat64Array(),PackedFloat64Array(),PackedFloat64Array()]
	var rid:=root.get_viewport_rid()
	var trace:=PackedVector2Array()
	var first:=0.
	var hot:=0
	for i in range(-warmup,samples):
		if i>=0 and i%16==0:actor.steer(DIRECTIONS[(i/16)%4])
		game.minutes=600
		var tick:=Time.get_ticks_usec()
		scene._process(1./60.)
		var update:=(Time.get_ticks_usec()-tick)*.001
		await process_frame
		await RenderingServer.frame_post_draw
		var ms:=(Time.get_ticks_usec()-tick)*.001
		if i<0:
			if i==-warmup:first=ms
			continue
		rows[0].append(ms)
		rows[1].append(update)
		rows[2].append(RenderingServer.viewport_get_measured_render_time_cpu(rid))
		rows[3].append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		rows[4].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		trace.append(scene.hero)
		if ms>16.667:hot+=1
	actor.release_all()
	if scene.world.region!="mine" or scene.world.floor_index!=n:errors.append("Unexpected exit at "+tag)
	var result:={"load_ms":open_ms,"first_ms":first,"late":hot,
		"texture_bytes":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),"trail":hash(trace)}
	for j in 5:result[NAMES[j]]=percentiles(rows[j])
	print(tag," ",result.frame_ms)
	return result

