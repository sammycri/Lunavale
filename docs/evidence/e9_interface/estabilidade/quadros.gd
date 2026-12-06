extends SceneTree
## Verify every file requested on approach and every season list. The
## uncached reference reads on the main thread. Hash raw pixels after draw.
const Approach=preload("res://scripts/landscape/streaming/approach.gd")
const P=Approach.Paths
const Pigments=Approach.Pigments
class Place extends Node:
	var region:="other"
	var exits:Array
	var portals:Array

var hint:RefCounted
var place:=Place.new()
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var checking:=true
var serial:=false
var loops:=1
var checks:=0
var phases:=0
var errors:Array[String]
var seen:Dictionary
var perf:Dictionary
var pixels:=0
var peak:=0
var queued:=0
var background:=false

func _initialize()->void:
	run.call_deferred()

func expect(ok:bool,why:String)->void:
	checks+=1
	if !ok and errors.size()<20:
		errors.append(why)
		printerr(why)

func pending()->bool:
	var loaded:Variant=hint.get("loading")
	return hint.read<hint.queued.size() or hint.get("staged") !=null or (loaded is Dictionary and !loaded.is_empty())

func stage()->int:
	var staged:Variant=hint.get("staged")
	if staged!=null:return int(P.BYTES[hint.staged_index])
	return 0

func tick()->int:
	var now:=Time.get_ticks_usec()
	hint.until_check=INF
	hint.anticipate(place,Vector2.ZERO,0,1./60.)
	var elapsed:=Time.get_ticks_usec()-now
	var cost:int=hint.borrowed+stage()
	peak=maxi(peak,cost)
	expect(cost<=Approach.BUDGET,"Orçamento "+str(cost))
	await process_frame
	await RenderingServer.frame_post_draw
	return elapsed

func frame_hash(t:Texture2D)->String:
	if t==null:return ""
	var image:=t.get_image()
	if !image or image.is_empty():return ""
	var bytes:=image.get_data()
	pixels+=image.get_width()*image.get_height()
	var ctx:=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(var_to_bytes(image.get_size()))
	ctx.update(var_to_bytes(image.get_format()))
	ctx.update(bytes)
	return ctx.finish().hex_encode()

func observe(k:int,asset:Resource)->void:
	var path:String=P.PATHS[k]
	expect(ResourceLoader.get_cached_ref(path)==asset,path+" não disponível")
	expect(load(path)==asset,path+" devolveu outra cópia")
	if !checking or seen.has(path):return
	var hashes:Array[String]
	if asset is Pigments:
		for layer:String in Pigments.PARTS:
			hashes.append(frame_hash(asset.get(layer)))
	elif asset is Texture2D:
		hashes.append(frame_hash(asset))
	else:
		expect(false,"Recurso sem leitura "+path)
	expect(hashes.size()>0 and "" not in hashes,"Imagem vazia "+path)
	seen[path]={"type":asset.get_class(),"planes":hashes}

func check_set(list:PackedInt32Array,greedy:bool)->void:
	var used:=0
	for idx:int in hint.ready.keys():
		expect(list.has(idx),"Excesso "+str(idx))
		observe(idx,hint.ready[idx])
		used+=int(P.BYTES[idx])
	expect(used==hint.borrowed,"Contabilidade")
	if !greedy:return
	var expected:=0
	for idx:int in list:
		var fits:bool=expected+int(P.BYTES[idx])<=Approach.BUDGET
		expect(hint.ready.has(idx)==fits,"Seleção "+str(idx))
		if fits:expected+=int(P.BYTES[idx])

func can_stall()->void:
	var areas:=["town","lake","stone","forest","farm","marsh","grove","sora_observatory"]
	for idx:int in 160:
		var key:String=areas[idx%areas.size()]
		var season:=posmod(idx/areas.size(),4)
		hint._select(key,season)
		if idx%4==0:
			await tick()
			hint.clear()
			expect(!pending() and hint.borrowed==0,"Limpeza")
			phases+=1
			continue
		if idx%3==0:
			await tick()
			var candidate:Variant=hint.get("staged")
			if candidate!=null:
				# Normal arrival can race a scheduled data preparation. The
				# ordinary loader still gets an immediately usable landscape.
				var source:=load(P.PATHS[hint.staged_index]) as Pigments
				expect(source and source.decode(),"Decodificação normal")
		if idx%5!=0:await tick()
		else:
			for count:int in 100:
				if !pending():break
				await tick()
			check_set(hint.queued,false)
		phases+=1
	hint.clear()

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	for arg:String in OS.get_cmdline_user_args():
		if arg=="--serial":serial=true
		if arg=="--perf":checking=false
		if arg.begins_with("--loops="):loops=clampi(int(arg.get_slice("=",1)),1,32)
	root.size=Vector2i(400,225)
	hint=Approach.new()
	if "async_read" in hint:
		if serial:hint.async_read=false
		background=hint.async_read
	for count:int in loops:
		var lists:=P.AREAS.keys()
		if count%2==1:lists.reverse()
		for group:String in lists:
			hint.clear()
			var list:=PackedInt32Array(P.AREAS[group])
			hint.queued=list
			var spans:=PackedInt64Array()
			var until:=Time.get_ticks_msec()+3000
			while pending() and Time.get_ticks_msec()<until:
				spans.append(await tick())
			if !perf.has(group):perf[group]=[]
			perf[group].append(spans)
			expect(!pending(),group+" não terminou")
			check_set(list,true)
			queued+=1
	if checking:
		for k:int in P.PATHS.size():
			if seen.has(P.PATHS[k]):continue
			hint.clear()
			hint.queued=PackedInt32Array([k])
			for index:int in 80:
				if !pending():break
				await tick()
			check_set(hint.queued,true)
		await can_stall()
	expect(hint.failed==0,"Falhas no carregamento")
	var asks:int=hint.requests
	var cache:int=hint.found
	hint.clear()
	hint=null
	place.free()
	await process_frame
	var f:=FileAccess.open(output.path_join("quadros.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"serial":serial,"background":background,"checksum":checking,"tests":checks,"lists":queued,"errors":errors,"raw_pixels":pixels,"assets":seen,"cpu_us":perf,"peak_bytes":peak,"cancel":phases,"requests":asks,"hits":cache}))
	f.close()
	print(checks," tests, ",errors.size()," errors, ",seen.size()," assets, ",queued," lists.")
	quit(0 if errors.is_empty() else 1)
