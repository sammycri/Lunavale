extends Control
## Single entry point for a festival activity inside the campaign's modal.
## Never reads campaign state. Replacing the view invalidates previous signals.
signal finished(result: Dictionary)
signal cancelled()
signal cue_requested(name: String)

const PanelBase = preload("res://scripts/festivals/game_panel.gd")
const Post = preload("res://scripts/festivals/post_game.gd")
const PREFERRED := Vector2(704,448)
const GAMES := {
	"post": Post,
	"linen": preload("res://scripts/festivals/linen_game.gd"),
	"boats": preload("res://scripts/festivals/boats_game.gd"),
	"stones": preload("res://scripts/festivals/stones_game.gd"),
	"broth": preload("res://scripts/festivals/broth_game.gd"),
}
var activity: PanelBase
var _suspended := false
var _attempt := 0


func begin(id: String, day: int, previous: Dictionary = {}, options: Dictionary = {}) -> bool:
	_attempt += 1
	_retire()
	if not GAMES.has(id) or day<1:
		return false
	mouse_filter = MOUSE_FILTER_STOP
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	activity = GAMES[id].new()
	add_child(activity)
	activity.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	activity.setup(day,previous,options)
	activity.set_suspended(_suspended)
	activity.finished.connect(_deliver.bind(_attempt))
	activity.cancelled.connect(_leave.bind(_attempt))
	activity.cue_requested.connect(_cue.bind(_attempt))
	return true


func _retire() -> void:
	if is_instance_valid(activity):
		activity.ended = true
		activity.hide()
		activity.queue_free()
		activity = null


func _deliver(result: Dictionary, attempt: int) -> void:
	if attempt==_attempt and not is_queued_for_deletion():
		_attempt += 1
		finished.emit(result)


func _leave(attempt: int) -> void:
	if attempt==_attempt and not is_queued_for_deletion():
		_attempt += 1
		cancelled.emit()


func _cue(key: String, attempt: int) -> void:
	if attempt==_attempt and not is_queued_for_deletion():
		cue_requested.emit(key)


func _input(event: InputEvent) -> void:
	# A terminal signal can replace this panel during consume().
	var target := get_viewport()
	if consume(event) and is_instance_valid(target):
		target.set_input_as_handled()


func consume(event: InputEvent) -> bool:
	return is_instance_valid(activity) and activity.consume(event)


func request_back() -> void:
	if is_instance_valid(activity):
		activity.request_back()


func set_suspended(value: bool) -> void:
	_suspended = value
	if is_instance_valid(activity):
		activity.set_suspended(value)


func snapshot() -> Dictionary:
	return activity.snapshot() if is_instance_valid(activity) else {}


func needs_musical_space() -> bool:
	return is_instance_valid(activity) and activity.needs_musical_space()
