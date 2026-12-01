class_name PlayerPreferences
extends RefCounted
## Presentation preferences are separate from progression and save versions.
const DEFAULTS := {"music":0.5,"sfx":0.7,"fullscreen":false,"touch_controls":"auto"}
var values: Dictionary = DEFAULTS.duplicate()

func load_from(path: String) -> void:
	values = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path)!=OK: return
	for key: String in ["music","sfx"]:
		var value: Variant = file.get_value("preferences",key,DEFAULTS[key])
		if typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)):
			values[key] = clampf(float(value),0.0,1.0)
	var full: Variant = file.get_value("preferences","fullscreen",false)
	if full is bool: values.fullscreen = full
	var touch: Variant=file.get_value("preferences","touch_controls","auto")
	if touch is String and touch in ["auto","on","off"]: values.touch_controls=touch

func set_value(key: String, value: Variant) -> bool:
	if key in ["music","sfx"]:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)): return false
		values[key] = clampf(float(value),0.0,1.0)
		return true
	if key=="fullscreen" and value is bool:
		values[key] = value
		return true
	if key=="touch_controls" and value is String and value in ["auto","on","off"]:
		values.touch_controls=value
		return true
	return false

func save_to(path: String) -> bool:
	var file := ConfigFile.new()
	for key: String in DEFAULTS: file.set_value("preferences",key,values[key])
	return file.save(path)==OK
