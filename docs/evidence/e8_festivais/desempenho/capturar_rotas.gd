extends SceneTree
## Captures routes requested while residents respond to stepped clock changes.
## Inputs and outputs retain exact float32 positions.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SITES := {
	"farm": Vector2(790,546), "town": Vector2(838,605), "lake": Vector2(1062,639),
	"forest": Vector2(808,439), "stone": Vector2(828,480), "grove": Vector2(803,520),
	"marsh": Vector2(1040,665),
}
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var digests := []
var scene: Node
var game: Node

func _initialize() -> void:
	run.call_deferred()

func sample(label: String, minute: int, n: int, advance: bool) -> void:
	var stream := HashingContext.new()
	stream.start(HashingContext.HASH_SHA256)
	game.minutes = minute
	for i: int in n:
		if not advance:
			game.minutes = minute
		scene.record(i,label)
		scene._process(1.0/60)
		for id: String in scene.npc_states:
			var s: Dictionary = scene.npc_states[id]
			stream.update(var_to_bytes([id,s.get("area"),s.get("pos"),s.get("route"),s.get("routine_key"),
				s.get("moving"),s.get("facing"),s.get("activity")]))
	var result := stream.finish().hex_encode()
	digests.append({"view":label,"steps":n,"sha256":result})
	print(label," · ",result.left(12))

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("O levantamento exige um perfil isolado.")
		quit(2)
		return
	scene = load("res://docs/evidence/e8_festivais/desempenho/sonda.gd").new()
	scene.save_directory = "user://e8_rotas"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	for site: String in SITES:
		scene.set_region(site,SITES[site],false)
		scene.hero = scene.world.nearest_walkable(SITES[site])
		for minute: int in [600,1260]:
			scene.elapsed = 12.0
			sample("%s-%d" % [site,minute],minute,720,false)
			await process_frame
	var rows: Array = scene.observations()
	var file := FileAccess.open(output.path_join("rotas.json"),FileAccess.WRITE)
	if file == null:
		push_error("Falha ao gravar levantamento.")
		quit(1)
		return
	file.store_string(JSON.stringify({"traces":digests,"samples":rows},"",true,true))
	file.close()
	print("Rotas · ",rows.size())
	var result := await Shutdown.shutdown(self,scene)
	quit(0 if result.released and not rows.is_empty() else 1)

