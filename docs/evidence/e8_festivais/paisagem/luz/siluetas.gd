extends SceneTree
## Bake the coverage needed for shadows at their projected resolution.
## Exact pane pixels are packed together without their transparent borders.
const Shapes=preload("res://scripts/landscape/light/cutouts.gd")
const Lamps=preload("res://scripts/landscape/light/lamps.gd")
const WIDTH:=512
var bank:=Shapes.new()
var shapes:Dictionary[String,Image]={}
var panels:Dictionary[String,Image]={}
var hashes:Dictionary
var target:String
var log:String
var failures:=0

func _initialize()->void:run.call_deferred()
func run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or not args[0].ends_with(".res") or not args[1].ends_with(".json"):
		quit(2)
		return
	target=args[0]
	log=args[1]
	for section in ["vegetation","settlement"]:
		var directory:="res://assets/art/landscape/"+str(section)
		for file in DirAccess.get_files_at(directory):
			if not file.ends_with(".png"):continue
			var path:=directory.path_join(file)
			var ink:=Image.new()
			if ink.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:
				failures+=1
				continue
			if file.begins_with("pane_"):
				window(path,ink)
			else:
				project(path,ink)
	for lamp:String in Lamps.POST:
		var path:String=Lamps.POST[lamp].path
		project(path,(load(path) as Texture2D).get_image())
	bank.shapes=assemble(shapes,bank.outlines,"ShapeMap",Image.FORMAT_R8)
	bank.glass=assemble(panels,bank.masks,"GlassMap",Image.FORMAT_LA8)
	bank.resource_scene_unique_id="LightCutouts"
	if failures or ResourceSaver.save(bank,target,ResourceSaver.FLAG_COMPRESS)!=OK:
		quit(1)
		return
	var auth:=FileAccess.open(log,FileAccess.WRITE)
	if not auth:
		quit(1)
		return
	auth.store_string(JSON.stringify(hashes," " )+"\n")
	auth.close()
	print("Silhuetas %d na textura %s, janelas %d na textura %s. Arquivo %d bytes."%[
		shapes.size(),bank.shapes.get_size(),panels.size(),bank.glass.get_size(),FileAccess.get_file_as_bytes(target).size()])
	quit()

func project(path:String,ink:Image)->void:
	var source:=ink.duplicate() as Image
	source.convert(Image.FORMAT_RGBA8)
	source.resize(ceili(source.get_width()/3.),ceili(source.get_height()/3.),Image.INTERPOLATE_LANCZOS)
	var area:=source.get_size()
	var mask:=Image.create_empty(area.x,area.y,false,Image.FORMAT_R8)
	for y in area.y:
		for x in area.x:
			mask.set_pixel(x,y,Color(source.get_pixel(x,y).a,0,0))
	shapes[path]=mask
	hashes[path]=FileAccess.get_sha256(path)

func window(path:String,ink:Image)->void:
	var bounds:=ink.get_used_rect()
	if not bounds.has_area():return
	var light:=ink.get_region(bounds)
	light.convert(Image.FORMAT_LA8)
	panels[path]=light
	var size:=Vector2(ink.get_size())
	bank.planes[path]=Rect2(Vector2(bounds.position)/size,Vector2(bounds.size)/size)
	hashes[path]=FileAccess.get_sha256(path)

func assemble(images:Dictionary[String,Image],placements:Dictionary[String,Rect2i],label:String,kind:Image.Format)->Texture2D:
	var queue:=images.keys()
	queue.sort_custom(func(a:String,b:String)->bool:
		var av:=images[a].get_height()
		var bv:=images[b].get_height()
		return av>bv if av!=bv else a<b)
	var p:=Vector2i(1,1)
	var tallest:=0
	for path:String in queue:
		var size:=images[path].get_size()
		if p.x+size.x+1>WIDTH:
			p.x=1
			p.y+=tallest+2
			tallest=0
		placements[path]=Rect2i(p,size)
		p.x+=size.x+2
		tallest=maxi(tallest,size.y)
	var image:=Image.create_empty(WIDTH,p.y+tallest+1,false,kind)
	for path:String in queue:
		var cell:Rect2i=placements[path]
		image.blit_rect(images[path],Rect2i(Vector2i.ZERO,cell.size),cell.position)
	image.resource_scene_unique_id="Source"+label
	var texture:=ImageTexture.create_from_image(image)
	texture.resource_scene_unique_id=label
	return texture
