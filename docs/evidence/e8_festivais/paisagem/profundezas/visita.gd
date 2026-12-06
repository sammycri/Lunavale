extends "mapas.gd"
## A disposable late-story state supplies the prerequisites only. Entries,
## valves, readings, offerings, traversals and exits use the real keys.
const W:=preload("res://scripts/e4_water_shrine.gd")
const L:=preload("res://scripts/e4_leaves_shrine.gd")
const E:=preload("res://scripts/e4_echo_shrine.gd")
const Driver:=preload("res://tests/real_input_driver.gd")
var actor:Driver
var camera_name:=""
var calls:Array
var tour:Array
var record:=false
var frame_count:=0
var frame_file:FileAccess
var silent:=false

func run()->void:
	silent=DisplayServer.get_name()=="headless"
	record="--film" in OS.get_cmdline_user_args() and not silent
	if not await populate():
		quit(2)
		return
	game.clovis=true
	game.quest_index=10
	for item:String in ["turnip","flower","fish","gear","crystal"]:
		game.add(item,3)
	if not silent:resize_to(PLAYER_VIEW)
	actor=Driver.new(scene)
	tour=[
		[W.AREA,W.EXTERIOR,W.ARRIVAL_OUTSIDE,W.SIGNAL,water],
		[L.AREA,L.EXTERIOR,L.ARRIVAL_OUTSIDE,L.SIGNAL,leaf],
		[E.AREA,E.EXTERIOR,E.ARRIVAL_OUTSIDE,E.SIGNAL,echoes]]
	for script:Array in tour:
		var place:String=script[0]
		var home:String=script[1]
		if not wanted(place):continue
		scene.set_region(home,script[2],false)
		await beat(48)
		if not await cross("enter_"+place) or scene.world.region!=place:
			errors.append("Entrance failed at "+home)
			break
		camera_name=place
		if record:
			frame_count=0
			frame_file=FileAccess.open(output.path_join(place+".rgb"),FileAccess.WRITE)
		await snap("entrada")
		var fn:Callable=script[4]
		var ok:bool=await fn.call()
		if not ok or not game.flag(script[3]):
			errors.append("Puzzle failed at "+place)
			break
		await beat(114)
		await snap("fonte")
		if frame_file:
			frame_file.close()
			frame_file=null
			print(camera_name," raw 960x540 20 Hz frames ",frame_count)
		if not await cross("exit_"+place) or scene.world.region!=home:
			errors.append("Exit failed at "+place)
			break
		# Return through the actual arch to verify the new appearance
		# is already present in the first frame of a restored room.
		await beat(46)
		if not await cross("enter_"+place) or not scene.world.interior_data.get("restored",false):
			errors.append("Reentry failed at "+place)
			break
		await snap("retorno")
		if not await cross("exit_"+place):
			errors.append("Second exit failed at "+place)
			break
	calls.append({"errors":Array(errors),"keys":actor.event_count,"ticks":actor.frame_count})
	actor.release_all()
	tour.clear()
	actor=null
	var path:=output.path_join("visita.json")
	FileAccess.open(path,FileAccess.WRITE).store_string(JSON.stringify(calls,"  "))
	if errors:printerr(errors)
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func cross(id:String)->bool:
	for p:Dictionary in scene.world.portals:
		if p.id==id:
			await beat(28)
			if not await actor.cross_portal(p):return false
			await beat(20)
			return scene.world.region==p.target
	return false

func beat(n:int)->void:
	for k:int in n:
		actor.step()
		scene.ui._process(1./60.)
		if actor.frame_count%3==0 and frame_file:await capture_frame()
	await process_frame
	await process_frame

func capture_frame()->void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	frame_file.store_buffer(img.get_data())
	frame_count+=1

func reach(point:Vector2)->bool:
	if not frame_file:return await actor.walk_to(point)
	# same 8 px navigation and steering keys as the regression driver,
	# yielding every third simulated tick to preserve a 20 Hz film.
	actor._prepare_nav()
	var route:=actor.nav.get_point_path(actor._grid_near(scene.hero),actor._grid_near(point))
	if route.is_empty():return false
	if scene.world.walkable(point):route.append(point)
	for p:Vector2 in route:
		var attempts:=0
		while scene.hero.distance_to(p)>3.:
			if scene.ui.modal or attempts>=100:
				actor.release_all()
				return false
			actor.steer(p-scene.hero)
			actor.step()
			scene.ui._process(1./60.)
			attempts+=1
			if actor.frame_count%3==0:await capture_frame()
	actor.release_all()
	await process_frame
	return true

func snap(step:String)->void:
	var w:Node=scene.world
	var key:=camera_name+"-"+step
	calls.append({"event":key,"region":w.region,"tick":actor.frame_count,
		"film_frame":frame_count,"feet":encode(scene.hero),"state":w.interior_data.get("state"),
		"played":w.interior_data.get("progress"),"read":w.interior_data.get("read"),
		"restored":w.interior_data.get("restored",false)})
	if not silent:
		await process_frame
		await RenderingServer.frame_post_draw
		save_picture(key)
	print(key)

func touch(p:Vector2)->bool:
	if not await reach(p):return false
	await beat(10)
	await actor.tap_key(KEY_E)
	return true

func reading(p:Vector2)->bool:
	if not await touch(p):return false
	return await actor.activate_button("Voltar ao santuário")

func use(p:Vector2,label:String,expected:int,attribute:="state")->bool:
	if not await touch(p):return false
	await beat(50)
	await snap(label)
	return int(scene.world.interior_data.get(attribute,-1))==expected

func offer(p:Vector2,action:String)->bool:
	if not await touch(p):return false
	return await actor.activate_button(action) and await actor.activate_button("Voltar ao santuário")

func water()->bool:
	return await reading(W.METER) and await use(W.LEVEL,"vau",W.LOW) \
		and await use(W.GATE,"retorno-livre",W.ALL) and await use(W.LEVEL,"flutuante",W.RETURN) \
		and await offer(W.ALTAR,"Devolver dois peixes ao viveiro")

func leaf()->bool:
	return await reading(L.NOTES_POS) and await use(L.CONTROL_POINTS[0],"cisterna",1) \
		and await use(L.CONTROL_POINTS[2],"leste",5) and await use(L.CONTROL_POINTS[1],"oeste",7) \
		and await use(L.CONTROL_POINTS[3],"ponte",15) \
		and await offer(L.ALTAR_POS,"Replantar a nascente")

func echoes()->bool:
	if not await reading(E.INSCRIPTION):return false
	for k in range(3):
		if not await use(E.READINGS[k],"leitura"+str(k+1),(1<<(k+1))-1,"read"):return false
	return await use(E.CONTROLS[2],"nota",1,"progress") \
		and await use(E.CONTROLS[1],"falsa",0,"progress") \
		and await use(E.CONTROLS[2],"um",1,"progress") \
		and await use(E.CONTROLS[0],"dois",2,"progress") \
		and await use(E.CONTROLS[1],"tres",3,"progress") \
		and await offer(E.ALTAR,"Restaurar a gravação")

