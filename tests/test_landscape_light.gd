extends SceneTree
## Geometry, source registration, light/occluder relationships, continuity
## and dynamic changes. Run with a disposable LUNAVALE_E8_PROFILE.
const D = preload("res://scripts/landscape/light/daylight.gd")
const L = preload("res://scripts/landscape/light/lamps.gd")
const H = preload("res://scripts/landscape/light/hearth.gd")
const ValeLight = preload("res://scripts/landscape/light/lighting.gd")
const Geo = preload("res://scripts/visual_prop_geometry.gd")
const I = preload("res://addons/lunavale_export/release_inventory.gd")
const Counts:={"town":5,"lake":2,"marsh":4}
var checks:=0
var failures:=0
var sky:ValeLight
var world:Node
var game:Node
var trace:Dictionary={}
var seed_ids:=PackedStringArray()

func _initialize()->void:
	run.call_deferred()

func expect(is_ok:bool,why:String)->void:
	checks+=1
	if not is_ok:
		failures+=1
		if failures<=32:push_error(why)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	clock()
	sources()
	rays()
	people()
	var script:=load("res://scripts/landscape/world.gd") as Script
	if not script or not script.can_instantiate():quit(1);return
	game=root.get_node("Game")
	game.save_override="user://test_light.json"
	game.new_game()
	world=script.new()
	world.art=load("res://scripts/art_library.gd").new()
	root.add_child(world)
	sky=ValeLight.new()
	root.add_child(sky)
	var last:=0
	var planted:=false
	for key in ValeLight.REGIONS:
		world.configure(key)
		expect(world.lighting_generation>last,"Generation changed on entry")
		last=world.lighting_generation
		await area(key)
		if key=="farm":
			planted=young_tree()
		if key=="forest":
			falling()
	expect(planted,"Planted a new tree in this fixture")
	world.configure("mine")
	expect(not sky.sync(world,730,"clear",false,world.lighting_generation,50),"Mine stays separate")
	expect(not sky.present and not sky.visible,"Layer is hidden underground")
	world.configure("farm")
	expect(sky.sync(world,730,"clear",false,world.lighting_generation,55),"Returned to the farm")
	sky.suspend()
	expect(not sky.present and not sky.visible,"Title may suspend layer")
	if "--inventory" in OS.get_cmdline_user_args():inventory()
	world.queue_free()
	sky.queue_free()
	await process_frame
	await process_frame
	var report:={"checks":checks,"failures":failures,"regions":trace,"version":Engine.get_version_info().string}
	if OS.has_environment("LUNAVALE_E8_OUTPUT"):
		var file:=FileAccess.open(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("functional.json"),FileAccess.WRITE)
		if file:file.store_string(JSON.stringify(report,"  ")+"\n")
	print("Light · %d checks · %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)

func clock()->void:
	for key:String in D.CONDITIONS:
		var a:=D.evaluate(0,key)
		var b:=D.evaluate(1440,key)
		expect(a==b,"Clock wraps at midnight for "+key)
		var lo:=true
		var smooth:=true
		for minute in range(1,1441):
			b=D.evaluate(minute,key)
			lo=lo and b.night>=0 and b.night<=1 and b.sun>=0 and b.sun<=1 and b.rays>=0 and b.rays<=1 and b.exposure.is_finite()
			smooth=smooth and Vector3(a.exposure).distance_to(b.exposure)<.04 and Vector2(a.direction).distance_to(b.direction)<.035 and absf(b.night-a.night)<.03
			a=b
		expect(lo,"All 1440 values valid for "+key)
		expect(smooth,"No sudden jumps over day for "+key)
	var morning:=D.evaluate(485,"clear")
	var noon:=D.evaluate(775,"clear")
	var eve:=D.evaluate(1050,"clear")
	expect(morning.direction.x>0.4 and eve.direction.x<-.45,"Shadows change direction")
	expect(Vector2(noon.direction).length()<Vector2(morning.direction).length()*.6,"Shorter noon shadows")
	expect(D.evaluate(1190,"clear").night>.99 and D.evaluate(1100,"clear").night<.55,"Gradual twilight ignition")
	expect(D.evaluate(485,"rain").rays<morning.rays*.2,"Cloud cover obscures rays")
	expect(D.evaluate(1300,"wind").rays==0.,"No direct shafts at night")
	expect(H.burning("forge",890,"clear")>.9 and H.burning("forge",1280,"clear")<.2,"Smithy rests late")
	expect(H.panes("archive",1290)>.95 and H.panes("seeds",1290)<.10,"Rooms reflect different occupancy")

func sources()->void:
	for name:String in L.POST:
		var record:Dictionary=L.POST[name]
		expect(Geo.validate(record).valid,"Valid scale and pivot of "+name)
		var images:Dictionary={}
		var valid:=true
		for part in ["path","glow","post","pendant"]:
			var tex:Texture2D=load(record[part])
			valid=valid and tex!=null
			if tex:images[part]=tex.get_image()
		expect(valid,"All lamp planes load, "+name)
		if not valid:continue
		var bounds:=Vector2i(record.native_canvas[0],record.native_canvas[1])
		expect(images.path.get_size()==bounds,"Correct canvas size "+name)
		var mismatch:=0
		var leak:=0
		var hot:=0
		for y in bounds.y:
			for x in bounds.x:
				var original:Color=images.path.get_pixel(x,y)
				var post:Color=images.post.get_pixel(x,y)
				var hanging:Color=images.pendant.get_pixel(x,y)
				if (post.a+hanging.a!=original.a) or (original.a>0.0 and original!=(post if post.a else hanging)):
					mismatch+=1
				if images.glow.get_pixel(x,y).a>0.0:
					hot+=1
					if hanging.a<=0.:leak+=1
		expect(mismatch==0,"Post plus pendant exactly reconstructs "+name)
		expect(leak==0 and hot>=20,"Light belongs to glass in the hanging piece "+name)
		var hinge:Vector2=record.hook
		var sway:=0.
		for i in 60:
			sway=maxf(sway,L.wind_lean(hinge,2.0,i*.075))
		expect(sway>.07 and sway<.12 and L.wind_lean(hinge,0.0,0.0)==0.,"Small wind deflection "+name)

func rays()->void:
	var block:=Rect2(-3,-4,6,5)
	expect(is_equal_approx(ValeLight.Map.blocked_distance(block,Vector2(0,8),Vector2(0,-20)),.35),"Source stopped at near wall")
	expect(ValeLight.Map.blocked_distance(block,Vector2(0,8),Vector2(1,0))==1.0,"Ray parallel to blocker")
	expect(ValeLight.Map.blocked_distance(block,Vector2(-8,-1),Vector2(-5,0))==1.,"Ray away from wall")
	expect(ValeLight.Map.blocked_distance(block,Vector2(9,1),Vector2(-3,0))==1.,"Ray shorter than distance to wall")

func people()->void:
	var bank:=load(ValeLight.Residents.PEOPLE)
	expect(bank!=null,"Resident mask atlas loads")
	if not bank:return
	expect(bank.outlines.size()==100,"25 people captured in 4 views")
	var canvas:Rect2i=Rect2i(Vector2i.ZERO,bank.shapes.get_size())
	var rects:Dictionary={}
	for id:String in bank.outlines:
		var patch:Rect2i=bank.outlines[id]
		expect(patch.has_area() and canvas.encloses(patch),"Mask exists "+id)
		expect(not rects.has(patch),"A dedicated mask for "+id)
		rects[patch]=true
	for i in 4:expect(bank.outlines.has("hero"+str(i)),"Hero direction captured")
	var f:=ValeLight.Map.new()
	f.lamps.append({"center":Vector2.ZERO,"reach":Vector2(100,80),"power":.94,"blockers":[]})
	for p:Vector2 in [Vector2(-30.,0.),Vector2(30.,0.),Vector2(0.,-30.),Vector2(0.,30.)]:
		var result:=f.resident_bearing(p,1.,0.)
		expect(Vector2(result.x,result.y).normalized().dot(p.normalized())>.99,"Shadow points away from nearby source")
	f.free()

func area(region:String)->void:
	var lamps:=0
	var houses:=0
	var panes:=0
	var air:=0
	var fires:=0
	var behind:=0
	for raw:Dictionary in world.props:
		expect(not L.SOURCE.has(raw.get("asset","")),"No old lantern in "+region)
		if raw.has("lantern"):
			lamps+=1
			expect(raw.lantern==region,"Regional fixture")
			var base:Rect2=raw.footprints.front()
			expect(base.size.x<=10 and base.size.y<=12,"Narrow contact at lamp base")
			expect(not world.walkable(base.get_center()),"Pole blocks at its foot")
			expect(base.end.distance_to(raw.pos)<6,"Contact and drawing anchored together")
			if world.walkable(Vector2(raw.pos)-Vector2(0,22)):behind+=1
			expect(not base.has_point(L.wick(raw)),"Glass is above contact")
		if raw.has("settlement"):
			houses+=1
			panes+=raw.settlement.windows.size()
			air+=raw.settlement.chimneys.size()
			fires+=raw.settlement.fires.size()
	var start:=Time.get_ticks_usec()
	expect(sky.sync(world,480.,"clear",false,world.lighting_generation,1.),"Can initialize at "+region)
	var load_us:=Time.get_ticks_usec()-start
	expect(sky.present and sky.visible and sky.night==0.,"Daylight in "+region)
	expect(sky.view.size==Vector2i((Vector2(world.bounds)/sky.sample_pitch).ceil()),"Field resolution "+region)
	var reflections:=0
	for light in sky.field.light:
		if light.get("reflection",false):reflections+=1
	expect(reflections==int(region in ["lake","marsh"]),"Each wharf has one light on water")
	for raw:Dictionary in world.props:
		if not raw.has("settlement"):continue
		var house:Dictionary=raw.settlement
		if not ValeLight.Map.Caves.PORTAL.has(house.art):continue
		var emit:=ValeLight.Map.Caves.sources(house)
		expect(emit.size()==3,"Three sources on the mine facade")
		for p:Vector2 in emit:expect(Rect2(house.rect).has_point(p),"Attached to mine sprite")
	expect(not sky.field.casters.is_empty(),"Shadows installed in "+region)
	expect(lamps==int(Counts.get(region,0)),"Lamp count in "+region)
	var originals:int=world.obstacles.size()
	expect(L.install(world)==0 and originals==world.obstacles.size(),"Idempotent poles")
	sky.sync(world,1300,"clear",false,world.lighting_generation,16.)
	expect(sky.night==1.,"Lamps active at night")
	sky.sync(world,516,"wind",true,world.lighting_generation,22.)
	sky.sync(world,516,"wind",true,world.lighting_generation,23.)
	expect(sky.wind>0. and sky.wind<2.,"Breeze develops gradually")
	sky.sync(world,516,"wind",true,world.lighting_generation,27.)
	expect(sky.reduced and sky.phase==0. and sky.wind==2.,"Reduced movement mode")
	if air:expect(sky.emitters.has(H.AIR),"Smoke sheet present")
	if fires:expect(sky.emitters.has(H.EMBERS),"Fire sheet present")
	trace[region]={"lamps":lamps,"houses":houses,"windows":panes,"chimneys":air,"hearths":fires,"casters":sky.field.casters.size(),"clear_behind":behind,"load_us":load_us}
	await process_frame

func young_tree()->bool:
	game.inventory["woodland_seed"]=1
	var candidate:=Vector2i.ZERO
	for y in range(4,30):
		for x in range(6,43):
			if world.can_plant_woodland(Vector2i(x,y)):
				candidate=Vector2i(x,y)
				break
		if candidate!=Vector2i.ZERO:break
	if candidate==Vector2i.ZERO:return false
	var generation:int=world.lighting_generation
	var result:Dictionary=world.plant_woodland_at(candidate)
	if not result.get("success",false):return false
	expect(world.lighting_generation>generation,"Tree planting invalidated shadows")
	sky.sync(world,520,"clear",false,world.lighting_generation,28.)
	for caster in sky.field.casters:
		if str(caster.src).get_file().begins_with("sprout"):
			return true
	return false

func falling()->void:
	var found:=false
	for raw:Dictionary in world.props:
		if not raw.has("woodland_id"):continue
		game.woodland_trees[raw.woodland_id]={"hp":0,"planted":0}
		world.animate_woodland_hit(raw,"test",Vector2.RIGHT,30.)
		sky.sync(world,490,"clear",false,world.lighting_generation,30.0)
		expect(sky.field.is_falling,"Fall invalidated shadows")
		sky.sync(world,490,"clear",false,world.lighting_generation,30.68)
		expect(sky.field.is_falling,"Shadow persists during break")
		sky.sync(world,490,"clear",false,world.lighting_generation,30.99)
		expect(not sky.field.is_falling,"Stopped continuously repainting after break")
		sky.field.register(world,35.)
		var trunk:=false
		for caster in sky.field.casters:
			if caster.pivot==raw.pos:trunk=true
		expect(not trunk,"Felled tree no longer casts tall shadow")
		found=true
		break
	expect(found,"Forest had a cuttable tree")

func inventory()->void:
	var manifest:=I.collect()
	for path in [ValeLight.Residents.PEOPLE,H.AIR,H.EMBERS,ValeLight.Map.BANK_FILE,ValeLight.Map.Clearings.RIBBON.resource_path]:
		expect(manifest.has(path),"Included in package "+path)
	for p:Dictionary in L.POST.values():
		for key in ["path","glow","post","pendant"]:
			expect(manifest.has(p[key]),"Lamp included "+p[key])
