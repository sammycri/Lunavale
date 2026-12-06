extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Alternating comparison on the final approach to six different boundaries.
const Driver=preload("res://tests/real_input_driver.gd")
const Runner="res://docs/evidence/e8_festivais/paisagem/travessias/prova.gd"
const DT:=1.0/60.0
const LEGS:=[
	["farm","town",4],["town","farm",4],
	["town","forest",13],["forest","grove",13],["town","lake",19],
	["town","stone",33],["forest","marsh",46],["farm_house","farm",12]
]
var driver:Driver
var positions:Dictionary
var pace:=false
var leg_name:=""
var current:Dictionary
var async_read:=false
var serial:=false
var phases:Script

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	if ResourceLoader.exists("res://intervalo.gd"):phases=load("res://intervalo.gd")
	serial="--serial" in OS.get_cmdline_user_args()
	pace="--ritmo" in OS.get_cmdline_user_args()
	scene=load(Runner).new() if "--study" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://ruas"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	var hint:RefCounted=scene.approach
	if "async_read" in hint:
		async_read=hint.async_read and not serial
		hint.async_read=async_read
	Engine.max_fps=60 if pace else 0
	resize_to(PLAYER_VIEW)
	for index:int in (1 if "--short" in OS.get_cmdline_user_args() else 4):
		for turn:Array in LEGS:
			leg_name=turn[0]+"-"+turn[1]
			for enabled:bool in ([false,true] if index%2==0 else [true,false]):
				var seen:=await travel(turn[0],turn[1],turn[2],enabled)
				if not seen:errors.append(leg_name+" não cruzou a passagem.")
	for failure in errors:push_error(failure)
	var file:=FileAccess.open(output.path_join("voltas.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"gpu":RenderingServer.get_video_adapter_name(),
		"pace":pace,"background":async_read,"errors":errors,"trials":measurements}))
	var released:=await Shutdown.shutdown(self,scene)
	print(measurements.size()," trajetos, ",errors.size()," falhas")
	quit(0 if errors.is_empty() and released.released else 1)

func frame()->void:
	var from:String=scene.world.region
	if phases:phases.call("begin")
	var now:=Time.get_ticks_usec()
	var hero_pos:Vector2=scene.hero
	scene._process(DT)
	var duration:=Time.get_ticks_usec()-now
	await process_frame
	await RenderingServer.frame_post_draw
	current.samples.append([duration,Time.get_ticks_usec()-now,str(from)!=str(scene.world.region),scene.approach.borrowed,scene.approach.ready.size(),scene.neighbor_archive.pool.size(),scene.neighbor_archive.bytes])
	current.steps.append([hero_pos.x,hero_pos.y,from])
	if phases:
		var parts:Dictionary=phases.call("finish")
		if scene.world.region!=from:current["parts"]=parts

func travel(home:String,other:String,day_number:int,enabled:bool)->bool:
	game.day=day_number
	game.minutes=992 if day_number==46 else 925 if day_number==33 else 842
	game.energy=100
	scene.approach.enabled=false
	scene.approach.clear()
	scene.neighbor_archive.clear()
	scene.set_region(home,SITES.get(home,Vector2(400,525)),false)
	scene.ui.close()
	driver=Driver.new(scene,DT)
	driver._prepare_nav()
	var pt:=Vector2.INF
	var edge:=Vector2.DOWN
	for gate:Dictionary in scene.world.exits:
		if gate.target==other:pt=gate.contact;edge=gate.outward
	for gate:Dictionary in scene.world.portals:
		if gate.target==other:pt=(gate.trigger as Rect2).get_center()
	if not pt.is_finite():return false
	var end:=driver._grid_near(pt)
	var start:=driver._grid_near(scene.hero)
	var points:=driver.nav.get_point_path(start,end)
	if points.is_empty():return false
	while points.size()>=2 and points[1].distance_to(pt)>295:points.remove_at(0)
	scene.hero=points[0]
	scene.update_camera(0.0,true)
	scene.transition_cooldown=0.
	for i in 5:
		scene._process(DT)
		await process_frame
		await RenderingServer.frame_post_draw
	scene.approach.enabled=enabled
	current={"route":leg_name,"stream":enabled,"day":day_number,"samples":[],"steps":[]}
	driver.press_key(KEY_SHIFT)
	points.append(pt+edge*5)
	for waypoint:Vector2 in points:
		var ttl:=25
		while scene.hero.distance_to(waypoint)>2.8 and ttl>0:
			ttl-=1
			driver.steer(waypoint-scene.hero)
			await frame()
			if scene.world.region!=home:break
		if scene.world.region!=home:break
	driver.release_all()
	driver=null
	for i in 8:await frame()
	var signature:=JSON.stringify(current.steps).sha256_text()
	if positions.has(leg_name) and signature!=positions[leg_name]:
		errors.append(leg_name+" trajetória diferente.")
	positions[leg_name]=signature
	current.steps=signature
	var label:="antecipada" if enabled else "normal"
	print(leg_name, " ",label," ",str(scene.world.region)," ",current.samples.size()," ",signature.substr(0,6))
	measurements.append(current)
	return scene.world.region==other
