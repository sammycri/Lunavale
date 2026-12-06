extends SceneTree
## Geometry, exact glass, mounting, weather and exterior transitions.
## Starts only with a disposable profile.
const RoomLight := preload("res://scripts/landscape/rooms/light/lighting.gd")
const Homes := preload("res://scripts/landscape/rooms/library.gd")
const Inventory := preload("res://addons/lunavale_export/release_inventory.gd")
var world:Node2D
var sky:RoomLight
var field:RoomLight.RoomMap
var game:Node
var failures:Array[String]=[]
var visits:Dictionary={}
var checks:=0
var supports:=0
var windows:=0
var surface:RID
var variants:Dictionary={}

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,why:String)->void:
	checks+=1
	if ok:return
	if failures.size()<15:push_error(why)
	failures.append(why)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	game=root.get_node("Game")
	game.save_override="user://indoor.json"
	game.new_game()
	var cls:=load("res://scripts/landscape/rooms/world.gd") as Script
	if not cls or not cls.can_instantiate():quit(1);return
	world=cls.new()
	world.art=load("res://scripts/art_library.gd").new()
	root.add_child(world)
	sky=RoomLight.new()
	root.add_child(sky)
	field=sky.field
	surface=sky.view.get_viewport_rid()
	check(Homes.ROOMS.size()>=31,"31 interior shells")
	check(sky.fixtures.Sheet.get_size()==Vector2(96,80),"Holders layer and warm glass layer")
	for key:String in Homes.ROOMS:
		visit(key)
		await process_frame
	check(variants.size()==4,"Four distinct wall fixture families")
	check(windows>=45,"Fitted windows in rooms")
	check(supports>=45,"Wall lamps in the room collection")
	var none:=0
	for area in ["farm","town","mine","echo_shrine","water_shrine","leaves_shrine","forest","celia_house"]:
		world.configure(area)
		var result:=sync(1200.)
		check(sky.view.get_viewport_rid()==surface,"One surface reused")
		if area in sky.REGIONS:
			check(result and not sky.indoors and not sky.fixtures.visible,"Back outdoors in "+area)
			check(not field.glass and field.hangers.is_empty(),"Room data detached")
			check(float(sky.sky.get_shader_parameter("rays"))==0.,"Normal evening outdoors")
		elif area in Homes.ROOMS:
			check(result and sky.indoors and sky.fixtures.visible,"Inside "+area)
		else:
			check(not result and not sky.present and not sky.visible,"Original lighting in "+area)
			none+=1
	game.house_level=0
	game.home_decor["farm_house"]={"west_wall":"copper_lamp","kitchen_corner":"wood_bench"}
	world.configure("farm_house")
	sync(1210.)
	check(field.base_decor.size()==1 and field.base_decor[0]==Vector2(344,444),"Installed copper lamp lights the floor at its base")
	var lamp:Rect2
	for p:Dictionary in world.props:
		if p.get("asset")=="copper_lamp" and p.has("furniture"):
			lamp=p.furniture.rect
	check(lamp.has_area(),"Copper lamp has its own furniture silhouette")
	if lamp.has_area():
		var bulb:=lamp.position+lamp.size*Vector2(.5,20./52.)
		check(field.wick_decor.size()==1 and field.wick_decor[0].is_equal_approx(bulb),"Only the glass below the cap emits")
	game.home_decor["farm_house"]={}
	world.configure("farm_house")
	sync(1210.)
	check(field.wick_decor.is_empty(),"Removed lamp stops casting light")
	check(none>=3,"Shrines and cave preserve their own lighting")
	if "--inventory" in OS.get_cmdline_user_args():inventory()
	sky.queue_free()
	world.queue_free()
	await process_frame
	await process_frame
	var payload:={"checks":checks,"failures":failures,"visits":visits,"engine":Engine.get_version_info().string,"supports":supports,"windows":windows}
	var dest:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not dest.is_empty():
		var file:=FileAccess.open(dest.path_join("functional.json"),FileAccess.WRITE)
		if file:file.store_string(JSON.stringify(payload,"  ")+"\n")
	print(checks," checks, ",visits.size()," interiors, ",supports," fixtures, ",windows," windows · ",failures.size()," failures.")
	quit(0 if failures.is_empty() else 1)

func sync(time_:float,state:="clear",safe:=false,elapsed:=1.)->bool:
	return sky.sync(world,time_,state,safe,world.lighting_generation,elapsed)

func visit(key:String)->void:
	var inside:=key
	game.house_level=0
	if key.begins_with("farm_house_"):
		game.house_level=int(key.right(1))
		inside="farm_house"
	world.configure(inside)
	check(world.interior_data.has("room_shell"),"Shell of "+key)
	if not world.interior_data.has("room_shell"):return
	var data:Dictionary=world.interior_data.room_shell
	var orig:Texture2D=load(data.path)
	check(orig!=null and orig.get_size()==Vector2(data.rect.size),"Original art "+key)
	check(sync(488.) and sky.indoors and sky.present,"Active morning "+key)
	check(sky.view.get_viewport_rid()==surface,"Reused light field "+key)
	check(field.house.key==key,"Loaded the right room "+key)
	check(field.region==inside,"Region "+key)
	check(field.hangers.size()==data.lamps.size(),"Mapped all lamps "+key)
	check(field.windows.size()==data.windows.size(),"Mapped all panes "+key)
	check(not field.casters.is_empty() and not field.footings.is_empty(),"Furniture projections "+key)
	check(not field.hangers.is_empty(),"Room has a source "+key)
	check(field.glass and field.with_atlas,"Fitted glass atlas "+key)
	windows+=field.windows.size()
	supports+=field.hangers.size()
	for fixture in field.hangers:
		var peg:Vector2=fixture.support
		var wick:Vector2=fixture.wick
		check(Rect2(data.rect).has_point(peg) and Rect2(data.rect).has_point(wick),"Lamp mounted within "+key)
		check(wick.y>peg.y and wick.distance_to(peg)<21,"Glass below crook "+key)
		var wall:=true
		for floor_:Rect2 in world.interior_data.rooms:
			if floor_.has_point(peg):wall=false
		check(wall,"Crook on a wall in "+key)
		var overlaps:=false
		for pane:Rect2 in data.windows:
			if pane.has_point(peg) or pane.has_point(wick):overlaps=true
		check(not overlaps,"Support anchored outside glass "+key)
		var near_floor:Rect2=field.closest(peg,world.interior_data.rooms)
		check(near_floor.grow(14.).has_point(fixture.base),"Light reaches floor "+key)
		variants[fixture.type]=true
	for slot in field.windows:
		var r:Rect2=slot.rect
		check(r.size==slot.uv.size,"Pane size matches art "+key)
		check(Rect2(data.rect).encloses(r),"Window in art "+key)
		check(slot.floor in world.interior_data.rooms,"Selects actual room floor "+key)
		var p:=Vector2(.50,.50)
		sync(486.)
		var early:=field.projection(slot)
		sync(731.)
		var noon:=field.projection(slot)
		sync(1031.)
		var late:=field.projection(slot)
		check((early*p).x>(noon*p).x and (late*p).x<(noon*p).x,"Light moves across floor "+key)
		check(early.is_finite() and late.is_finite(),"Stable projection "+key)
		var plane:=noon*field.corners(Rect2(Vector2.ZERO,Vector2.ONE))
		check(not Geometry2D.intersect_polygons(plane,field.corners(slot.floor)).is_empty(),"Window reaches a floor at noon "+key)
	sync(488.)
	if key in ["dora_kitchen","bento_workshop"]:
		var heat:=field.stoves
		check(heat.size()==1,"Real hearth in "+key)
		for p:Dictionary in world.props:
			if heat.has(p.get("id","")):
				check(Rect2(p.furniture.rect).encloses(heat[p.id].uv),"Flame registered to furniture")
				check(heat[p.id].heat>.5,"Working flame")
				if key=="dora_kitchen":
					check(Rect2(p.furniture.rect).has_point(heat[p.id].vent),"Steam arises at cooking pot")
	var daytime:=float(sky.fixtures.dust)
	check(sky.fixtures.light==0. and daytime>.8,"Window light on clear morning "+key)
	sync(1238.)
	check(sky.fixtures.light>.90 and sky.fixtures.dust<.1,"Warm at night in "+key)
	sync(488.,"rain",false,2.)
	sync(488.,"rain",false,3.)
	var interval:=sky.fixtures.weather.x
	check(interval>.0 and interval<1.0,"Rain arrives gradually "+key)
	sync(488.,"rain",false,5.)
	check(sky.fixtures.weather==Vector2.RIGHT and sky.fixtures.dust<daytime and sky.fixtures.light>.31,"Clouded light "+key)
	sync(488.,"snow",true,8.)
	sync(488.,"snow",true,12.)
	check(sky.fixtures.safe and sky.fixtures.time==0. and sky.fixtures.weather==Vector2.DOWN,"Reduced effects freeze winter "+key)
	visits[key]={"lamps":field.hangers.size(),"windows":field.windows.size(),"casters":field.casters.size(),"footings":field.footings.size(),"lamplight":sky.fixtures.light}

func inventory()->void:
	var data:=Inventory.collect()
	for p in [sky.fixtures.Horizon.resource_path,sky.get_script().resource_path]:
		check(ResourceLoader.exists(p),"Shader/script in resource graph "+p)
	for p in [field.Glass,sky.fixtures.Sheet.resource_path]:
		check(data.has(p),"Packaged "+p)
	for spec:Dictionary in Homes.ROOMS.values():
		check(data.has(spec.windows_path),"Packaged window "+str(spec.windows_path))

