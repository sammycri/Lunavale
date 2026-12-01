extends "res://scripts/review/rod_release_bridge_router01.gd"
## Retains the four accepted overlays and adds the three rear views.

const Rear = preload("res://scripts/review/rod_rear_pre_release_bridge01.gd")
const REAR_REGISTRY := "res://assets/art/action_v6/rod_directional01/release_bridge01/registry_rear01.json"
const REAR_SHA := "225698213a2c4694a9b22afebd0efcad836d22f3395e91d106429bdb87c8c7c5"
const REAR_VIEWS := ["up", "up_right", "up_left"]

func configure(base: RefCounted) -> bool:
	if not super.configure(base):
		return false
	if FileAccess.get_sha256(REAR_REGISTRY) != REAR_SHA:
		return _fail("rear_bridge_registry_pin")
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(REAR_REGISTRY))
	if not raw is Dictionary or raw.get("schema") != "lv_rod_private_rear_release_bridges01" or not raw.get("views") is Dictionary or raw.views.size() != REAR_VIEWS.size():
		return _fail("rear_bridge_registry_schema")
	for view: String in REAR_VIEWS:
		var row: Variant = raw.views.get(view)
		if not row is Dictionary or not row.get("path") is String or not row.get("sha256") is String:
			return _fail("rear_bridge_registry_scope:" + view)
		var source := Rear.new()
		if not source.configure(base.cast_for(view), base.exit_for(view), view, row.path, row.sha256):
			return _fail(view + ":" + source.error)
		_bridges[view] = source
	return true

