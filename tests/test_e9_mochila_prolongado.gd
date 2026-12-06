extends "res://tests/test_e9_mochila.gd"
## Cycles visible menu journeys for a bounded wall-clock interval. Drive inside
## a disposable desktop. No real keyboard, mouse or application preferences
## are changed. Write a checkpoint after each completed round.
const DELAY:=5400
const MAX_RATE:=30
const SCOPES:=["res://scripts/interface/mochila","res://assets/art/interface/mochila"]
const FILES:=["res://scripts/interface.gd","res://scripts/main.gd","res://scripts/release_campaign.gd","res://scripts/item_catalog.gd","res://scripts/game_state.gd",
	"res://scripts/interface/atelier.gd","res://scripts/interface/binding.gd","res://tests/test_e9_mochila.gd","res://tests/test_e9_mochila_prolongado.gd"]
var origin:int
var manifest:Dictionary={}
var rounds:Array[Dictionary]=[]
var total:=DELAY
var parse_times:Array[int]=[]
var until_draw:Array[int]=[]
var events:=0
var previous_frames:=0
var initial_orphan:= -1
var clock:String
var raw:Dictionary
var private_marker:bool
var profile_hash:String

func sources()->Dictionary:
	var map:Dictionary={}
	for file:String in FILES:
		map[file]=FileAccess.get_sha256(file)
	for name_:String in SCOPES:
		for filename:String in DirAccess.get_files_at(name_):
			if filename.get_extension() not in ["png","gd"]:continue
			var path:=name_.path_join(filename)
			map[path]=FileAccess.get_sha256(path)
	return map

func heading(page:String)->void:
	phase=("ampliada-" if is_compact else "padrão-")+page

func send(event:InputEvent)->void:
	events+=1
	var t:=Time.get_ticks_usec()
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	parse_times.append(Time.get_ticks_usec()-t)
	if events%17==0:
		await RenderingServer.frame_post_draw
		until_draw.append(Time.get_ticks_usec()-t)
	await wait_frames(2)

func stats(series:Array[int])->Dictionary:
	if series.is_empty():return {"samples":0}
	series.sort()
	var n:=series.size()
	return {"samples":n,"p50_us":series[n/2],"p95_us":series[ceili(n*.95)-1],"max_us":series[-1]}

func read_count()->Dictionary:
	var n:=Engine.get_frames_drawn()
	var span:=n-previous_frames
	previous_frames=n
	return {"elapsed_s":(Time.get_ticks_msec()-origin)/1000.0,"window":str(root.size),
		"drawn":span,"drawn_total":n,"slots_checked":observations,
		"gestures":gestures,"keyboard_events":driver.event_count,"other_events":events,
		"sync_input_cost":stats(parse_times),"to_next_draw":stats(until_draw),
		"nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"resources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
		"orphans":Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"static_bytes":OS.get_static_memory_usage(),
		"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)}

func checkpoint(done:bool,observed:Dictionary={})->void:
	raw={"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),
		"started_utc":clock,"updated_utc":Time.get_datetime_string_from_system(true),
		"elapsed_s":(Time.get_ticks_msec()-origin)/1000.0,"target_s":total,"completed":done,
		"verified_profile":private_marker,"profile_path_sha256":profile_hash,"fps_limit":MAX_RATE,
		"candidate":"--candidate" in OS.get_cmdline_user_args(),
		"rounds":rounds,"issues":Array(errors),"latest_checks":checks,
		"sha256":manifest,"final_sha256":observed,"same_source_at_finish":done and manifest==observed}
	var f:=FileAccess.open(output.path_join("uso.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(raw,"\t"))
	f.close()

func run()->void:
	if DisplayServer.get_name()=="headless":
		push_error("O ensaio prolongado exige a janela gráfica.")
		quit(2)
		return
	if not begin():return
	if not ui.crafted_ui:
		push_error("A versão ativa ainda não emprega o estojo.")
		await Shutdown.shutdown(self,app)
		quit(2)
		return
	private_marker=true # begin() verified the path is below the disposable profile.
	profile_hash=OS.get_user_data_dir().sha256_text()
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--seconds="):total=clampi(int(arg.get_slice("=",1)),1,86400)
	driver=Driver.new(app)
	Engine.max_fps=MAX_RATE
	manifest=sources()
	clock=Time.get_datetime_string_from_system(true)
	origin=Time.get_ticks_msec()
	var start_frames:=Engine.get_frames_drawn()
	previous_frames=start_frames
	checkpoint(false)
	while Time.get_ticks_msec()-origin<total*1000 and errors.is_empty():
		var count:=rounds.size()
		is_compact=count%2==1
		await viewport(Vector2i(640,360) if is_compact else Vector2i(960,540),is_compact,is_compact)
		driver.trace.clear()
		checks.clear()
		parse_times.clear()
		until_draw.clear()
		await family()
		await organize()
		await primary_action()
		await supplies()
		await sale()
		await limits()
		await store()
		await kitchen()
		await field()
		await parcels()
		verify(checks.size()>=90,"Roteiro completo em cada rodada")
		ui.close()
		await wait_frames(8)
		var sample:=read_count()
		rounds.append(sample)
		if initial_orphan<0:initial_orphan=int(sample.orphans)
		if int(sample.orphans)>initial_orphan:errors.append("Mais nós órfãos após o fechamento.")
		if driver.failures:errors.append_array(driver.failures)
		checkpoint(false)
		print("Rodada %d · %.1f s · %d verificações · %d eventos"%[count+1,sample.elapsed_s,observations,events+driver.event_count])
	var seen:=sources()
	if seen!=manifest:print("Arquivos atualizados depois do início. Consulte as duas listas de SHA-256.")
	driver.release_all()
	driver=null
	var result:=await Shutdown.shutdown(self,app)
	if not result.released:errors.append("A cena não fechou por completo.")
	checkpoint(true,seen)
	print("Ensaio de uso · ",rounds.size()," rodadas · ",errors.size()," falhas")
	quit(0 if errors.is_empty() else 1)
