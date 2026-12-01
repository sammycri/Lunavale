extends "res://scripts/e3_celia_activity_view.gd"
## Célia's motion and gestures in the E3 world, driven by her real schedule.

const FamilySource := "res://assets/art/e3_celia_motion/"
const Footing := preload("res://scripts/resident_footing.gd")
const STOP_TIMES := [0.042, 0.083, 0.125]

var walking_views: Dictionary = {}
var reviewed_walk_frames := 0
var corrected_walk_frames := 0
var _walk: Dictionary = {}
var _start: Dictionary = {}
var _stop: Dictionary = {}
var _start_stop: Dictionary = {}
var _start_phase := 0
var _start_heading := ""
var _phase_offset := 0.0
var _walk_cell: Dictionary = {}
var _walk_visual: Dictionary = {}
var _footing := Footing.new()
var _last_heading := ""
var _last_index := -1
var _last_start_index := -1
var _last_position := Vector2.INF
var _last_region := ""
var _last_shift := Vector2i.ZERO
var _stop_elapsed := 0.0
var _stop_stage := -1

func _load_activity_art() -> void:
	var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(FamilySource + "celia.json"))
	if not plan is Dictionary or plan.walk.size() != 8 or plan.idle.size() != 8 \
			or plan.stop.size() != 8 or plan.start.size() != 8:
		push_error("O conjunto de Célia precisa das oito vistas de caminhada e repouso.")
		return
	var atlas := load(FamilySource + "poses.png") as Texture2D
	var supports := load(FamilySource + "apoios.png") as Texture2D
	if atlas == null or supports == null or not _footing.configure(plan.support, supports.get_image()):
		push_error("As folhas da revisão de Célia estão indisponíveis.")
		return
	_walk = plan.walk
	_start = plan.start
	_stop = plan.stop
	_start_stop = plan.start_stop
	_start_phase = int(plan.start_phase)
	resting = plan.idle
	gestures = plan.gestures
	rest_texture = atlas
	gesture_texture = rest_texture

func _process(delta: float) -> void:
	super._process(delta)
	_update_celia_walking_pose(delta)

func _update_celia_walking_pose(delta: float = 0.0) -> void:
	if _walk.is_empty():
		return
	var source: Dictionary = npc_states.get("celia", {})
	if not started or source.get("area", "") != world.region:
		_clear_walk_pose()
		return
	if ui.modal:
		return
	var heading := actor_direction(source.facing)
	if not source.moving:
		_footing.reset()
		_update_celia_stop(source, heading, delta)
		return
	var walked: float = float(source.distance)
	if (_last_index < 0 or _stop_stage >= 0) and walked < 1.0:
		_start_heading = heading
		_phase_offset = _start_phase / 30.0
	elif heading != _start_heading:
		_start_heading = ""
	var start_index := floori(walked)
	if _start_heading.is_empty() or start_index >= _start[heading].size():
		start_index = -1
	var phase: float = float(source.time) + _phase_offset
	var index := mini(29, floori(fposmod(phase, 1.0) * 30.0))
	var cell: Dictionary = _walk[heading][index] if start_index < 0 else _start[heading][start_index]
	var sole: Array = cell.sole
	var natural := (Vector2(source.pos) - Vector2(32, 60)).round() + Vector2(sole[0], sole[1])
	var solved := _footing.solve(heading, index, phase, natural, start_index)
	var shift: Vector2i = solved.shift
	_last_heading = heading
	_last_index = index
	_last_start_index = start_index
	_last_position = source.pos
	_last_region = world.region
	_last_shift = shift
	_stop_elapsed = 0.0
	_stop_stage = -1
	_walk_cell = cell
	_walk_visual = {} if shift == Vector2i.ZERO else _footing.compose(heading, index, shift, -1, start_index)
	walking_views[heading] = true
	reviewed_walk_frames += 1
	corrected_walk_frames += int(not _walk_visual.is_empty())

func _clear_walk_pose() -> void:
	_footing.reset()
	_walk_cell = {}
	_walk_visual = {}
	_last_index = -1
	_last_start_index = -1
	_start_heading = ""
	_phase_offset = 0.0
	_stop_stage = -1

func _update_celia_stop(source: Dictionary, heading: String, delta: float) -> void:
	# A turn to greet or work belongs to the new pose. Only gather the feet
	# when Célia is still at the point where her last step ended.
	if _last_index < 0 or _last_heading != heading or _last_region != world.region \
			or Vector2(source.pos).distance_squared_to(_last_position) > 0.01 \
			or not gesture_mode.is_empty():
		_clear_walk_pose()
		return
	_stop_elapsed += delta
	if _stop_elapsed >= STOP_TIMES.back():
		_clear_walk_pose()
		return
	_stop_stage = 0 if _stop_elapsed < STOP_TIMES[0] else (1 if _stop_elapsed < STOP_TIMES[1] else 2)
	# The last pose moves the old support 72% toward idle in the atlas.
	# Carry only the remaining 28% of the turn correction into its new position.
	var shift := _last_shift if _stop_stage < 2 else Vector2i((Vector2(_last_shift) * 0.28).round())
	_walk_cell = _stop[heading][_last_index][_stop_stage] if _last_start_index < 0 \
		else _start_stop[heading][_last_start_index][_stop_stage]
	_walk_visual = {} if shift == Vector2i.ZERO \
		else _footing.compose(heading, _last_index, shift, _stop_stage, _last_start_index)

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id == "celia" and not _walk_cell.is_empty() \
			and (state == "walk" or (state == "idle" and _stop_stage >= 0)):
		if _walk_visual.is_empty():
			_draw_registered(rest_texture, _walk_cell, at, height, tint)
		else:
			var scale := height / 48.0
			var anchor := Vector2(32, 60) + Vector2(Footing.MARGIN)
			var destination := Rect2((at - anchor * scale).round(), (Vector2(Footing.SIZE) * scale).round())
			draw_texture_rect(_walk_visual.texture, destination, false, tint)
		return
	super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)

