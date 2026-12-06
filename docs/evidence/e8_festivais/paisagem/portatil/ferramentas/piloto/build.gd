extends SceneTree
const Book:=preload("res://scripts/packing_trial/catalog.gd")
const Filename:="res://scripts/packing_trial/rod.res"
const BASE:="res://assets/art/rod_actions_v1/"
const WIDTH:=512
const PAD:=2
var board:=Book.new()
var patches:Array[Dictionary]=[]
var lookup:Dictionary={}
var original_pixels:=0
var duplicated:=0
func _initialize()->void:
	var pointer:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"publication.json"))
	var profile:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(pointer.path))
	for name:String in profile.directions:
		var view:Dictionary=profile.directions[name]
		var size:=Vector2i(view.canvas[0],view.canvas[1])
		slice_grid(view.atlas,size,profile.source_hashes[view.atlas])
	build()
	quit(0 if ResourceSaver.save(board,Filename,ResourceSaver.FLAG_COMPRESS)==OK else 1)

func hash_of(raw:Image)->String:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(raw.get_data())
	return context.finish().hex_encode()

func slice_grid(path:String,size:Vector2i,sha:String)->void:
	assert(sha==FileAccess.get_sha256(path))
	var source:=load(path) as Texture2D
	var image:=source.get_image()
	if image.is_compressed():image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var original:=image.get_size()
	var cells:=original/size
	original_pixels+=original.x*original.y
	assert(cells*size==original)
	var pics:Dictionary={}
	for y in cells.y:
		for x in cells.x:
			var port:=Rect2i(Vector2i(x,y)*size,size)
			var box:=image.get_region(port)
			var cut:=box.get_used_rect()
			if cut.has_area():
				cut=cut.grow(1).intersection(Rect2i(Vector2i.ZERO,size))
				var rect:=box.get_region(cut)
				var key:=hash_of(rect)+"#"+str(cut.size)
				if lookup.has(key):
					duplicated+=1
				else:
					var raw:={"bytes":rect,"size":cut.size,"key":key}
					lookup[key]=raw
					patches.append(raw)
				pics[Rect2(port)]=[Rect2(cut),key]
			else:pics[Rect2(port)]=[Rect2(),""]
	board.sources[path]={"size":original,"hash":sha,"crops":pics}
	board.pixels[path]=hash_of(image)
func build()->void:
	patches.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		if a.size.y==b.size.y:return a.key<b.key
		return a.size.y>b.size.y)
	var row:=0
	var x:=PAD
	var y:=PAD
	for item in patches:
		var size:Vector2i=item.size
		if x+size.x>WIDTH-PAD:
			x=PAD
			y+=row+PAD
			row=0
		row=maxi(row,size.y)
		item["slot"]=Rect2i(Vector2i(x,y),size)
		x+=size.x+PAD
	var page:=Image.create_empty(WIDTH,y+row+PAD,false,Image.FORMAT_RGBA8)
	for item in patches:
		page.blit_rect(item.bytes,Rect2i(Vector2i.ZERO,item.size),Vector2i(item.slot.position))
	for data:Dictionary in board.sources.values():
		for key in data.crops:
			var target:String=data.crops[key][1]
			data.crops[key][1]=Rect2(lookup[target].slot) if not target.is_empty() else Rect2()
	board.page=ImageTexture.create_from_image(page)
	print(patches.size()," packed · ",duplicated," duplicates · ",original_pixels," → ",page.get_size())

