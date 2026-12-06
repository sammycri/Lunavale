extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Stage the live shrine or dungeon floor and sample both the regular
## player camera and the complete plan. Save data remains disposable.
const Content:=preload("res://scripts/content.gd")
const SHRINES:=["water_shrine","leaves_shrine","echo_shrine"]
const AURORA:=[1,2,3,4,5,6,7,8,9,10,11,12]
const ABYSS:=[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24]
var report:Dictionary={}
var tags:=PackedStringArray()

func populate()->bool:
	var root_path:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or root_path.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(root_path+"/"):
		return false
	for arg:String in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):tags.append(arg)
	if "--trial" in OS.get_cmdline_user_args():
		scene=load("res://docs/evidence/e8_festivais/paisagem/profundezas/candidata.gd").new()
	else:
		scene=load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.day=1
	game.minutes=600
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	await process_frame
	return true

func run()->void:
	if not await populate():
		quit(2)
		return
	for place:String in SHRINES:
		if wanted(place):
			scene.set_region(place,Vector2.ZERO,false)
			await capture(place)
	game.flags["talk_rony"]=true
	for n:int in AURORA:
		var tag:="aurora-%02d"%n
		if wanted(tag):
			scene.set_region("mine",Vector2.ZERO,false,n,false)
			await capture(tag)
	var need_abyss:=false
	for n:int in ABYSS:
		if wanted("abismo-%02d"%n):need_abyss=true
	if need_abyss:
		game.quest_index=Content.QUESTS.size()
		game.set_flag("home")
		scene.set_region("stone",Vector2(1184,312),false)
	if need_abyss and game.prepare_abyss_expedition().get("valid",false):
		for n:int in ABYSS:
			var tag:="abismo-%02d"%n
			if wanted(tag):
				scene.set_region("mine",Vector2.ZERO,false,n,true)
				await capture(tag)
	elif need_abyss:errors.append("Invalid expedition")
	var file:=FileAccess.open(output.path_join("survey.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report))
	if errors:printerr(errors)
	for n in 8:await process_frame
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() and not report.is_empty() else 1)

func wanted(tag:String)->bool:
	if tags.is_empty():return true
	for prefix in tags:
		if tag.begins_with(prefix):return true
	return false

func capture(tag:String)->void:
	var world:Node2D=scene.world
	if tag.ends_with("_shrine") and world.region!=tag or "-" in tag and world.region!="mine":
		errors.append("Failed opening "+tag+" got "+world.region)
		return
	var details:Dictionary={"bounds":world.bounds,"hero":scene.hero,"doors":world.portals,
		"interactions":world.interactions,"obstacles":world.obstacles,"props":world.props,
		"room":world.interior_data,"resources":world.resources,"floor":world.floor_index}
	if world.region=="mine":
		for k:String in ["tiles","biome","spawn","exit","rooms","floor_seed","arena"]:
			if world.data.has(k):details[k]=world.data[k]
		for k:String in ["guardian_arena","blue_chamber","core_layout","aurora_pool","abyss_stairs"]:
			if world.get(k):details[k]=world.get(k)
	report[tag]=encode(details)
	if DisplayServer.get_name()=="headless":
		for i in 5:
			scene._process(1./60.)
			await process_frame
		return
	resize_to(PLAYER_VIEW)
	scene.elapsed=12.
	game.minutes=600
	scene.update_camera(0.0,true)
	for i in 8:
		scene._process(1./60.)
		await process_frame
	await RenderingServer.frame_post_draw
	save_picture(tag)
	resize_to(Vector2i(world.bounds))
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	save_picture(tag+"-mapa")
	print(tag)

func encode(value:Variant)->Variant:
	match typeof(value):
		TYPE_VECTOR2,TYPE_VECTOR2I:return [value.x,value.y]
		TYPE_RECT2,TYPE_RECT2I:return [value.position.x,value.position.y,value.size.x,value.size.y]
		TYPE_ARRAY,TYPE_PACKED_VECTOR2_ARRAY,TYPE_PACKED_INT32_ARRAY,TYPE_PACKED_BYTE_ARRAY:
			var a:=Array()
			for v in value:a.append(encode(v))
			return a
		TYPE_DICTIONARY:
			var d:={}
			for k in value:
				var item:Variant=encode(value[k])
				if item!=null:d[str(k)]=item
			return d
		TYPE_COLOR:return value.to_html(false)
		TYPE_NIL,TYPE_BOOL,TYPE_STRING,TYPE_STRING_NAME,TYPE_INT,TYPE_FLOAT:return value
	return null
