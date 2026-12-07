extends SceneTree
## Use as an external script with the exported PCK, with a clean user profile.
const Tracks := [
	"fazenda_do_recomeco", "praca_de_lunavale", "mina_da_aurora", "margens_serenas",
	"entre_folhas", "pedra_clara", "sob_a_aurora", "luzes_acesas", "sob_o_mesmo_teto",
]
const Environments := [
	"depth_aurora","depth_cistern","depth_copper","depth_roots","farm","grove","hearth",
	"house","lake","marsh","rain_ground","rain_roof","ridge","square","stone_room",
	"water_chamber","water_reeds","water_shore","water_well","wind_trees","wind_window",
	"wood","workroom",
]
const Wildlife := ["duck_1","duck_2","hare_1","hare_2","squirrel_1","squirrel_2"]
var failures: Array[String] = []
var count := 0

func _initialize() -> void:
	run.call_deferred()

func validate(path: String, looping: bool) -> void:
	count += 1
	var stream := load(path) as AudioStream
	if not stream or stream.get_length() <= 0.0:
		failures.append(path)
	elif looping and stream is AudioStreamOggVorbis and not stream.loop:
		failures.append("Repetition disabled: " + path)
	elif not looping and stream is AudioStreamOggVorbis and stream.loop:
		failures.append("One-shot repeats: " + path)

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E10_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/"):
		quit(2)
		return
	for track_name: String in Tracks:
		validate("res://assets/audio/campaign/" + track_name + ".ogg",true)
	for area: String in Environments:
		validate("res://assets/audio/valley_rooms/" + area + ".ogg",true)
	for animal: String in Wildlife:
		validate("res://assets/audio/valley_rooms/" + animal + ".ogg",false)
	var catalogue: GDScript = load("res://scripts/audio/gameplay_cues.gd")
	for key: String in catalogue.TAKES:
		for path: String in catalogue.cue(key):
			validate(path,false)
	for id: String in ["dois_enderecos","avesso_da_folha","vento_de_traves","a_pedra_rachada","a_ultima_concha"]:
		validate("res://assets/audio/festivals/" + id + ".ogg",true)
	await open_campaign()
	for issue: String in failures:
		push_error(issue)
	print("Áudio do pacote · %d recursos · %d falhas" % [count,failures.size()])
	quit(int(not failures.is_empty()))

func open_campaign() -> void:
	var scene: Node = load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	var game := root.get_node("Game")
	game.new_game()
	scene.set_up_new_progress()
	scene.started = true
	scene.ui.close()
	scene.start_audio()
	scene.set_region("farm",Vector2.ZERO,false)
	scene._process(0.016)
	await create_timer(0.15).timeout
	var sound: Node = scene.music
	var stream: AudioStream = sound._music.stream
	if not stream or not stream.resource_path.ends_with("/fazenda_do_recomeco.ogg") or not sound._music.playing:
		failures.append("Campaign fails to start the integrated farm score from the pack")
	if not sound._world_ambience._beds.keys.has("farm"):
		failures.append("Campaign fails to route the farm environment from the pack")
	scene.save_and_title()
	if scene.ui.screen_id != "title" or sound._music.stream != null:
		failures.append("Campaign fails to release the score on return to the pack's title")
	scene.queue_free()
	await create_timer(0.25).timeout
