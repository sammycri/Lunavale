extends SceneTree
## Minimal reproduction of the resource/render lock inversion. Explicit
## --legacy tests the old engine loading sequence in a disposable process.
const Approach=preload("res://scripts/landscape/streaming/approach.gd")
const EMBERS:="res://assets/art/landscape/light/embers.res"
const TABLE:="res://assets/art/landscape/settlement/table.png"
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var main:=ShaderMaterial.new()
var legacy:=false
var cnt:=4000
var ticks:=0
var completed:=0
var failed:=0
var first:=0
var last:=0
var meter:FileAccess
var approach:RefCounted=Approach.new()
var pair:PackedInt32Array
var wait_usec:=0
var stagger:=false
var jitter:=0

func delay_sample()->void:
	if jitter>0:
		var until:=Time.get_ticks_usec()+posmod(completed*47,jitter)
		while Time.get_ticks_usec()<until:pass

func _initialize()->void:
	run.call_deferred()

func stamp(step:String)->void:
	var now:=Time.get_ticks_usec()
	if step=="running" and now-last<250000:return
	last=now
	meter.store_line(JSON.stringify({"elapsed":(now-first)/1000000.0,"completed":completed,"failures":failed,"ticks":ticks,"step":step}))
	meter.flush()

func update_material()->void:
	ticks+=1
	main.set_shader_parameter("seconds",float(ticks)*.03125)

func old_pair()->void:
	for path:String in [EMBERS,TABLE]:
		if ResourceLoader.load_threaded_request(path)!=OK:failed+=1
		if path==EMBERS and stagger:
			OS.delay_usec(1800)
	delay_sample()
	update_material()
	var saved:Array[Resource]
	for path:String in [EMBERS,TABLE]:
		while ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			update_material()
			if wait_usec>0:OS.delay_usec(wait_usec)
		var res:=ResourceLoader.load_threaded_get(path)
		if res==null:failed+=1
		saved.append(res)
	update_material()

func current_pair()->void:
	approach.queued=pair
	approach.read=0
	if stagger:
		approach.queued=PackedInt32Array([pair[0]])
		approach._start()
		OS.delay_usec(1800)
		approach.queued=pair
	approach._start()
	delay_sample()
	update_material()
	while approach.ready.size()!=2 and not approach.failed:
		update_material()
		if wait_usec>0:OS.delay_usec(wait_usec)
		if approach.has_method("_poll"):approach._poll()
		approach._start()
	failed+=approach.failed
	for idx:int in pair:
		var res:Resource=approach.ready.get(idx)
		if res==null or ResourceLoader.get_cached_ref(Approach.Paths.PATHS[idx])!=res:failed+=1
	approach.clear()
	update_material()

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	for arg:String in OS.get_cmdline_user_args():
		if arg=="--legacy":legacy=true
		if arg=="--stagger":stagger=true
		if arg.begins_with("--jitter="):jitter=int(arg.get_slice("=",1))
		if arg.begins_with("--rounds="):cnt=int(arg.get_slice("=",1))
		if arg.begins_with("--wait="):wait_usec=int(arg.get_slice("=",1))
		if arg=="--serial" and "async_read" in approach:approach.async_read=false
	pair=PackedInt32Array([Approach.Paths.PATHS.find(EMBERS),Approach.Paths.PATHS.find(TABLE)])
	var shader:=Shader.new()
	shader.code="shader_type canvas_item; uniform float seconds; void fragment(){COLOR=vec4(seconds);}"
	main.shader=shader
	main.get_rid()
	first=Time.get_ticks_usec()
	meter=FileAccess.open(output.path_join("pulso.jsonl"),FileAccess.WRITE)
	stamp("start")
	for index:int in range(cnt):
		if legacy:old_pair()
		else:current_pair()
		completed+=1
		stamp("running")
		if failed:break
		if index%50==0:await process_frame
	stamp("done")
	meter.close()
	print(completed," pairs, ",failed," failures, ",ticks," material updates.")
	quit(0 if not failed and cnt>0 else 1)
