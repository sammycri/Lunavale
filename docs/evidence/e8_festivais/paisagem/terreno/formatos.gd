extends SceneTree
## Trial alternate packaging of exact texture pixels in temporary storage.
## Measures pack size, read/expand/upload time and decoded byte equality.
const Plate:=preload("res://scripts/landscape/terrain/pigments.gd")
const AREAS:=["farm","town","lake","marsh","stone","forest","grove"]
const FORMATS:={"plain":-1,"fastlz":0,"zstd":2}
const PARTS:=["field","climate","paints","traces"]
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var report:Dictionary={}
var failures:=0

func _initialize()->void:
	go.call_deferred()

func go()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	for id:String in AREAS:
		var path:="res://assets/art/landscape/terrain/%s.res"%id
		var original:=load(path) as Plate
		if original.has_method("decode"):original.call("decode")
		for mode:String in FORMATS:
			var tmp:=packed(original,FORMATS[mode])
			var tile:=output.path_join(id+"-"+mode+".res")
			var error:=ResourceSaver.save(tmp,tile)
			if error!=OK:failures+=1
			for key:String in PARTS:
				var copy:=unpack(tmp.get_meta(key))
				if not copy or copy.get_image().get_data()!=original.get(key).get_image().get_data():failures+=1
		original=null
		var costs:Dictionary={}
		var sizes:Dictionary={}
		for mode:String in FORMATS.keys()+["builtin"]:
			costs[mode]=[]
			var tile:=path if mode=="builtin" else output.path_join(id+"-"+mode+".res")
			sizes[mode]=FileAccess.get_file_as_bytes(tile).size()
		for iteration in 7:
			var order:=costs.keys()
			if iteration%2:order.reverse()
			for mode:String in order:
				var file:=path if mode=="builtin" else output.path_join(id+"-"+mode+".res")
				var textures:Array[Texture2D]=[]
				var t:=Time.get_ticks_usec()
				var bundle:=ResourceLoader.load(file,"",ResourceLoader.CACHE_MODE_IGNORE)
				if mode!="builtin":
					for key:String in PARTS:textures.append(unpack(bundle.get_meta(key)))
				elif bundle.has_method("decode"):bundle.call("decode")
				var duration:=Time.get_ticks_usec()-t
				costs[mode].append(duration*.001)
				textures.clear()
				bundle=null
		report[id]={"bytes":sizes,"samples_ms":costs}
		await process_frame
	var file:=FileAccess.open(output.path_join("formats.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"failures":failures,"areas":report})+"\n")
	quit(1 if failures else 0)

func packed(original:Plate,mode:int)->Resource:
	var result:=Resource.new()
	for key:String in PARTS:
		var source:Image=original.get(key).get_image()
		var bytes:=source.get_data()
		var blob:=bytes if mode<0 else bytes.compress(mode)
		result.set_meta(key,[blob,source.get_width(),source.get_height(),source.get_format(),bytes.size(),mode])
	return result

func unpack(data:Array)->Texture2D:
	var mode:int=data[5]
	var packet:PackedByteArray=data[0]
	var bytes:=packet if mode<0 else packet.decompress(data[4],mode)
	var map:=Image.create_from_data(data[1],data[2],false,data[3],bytes)
	return ImageTexture.create_from_image(map)

