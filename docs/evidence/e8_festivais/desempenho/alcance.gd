extends SceneTree
## Confirms which interaction wins around residents, stations, doors and
## obstructions when broad-phase distance eliminates irrelevant sight lines.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SEED_VALUE := 906111
const SITES := {
	"farm": Vector2(790,546), "town": Vector2(838,605), "lake": Vector2(1062,639),
	"forest": Vector2(808,439), "stone": Vector2(828,480), "grove": Vector2(803,520),
	"marsh": Vector2(1040,665),
}
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var scene: Node
var game: Node
var rng := RandomNumberGenerator.new()
var results := []

func _initialize() -> void: run.call_deferred()

func around(all: Array[Vector2],position: Vector2) -> void:
	all.append(position)
	for angle in 8:
		for length: float in [12.0,24.0,36.0,48.0,60.0]:
			all.append(position+Vector2.from_angle(TAU/8.0*angle)*length)

func measure(region: String,day: int,minute: int) -> void:
	game.day=day
	game.minutes=minute
	scene.set_region(region,SITES[region],false)
	scene.hero=scene.world.nearest_walkable(SITES[region])
	for i in 240:
		scene.update_npcs(1.0/12)
	var positions: Array[Vector2] = []
	for resident: Dictionary in scene.available_npcs():
		around(positions,scene.npc_position(resident))
	for marker: Dictionary in scene.world.interactions:
		around(positions,marker.pos)
	for i in 128:
		positions.append(Vector2(rng.randf(),rng.randf())*Vector2(scene.world.bounds))
	var stream:=HashingContext.new()
	stream.start(HashingContext.HASH_SHA256)
	var durations:=PackedInt32Array()
	var types: Dictionary={}
	for p: Vector2 in positions:
		if not scene.world.walkable(p):continue
		scene.hero=p
		var t:=Time.get_ticks_usec()
		scene.find_nearest()
		durations.append(Time.get_ticks_usec()-t)
		var nearest: Dictionary=scene.nearest
		var kind: String=nearest.get("kind","-" if nearest.is_empty() else "marker")
		types[kind]=int(types.get(kind,0))+1
		stream.update(var_to_bytes([p,kind,nearest.get("id"),nearest.get("pos"),
			nearest.get("label"),nearest.get("index"),nearest.get("data",{}).get("id")]))
	var sha:=stream.finish().hex_encode()
	durations.sort()
	results.append({"view":[region,day,minute],"cases":durations.size(),"types":types,"sha256":sha,
		"median_us":durations[ceili(.5*durations.size())-1],"p95_us":durations[ceili(.95*durations.size())-1],"max_us":durations[-1]})
	print(region," ",day," ",minute," ",durations.size()," ",sha.left(12))

func run() -> void:
	var prefix:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if prefix.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(prefix+"/") or output.is_empty():
		quit(2)
		return
	rng.seed=SEED_VALUE
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e8_alcance"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	for site: String in SITES:
		for minute: int in [600,1260]:
			measure(site,1,minute)
			await process_frame
	for row: Array in [["town",7,610],["lake",23,1040],["marsh",39,970],["town",55,570],["town",60,760]]:
		measure(row[0],row[1],row[2])
		await process_frame
	var f:=FileAccess.open(output.path_join("alcance.json"),FileAccess.WRITE)
	if f==null:
		quit(1)
		return
	f.store_string(JSON.stringify(results,"  "))
	f.close()
	var result:=await Shutdown.shutdown(self,scene)
	quit(0 if result.released else 1)

