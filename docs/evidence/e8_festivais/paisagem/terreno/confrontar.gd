extends SceneTree
## Compare decoded data with a fresh build. The comparison excludes
## resource UIDs and compressor metadata, including only served pixels.
const PARTS:=["field","paints","climate","traces"]
const DEST:="res://assets/art/landscape/terrain"
var records:Dictionary={}
var failures:=0

func _initialize()->void:
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var data_root:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or data_root.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(data_root+"/"):
		quit(2)
		return
	for key:String in OS.get_cmdline_user_args():
		var name:=key+".res"
		var current:Resource=load(DEST.path_join(name))
		var fresh:Resource=load(output.path_join(name))
		if not current or not fresh:
			failures+=1
			continue
		if current is Texture2D:
			compare(key,current,fresh)
		else:
			if not current.decode() or not fresh.decode():
				failures+=1
				continue
			for field:String in ["bleed","size","region","water"]:
				if current.get(field)!=fresh.get(field):
					failures+=1
			for part:String in PARTS:
				compare(key+"/"+part,current.get(part),fresh.get(part))
	var report:=FileAccess.open(output.path_join("payloads.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"failures":failures,"records":records},"  ")+"\n")
	print("Reconstruction: ",records.size()," decoded textures, ",failures," mismatches")
	quit(1 if failures or records.is_empty() else 0)

func compare(key:String,before:Texture2D,after:Texture2D)->void:
	if not before or not after:
		failures+=1
		return
	var a:=before.get_image()
	var b:=after.get_image()
	var pixels:=a.get_data()
	if a.get_size()!=b.get_size() or a.get_format()!=b.get_format() or pixels!=b.get_data():
		printerr(key+" has changed")
		failures+=1
	var hash:=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(pixels)
	records[key]={"width":a.get_width(),"height":a.get_height(),"format":a.get_format(),"bytes":pixels.size(),"sha256":hash.finish().hex_encode()}
