class_name PlayerPreferences
extends RefCounted
## Presentation preferences are separate from progression and save versions.
const Bindings := preload("res://scripts/control_bindings.gd")
const MIN_WINDOW_SIZE := Vector2i(640,360)
const DEFAULTS := {"music":0.5,"sfx":0.7,"fullscreen":false,"window_size":Vector2i.ZERO,"touch_controls":"auto",
	"large_story_text":false,"reduced_effects":false,"fishing_assistance":false}
var values: Dictionary = DEFAULTS.duplicate()
var controls: Dictionary = {}

func load_from(path: String) -> void:
	values = DEFAULTS.duplicate()
	controls = {}
	var file := ConfigFile.new()
	if file.load(path)!=OK: return
	for key: String in ["music","sfx"]:
		var value: Variant = file.get_value("preferences",key,DEFAULTS[key])
		if typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)):
			values[key] = clampf(float(value),0.0,1.0)
	var full: Variant = file.get_value("preferences","fullscreen",false)
	if full is bool: values.fullscreen = full
	set_value("window_size",file.get_value("preferences","window_size",Vector2i.ZERO))
	var touch: Variant=file.get_value("preferences","touch_controls","auto")
	if touch is String and touch in ["auto","on","off"]: values.touch_controls=touch
	for key: String in ["large_story_text", "reduced_effects", "fishing_assistance"]:
		set_value(key, file.get_value("preferences", key, false))
	controls = Bindings.sanitize(file.get_value("controls", "assignments", {}))

func set_value(key: String, value: Variant) -> bool:
	if key in ["music","sfx"]:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)): return false
		values[key] = clampf(float(value),0.0,1.0)
		return true
	if key in ["fullscreen", "large_story_text", "reduced_effects", "fishing_assistance"] and value is bool:
		values[key] = value
		return true
	if key=="window_size" and value is Vector2i:
		if value != Vector2i.ZERO and (value.x < MIN_WINDOW_SIZE.x or value.y < MIN_WINDOW_SIZE.y or value.x < value.y):
			return false
		values[key] = value
		return true
	if key=="touch_controls" and value is String and value in ["auto","on","off"]:
		values.touch_controls=value
		return true
	return false

func save_to(path: String) -> bool:
	var file := ConfigFile.new()
	for key: String in DEFAULTS: file.set_value("preferences",key,values[key])
	if not controls.is_empty():
		file.set_value("controls", "assignments", controls)
	var temporary := path + ".tmp"
	if file.save(temporary) != OK:
		return false
	return DirAccess.rename_absolute(temporary, path) == OK
