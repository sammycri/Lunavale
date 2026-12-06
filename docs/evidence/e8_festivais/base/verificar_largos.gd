extends SceneTree
## Preproduction check of candidate spaces against generated objects and
## ordinary interaction targets on the proposed dates. No festival objects
## are inserted here. Their actual collisions are tested during integration.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SITES := {
	"town": [4, Vector2(160,496), Vector2(320,512)],
	"grove": [13, Vector2(624,704), Vector2(880,624)],
	"lake": [19, Vector2(1120,528), Vector2(976,608)],
	"stone": [33, Vector2(848,848), Vector2(976,832)],
	"marsh": [46, Vector2(784,608), Vector2(640,656)]
}
const SEEDS := [81427, 1023, 9, 42076, 779321, 8520]
var game: Node
var scene: Node
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize() -> void:
	run.call_deferred()

func sites() -> Dictionary:
	return SITES

func check_point(at: Vector2, kind: int) -> Dictionary:
	var world: Node = scene.world
	var row := {"samples":0, "blocked":0, "spots":0, "competing":{}}
	var half_width := 42 if kind==1 else 31
	# Contact base and the standing space for the visitor in front.
	for y in range(-12,37,4):
		for x in range(-half_width,half_width+1,4):
			row.samples+=1
			if not world.walkable(at+Vector2(x,y)):
				row.blocked+=1
	for y in range(14,36,4):
		for x in range(-18,19,6):
			scene.hero=at+Vector2(x,y)
			if not world.walkable(scene.hero):
				continue
			row.spots+=1
			scene.find_nearest()
			var target: Dictionary=scene.nearest
			if target.is_empty():
				continue
			var id: String = str(target.get("kind","marker"))+":"+str(target.get("id",target.get("data",{}).get("id","")))
			row.competing[id] = int(row.competing.get(id,0))+1
	return row

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty():
		push_error("Forneça perfil isolado e pasta de saída.")
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_sitios"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	var report := {}
	for name: String in sites():
		var entry: Array = sites()[name]
		var rows := []
		for year in range(3):
			for seed_value: int in SEEDS:
				game.world_seed=seed_value
				game.day=entry[0]+year*56
				game.minutes=1020 if name=="marsh" else 660
				scene.set_region(name,entry[1]+Vector2(0,24),false)
				var probes: Array[Dictionary]=[]
				for i in [1,2]:
					probes.append(check_point(entry[i],i))
				rows.append({"seed":seed_value,"year":year+1,"day":game.day,"probes":probes})
		report[name]={"stand":[entry[1].x,entry[1].y],"seller":[entry[2].x,entry[2].y],"fixtures":rows}
		print(name," ",rows.size())
	var houses: Array[Dictionary]=[]
	for level in range(3):
		game.house_level=level
		scene.set_region("farm_house",Vector2(338,260),false)
		houses.append(check_point(Vector2(306,236),2))
	report["farm_house"]=houses
	var file := FileAccess.open(output.path_join("largos_em_jogo.json"),FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report," ")+"\n")
	var ok := await Shutdown.shutdown(self,scene)
	quit(0 if file and ok.released else 1)
