extends SceneTree
## External test script run against --main-pack in a directory without the
## source project. Reads only the exported residents and exercises their poses.
const HEADINGS := ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, why: String) -> bool:
	checks += 1
	if not ok:
		failures.append(why)
		push_error(why)
	return ok

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\", "/").simplify_path()
	var directory := OS.get_environment("LUNAVALE_E8_OUTPUT")
	if profile.is_empty() or directory.is_empty() or not OS.get_user_data_dir().replace("\\", "/").begins_with(profile + "/"):
		quit(2)
		return
	var baseline := "--original" in OS.get_cmdline_user_args()
	var strides: GDScript = load("res://scripts/e3_resident_stride.gd")
	var original: Dictionary = strides.OPTIONAL_ART
	var gaits: RefCounted = strides.new()
	check(original.size() == 19, "Missing residents in manifest")
	gaits.load_art()
	check(gaits.texture_for("iara") != null, "Shared sheet missing")
	var results := {}
	for id: String in original:
		var source: String = original[id]
		check(ResourceLoader.exists(source + "stride.res") != baseline, "Archive availability " + id)
		check(ResourceLoader.exists(source + "poses.png") == baseline, "Source PNG " + id)
		check(FileAccess.file_exists(source + "stride.json") == baseline, "Source JSON " + id)
		if not check(gaits._load_pack(source), "Pack failed to load " + id):
			continue
		var atlas: Image = gaits.footing[id]._atlas
		var stream := HashingContext.new()
		stream.start(HashingContext.HASH_SHA256)
		stream.update(atlas.get_data())
		for heading: String in HEADINGS:
			var idle: Dictionary = gaits.idle_pose(id, heading)
			check(not idle.is_empty(), id + " missing idle " + heading)
			stream.update(var_to_bytes(idle))
			var state := {"moving": true, "pos": Vector2(600, 420), "distance": 0.0}
			for tick: int in 24:
				state.pos += Vector2(.7, .5)
				state.distance += 1
				gaits.update_resident(id, state, heading, 1.0/60)
				stream.update(var_to_bytes(gaits.pose(id)))
			check(not gaits.pose(id).is_empty(), id + " missing gait " + heading)
		results[id] = stream.finish().hex_encode()
		gaits.clear()
		check(gaits.texture_for(id) == null, id + " kept alive")
	var log_file := FileAccess.open(directory.path_join("pacote.json"), FileAccess.WRITE)
	log_file.store_string(JSON.stringify({"original":baseline,"checks":checks,"residents":results,"failures":failures}, "  "))
	log_file.close()
	print("Inventário em distribuição · ", checks, " verificações · ", failures.size(), " falhas.")
	quit(0 if failures.is_empty() else 1)
