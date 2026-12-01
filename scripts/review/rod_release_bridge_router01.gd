extends RefCounted
## Optional private source overlay. Unchanged directions retain the same readers.

const Bridge = preload("res://scripts/review/rod_pre_release_bridge01.gd")
const REGISTRY := "res://assets/art/action_v6/rod_directional01/release_bridge01/registry01.json"
const SHA := "24af8a23b05e7308b0b0ddd259c0ee7be9f9ec1a15712e3fb3343cb405c222f8"
const VIEWS := ["left", "down", "down_right", "down_left"]

var valid := false
var error := "unconfigured"
var _base: RefCounted
var _bridges: Dictionary = {}

func configure(base: RefCounted) -> bool:
	if valid:
		return false
	if base == null or not base.valid or FileAccess.get_sha256(REGISTRY) != SHA:
		return _fail("bridge_registry_pin")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_private_release_bridges01" or not raw.get("views") is Dictionary or raw.views.size() != VIEWS.size():
		return _fail("bridge_registry_schema")
	_base = base
	for view: String in VIEWS:
		var row: Variant = raw.views.get(view)
		if not row is Dictionary or not row.get("path") is String or not row.get("sha256") is String:
			return _fail("bridge_registry_scope:" + view)
		var source := Bridge.new()
		if not source.configure(base.cast_for(view), base.exit_for(view), view, row.path, row.sha256):
			return _fail(view + ":" + source.error)
		_bridges[view] = source
	valid = true
	error = ""
	return true

func _fail(reason: String) -> bool:
	error = reason
	valid = false
	_bridges.clear()
	_base = null
	return false

func cast_for(view: String) -> RefCounted:
	if not valid:
		return null
	if _bridges.has(view):
		return _bridges[view]
	return _base.cast_for(view)

func exit_for(view: String) -> RefCounted:
	if not valid:
		return null
	if _bridges.has(view):
		return _bridges[view]
	return _base.exit_for(view)

