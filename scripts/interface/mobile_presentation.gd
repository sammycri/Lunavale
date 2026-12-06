extends Node
## Keeps small mobile surfaces at native resolution when the UI fits.
## System Back travels through the same input chain as pause/cancel.

const MINIMUM := Vector2i(640, 360)

var handle_android_back := false
var _base := Vector2i.ZERO
var _surface := Vector2i.ZERO
var _applied := Vector2i.ZERO
var _window: Window
var _cancel_queued := false
var _previous_quit := true


static func logical_size(surface: Vector2i, base: Vector2i) -> Vector2i:
	if base.x <= 0 or base.y <= 0 or surface.x <= 0 or surface.y <= 0:
		return base
	if surface.x >= base.x and surface.y >= base.y:
		return base
	# With stretch aspect "expand" the minimum still fills unusually wide
	# or tall surfaces without distorting the drawing.
	var minimum := Vector2i(mini(MINIMUM.x, base.x), mini(MINIMUM.y, base.y))
	if surface.x < minimum.x or surface.y < minimum.y:
		return minimum
	return surface


func _enter_tree() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_window = get_window()
	_base = _window.content_scale_size
	if handle_android_back:
		_previous_quit = get_tree().quit_on_go_back
		get_tree().quit_on_go_back = false
	_sync_size()


func _exit_tree() -> void:
	if handle_android_back:
		get_tree().quit_on_go_back = _previous_quit
	if _window.content_scale_size == _applied and _applied != _base:
		_window.content_scale_size = _base
	_window = null
	_surface = Vector2i.ZERO


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and handle_android_back and not _cancel_queued:
		_cancel_queued = true
		_send_cancel.call_deferred()


func _process(_delta: float) -> void:
	# Viewport.size_changed may stay silent if only the physical size
	# changes. WM_SIZE_CHANGED belongs exclusively to Window. Compare
	# the cached pair without allocating or laying out unchanged frames.
	if _surface != _window.size:
		_sync_size()


func _sync_size() -> void:
	_surface = _window.size
	if _window.content_scale_mode != Window.CONTENT_SCALE_MODE_VIEWPORT:
		return
	_applied = logical_size(_surface, _base)
	if _window.content_scale_size != _applied:
		_window.content_scale_size = _applied


func _send_cancel() -> void:
	_cancel_queued = false
	if not is_inside_tree():
		return
	# A logical action cannot be captured as a replacement physical key.
	# The film and other active controls get first refusal. Unhandled input
	# then follows the campaign's modal/fishing/pause rules.
	var event := InputEventAction.new()
	event.action = &"pause"
	event.pressed = true
	get_viewport().push_input(event, true)
