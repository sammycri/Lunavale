extends "mapas.gd"
## Complete state sweep, suitable for pairwise comparison with the
## unmodified renderer. The digest includes collision, water & current.
const W:=preload("res://scripts/e4_water_shrine.gd")
const L:=preload("res://scripts/e4_leaves_shrine.gd")
const E:=preload("res://scripts/e4_echo_shrine.gd")
const GRID:=8
var references:Array[WeakRef]
var checked:=0
var points:=0
var trial:=false
var with_images:=false
var settled:=0

func run()->void:
	if not await populate():
		quit(2)
		return
	trial="--expect" in OS.get_cmdline_user_args() or "--trial" in OS.get_cmdline_user_args()
	with_images=DisplayServer.get_name()!="headless"
	var ok:=true
	for area:String in SHRINES:
		if not wanted(area):continue
		if area==W.AREA:
			for state:int in [0,1,3,2]:
				game.flags[W.CONTROL_FLAG]=state
				ok=await check_plan(area,str(state)) and ok
			game.flags[W.SIGNAL]=true
			ok=await check_plan(area,"done") and ok
		if area==L.AREA:
			for state:int in range(16):
				game.flags[L.CONTROL_FLAG]=state
				ok=await check_plan(area,str(state)) and ok
			game.flags[L.SIGNAL]=true
			ok=await check_plan(area,"done") and ok
		if area==E.AREA:
			for read:int in range(7):
				game.flags[E.READ_FLAG]=read
				ok=await check_plan(area,"hear"+str(read)) and ok
			game.flags[E.READ_FLAG]=7
			for answer:int in 4:
				game.flags[E.CHORD_FLAG]=answer
				ok=await check_plan(area,"answer"+str(answer)) and ok
			game.flags[E.SIGNAL]=true
			ok=await check_plan(area,"done") and ok
	scene.set_region("town",Vector2.ZERO,false)
	for f in 4:await process_frame
	for item:WeakRef in references:
		if item.get_ref()!=null:
			errors.append("Retained stage")
	if scene.world.get("vault") and scene.world.vault.visible:
		errors.append("Stale stage")
	FileAccess.open(output.path_join("plans.json"),FileAccess.WRITE).store_string(JSON.stringify(report))
	print("STATES ",checked," checked, ",points," collision + water + current samples, ",settled," transitions")
	if errors:printerr(errors)
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and ok and errors.is_empty() and checked else 1)

func check_plan(area:String,id:String)->bool:
	checked+=1
	var title:=area+"-"+id
	scene.set_region(area,Vector2.ZERO,false)
	var world:Node2D=scene.world
	if world.region!=area:return false
	if with_images:resize_to(Vector2i(world.bounds))
	scene.update_camera(0.,true)
	scene.elapsed=12.
	scene.ui.hud.hide()
	for f in 4:await process_frame
	if with_images:
		await RenderingServer.frame_post_draw
		save_picture(title)
	var vault:Node=world.get("vault")
	if trial and (not vault or not vault.visible or not vault.stage or vault.stage.place!=area):
		errors.append("Wrong stage: "+title)
		return false
	var digest:=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	var buffer:=PackedByteArray()
	var floor_count:=0
	var current_count:=0
	for y in range(0,704,GRID):
		for x in range(0,1024,GRID):
			var at:=Vector2(x,y)
			var current:Vector2=world.surface_current(at)
			var available:=int(world.walkable(at))
			buffer.append(available)
			buffer.append(int(world.water_at(at)))
			buffer.append(int(current.y))
			buffer.append(int(current.x))
			points+=1
			floor_count+=available
			current_count+=int(current.length()>0.)
	digest.update(buffer)
	# Only scene rendering changes. All prompts, arrivals, obstacles,
	# spatial descriptors, sorting pivots & actor resources are compared.
	report[title]=encode({"room":world.interior_data.duplicate(true),
		"walkable":floor_count,"current":current_count,
		"props":world.props.duplicate(true),"triggers":world.portals.duplicate(true),
		"interactions":world.interactions.duplicate(true),"obstacles":world.obstacles.duplicate(true),
		"hash":digest.finish().hex_encode()})
	if not vault:return true
	references.append(weakref(vault.stage))
	if vault.phase!=vault.targets() or bool(vault.recovered)!=bool(world.interior_data.restored):
		errors.append("Initial state was not settled in "+title)
		return false
	# Mutate the live plan through the same synchronization hook used
	# by the lever/answer. Observe response at 21 ms and at 500 ms.
	vault.tick(12.,false)
	var start:Vector4=vault.phase
	var next:=int(world.interior_data.get("state",0))^1
	if area==W.AREA:W.sync(world,next,false)
	elif area==L.AREA:L.sync(world,next,false)
	else:E.sync(world,{E.READ_FLAG:7,E.CHORD_FLAG:0 if world.interior_data.progress else 3})
	vault.tick(12.021,false)
	if vault.phase==start or vault.phase==vault.targets():
		errors.append("No intermediate response: "+title)
		return false
	vault.tick(12.50,false)
	if vault.phase!=vault.targets():
		errors.append("Late response: "+title)
		return false
	if area==W.AREA:W.sync(world,next^1,false)
	elif area==L.AREA:L.sync(world,next^1,false)
	else:E.sync(world,{E.READ_FLAG:7,E.CHORD_FLAG:0 if world.interior_data.progress else 3})
	vault.tick(12.501,true)
	if vault.phase!=vault.targets() or vault.age!=0. or vault.shader.get_shader_parameter("motion")!=0.:
		errors.append("Motion reduction: "+title)
		return false
	settled+=1
	return true

