extends SceneTree
## Build the optional resident stride archives from their authored PNG/JSON.
## Invoke after importing the sources. --check validates without writing.
const Archive := preload("res://scripts/resident_stride_archive.gd")
var directions := 0
var records := 0
var raw_bytes := 0
var packed_bytes := 0


func _initialize() -> void:
	_run.call_deferred()


func _convert(clip: Dictionary, writing: bool) -> void:
	var groups: Array = [clip.walk, clip.start]
	groups.append_array(clip.stop)
	groups.append_array(clip.start_stop)
	for cells: Array in groups:
		for i in cells.size():
			if writing:
				cells[i] = var_to_bytes(cells[i])
			else:
				Archive.pose(cells, i)
				records += 1


func _write(file: String, info: Dictionary, clips: Dictionary, pixels: PackedByteArray) -> bool:
	var pack := Archive.new()
	pack.info = info
	pack.pixels = pixels.compress(FileAccess.COMPRESSION_ZSTD)
	for key: String in Archive.HEADINGS:
		var clip: Dictionary = clips[key].duplicate(true)
		var idle: Dictionary = clip.idle
		clip.erase("idle")
		_convert(clip, true)
		var bytes := var_to_bytes(clip)
		pack.directions[key] = {
			"idle": idle, "size": bytes.size(),
			"records": bytes.compress(FileAccess.COMPRESSION_ZSTD),
		}
	return pack.matches_actor(info.actor) and ResourceSaver.save(pack, file) == OK


func _verify(file: String, info: Dictionary, clips: Dictionary, pixels: PackedByteArray) -> bool:
	var actual := ResourceLoader.load(file, "", ResourceLoader.CACHE_MODE_IGNORE) as Archive
	if not actual or not actual.matches_actor(info.actor) or actual.info != info:
		return false
	if not actual.prepare_image() or actual.image.get_data() != pixels:
		return false
	for key: String in Archive.HEADINGS:
		var decoded := actual.read(key)
		if decoded.is_empty():
			return false
		_convert(decoded, false)
		if decoded != clips[key] or actual.idle(key) != clips[key].idle:
			return false
		directions += 1
	raw_bytes += pixels.size()
	packed_bytes += FileAccess.open(file, FileAccess.READ).get_length()
	return true


func _build(id: String, folder: String, check: bool) -> bool:
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder + "stride.json"))
	var original := load(folder + "poses.png") as Texture2D
	if not original or not info.get("actors", {}).has(id):
		return false
	var source := original.get_image()
	source.convert(Image.FORMAT_RGBA8)
	var clips: Dictionary = info.actors[id]
	info.erase("actors")
	info["actor"] = id
	info["source_json"] = FileAccess.get_sha256(folder + "stride.json")
	info["source_png"] = FileAccess.get_sha256(folder + "poses.png")
	if info.get("atlas_sha256", "") != info.source_png or clips.size() != Archive.HEADINGS.size() \
			or not clips.has_all(Archive.HEADINGS):
		return false
	var file := folder + Archive.FILE_NAME
	var pixels := source.get_data()
	if not check and not _write(file, info, clips, pixels):
		return false
	return _verify(file, info, clips, pixels)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var check := args == PackedStringArray(["--check"])
	if not args.is_empty() and not check:
		push_error("Use --check para conferir sem gravar, ou execute sem argumentos para gerar.")
		quit(2)
		return
	var paths: Dictionary = load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	for id: String in paths:
		if not _build(id, paths[id], check):
			push_error("Passadas divergentes em " + id + ". Confira a importação do PNG e o JSON.")
			quit(1)
			return
	print("OK · ", paths.size(), " moradores, ", directions, " direções, ", records, " poses, ",
		raw_bytes, " bytes RGBA, ", packed_bytes, " bytes de recursos")
	quit()
