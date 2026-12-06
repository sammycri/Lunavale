extends "res://docs/evidence/e8_festivais/base/paisagem.gd"

const Candidate=preload("ensaio/candidata.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const ROUTES={
	"town":[Vector2(735,536),Vector2.RIGHT],
	"forest":[Vector2(801,117),Vector2.DOWN],
	"grove":[Vector2(1452,546),Vector2.LEFT],
	"farm":[Vector2(550,518),Vector2.RIGHT],
	"marsh":[Vector2(956,585),Vector2.LEFT],
	"lake":[Vector2(836,575),Vector2.LEFT],
	"stone":[Vector2(786,618),Vector2.UP],
}
var columns:=PackedStringArray(["frame_ms","update_ms","cpu_ms","gpu_ms","draw_calls"])
var frames:=180
var driver:RefCounted
var modes:=PackedStringArray(["empty","plants","plants","empty"])
var regions:PackedStringArray=ROUTES.keys()


func run()->void:
	var prof:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not prof or not OS.get_user_data_dir().replace("\\","/").begins_with(prof+"/") or not output or DisplayServer.get_name()=="headless":
		quit(2)
		return
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--modes="):modes=arg.trim_prefix("--modes=").split(",")
		if arg.begins_with("--frames="):frames=maxi(40,int(arg.trim_prefix("--frames=")))
		if arg.begins_with("--sites="):regions=arg.trim_prefix("--sites=").split(",")
	var data:={
		"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),
		"platform":OS.get_name(),"processor":OS.get_processor_name(),"display":DisplayServer.get_name(),
		"frames":frames,"warmup":warmup,"runs":[]}
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	game=root.get_node("Game")
	for m in modes.size():
		var samples_per_mode:Dictionary
		scene=Candidate.source(modes[m]).new()
		scene.save_directory="user://e8_tree_cost_"+str(m)
		root.add_child(scene)
		scene.set_process(false)
		game.new_game()
		driver=Driver.new(scene)
		scene.started=true
		scene.ui.close()
		scene.ui.hud.show()
		for region:String in regions:
			var start:=Time.get_ticks_usec()
			scene.set_region(region,ROUTES[region][0],false)
			var cost:=float(Time.get_ticks_usec()-start)*.001
			scene.elapsed=17.0
			scene.preferences.values.reduced_effects=false
			resize_to(PLAYER_VIEW)
			samples_per_mode[region]=await _route(region,cost)
			print(modes[m]," ",region," ",samples_per_mode[region].frame_ms)
		driver.release_all()
		driver=null
		data.runs.append({"mode":modes[m],"regions":samples_per_mode})
		var teardown:=await Shutdown.shutdown(self,scene)
		if not teardown.released:errors.append("Cena ainda ativa")
	var f:=FileAccess.open(output.path_join("quadros.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(data,"  ")+"\n")
	f.close()
	for issue in errors:push_error(issue)
	quit(0 if errors.is_empty() else 1)


func _route(region:String,load_ms:float)->Dictionary:
	var rows:Array[PackedFloat64Array]=[]
	for key in columns:rows.append(PackedFloat64Array())
	var viewport:=root.get_viewport_rid()
	var turn:=maxi(frames/4,1)
	var length:=0.
	var footprints:PackedVector2Array
	var watch:Array=[]
	var hot:Array=[]
	var max_visible:=0
	for i:int in range(-warmup,frames):
		if i>=0 and i%turn==0:driver.steer(ROUTES[region][1]*(1 if (i/turn)%2==0 else -1))
		game.minutes=600
		var last:Vector2=scene.hero
		var t:=Time.get_ticks_usec()
		scene._process(1./60)
		var cpu:=float(Time.get_ticks_usec()-t)*.001
		await process_frame
		await RenderingServer.frame_post_draw
		var duration:=float(Time.get_ticks_usec()-t)*.001
		if i<0:
			if i==-warmup:watch.append(duration)
			continue
		length+=last.distance_to(scene.hero)
		footprints.append(scene.hero)
		rows[0].append(duration)
		rows[1].append(cpu)
		rows[2].append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		rows[3].append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
		rows[4].append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if duration>16.667:
			hot.append([i,duration,cpu])
	driver.steer(Vector2.ZERO)
	if scene.world.region!=region or length<50.0:errors.append("Rota interrompida em "+region)
	var data:={"size":[root.size.x,root.size.y],"load_ms":load_ms,"first_frame_ms":watch[0],
		"position_hash":hash(footprints),"walked":length,"texture_bytes":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"over_budget":hot}
	for index:int in range(columns.size()):data[columns[index]]=percentiles(rows[index])
	return data
