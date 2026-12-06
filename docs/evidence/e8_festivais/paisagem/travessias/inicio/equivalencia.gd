extends SceneTree
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Content:=preload("res://scripts/content.gd")
const OPEN=["farm","town","stone","forest","marsh","lake","grove"]
var cases:Array
var checks:=0
var errors:=0
var examples:Array
var world:Node2D
var game:Node
func _initialize()->void:
	run.call_deferred()

func compare(label:String)->void:
	var count:=0
	for spacing:int in [8,16]:
		var blocked:Dictionary=world.navigation_bases(spacing)
		for y:int in range(ceili(world.bounds.y/spacing)):
			for x:int in range(ceili(world.bounds.x/spacing)):
				var p:=Vector2(x,y)*spacing
				var snapshot:bool=not blocked.has(Vector2i(x,y)) and world.navigation_floor(p)
				var expected:bool=world.walkable(p)
				count+=1
				if snapshot!=expected:
					errors+=1
					if examples.size()<16:
						examples.append([label,p,snapshot,expected])
	cases.append([label,count,world.resources.size(),game.removed.size()])
	checks+=count

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2)
		return
	var app:Node=load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://malha"
	root.add_child(app)
	app.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	world=app.world.get_script().new()
	var rng:=RandomNumberGenerator.new()
	rng.seed=371503
	for day:int in [1,4,13,19,33,46,112]:
		game.day=day
		game.pet=day>13
		game.clovis=day>33
		game.minutes=960
		game.world_seed=rng.randi()
		world.navigation_only=day==112
		for region:String in OPEN:
			world.configure(region)
			compare(region+" "+str(day))
			if day==4:
				for resource:Dictionary in world.resources:
					game.removed[resource.id]=true
				compare(region+" colheita")
				game.removed.clear()
		print("Dia ",day,", ",checks," pontos.")
	world.navigation_only=false
	var houses:Array=app._managed_areas.duplicate()
	if not houses.has("farm_house"):houses.append("farm_house")
	for area:String in houses:
		if area in OPEN:continue
		world.configure(area)
		compare(area)
	for tier:int in [1,2]:
		game.house_level=tier
		world.configure("farm_house")
		compare("farm_house "+str(tier))
	world.free()
	game.new_game()
	app.started=true
	app.ui.close()
	game.flags["talk_rony"]=true
	for abyss:bool in [false,true]:
		if abyss:
			game.quest_index=Content.QUESTS.size()
			game.set_flag("home")
			app.set_region("stone",Vector2(1184,312),false)
			if not game.prepare_abyss_expedition().get("valid",false):
				errors+=1
				continue
		for depth:int in range(1,25 if abyss else 13):
			app.set_region("mine",Vector2.ZERO,false,depth,abyss)
			world=app.world
			if world.region!="mine" or world.floor_index!=depth or world.data.is_empty() or not world.configuration_error.is_empty():
				errors+=1
				continue
			compare(("abismo " if abyss else "aurora ")+str(depth))
	var file:=FileAccess.open(output.path_join("equivalencia.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"cases":cases,"errors":errors,"examples":examples}))
	file.close()
	print(checks," pontos, ",cases.size()," cenários, ",errors," diferenças.")
	var state:=await Shutdown.shutdown(self,app)
	quit(0 if state.released and not errors else 1)
