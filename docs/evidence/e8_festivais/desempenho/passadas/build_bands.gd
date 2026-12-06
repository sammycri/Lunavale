extends SceneTree
## Builds and verifies a page for each heading of each optional stride atlas.
const Pack := preload("res://scripts/gait_pages.gd")
const DEST := "res://runtime_stride_bands"

func _initialize() -> void:
	run.call_deferred()

func rectangles(root: Variant, out: Array[Array]) -> void:
	if root is Dictionary:
		for k: String in root:
			if k == "rect":
				out.append(root[k])
			else:
				rectangles(root[k], out)
	elif root is Array:
		for entry: Variant in root:
			rectangles(entry, out)

func group(clip: Dictionary, image: Image) -> Dictionary:
	var local := clip.duplicate(true)
	var rects: Array[Array] = []
	rectangles(local, rects)
	if rects.is_empty():
		return {}
	var lo := image.get_height()
	var hi := 0
	for cell: Array in rects:
		var first := int(cell[1])
		var last := first + int(cell[3])
		if first < 0 or last > image.get_height():
			return {}
		lo = mini(lo, first)
		hi = maxi(hi, last)
	for cell: Array in rects:
		cell[1] -= lo
	var page := image.get_region(Rect2i(0, lo, image.get_width(), hi - lo))
	var metadata := var_to_bytes(local)
	return {
		"clip": metadata.compress(FileAccess.COMPRESSION_ZSTD),
		"image": page.get_data().compress(FileAccess.COMPRESSION_ZSTD),
		"length": metadata.size(),
		"size": page.get_size(),
		"offset": lo
	}

func matches(output: Resource, key: String, clip: Dictionary, src: Image) -> bool:
	var stored: Dictionary = output.pages[key]
	var page: Dictionary = output.open(key)
	if page.is_empty():
		return false
	var rect := Rect2i(Vector2i(0,stored.offset), stored.size)
	if page.image.get_data() != src.get_region(rect).get_data():
		return false
	var rects: Array[Array] = []
	rectangles(page.clip, rects)
	for cell: Array in rects:
		cell[1] += stored.offset
	return page.clip == clip

func build(id: String, src: String, check_only: bool) -> bool:
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(src + "stride.json"))
	var texture := load(src + "poses.png") as Texture2D
	if texture == null or not info.get("actors", {}).has(id):
		return false
	var img := texture.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var clips: Dictionary = info.actors[id]
	info.erase("actors")
	info["actor"] = id
	info["source_json"] = FileAccess.get_sha256(src + "stride.json")
	info["source_png"] = FileAccess.get_sha256(src + "poses.png")
	var file := DEST.path_join(id + ".res")
	if not check_only:
		var pack := Pack.new()
		pack.info = info
		for key: String in clips:
			var page := group(clips[key], img)
			if page.is_empty():
				return false
			pack.pages[key] = page
		if ResourceSaver.save(pack, file) != OK:
			return false
	var decoded: Resource = load(file)
	if not decoded or decoded.info != info or decoded.pages.size() != clips.size():
		return false
	for key: String in clips:
		if not matches(decoded, key, clips[key], img):
			return false
	return true

func run() -> void:
	var dirs: Dictionary = load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	var check_only := "--check" in OS.get_cmdline_user_args()
	if not check_only:
		DirAccess.make_dir_recursive_absolute(DEST)
	for id: String in dirs:
		var src: String = dirs[id]
		if not build(id, src, check_only):
			push_error("Divergência ao ler as passadas de " + id)
			quit(1)
			return
		print(id, " ok")
	quit()

