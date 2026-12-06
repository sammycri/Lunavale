extends SceneTree
## Build resources from the pigments emitted by pintar.py. Writes into the
## same disposable output folder so packing never touches source art.
const Pigments=preload("res://scripts/landscape/terrain/pigments.gd")

func _initialize()->void:
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if output.is_empty():
		quit(2)
		return
	var regions:=OS.get_cmdline_user_args()
	for id:String in regions:
		if id not in ["farm","town","forest","grove","lake","marsh","stone"] or not compile_plate(id,output):
			quit(1)
			return
	quit(0 if regions.size() else 2)

func compile_plate(id:String,output:String) -> bool:
	var climate:=Image.load_from_file(output.path_join(id+"_climate.png"))
	var field:=Image.load_from_file(output.path_join(id+"_pigments.png"))
	var paints:=Image.load_from_file(output.path_join(id+"_ramp.png"))
	if field==null or paints==null:return false
	field.convert(Image.FORMAT_R8)
	paints.convert(Image.FORMAT_RGBA8)
	var data:=Pigments.new()
	data.region=id
	data.size=Vector2i(1600,1088)
	data.bleed=192
	var traces:=Image.load_from_file(output.path_join(id+"_traces.png"))
	if traces==null:return false
	traces.convert(Image.FORMAT_R8)

	var atlas:=Image.load_from_file(output.path_join("seasons.png"))
	if atlas==null or ResourceSaver.save(ImageTexture.create_from_image(atlas),output.path_join("seasons.res"),ResourceSaver.FLAG_COMPRESS)!=OK:return false
	if id not in ["lake","marsh"]:climate.convert(Image.FORMAT_RG8)

	data.water=id in ["lake","marsh"]
	if data.water:
		var waves:=Image.load_from_file(output.path_join("ripples.png"))
		var saved:=ResourceSaver.save(ImageTexture.create_from_image(waves),output.path_join("ripples.res"),ResourceSaver.FLAG_COMPRESS)
		if saved!=OK:return false
	if id=="stone":
		var markers:=Image.load_from_file(output.path_join("markers.png"))
		if ResourceSaver.save(ImageTexture.create_from_image(markers),output.path_join("markers.res"),ResourceSaver.FLAG_COMPRESS)!=OK:return false
	if not data.encode(id,{"field":field,"paints":paints,"climate":climate,"traces":traces}):
		return false
	return ResourceSaver.save(data,output.path_join(id+".res"))==OK
