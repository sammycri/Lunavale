extends RefCounted

const ENTRYPOINTS := ["res://scenes/main.tscn", "res://scenes/release.tscn",
	"res://scripts/game_state.gd", "res://assets/icon.svg"]
# Font licenses are runtime companions and travel with their own font.
const FONT_LICENSES := {
	"res://assets/fonts/atelier/AtkinsonNext.ttf": "res://assets/fonts/atelier/atkinsonhyperlegiblenext-OFL.txt",
	"res://assets/fonts/atelier/Fraunces.ttf": "res://assets/fonts/atelier/fraunces-OFL.txt",
}
const TEXT_RESOURCES := ["gd", "json", "tscn", "tres"]
const FOLDER_RESOURCES := ["png", "svg", "webp", "ogg", "wav", "json"]
const RESIDENT_SHEETS := ["poses.png", "apoios.png", "stride.json", "dialogue.png",
	"dialogue.json", "bento.json", "celia.json", "work.png", "work.json"]
const VALIDATION_PREFIXES := ["res://assets/art/", "res://assets/art/action_v6/",
	"res://assets/art/tile_resources_v1/"]

static func collect() -> Dictionary:
	var references := RegEx.create_from_string('"(res://(?:assets|scripts|scenes)/[^"\\r\\n]*)"')
	var relative := RegEx.create_from_string('"([\\w./-]+\\.(?:png|json|svg|webp|ogg|wav))"')
	var linked := RegEx.create_from_string("(?:\\bpreload\\s*\\(\\s*|\\bextends\\s+)[\"']((?:res://)?[\\w./ -]+\\.[\\w]+)[\"']")
	# GDScript can refer to a named script without loading its file path.
	# Use the engine's class catalog so only classes actually named by
	# reachable scripts add their dynamic asset references to the package.
	var globals:Dictionary[String,String]={}
	for item:Dictionary in ProjectSettings.get_global_class_list():
		var file:=str(item.get("path",""))
		if file.begins_with("res://scripts/") and file.ends_with(".gd"):
			globals[str(item.class)]=file
	var symbols:RegEx
	if not globals.is_empty():
		# Ignore comments, multiline strings and ordinary string literals.
		# Class names are GDScript identifiers, so the alternation is literal.
		var strings:="(?s:\"\"\"(?:\\\\.|.)*?\"\"\"|'''(?:\\\\.|.)*?'''|\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*'|#[^\\r\\n]*)"
		symbols=RegEx.create_from_string(strings+"(*SKIP)(*F)|\\b("+"|".join(globals.keys())+")\\b")
	var pending: Array = ENTRYPOINTS.duplicate()
	var seen := {}
	var assets := {}
	while not pending.is_empty():
		var path: String = pending.pop_back()
		if seen.has(path):
			continue
		seen[path] = true
		if not FileAccess.file_exists(path):
			_expand_reference(path, pending)
			continue
		if path.begins_with("res://assets/") and not path.ends_with(".npz"):
			# The source partitions of tool poses are referenced for auditing
			# in their artwork metadata. Godot draws their compiled frames.
			assets[path] = true
			if FONT_LICENSES.has(path):pending.append(FONT_LICENSES[path])
		if path.get_extension() not in TEXT_RESOURCES:
			continue
		var source := FileAccess.get_file_as_string(path)
		for found: RegExMatch in references.search_all(source):
			pending.append(found.get_string(1))
		if path.ends_with(".gd"):
			if symbols:
				for name:RegExMatch in symbols.search_all(source):
					var script:String=globals[name.get_string(1)]
					if not seen.has(script):pending.append(script)
			# A literal preload or quoted base is relative to its containing
			# script. Follow those edges so tracked dynamic art in a nested
			# script makes it into the reduced distribution.
			for found: RegExMatch in linked.search_all(source):
				var ref := found.get_string(1)
				var local := (ref if ref.begins_with("res://") else path.get_base_dir().path_join(ref)).simplify_path()
				if (local.begins_with("res://scripts/") or local.begins_with("res://assets/") or local.begins_with("res://scenes/")) and FileAccess.file_exists(local):
					pending.append(local)
		if path.ends_with(".json"):
			for found: RegExMatch in relative.search_all(source):
				var local := path.get_base_dir().path_join(found.get_string(1)).simplify_path()
				if local.begins_with("res://assets/") and FileAccess.file_exists(local):
					pending.append(local)
	return assets

static func _expand_reference(path: String, pending: Array) -> void:
	if path in VALIDATION_PREFIXES or not path.begins_with("res://assets/"):
		return
	if path == "res://assets/art/%s/":
		const ROOT := "res://assets/art"
		for folder: String in DirAccess.get_directories_at(ROOT):
			if folder.begins_with("e3_"):
				_append_portrait(ROOT.path_join(folder), pending)
		for folder: String in DirAccess.get_directories_at(ROOT.path_join("e3_resident_dialogue")):
			_append_portrait(ROOT.path_join("e3_resident_dialogue").path_join(folder), pending)
		return
	if path.contains("%s"):
		var prefix := path.get_slice("%", 0)
		var folder := prefix.trim_suffix("/") if prefix.ends_with("/") else prefix.get_base_dir()
		_append_pattern(folder, path.replace("%s", "*"), pending)
		return
	if not path.ends_with("/"):
		return
	# The compiled archive contains the exact optional stride sheet and records.
	# Keep the editable pair in the project. The shared base has no archive.
	var archive := path.path_join("stride.res")
	var packed := path.begins_with("res://assets/art/e3_") and FileAccess.file_exists(archive)
	if packed:
		pending.append(archive)
	for filename: String in DirAccess.get_files_at(path):
		if path.begins_with("res://assets/art/e3_"):
			if packed and filename in ["poses.png", "stride.json"]:
				continue
			if filename in RESIDENT_SHEETS:
				pending.append(path.path_join(filename))
		elif filename.get_extension() in FOLDER_RESOURCES:
			pending.append(path.path_join(filename))

static func _append_portrait(folder: String, pending: Array) -> void:
	for filename: String in ["dialogue.png", "dialogue.json"]:
		var path := folder.path_join(filename)
		if FileAccess.file_exists(path):
			pending.append(path)

static func _append_pattern(folder: String, pattern: String, pending: Array) -> void:
	for filename: String in DirAccess.get_files_at(folder):
		var path := folder.path_join(filename)
		if path.match(pattern):
			pending.append(path)
	for child: String in DirAccess.get_directories_at(folder):
		if not child.begins_with("."):
			_append_pattern(folder.path_join(child), pattern, pending)
