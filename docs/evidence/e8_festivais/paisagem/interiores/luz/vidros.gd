extends SceneTree
const Bank:=preload("res://scripts/landscape/light/cutouts.gd")
const Homes:=preload("res://scripts/landscape/rooms/library.gd")
const WIDTH:=384
const PAD:=2
var bank:=Bank.new()
var crops:Array[Dictionary]=[]
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2 or not args[0].ends_with(".res"):quit(2);return
	var hashes:Dictionary={}
	for room:String in Homes.ROOMS:
		var spec:Dictionary=Homes.ROOMS[room]
		if spec.windows.is_empty():continue
		var im:=Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(spec.windows_path))!=OK:quit(1);return
		hashes[room]=FileAccess.get_sha256(spec.windows_path)
		im.convert(Image.FORMAT_LA8)
		for i in spec.windows.size():
			var arr:Array=spec.windows[i]
			var crop:=Rect2i(arr[0]-spec.rect[0],arr[1]-spec.rect[1],arr[2],arr[3])
			crops.append({"name":room+"#"+str(i),"rect":crop,"im":im.get_region(crop)})
	crops.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
		if a.rect.size.y==b.rect.size.y:return a.name<b.name
		return a.rect.size.y>b.rect.size.y)
	var x:=PAD
	var y:=PAD
	var row:=0
	for crop in crops:
		var size:Vector2i=crop.rect.size
		if size.x>WIDTH-2*PAD:push_error("Crop wider than atlas");quit(1);return
		if x+size.x>WIDTH-PAD:
			x=PAD
			y+=row+2*PAD
			row=0
		bank.masks[crop.name]=Rect2i(Vector2i(x,y),size)
		bank.planes[crop.name]=crop.rect
		row=maxi(size.y,row)
		x+=size.x+PAD*2
	var board:=Image.create_empty(WIDTH,y+row+PAD,false,Image.FORMAT_LA8)
	for crop in crops:
		var dest:Rect2i=bank.masks[crop.name]
		board.blit_rect(crop.im,Rect2i(Vector2i.ZERO,dest.size),dest.position)
	board.resource_scene_unique_id="RoomPanePixels"
	bank.glass=ImageTexture.create_from_image(board)
	bank.glass.resource_scene_unique_id="RoomGlass"
	bank.resource_scene_unique_id="Apertures"
	var file:=FileAccess.open(args[1],FileAccess.WRITE)
	if not file:quit(1);return
	file.store_string(JSON.stringify(hashes,"  ")+"\n")
	print(crops.size()," panes in ",board.get_size())
	quit(0 if ResourceSaver.save(bank,args[0],ResourceSaver.FLAG_COMPRESS)==OK else 1)

