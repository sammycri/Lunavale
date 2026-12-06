extends SceneTree
## Compiles the original transparent boards into native sprites and tree profiles.
const DIRECT := "res://docs/evidence/e8_festivais/paisagem/vegetacao/"
const SPACE := preload("res://scripts/visual_space.gd")
# Every cell records the intended world height at the game's 1× logical zoom.
const BOARDS = {
	"biomas":[3,3,false,[
		["chanterelle",19],["hart_fern",32],["bluebell",28],
		["broom",33],["saxifrage",17],["juniper",24],
		["bee_balm",36],["lavender",25],["thyme",21]]],
	"copas":[3,2,true,[
		["wide_linden",128],["silver_birch",110],["shelter_oak",140],
		["hazel_nut",95],["blush_tree",112],["orchard_apple",115]]],
	"sereno":[3,3,false,[
		["bare_rose",35],["snow_juniper",40],["snow_laurel",31],
		["snow_reed",26],["snow_bracken",27],["snowdrop",19],
		["snow_bank",31],["bare_bank",39],["snow_spike",18]]],
	"geada":[3,2,true,[
		["bare_oak",151],["bare_beech",147],["snow_chestnut",166],
		["bare_hollow",144],["snow_broadleaf",164],["bare_hazel",116]]],
	"neve":[3,2,true,[
		["snow_fir",178],["snow_old_fir",166],["snow_pine",142],
		["bare_poplar",132],["bare_almond",115],["bare_birch",108]]],
	"coleta":[3,3,false,[
		["wood",20],["flower",27],["herb",23],["fiber",25],
		["stump",20],["old_stump",24],["sprout",17],["sapling",35],["youth",70]]],
	"brejo":[3,2,true,[
		["willow",162],["lean_willow",118],["swamp_cypress",173],
		["alder",147],["almond",104],["whispering_fig",189]]],
	"ribeira":[3,3,false,[
		["cattail",37],["iris",29],["reeds",26],["star_moss",18],["marigold",18],
		["lily_pad",17],["horsetail",27],["loosestrife",34],["medicinal",21]]],
	"vultos":[3,2,true,[
		["poplar",172],["maple",122],["chestnut",176],
		["birch",110],["yew",138],["rowan",99]]],
	"canteiros":[2,3,false,[
		["phlox",48],["dog_rose",36],["daisy_bank",38],
		["spruce_bank",44],["hydrangea",46],["fern_bank",33]]],
	"pomar":[3,2,true,[
		["linden",120],["elder_linden",119],["red_apple",114],
		["bent_cherry",121],["young_cherry",125],["pale_pear",119]]],
	"dossel":[3,2,true,[
		["oak",159],["lean_beech",155],["deep_oak",170],
		["hollow_oak",149],["tall_beech",168],["hazel",127]]],
	"jardim":[3,3,false,[
		["laurel",39],["elder",47],["rose",38],
		["lupine",32],["daisy",22],["poppy",26],
		["grass",25],["fern",29],["buttercup",22]]],
	"agulhas":[3,2,true,[
		["fir",179],["old_fir",181],["lean_pine",160],
		["dark_fir",192],["young_fir",145],["sparse_fir",126]]],
}

const HUES = [
	"18283c","233550","2c4661","435475","495e83","6581a2","93a9c4","b3c7dd","d6e2ec","f2eff6","fff7ff",
	"122332","162d3a","173840","1c4646","225248","2c5f48","396d4b","507b48",
	"608840","789537","8fa83c","a6b447","bdc150","d2ce58","e2d967","eee382","f9eb9b","fff3bb",
	"25312e","34362c","463e2d","534b2e","665b30","7f6c34","987f36","b2973b",
	"2f2432","453039","553533","614035","754932","885534","9d6334","b2753f",
	"ca8c4b","dd9e57","edae67","ffc57d","ffd899",
	"4c2f43","673548","813851","9a4658","b65565","cd6871","e77d7d","f6928c","ffaea4","ffc4b7","ffdbcb",
	"6b3729","863c2c","a64230","c45539","e36a42","fa834f",
	"3b3350","4e456d","635789","806baf","977dc5","b39ad3","cfb8e1","e9d0eb",
	"d9b459","e9c466","f8da76","d9ccac","ebe0c8","fff2da","fffaee",
]

var seasons:=preload("paletas.gd").new()
var masks:=preload("res://scripts/landscape/vegetation/masks.gd").new()
var pal: Array[Color]
var index: Dictionary
var assets: Dictionary
var destination:=DIRECT+"prototipo/"
var errors:PackedStringArray


func _initialize()->void:
	for h:String in HUES:pal.append(Color(h))
	var args:=OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--output="):destination=arg.trim_prefix("--output=").trim_suffix("/")+"/"
	if DirAccess.make_dir_recursive_absolute(destination)!=OK:
		push_error("Cannot create asset directory")
		quit(1)
		return
	for id:String in BOARDS:
		var s:Array=BOARDS[id]
		var path:String=DIRECT+"originais/"+id+".png"
		if FileAccess.file_exists(path):_slice(id,path,s[0],s[1],s[2],s[3])
	var manifest:=FileAccess.open(destination+"flora.json",FileAccess.WRITE)
	manifest.store_string(JSON.stringify(assets,"  ")+"\n")
	manifest.close()
	if ResourceSaver.save(masks,destination+"leaf_masks.res",ResourceSaver.FLAG_COMPRESS)!=OK:errors.append("Save masks failed")
	if not preload("mudas.gd").assemble(assets,destination):errors.append("Could not build small leaves atlas")
	for e in errors:push_error(e)
	print("Compiled ",assets.size()," silhouettes. ",errors.size()," errors.")
	quit(1 if errors else 0)


func _slice(board:String,path:String,cols:int,rows:int,trees:bool,targets:Array)->void:
	var source:=Image.load_from_file(path)
	if not source or source.is_empty():
		errors.append("Invalid image "+path)
		return
	source.convert(Image.FORMAT_RGBA8)
	var box:=Rect2i(Vector2i.ZERO,source.get_size())
	if board=="biomas":
		var borders:=_cuts(source,box,true,cols)
		for col:int in cols:
			var line:=Rect2i(borders[col],0,borders[col+1]-borders[col],box.size.y)
			var rows_bottom:=_cuts(source,line,false,rows)
			for row:int in rows:
				var separate:=Rect2i(line.position.x,rows_bottom[row],line.size.x,rows_bottom[row+1]-rows_bottom[row])
				var crop:=_occupied(source,separate)
				var label:Array=targets[row*cols+col]
				_save(board,source,crop,label[0],label[1],trees)
		_sheet(board,cols,rows,targets)
		return
	var y_marks:=_cuts(source,box,false,rows)
	for row:int in range(rows):
		var stripe:=Rect2i(0,y_marks[row],box.size.x,y_marks[row+1]-y_marks[row])
		var x_marks:=_cuts(source,stripe,true,cols)
		for col:int in range(cols):
			var cell:=Rect2i(x_marks[col],stripe.position.y,x_marks[col+1]-x_marks[col],stripe.size.y)
			var bbox:=_occupied(source,cell)
			var target:Array=targets[row*cols+col]
			if not bbox.has_area():
				errors.append("Missing subject "+str(target[0]))
				continue
			_save(board,source,bbox,target[0],target[1],trees)
	_sheet(board,cols,rows,targets)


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
		if value>4:errors.append("No transparent gutter between cells at "+str(best))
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


func _save(board:String,src:Image,r:Rect2i,id:String,height:int,tree:bool)->void:
	var h:=roundi(height/SPACE.WORLD_SCALE)
	var w:=roundi(float(r.size.x)*h/r.size.y)
	var sprite:=Image.create_empty(w+4,h+4,false,Image.FORMAT_RGBA8)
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
			if board=="copas" and y<h*.68 and v.g>v.r*.69 and v.b<v.g*.8:
				v.r*=.93
				v.g=minf(1.,v.g*1.115)
			sprite.set_pixel(x+2,y+2,_swatch(v))
	_ship(sprite,board,r,id,tree)
	if id=="orchard_apple":_ship(seasons.empty_fruit(sprite),board,r,"orchard_empty",true)


func _ship(sprite:Image,board:String,r:Rect2i,id:String,tree:bool) -> void:
	var mask:=BitMap.new()
	mask.create_from_image_alpha(sprite,.10)
	masks.by_species[id]=mask
	var content:=sprite.get_used_rect()
	var stem:=_stem(sprite) if tree else []
	var px: int = stem[0][0] if tree else sprite.get_width()/2
	var py:=content.end.y-2
	var width:=18 if tree else 8
	var file:=destination+id+".png"
	if sprite.save_png(file)!=OK:errors.append("Save failed "+file)
	var profile:={"path":file,"geometry_units":"native_pixels","native_canvas":[sprite.get_width(),sprite.get_height()],
		"alpha_bbox":[content.position.x,content.position.y,content.size.x,content.size.y],
		"pivot_native":[px,py],"sort_offset_native":0,"footprints_native":[[-width/2,-6,width,7]],
		"sha256":FileAccess.get_sha256(file),"source":board,"crop":[r.position.x,r.position.y,r.size.x,r.size.y]}
	if tree:profile["trunk_native"]=stem
	profile["name"]=id
	var pxw:=px
	var row:=py-roundi(12/SPACE.WORLD_SCALE)
	if tree:
		for path:Array in stem:
			pxw=path[0]
			if int(path[1])<=row:break
		var left:=pxw
		var right:=pxw
		while left>0 and sprite.get_pixel(left-1,row).a>.5:left-=1
		while right<sprite.get_width()-1 and sprite.get_pixel(right+1,row).a>.5:right+=1
		profile["notch_native"]=[pxw,row,clampi(right-left,6,29)]
	seasons.variants(sprite,id,profile)
	assets[id]=profile


func _swatch(c:Color)->Color:
	var x:=clampi(roundi(c.r*31),0,31)
	var y:=clampi(roundi(c.g*31),0,31)
	var z:=clampi(roundi(c.b*31),0,31)
	var key:=(x<<10)|(y<<5)|z
	if index.has(key):return index[key]
	var v:=Vector3(x,y,z)/31.0
	var best:=Color.BLACK
	var dist:=INF
	for tone:Color in pal:
		var dr:=v.x-tone.r
		var dg:=v.y-tone.g
		var db:=v.z-tone.b
		var d:=dr*dr*1.5+dg*dg*2.2+db*db
		if d<dist:
			best=tone
			dist=d
	index[key]=best
	return best


func _stem(img:Image)->Array:
	# Trace an unbroken path from a root to a sheltered branch. Dynamic
	# programming favours interior bark, with safe opaque pixels as fallback.
	var box:=img.get_used_rect()
	var start:=box.end.y-5
	var stop:=box.position.y+roundi(box.size.y*.57)
	var width:=img.get_width()
	var cost:=PackedFloat32Array()
	cost.resize(width)
	cost.fill(INF)
	var steps:Array[PackedInt32Array]
	var chosen:=-1
	for y in range(start,stop-1,-1):
		var next:=PackedFloat32Array()
		var history:=PackedInt32Array()
		next.resize(width)
		next.fill(INF)
		history.resize(width)
		chosen=-1
		for x in range(2,width-2):
			var c:=img.get_pixel(x,y)
			if c.a<.9:continue
			if y==start:
				next[x]=absf(x-width*.5)*.02
				history[x]=x
			else:
				for dx in range(-2,3):
					var value:=cost[x+dx]+.05*absf(dx)
					if value<next[x]:
						next[x]=value
						history[x]=x+dx
			if not is_finite(next[x]):continue
			if c.r < c.g*1.06:next[x]+=1.0
			if img.get_pixel(x-2,y).a<.9 or img.get_pixel(x+2,y).a<.9:next[x]+=.4
			if chosen<0 or next[x]<next[chosen]:chosen=x
		cost=next
		steps.append(history)
	if chosen<0:
		errors.append("Stem could not be located")
		return [[width/2,start],[width/2,stop]]
	var result:Array=[]
	for step in range(steps.size()-1,-1,-1):
		if step%3==0 or step==steps.size()-1:
			result.push_front([chosen,start-step])
		chosen=steps[step][chosen]
	return result


func _sheet(board:String,cols:int,rows:int,ids:Array)->void:
	var gap:=8
	var tile:=Vector2i.ZERO
	for d:Array in ids:
		var n:Array=assets[d[0]].native_canvas
		tile=tile.max(Vector2i(roundi(n[0]*SPACE.WORLD_SCALE),roundi(n[1]*SPACE.WORLD_SCALE)))
	tile+=Vector2i(16,14)
	var canvas:=Image.create_empty(tile.x*cols+gap*2,tile.y*rows+gap*2,false,Image.FORMAT_RGBA8)
	canvas.fill(Color("#737c57"))
	for ix in ids.size():
		var id:String=ids[ix][0]
		var img:=Image.new()
		img.load_png_from_buffer(FileAccess.get_file_as_bytes(assets[id].path))
		img.resize(roundi(img.get_width()*SPACE.WORLD_SCALE),roundi(img.get_height()*SPACE.WORLD_SCALE),Image.INTERPOLATE_NEAREST)
		var start:=Vector2i(tile.x*(ix%cols)+gap,tile.y*(ix/cols)+gap)
		var at:=start+Vector2i((tile.x-img.get_width())/2,tile.y-4-img.get_height())
		canvas.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),at)
	canvas.save_png(DIRECT+board+".png")





