extends SceneTree
## Validate encoded geology, independent art and concave room silhouettes.
const Field:=preload("res://scripts/landscape/depths/mines/field.gd")
const Gallery:=preload("res://scripts/landscape/depths/mines/gallery.gd")
const Gear:=preload("res://scripts/landscape/depths/mines/fixtures.gd")
const Palette:=preload("res://scripts/landscape/depths/mines/materials.gd")
const NEIGHBORS:=[Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,
	Vector2i.LEFT,Vector2i(0,2),Vector2i(-1,1),Vector2i.ONE]
var checks:=0
var bad:=0

func _initialize()->void:run.call_deferred()

func expect(valid:bool,hint:String)->void:
	checks+=1
	if not valid:
		bad+=1
		if bad<12:printerr(hint)

func run()->void:
	var gear:=load(Gear.field("machines")) as Gear
	if not gear or not gear.texture:
		printerr("Missing mine equipment")
		quit(1)
		return
	for key:String in gear.frames:
		var frame:Rect2=gear.frames[key]
		expect(frame.has_area() and Rect2(Vector2.ZERO,gear.texture.get_size()).encloses(frame),"Atlas: "+key)
	var inks:Dictionary={}
	for name:String in Gear.LAYERS:
		var slab:=load(Gear.field(name)) as Palette
		expect(slab!=null and slab.valid(),"Missing "+name)
		if not slab or not slab.valid():continue
		var im:=slab.index.get_image()
		expect(im.get_format()==Image.FORMAT_R8,"Index format")
		inks[hash(slab.inks.get_image().get_data())]=name
		for prefix:String in ["","work_","lean_","lean_r_","crumb_"]:
			expect(gear.frames.has(prefix+name),"Gear frame: "+prefix+name)
	expect(inks.size()==Gear.LAYERS.size(),"Duplicate palettes")
	var random:=RandomNumberGenerator.new()
	random.seed=36618
	for epoch in 18:
		var data:=make_plan(random)
		var layout:=Gallery.new()
		var before:=JSON.stringify(data)
		layout.design(data,[],Gear.LAYERS[epoch%6],epoch*3221)
		expect(before==JSON.stringify(data),"Changed the live plan")
		for frame:Dictionary in layout.shapes:
			expect(gear.frames.has(frame.id),"Gear "+frame.id)
		var plan:=Field.prepare(data,layout.lights)
		check_field(data,plan)
	print("Mine materials and field ",checks," checks, ",bad," failed")
	quit(0 if not bad else 1)

func make_plan(rng:RandomNumberGenerator)->Dictionary:
	var w:=rng.randi_range(8,40)
	var h:=rng.randi_range(7,26)
	var map:Array=[]
	for _y:int in range(h):
		var line:Array=[]
		for _x:int in range(w):line.append(int(rng.randi()%2))
		map.append(line)
	return {"width":w,"height":h,"tiles":map}

func check_field(data:Dictionary,plan:Image)->void:
	var extent:=Rect2i(0,0,int(data.width),int(data.height))
	for y:int in range(-1,extent.size.y+1):
		for x:int in range(-1,extent.size.x+1):
			var bits:=0
			for n:int in range(NEIGHBORS.size()):
				var p:Vector2i=Vector2i(x,y)+NEIGHBORS[n]
				if extent.has_point(p) and data.tiles[p.y][p.x]==1:bits|=1<<n
			var mask:=plan.get_pixel(x+Field.PAD,y+Field.PAD)
			expect(bits==roundi(mask.r*255.),"Broken silhouette %s"%Vector2i(x,y))
			expect(bool(bits&1)==(mask.g==0.),"Incorrect distance band")

