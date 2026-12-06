extends SceneTree
## Offline alignment and native-size packing of original transparent sprites.
## Source stays untouched. The descriptor in artifacts.json documents all cells.
const ORIGINAL:="res://docs/evidence/e9_interface/mochila/originais/"
const OUT:="res://assets/art/interface/mochila/"
const EMBLEMS:=["mochila","bau","cozinha","campo","reserva","venda"]
const MATERIALS:=["forro","couro","bolso","ficha","esmalte","madeira"]
const EMBLEM_CELLS:=[
	Rect2i(30,25,462,452),Rect2i(553,49,430,420),Rect2i(1024,90,503,357),
	Rect2i(13,576,485,417),Rect2i(540,559,458,417),Rect2i(1096,524,357,466),
]
const MATERIAL_CELLS:=[
	Rect2i(37,18,469,469),Rect2i(534,18,469,469),Rect2i(1031,18,469,469),
	Rect2i(37,524,468,467),Rect2i(534,523,468,468),Rect2i(1032,524,468,467),
]
const CRAFTS:=["combat","farming","mining","fishing","nature","protection"]
const CRAFT_CELLS:=[
	Rect2i(75,67,392,406),Rect2i(535,42,448,437),Rect2i(1077,74,394,404),
	Rect2i(57,581,400,380),Rect2i(551,544,417,400),Rect2i(1046,562,443,401),
]
const CANVAS := Vector2i(384,384)
var errors:Array[String]=[]
var records:Dictionary={}
var total:=0
var tiles:Image
func _initialize()->void:
	if "--compile" not in OS.get_cmdline_user_args():
		print("Confirme a compilação com -- --compile.")
		quit(2)
		return
	run.call_deferred()

func run()->void:
	tiles=Image.create_empty(CANVAS.x,CANVAS.y,false,Image.FORMAT_RGBA8)
	var materials:=Image.load_from_file(ORIGINAL+"swatches.png")
	var objects:=Image.load_from_file(ORIGINAL+"pieces.png")
	if not materials or not objects:
		quit(1)
		return
	for idx:int in MATERIALS.size():
		pack(materials,MATERIAL_CELLS[idx],Rect2i(64*idx,0,64,64),MATERIALS[idx],false)
	for idx:int in EMBLEMS.size():
		pack(objects,EMBLEM_CELLS[idx],Rect2i(64*idx,64,64,64),EMBLEMS[idx]+"64",true)
		pack(objects,EMBLEM_CELLS[idx],Rect2i(40*idx,128,40,40),EMBLEMS[idx]+"40",true)
		pack(objects,EMBLEM_CELLS[idx],Rect2i(24*idx,168,24,24),EMBLEMS[idx]+"24",true)
		pack(objects,EMBLEM_CELLS[idx],Rect2i(96*(idx%4),192+96*floori(idx/4.0),96,96),EMBLEMS[idx]+"96",true)
	var crafts:=Image.load_from_file(ORIGINAL+"crafts.png")
	for idx:int in CRAFTS.size():
		pack(crafts,CRAFT_CELLS[idx],Rect2i(192+idx*32,288,32,32),CRAFTS[idx]+"32",true)
		pack(crafts,CRAFT_CELLS[idx],Rect2i(192+idx*24,320,24,24),CRAFTS[idx]+"24",true)
	var metadata:={"width":CANVAS.x,"height":CANVAS.y,"cells":records,
		"inputs":{"crafts":FileAccess.get_sha256(ORIGINAL+"crafts.png"),"pieces":FileAccess.get_sha256(ORIGINAL+"pieces.png"),"swatches":FileAccess.get_sha256(ORIGINAL+"swatches.png")}}
	var f:=FileAccess.open(ORIGINAL+"artifacts.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(metadata,"\t")+"\n")
	f.close()
	DirAccess.make_dir_recursive_absolute(OUT)
	if tiles.save_png(OUT+"estojo.png")!=OK:errors.append(OUT)
	compile_pages()
	compile_objects()
	compile_habitats()
	for issue in errors:push_error(issue)
	print(total," células · ",errors.size()," falhas")
	quit(0 if errors.is_empty() else 1)

func pack(src:Image,rect:Rect2i,to:Rect2i,label:String,keep:bool)->void:
	total+=1
	var part:=src.get_region(rect)
	var target:=to.size
	if keep:
		var ratio:=minf(float(to.size.x-2)/rect.size.x,float(to.size.y-2)/rect.size.y)
		target=Vector2i((Vector2(rect.size)*ratio).round())
	# At native pixel scale the outline has a single coverage decision per pixel.
	# Remove faint transparent edge noise from the working copy before reducing.
	for y:int in part.get_height():
		for x:int in part.get_width():
			var c:=part.get_pixel(x,y)
			c.a=1.0 if c.a>=0.5 else 0.0
			part.set_pixel(x,y,c)
	part.resize(target.x,target.y,Image.INTERPOLATE_LANCZOS)
	var count:=0
	for y:int in part.get_height():
		for x:int in part.get_width():
			var c:=part.get_pixel(x,y)
			if c.a<0.5:c=Color.TRANSPARENT
			else:
				c.a=1.0
				# The textile should catch light only between the objects. Suppress
				# the shimmer of the herringbone weave at a one-pixel scale.
				var d:=mini(mini(x,target.x-x-1),mini(y,target.y-y-1))
				var mix:=clampf((d-2)/5.0,0,1)
				if label=="forro":c=c.lerp(Color("213c40"),mix*0.58)
				if label=="ficha":c=c.lerp(Color("f7e8c8"),mix*0.48)
				if label=="madeira":c=c.lerp(Color("734732"),mix*0.54)
				count+=1
			part.set_pixel(x,y,c)
	if count<target.x*target.y*0.2:errors.append(label)
	tiles.blit_rect(part,Rect2i(Vector2i.ZERO,target),to.position+Vector2i(((Vector2(to.size-target))*0.5).floor()))
	records[label]={"source":[rect.position.x,rect.position.y,rect.size.x,rect.size.y],"tile":[to.position.x,to.position.y,to.size.x,to.size.y],"painted":count}

func compile_pages()->void:
	var input:=Image.load_from_file(ORIGINAL+"lembrancas.png")
	input.convert(Image.FORMAT_RGBA8)
	var animals:=Image.load_from_file(ORIGINAL+"especies.png")
	var swatches:=[Rect2i(0,0,1536,339),Rect2i(0,342,1536,337),Rect2i(0,684,1536,340)]
	var plates:=["chest","journal","parcel"]
	var bugs:=["borboleta_manteiga","borboleta_nabo","borboleta_vitral","borboleta_musgo","borboleta_orvalho","borboleta_quartzo","vagalume_lago","vagalume_azul"]
	var cells:=[Rect2i(46,165,295,205),Rect2i(405,140,342,244),Rect2i(778,119,362,280),Rect2i(1160,140,365,254),
		Rect2i(33,642,320,233),Rect2i(400,625,359,270),Rect2i(800,636,315,238),Rect2i(1186,626,317,243)]
	records={}
	tiles=Image.create_empty(560,424,false,Image.FORMAT_RGBA8)
	for idx:int in swatches.size():
		pack(input,swatches[idx],Rect2i(0,124*idx,560,124),plates[idx],false)
	for idx:int in cells.size():
		pack(animals,cells[idx],Rect2i(64*idx,376,64,48),"bug_"+bugs[idx],true)
	var metadata:={"width":560,"height":424,"cells":records,
		"inputs":{"especies":FileAccess.get_sha256(ORIGINAL+"especies.png"),"lembrancas":FileAccess.get_sha256(ORIGINAL+"lembrancas.png")}}
	var f:=FileAccess.open(ORIGINAL+"folios.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(metadata,"\t")+"\n")
	f.close()
	if tiles.save_png(OUT+"folios.png")!=OK:errors.append("folios.png")

func compile_objects()->void:
	const items:=["copper_fitting","apple_compote","wood_bench","woven_rug","copper_lamp","apple","compost","sprinkler_cross","sprinkler_ring","axe","woodland_seed","coin"]
	var objects:=Image.load_from_file(ORIGINAL+"objetos.png")
	var cells:=[Rect2i(55,92,287,199),Rect2i(430,33,282,297),Rect2i(781,47,322,284),Rect2i(1160,84,348,217),
		Rect2i(71,360,250,300),Rect2i(438,374,255,280),Rect2i(778,367,319,294),Rect2i(1182,352,294,302),
		Rect2i(70,713,261,282),Rect2i(430,690,285,307),Rect2i(828,701,230,287),Rect2i(1185,711,275,268)]
	records={}
	tiles=Image.create_empty(256,192,false,Image.FORMAT_RGBA8)
	for idx:int in cells.size():
		pack(objects,cells[idx],Rect2i(idx%4*64,floori(idx/4.0)*64,64,64),items[idx],true)
	var f:=FileAccess.open(ORIGINAL+"itens.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"width":256,"height":192,"cells":records,
		"inputs":{"objetos":FileAccess.get_sha256(ORIGINAL+"objetos.png")}},"\t")+"\n")
	f.close()
	if tiles.save_png(OUT+"itens.png")!=OK:errors.append("itens.png")

func compile_habitats()->void:
	var habitats:=Image.load_from_file(ORIGINAL+"habitats.png")
	var labels:=["lake","marsh","aurora_pool","meadow"]
	habitats.convert(Image.FORMAT_RGBA8)
	records={}
	tiles=Image.create_empty(480,320,false,Image.FORMAT_RGBA8)
	for idx:int in labels.size():
		pack(habitats,Rect2i(0,idx*256+2,1536,252),Rect2i(0,idx*80,480,80),labels[idx],false)
	var f:=FileAccess.open(ORIGINAL+"ambientes.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"width":480,"height":320,"cells":records,
		"inputs":{"habitats":FileAccess.get_sha256(ORIGINAL+"habitats.png")}},"\t")+"\n")
	f.close()
	if tiles.save_png(OUT+"ambientes.png")!=OK:errors.append("ambientes.png")
