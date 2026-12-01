extends SceneTree
## Inventory the current custom variants against the footprint vocabulary in V2.
const Geometry = preload("res://scripts/tile_resource_geometry.gd")
const Generator = preload("res://scripts/generation/dungeon_generator_v2.gd")
const ROOT := "res://assets/art/tile_resources_v1/"
const DEFINITIONS := [
	"pilot_stone01/variant_pending01.json",
	"large_family01/stone_2x1/take01/variant_pending01.json",
	"large_family01/stone_1x2/take02/variant_pending02.json",
	"large_family01/stone_2x2/take02/variant_pending02.json",
	"private_east_contact_pilot01/small/variant_pending01.json",
	"private_east_contact_pilot01/large/variant_pending01.json",
	"small_family02/iron/take01/variant_pending01.json",
	"small_family02/crystal/take02/variant_pending02.json",
]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].begins_with("--evidence-root=res://test-results/"):
		quit(2)
		return
	var output := args[0].trim_prefix("--evidence-root=")
	if ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(output) != OK:
		quit(2)
		return
	var definitions: Array[Dictionary] = []
	var pngs: Dictionary = {}
	var sources: Dictionary = {}
	for filename: String in DEFINITIONS:
		var path := ROOT + filename
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not data is Dictionary:
			push_error("Could not load " + path)
			quit(1)
			return
		definitions.append(data)
		pngs[data.path] = FileAccess.get_file_as_bytes(data.path)
		var key := Geometry.variant_key(data.kind, Vector2i(int(data.tile_size[0]), int(data.tile_size[1])))
		sources[key] = {"definition": path, "definition_sha256": FileAccess.get_sha256(path),
			"image": data.path, "image_sha256": FileAccess.get_sha256(data.path)}
	var compiled := Geometry.compile_variants(definitions, pngs)
	var gate := Geometry.publication_gate(compiled.variants, Generator.CAPABILITY_ORDER)
	var report := {"schema": "lv_rectangular_art_inventory01",
		"scope": "Candidate mineral inventory against the V2 vocabulary. The project does not select this catalog.",
		"compiled": compiled.valid, "compiler_errors": compiled.errors,
		"capability_vocabulary": Generator.CAPABILITY_ORDER,
		"sources": sources, "publication_valid": gate.valid, "publication_errors": gate.errors}
	var file := FileAccess.open(output + "/report01.json", FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify(report, "  ") + "\n")
	file.close()
	quit(0 if compiled.valid else 1)
