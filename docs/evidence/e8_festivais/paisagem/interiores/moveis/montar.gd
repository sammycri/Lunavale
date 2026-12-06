extends SceneTree
## Create native-pixel sheets from the original transparent artwork, offline.
const PATH:="res://docs/evidence/e8_festivais/paisagem/interiores/moveis/"
const ATLAS:="res://assets/art/landscape/rooms/furniture/"
const SERVICE:="res://scripts/landscape/rooms/furniture/"
const HUES:=preload("cores.gd")
var errors:PackedStringArray
var library:Dictionary={}
var compiled:Dictionary
var _name:String
var _required:PackedStringArray
var _incomplete:=false
var _count:=0

func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ATLAS)
	DirAccess.make_dir_recursive_absolute(SERVICE)
	var recipe:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PATH+"modelos.json"))
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--sheets="):_required=arg.trim_prefix("--sheets=").split(",",false)
	if not _required.is_empty() and FileAccess.file_exists(PATH+"recortes.json"):
		library=JSON.parse_string(FileAccess.get_file_as_string(PATH+"recortes.json"))
	for board:String in recipe:
		if not _required.is_empty() and not board in _required:continue
		var path:=PATH+"originais/"+board+".png"
		if not FileAccess.file_exists(path):
			_incomplete=true
			if board in _required:errors.append(board+" · original pendente")
			continue
		_name=board
		var pixels:=Image.load_from_file(ProjectSettings.globalize_path(path))
		_compile(pixels,recipe[board])
	if not errors.is_empty():
		for message in errors:push_error(message)
		quit(1)
		return
	for path:String in compiled:
		var image:Image=compiled[path]
		if image.save_png(path)!=OK:
			push_error("Falha ao escrever "+path)
			quit(1)
			return
	var store:=FileAccess.open(PATH+"recortes.json",FileAccess.WRITE)
	store.store_string(JSON.stringify(library,"\t"))
	store.close()
	var file:=FileAccess.open(SERVICE+"atlas.gd",FileAccess.WRITE)
	file.store_string("extends RefCounted\n## Native pieces with regions on a transparent sheet, generated in the studio.\nconst SHEETS:={\n")
	var names:=library.keys()
	names.sort()
	for key:String in names:
		file.store_string("\t"+JSON.stringify(key)+":{\n\t\t\"path\":"+JSON.stringify(library[key].path)+",\n\t\t\"pieces\":{\n")
		var pieces:Dictionary=library[key].pieces
		var ids:=pieces.keys()
		ids.sort()
		for id:String in ids:
			var a:Array=pieces[id]
			file.store_line('\t\t\t"%s":Rect2(%d,%d,%d,%d),'%[id,a[0],a[1],a[2],a[3]])
		file.store_string("\t\t},\n\t},\n")
	file.store_line("}")
	file.close()
	print(_count," imagens em ",library.size()," pranchas. ", "Estudo parcial." if _incomplete else "Conjunto completo.")
	quit()

func _compile(board:Image,model:Dictionary)->void:
	var sides:=roundi(sqrt(model.ids.size()))
	assert(sides*sides==model.ids.size())
	var taken:Dictionary
	var pieces:Dictionary
	var boxes:Array[Rect2i]
	var original:=Rect2i(Vector2i.ZERO,board.get_size())
	if model.has("crops"):
		for coords:Array in model.crops:
			boxes.append(Rect2i(coords[0],coords[1],coords[2],coords[3]))
	else:
		var issues:=errors.size()
		var yvals:=_cuts(board,original,false,sides)
		for y in range(sides):
			var row:=Rect2i(0,yvals[y],board.get_width(),yvals[y+1]-yvals[y])
			var xvals:=_cuts(board,row,true,sides)
			for x in range(sides):boxes.append(Rect2i(xvals[x],row.position.y,xvals[x+1]-xvals[x],row.size.y))
		if errors.size()!=issues:
			# A taller item in the adjacent column may straddle a nominal row boundary.
			errors.resize(issues)
			var xvals:=_cuts(board,original,true,sides)
			for x in range(sides):
				var column:=Rect2i(xvals[x],0,xvals[x+1]-xvals[x],board.get_height())
				yvals=_cuts(board,column,false,sides)
				for y in range(sides):boxes[y*sides+x]=Rect2i(column.position.x,yvals[y],column.size.x,yvals[y+1]-yvals[y])
	var original_bounds:Dictionary
	var row_y:=2
	var width:=0
	var counter:=0
	for y in range(sides):
		var row_height:=0
		var row_x:=2
		for x in range(sides):
			var slot:=y*sides+x
			var src:=_occupied(board,boxes[slot])
			if not src.has_area():
				errors.append("%s · recorte vazio %s"%[_name,slot])
				continue
			var id:String=model.ids[slot]
			var w:=int(model.sizes[slot][0])
			var h:=int(model.sizes[slot][1])
			var tile:=_reduce(board,src,w,h)
			taken[id]=tile
			original_bounds[id]=[src.position.x,src.position.y,src.size.x,src.size.y]
			pieces[id]=[row_x,row_y,w,h]
			row_height=maxi(h,row_height)
			row_x+=w+4
			counter+=1
		width=maxi(width,row_x)
		row_y+=row_height+4
	if counter!=sides*sides:return
	var sheet:=Image.create_empty(width,row_y,false,Image.FORMAT_RGBA8)
	for id:String in pieces:
		var rect:Array=pieces[id]
		sheet.blit_rect(taken[id],Rect2i(0,0,rect[2],rect[3]),Vector2i(rect[0],rect[1]))
	HUES.new().simplify(sheet)
	var dest:=ATLAS+_name+".png"
	compiled[dest]=sheet
	library[_name]={"path":dest,"pieces":pieces,"original":original_bounds}
	_count+=counter

func _cuts(img:Image,r:Rect2i,x_axis:bool,num:int)->PackedInt32Array:
	var dim:=0 if x_axis else 1
	var result:=PackedInt32Array([r.position[dim]])
	for n in range(1,num):
		var best:=0
		var value:=INF
		var middle:=r.position[dim]+roundi(float(r.size[dim])*n/num)
		var radius:=roundi(float(r.size[dim])/num*.43)
		for t in range(middle-radius,middle+radius):
			var cost:=absf(t-middle)*.001
			for p in range(r.position[1-dim],r.end[1-dim]):
				var alpha:=img.get_pixel(t if x_axis else p,p if x_axis else t).a
				if alpha>.25:cost+=alpha
			if cost<value:
				value=cost
				best=t
		if value>4:errors.append("%s · janela %s sem margem no pixel %d (%s)"%[_name,r,best,value])
		result.append(best)
	result.append(r.end[dim])
	return result


func _occupied(img:Image,box:Rect2i)->Rect2i:
	var start:=box.end
	var end:=box.position
	for y:int in range(box.position.y,box.end.y):
		for x:int in range(box.position.x,box.end.x):
			if img.get_pixel(x,y).a<.42:continue
			start.x=mini(start.x,x)
			start.y=mini(start.y,y)
			end.x=maxi(end.x,x+1)
			end.y=maxi(end.y,y+1)
	return Rect2i(start,end-start)


func _reduce(src:Image,r:Rect2i,w:int,h:int)->Image:
	var sprite:=Image.create_empty(w,h,false,Image.FORMAT_RGBA8)
	var cell:=src.get_region(r)
	var stride:=Vector2(r.size)/Vector2(w,h)
	for y in h:
		for x in w:
			# Source alpha weights every sample, preventing dark matte or colored fringe.
			var origin:=Vector2(x,y)*stride
			var block:=origin+stride
			var c:=Color(0,0,0,0)
			var a:=0.0
			for sy in range(floori(origin.y),mini(ceili(block.y),r.size.y)):
				var over_y:=minf(sy+1,block.y)-maxf(sy,origin.y)
				for sx in range(floori(origin.x),mini(ceili(block.x),r.size.x)):
					var over_x:=minf(sx+1,block.x)-maxf(sx,origin.x)
					var sample:=cell.get_pixel(sx,sy)
					var weight:=sample.a*over_y*over_x
					a+=weight
					c+=sample*weight
			if a<stride.x*stride.y*.42:continue
			var nearest:=Vector2i(origin+stride*.5)
			var mid:=cell.get_pixelv(nearest)
			# Most pixel colors are a coverage average, with the center retained for sharp edges.
			var v:=(c/a).lerp(mid,.18*mid.a)
			v.a=1.0
			sprite.set_pixel(x,y,v)
	return sprite



