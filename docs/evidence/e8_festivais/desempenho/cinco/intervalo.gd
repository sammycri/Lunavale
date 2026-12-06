extends RefCounted
## Optional measurements in a disposable project. One object per monitored
## scope tracks inclusive wall time, including nested function calls.
static var enabled := false
static var totals := {}
var key := ""
var t0 := 0


func _init(name_: String) -> void:
	if enabled:
		key = name_
		t0 = Time.get_ticks_usec()


func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE or key.is_empty():
		return
	var duration := Time.get_ticks_usec() - t0
	if duration > 100:
		totals[key] = totals.get(key, 0) + duration


static func begin() -> void:
	totals = {}
	enabled = true


static func finish() -> Dictionary:
	enabled = false
	return totals


static func asset(path: String) -> Resource:
	if not enabled:
		return load(path)
	var begin_us := Time.get_ticks_usec()
	var result := load(path)
	var duration := Time.get_ticks_usec() - begin_us
	if duration > 100:
		totals[path] = totals.get(path, 0) + duration
	return result
