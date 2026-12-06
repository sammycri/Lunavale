extends RefCounted
const Sprays=preload("res://scripts/landscape/vegetation/sprays.gd")
const WIDTH:=768


static func assemble(profiles:Dictionary,dest:String)->bool:
	var shelf:=Sprays.new()
	var entries:Array
	for shape:Dictionary in profiles.values():
		if shape.has("trunk_native"):continue
		var dim:Array=shape.native_canvas
		for slot:String in ["path","summer","autumn"]:
			if shape.has(slot):entries.append([str(shape[slot]),Vector2i(dim[0],dim[1])])
	entries.sort_custom(func(a,b):return a[0]<b[0] if a[1].y==b[1].y else a[1].y>b[1].y)
	var cursor:=Vector2i.ZERO
	var height:=0
	for part:Array in entries:
		var size:Vector2i=part[1]
		if cursor.x+size.x>WIDTH:
			cursor.y+=height
			cursor.x=0
			height=0
		shelf.spots[part[0]]=Rect2(Vector2(cursor),Vector2(size))
		height=maxi(height,size.y)
		cursor.x+=size.x
	var img:=Image.create_empty(WIDTH,cursor.y+height,false,Image.FORMAT_RGBA8)
	for path:String in shelf.spots:
		var tile:=Image.new()
		if tile.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return false
		var rect:=Rect2i(shelf.spots[path])
		img.blit_rect(tile,Rect2i(Vector2i.ZERO,tile.get_size()),rect.position)
	shelf.sheet=ImageTexture.create_from_image(img)
	print(shelf.spots.size()," ground sprites in ",img.get_size())
	return ResourceSaver.save(shelf,dest+"sprays.res",ResourceSaver.FLAG_COMPRESS)==OK
