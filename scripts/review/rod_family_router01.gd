extends RefCounted
## Private registry for eight authored rod projections and their exit paths.

const East = preload("res://scripts/review/rod_east_exit_source03.gd")
const South = preload("res://scripts/review/rod_south_exit_source01.gd")
const Directional = preload("res://scripts/review/rod_directional_source01.gd")
const REGISTRY := "res://assets/art/action_v6/rod_directional01/family_preview01.json"
const REGISTRY_SHA := "8b20e93e8c264c64562e9867958fa16ff8afa2f51f105dcf745626ccada21d19"
const VIEWS := ["right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"]

var valid := false
var error := "unconfigured"
var _casts: Dictionary = {}
var _exits: Dictionary = {}

func configure() -> bool:
	if valid:
		return false
	if FileAccess.get_sha256(REGISTRY) != REGISTRY_SHA:
		return _fail("rod_registry_pin")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_private_family_registry01":
		return _fail("rod_registry_schema")
	if not raw.get("source_views") is Dictionary or raw.source_views.size() != Directional.DIRECTIONS.size():
		return _fail("rod_registry_views")
	var east := East.new()
	if not east.valid:
		return _fail("rod_right:" + east.error)
	var south := South.new()
	if not south.valid:
		return _fail("rod_down:" + south.error)
	_casts = {"right": east.cast, "down": south.cast}
	_exits = {"right": east, "down": south}
	for view: String in Directional.DIRECTIONS:
		var row: Variant = raw.source_views.get(view)
		if not row is Dictionary or not row.get("path") is String or not row.get("sha256") is String:
			return _fail("rod_registry_view:" + view)
		var source := Directional.new()
		if not source.configure(row.path, row.sha256, view):
			return _fail("rod_" + view + ":" + source.error)
		_casts[view] = source
		_exits[view] = source
	valid = true
	error = ""
	return true

func _fail(reason: String) -> bool:
	error = reason
	valid = false
	_casts.clear()
	_exits.clear()
	return false

func cast_for(view: String) -> RefCounted:
	return _casts.get(view) as RefCounted if valid else null

func exit_for(view: String) -> RefCounted:
	return _exits.get(view) as RefCounted if valid else null

