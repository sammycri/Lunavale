extends SceneTree
## Import original masters into one lossless atlas with named native-size regions.
## Authoring only. No external master or import step is needed at runtime.
const SOURCES = {
	"madeira":["rim","enamel","pocket","note","gold","round"],
	"distintivos":["heart","leaf","bread","quill","float","inventory"],
	"gestos":["pause","journal","run","use_tool","interact","dash"],
	"quatro_estacoes":["orchard0","orchard1","orchard2","orchard3"],
	"medidores":["meter"],
	"estojo":["case"],
}
const BOXES={
	"madeira":[[53,59,404,416],[534,151,469,232],[1101,70,374,380],[23,633,461,276],[584,566,365,387],[1099,572,355,373]],
	"distintivos":[[125,144,315,286],[593,96,342,347],[1065,137,365,267],[109,571,342,372],[640,554,253,389],[1066,568,362,358]],
	"gestos":[[154,157,243,270],[590,113,332,340],[1015,127,429,304],[120,585,293,353],[575,606,368,321],[1050,608,395,311]],
	"quatro_estacoes":[[32,114,826,302],[918,114,826,302],[32,553,826,302],[918,553,826,302]],
	"medidores":[[160,112,1562,615]],
	"estojo":[[32,214,2108,328]],
}
const GLYPHS = ["heart","leaf","bread","quill","gold","float","inventory","pause","journal","run","use_tool","interact","dash"]
const TIMES=[
	["dawn","b08ea0","ffdda2"],["day","68aabc","fcdeac"],
	["dusk","8f789a","ffa16c"],["night","172e57","715580"],
	["cloudy","69869d","c8ced0"],["evening","354675","d58c8a"],
]
const COLORS={
	"#":Color("fdcf70"), "*":Color("fff4bd"), "+":Color("ec9158"),
	"m":Color("fff0c7"), "n":Color("cbb3d2"), "s":Color("ffffe8"),
	"o":Color("f3e9db"), "p":Color("b0c3d7"), "q":Color("768daf"),
	"a":Color("d9f4fe"), "b":Color("90cce6"),"w":Color("fff1b6"),"x":Color("bc978c"),
}
const GLYPH_ROWS={
	"sun":["....#....","..#####..",".#*****#.",".#*****#.","#******#+",".#****#+.",".+##*##+.","..++#++..","....+...."],
	"moon":["...mmm..","..ms....",".ms.....","msm.....","msm.....","msmm....",".msmmm.m","..nmmmn.","...nnn.."],
	"cloud":["...ooo.......","..ooooo..oo..",".ooooopoooop.","ooooooppooop.","opppppppppppp",".qqqqqqqqqqq."],
	"drip":[".b",".a","b."],"flake":["s"],"gust":["...xx","...w.","www.."],"star":[".s.","m*m",".n."],
}
const CASE_CUTS=[0,120,386,659,923,1188,1453,1720,1985,2108]
const SHEET:=512
var original:Dictionary
var native:Dictionary
var cuts:Dictionary
var output:=OS.get_environment("LUNAVALE_HUD_ASSET")
var proof:=OS.get_environment("LUNAVALE_HUD_QA")
var path:="res://docs/evidence/e9_interface/hud/atelier/"
var failure:=false

func _initialize()->void:
	if output.is_empty() or proof.is_empty() or not output.ends_with(".res"):
		printerr("Informe LUNAVALE_HUD_ASSET e LUNAVALE_HUD_QA.")
		quit(2)
		return
	run.call_deferred()

func run()->void:
	for key:String in SOURCES:
		var bitmap:=Image.load_from_file(path+key+".png")
		if not bitmap or bitmap.is_empty():
			quit(2)
			return
		bitmap.convert(Image.FORMAT_RGBA8)
		for i:int in SOURCES[key].size():
			var name:String=SOURCES[key][i]
			var box:Array=BOXES[key][i]
			original[name]=bitmap.get_region(Rect2i(box[0],box[1],box[2],box[3]))
	for name:String in GLYPHS:
		for dim:int in [12,16,22,28]:
			var sprite:Image=original[name]
			var extent:=sprite.get_size()
			var dest:=Vector2i((Vector2(extent)*dim/maxi(extent.x,extent.y)).round())
			native[name+str(dim)]=scale_image(sprite,dest)
	for row:Array in [
		["enamel",Vector2i(83,41)],["note",Vector2i(76,43)],["round",Vector2i(37,38)],
		["rim",Vector2i(60,62)],["pocket",Vector2i(40,41)],
	]:
		native[row[0]]=scale_image(original[row[0]],row[1])
	for dim:int in [120,144,168]:
		native["meter"+str(dim)]=scale_image(original.meter,Vector2i(dim,roundi(dim*0.505)))
	for slot:int in [30,36,42,46,52]:
		native["case"+str(slot)]=case_strip(slot)
	for row:Array in TIMES:
		native[row[0]]=sky(Color(row[1]),Color(row[2]))
	for i:int in 4:
		var tiny:=scale_image(original["orchard"+str(i)],Vector2i(39,18))
		var dial:=empty(39,39)
		dial.blit_rect(tiny,Rect2i(Vector2i.ZERO,tiny.get_size()),Vector2i(0,17))
		var base:=tiny.get_pixel(23,14)
		base.a=1.0
		for y:int in range(34,39):
			for x:int in 39:dial.set_pixel(x,y,base)
		crop_disc(dial)
		native["orchard"+str(i)]=dial
	for name:String in GLYPH_ROWS:
		native[name]=draw_rows(GLYPH_ROWS[name])
	var sheet:=pack()
	if failure:
		quit(1)
		return
	var tex:=PortableCompressedTexture2D.new()
	tex.keep_compressed_buffer=true
	tex.create_from_image(sheet,PortableCompressedTexture2D.COMPRESSION_MODE_LOSSLESS)
	tex.set_meta("parts",cuts)
	var status:=ResourceSaver.save(tex,output,ResourceSaver.FLAG_COMPRESS)
	if status!=OK:
		printerr("Falha ao gravar recurso ",status)
		quit(1)
		return
	sheet.save_png(proof.path_join("prancha.png"))
	var manifest:FileAccess=FileAccess.open(proof.path_join("pecas.json"),FileAccess.WRITE)
	var items:={}
	for name:String in cuts:
		var box:Rect2=cuts[name]
		items[name]=[box.position.x,box.position.y,box.size.x,box.size.y]
	manifest.store_string(JSON.stringify({"sources":SOURCES.keys(),"cuts":items,"width":sheet.get_width(),"height":sheet.get_height()}))
	manifest.close()
	var readback:=ResourceLoader.load(output,"",ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
	var pixels:=readback.get_image()
	pixels.convert(Image.FORMAT_RGBA8)
	if pixels.get_data()!=sheet.get_data():
		printerr("Os pixels mudaram ao recuperar a prancha.")
		quit(1)
		return
	print("Prancha ",sheet.get_size()," · ",cuts.size()," peças.")
	quit()

func empty(w:int,h:int)->Image:
	return Image.create_empty(w,h,false,Image.FORMAT_RGBA8)

func draw_rows(rows:Array)->Image:
	var out:=empty(str(rows[0]).length(),rows.size())
	for y:int in rows.size():
		var line:=str(rows[y])
		for x:int in line.length():
			if COLORS.has(line[x]):out.set_pixel(x,y,COLORS[line[x]])
	return out

func scale_image(src:Image,dim:Vector2i)->Image:
	# Several bilinear reductions give stable small clusters even on a
	# master whose source pixels have variable widths. A single threshold
	# gives the outer silhouette crisp, alpha-correct pixel steps.
	var cell:=src.duplicate() as Image
	while cell.get_width()>=dim.x*2 and cell.get_height()>=dim.y*2:
		cell.shrink_x2()
	cell.resize(dim.x,dim.y,Image.INTERPOLATE_LANCZOS)
	for y:int in dim.y:
		for x:int in dim.x:
			var source:=cell.get_pixel(x,y)
			if source.a<.45:
				cell.set_pixel(x,y,Color(0,0,0,0))
			else:
				cell.set_pixel(x,y,stepped(source))
	return cell

func stepped(v:Color)->Color:
	return Color(roundf(v.r*31.0)/31.0,roundf(v.g*31.0)/31.0,roundf(v.b*31.0)/31.0)

func crop_disc(img:Image)->void:
	var radius:=float(img.get_width())/2.0
	var mid:=Vector2.ONE*(radius-.5)
	for y:int in img.get_height():
		for x:int in img.get_width():
			if Vector2(x,y).distance_squared_to(mid)>radius*radius:
				img.set_pixel(x,y,Color(0,0,0,0))

func sky(upper:Color,lower:Color)->Image:
	var out:=empty(39,39)
	for y:int in 39:
		var a:=clampf(float(y)/26.0,0.0,1.0)
		var skycolor:=stepped(upper.lerp(lower,a))
		out.fill_rect(Rect2i(0,y,39,1),skycolor)
	crop_disc(out)
	return out

func case_strip(slot:int)->Image:
	var src:Image=original.case
	var cap:=roundi(slot*.37)
	var height:=maxi(36,slot+3)
	var total:=7*slot+cap*2
	var strip:=empty(total,height)
	var offset:=0
	for part:int in range(9):
		var x:int=CASE_CUTS[part]
		var section:=src.get_region(Rect2i(x,0,CASE_CUTS[part+1]-x,src.get_height()))
		var w:=cap if part==0 or part==8 else slot
		strip.blit_rect(scale_image(section,Vector2i(w,height)),Rect2i(0,0,w,height),Vector2i(offset,0))
		offset+=w
	return strip

func pack()->Image:
	var ordered:=native.keys()
	ordered.sort_custom(func(a:String,b:String)->bool:
		var l:=native[a] as Image
		var r:=native[b] as Image
		if l.get_height()==r.get_height():
			if l.get_width()==r.get_width():return a<b
			return l.get_width()>r.get_width()
		return l.get_height()>r.get_height())
	var ends:Array[Vector3i]=[]
	var bottom:=1
	for label:String in ordered:
		var tile:Image=native[label]
		var index:=-1
		for k:int in ends.size():
			var pos:=ends[k]
			if tile.get_height()<=pos.z and tile.get_width()+pos.x+2<=SHEET:
				index=k
				break
		if index<0:
			index=ends.size()
			ends.append(Vector3i(1,bottom,tile.get_height()))
			bottom+=tile.get_height()+2
		var at:=ends[index]
		cuts[label]=Rect2(Vector2(at.x,at.y),Vector2(tile.get_size()))
		ends[index].x+=tile.get_width()+2
	var packed:=empty(SHEET,bottom)
	for n:String in ordered:
		var img:Image=native[n]
		var point:Rect2=cuts[n]
		packed.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(point.position))
	return packed
