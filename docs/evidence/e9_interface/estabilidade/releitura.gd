extends SceneTree
## Request an image before its hint completes, and keep it while that hint
## is accepted, replaced, or cleared. All callers should receive the same
## live resource. A hint must never replace an object already in use.
const Approach=preload("res://scripts/landscape/streaming/approach.gd")
const P=Approach.Paths
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var hint:RefCounted
var checks:=0
var failures:=0
var errors:Array
var sources:=0

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,context:String)->void:
	checks+=1
	if !ok:
		failures+=1
		if errors.size()<12:errors.append(context)

func pending()->bool:
	var running:Variant=hint.get("loading")
	return hint.read<hint.queued.size() or hint.get("staged")!=null or (running is Dictionary and !running.is_empty())

func probe(index:int,option:String)->void:
	var path:String=P.PATHS[index]
	hint.clear()
	hint.queued=PackedInt32Array([index])
	# Begin the hint, then reach the region and call the ordinary loader
	# immediately with the hint still active.
	var kept:Resource=load(path) if option=="cached" else null
	hint._start()
	if kept==null:kept=load(path)
	check(kept!=null,option+" unavailable "+path)
	if kept is Approach.Pigments:check((kept as Approach.Pigments).decode(),path+" decode")
	sources+=1
	check(ResourceLoader.get_cached_ref(path)==kept,option+" before completion "+path)
	check(load(path)==kept,option+" second read "+path)
	if option=="release":hint.clear()
	elif option=="redirect":hint._select("",0)
	var limit:=Time.get_ticks_msec()+1000
	while pending() and Time.get_ticks_msec()<limit:
		if hint.has_method("_poll"):hint._poll()
		hint._start()
	check(!pending(),option+" remained active "+path)
	check(kept.resource_path==path,option+" path "+path)
	check(ResourceLoader.get_cached_ref(path)==kept,option+" cached "+path)
	check(load(path)==kept,option+" subsequent read "+path)
	if option!="release" and option!="redirect":
		check(hint.ready.get(index)==kept,option+" reserved "+path)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	hint=Approach.new()
	if "--serial" in OS.get_cmdline_user_args() and "async_read" in hint:hint.async_read=false
	for idx:int in P.PATHS.size():
		for option:String in ["plain","redirect","release","cached"]:
			probe(idx,option)
		if idx%24==0:await process_frame
	hint.clear()
	check(hint.failed==0,"hint failure")
	hint=null
	var f:=FileAccess.open(output.path_join("releitura.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"errors":errors,"checks":checks,"failures":failures,"cases":sources}))
	f.close()
	print(checks," tests, ",failures," errors. ",errors.slice(0,2))
	quit(1 if failures else 0)
