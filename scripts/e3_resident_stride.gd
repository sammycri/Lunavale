extends RefCounted
## Keeps an authored gait's phase and planted foot through a route change.

const Routines := preload("res://scripts/vertical_slice_routines.gd")
const Footing := preload("res://scripts/resident_footing.gd")
const Archive := preload("res://scripts/resident_stride_archive.gd")
const PREPARE_DISTANCE := 28.0
const MAX_DECODED_DIRECTIONS := 2
const ART := "res://assets/art/e3_resident_stride/"
const OPTIONAL_ART := {
	"amelia": "res://assets/art/e3_amelia/",
	"baltazar": "res://assets/art/e3_baltazar/",
	"caio": "res://assets/art/e3_caio/",
	"davi": "res://assets/art/e3_davi/",
	"dora": "res://assets/art/e3_dora/",
	"ema": "res://assets/art/e3_ema/",
	"flora": "res://assets/art/e3_flora/",
	"gaspar": "res://assets/art/e3_gaspar/",
	"ines": "res://assets/art/e3_ines/",
	"joana": "res://assets/art/e3_joana/",
	"lia": "res://assets/art/e3_lia/",
	"mara": "res://assets/art/e3_mara/",
	"nara": "res://assets/art/e3_nara/",
	"nilo": "res://assets/art/e3_nilo/",
	"otavio": "res://assets/art/e3_otavio/",
	"rui": "res://assets/art/e3_rui/",
	"sol": "res://assets/art/e3_sol/",
	"sora": "res://assets/art/e3_sora/",
	"teo": "res://assets/art/e3_teo/",
}
const STOP_TIMES := [0.042, 0.083, 0.125]
const DISPLAY_HEIGHT := 52.0
const PIVOT := Vector2(32, 60)

var _textures: Dictionary = {}
var _archives: Dictionary = {}
var _incoming: Archive
var _missing: Dictionary = {}
var native_height := 56.0
var stride := 0
var start_phase := 0
var actors: Dictionary = {}
var active: Dictionary = {}
var footing: Dictionary = {}
var _display_heights: Dictionary = {}

func load_art() -> void:
	_load_pack(ART)

func _load_pack(folder: String) -> bool:
	var id: Variant = OPTIONAL_ART.find_key(folder)
	if id != null:
		var archive := _take_archive(id)
		if archive and archive.prepare_texture():
			var info := archive.info.duplicate()
			info["actors"] = {id: {}}
			if _install(info, archive.image, archive.texture):
				_archives[id] = archive
				return true
	# Keep the shared original folder and authoring copies without an archive usable.
	return _load_original(folder)

func _load_original(folder: String) -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder + "stride.json"))
	var atlas_texture := load(folder + "poses.png") as Texture2D
	var atlas := atlas_texture.get_image() if atlas_texture != null else null
	if not data is Dictionary or not data.has("actors") or atlas == null or atlas.is_empty():
		push_error("As caminhadas revisadas não puderam ser carregadas de " + folder)
		return false
	return _install(data, atlas, atlas_texture)

func _install(data: Dictionary, atlas: Image, atlas_texture: Texture2D) -> bool:
	if stride > 0 and (stride != int(data.stride_pixels) or start_phase != int(data.start_phase) \
			or native_height != float(data.native_height)):
		push_error("O atlas usa outro registro de passada.")
		return false
	var plan := {"atlas_size": data.atlas_size, "outline": [0, 0, 0, 255],
		"use_source_sole_palette": true, "protect_ground_contact": true}
	for id: String in data.actors:
		var controller := Footing.new()
		if not controller.configure(plan, atlas):
			push_error("O atlas das caminhadas revisadas está incompleto.")
			return false
		footing[id] = controller
		_textures[id] = atlas_texture
	actors.merge(data.actors, true)
	_display_heights.merge(data.get("display_heights", {}), true)
	native_height = float(data.native_height)
	stride = int(data.stride_pixels)
	start_phase = int(data.start_phase)
	return true

func clear() -> void:
	active.clear()
	_update_optional_art({}, "")

func texture_for(id: String) -> Texture2D:
	return _textures.get(id)

func update(states: Dictionary, region: String, delta: float, heading_for: Callable) -> void:
	_update_optional_art(states, region)
	for id: String in actors:
		var state: Dictionary = states.get(id, {})
		if state.get("area", "") != region:
			active.erase(id)
			continue
		update_resident(id, state, heading_for.call(state.facing), delta)

func _read_archive(id: String) -> Archive:
	var path := str(OPTIONAL_ART[id]) + Archive.FILE_NAME
	if not ResourceLoader.exists(path):
		return null
	var pack := load(path) as Archive
	return pack if pack and pack.matches_actor(id) else null

func _take_archive(id: String) -> Archive:
	if _incoming and _incoming.info.actor == id:
		var pack := _incoming
		_incoming = null
		return pack
	return _read_archive(id)

func _about_to_arrive(state: Dictionary, region: String) -> bool:
	# The crossing data can survive a schedule change. Require the actual
	# route to lead to this exit, not just its previous destination.
	if not state.get("moving", false):
		return false
	var portal: Dictionary = state.get("crossing", {})
	if portal.get("target", "") != region:
		return false
	var route: PackedVector2Array = state.route
	if route.is_empty() or route.size() > 2:
		return false
	var last := route[route.size() - 1]
	if last.distance_squared_to(state.pos) > PREPARE_DISTANCE * PREPARE_DISTANCE:
		return false
	if portal.has("trigger"):
		return (portal.trigger as Rect2).has_point(last)
	return last.is_equal_approx(portal.get("contact", Vector2.INF))

func _prepare_arrival(candidate: String, busy: bool) -> void:
	if _incoming and _incoming.info.actor != candidate:
		_incoming = null
	if candidate.is_empty() or busy:
		return
	# One resident on the far side of a nearby entrance, one preparation
	# stage each frame. Changing routes/regions drops this reference.
	if _incoming == null:
		_incoming = _read_archive(candidate)
	elif _incoming.image == null:
		_incoming.prepare_image()
	elif _incoming.texture == null:
		_incoming.prepare_texture()

func _update_optional_art(states: Dictionary, region: String) -> void:
	var incoming := ""
	var busy := false
	for id: String in OPTIONAL_ART:
		var state: Dictionary = states.get(id, {})
		if not state.is_empty() and state.area == region:
			if not actors.has(id) and not _missing.has(id):
				busy = true
				if not _load_pack(OPTIONAL_ART[id]):
					_missing[id] = true
		elif actors.has(id):
			active.erase(id)
			actors.erase(id)
			footing.erase(id)
			_textures.erase(id)
			_display_heights.erase(id)
			_archives.erase(id)
		elif not state.is_empty() and (incoming.is_empty() or (_incoming and _incoming.info.actor == id)) \
				and _about_to_arrive(state, region):
			incoming = id
	_prepare_arrival(incoming, busy)

func _clip(id: String, direction: String) -> Dictionary:
	var views: Dictionary = actors[id]
	if views.has(direction):
		return views[direction]
	var archive: Archive = _archives.get(id)
	if not archive:
		return {}
	var result := archive.read(direction)
	if result.is_empty():
		return {}
	if views.size() >= MAX_DECODED_DIRECTIONS:
		views.erase(views.keys().front())
	views[direction] = result
	return result

func update_resident(id: String, state: Dictionary, heading: String, delta: float) -> void:
	var track: Dictionary = active.get(id, {})
	if not state.moving:
		_stop(id, state, track, delta)
		return
	var clip := _clip(id, heading)
	if clip.is_empty():
		active.erase(id)
		return
	var scale := _display_scale(id)
	var distance := float(state.distance) / scale
	var first_step := float(state.distance) <= Routines.PACE * delta + 0.001
	var half := float(stride) / 2.0
	var phase_shift := float(clip.lead) * half
	if first_step and int(track.get("stop", -1)) >= 0:
		track.phase_offset = track.cycle_distance
		track.start_heading = ""
	elif first_step and track.is_empty():
		footing[id].reset()
		track.phase_offset = float(start_phase) - phase_shift
		track.start_heading = heading
	elif track.is_empty():
		footing[id].reset()
	elif track.get("start_heading") != heading:
		track.start_heading = ""

	var cycle_distance := distance + float(track.get("phase_offset", 0.0))
	var frame := posmod(floori(cycle_distance + phase_shift), stride)
	var start := floori(distance)
	if start >= clip.start.size() or track.get("start_heading") != heading:
		start = -1
	var cell := Archive.pose(clip.walk, frame) if start < 0 else Archive.pose(clip.start, start)
	var stance := floori(cycle_distance / half)
	var natural := project_contact(id, state.pos, cell)
	# Keep the last drawn pixel on a turn. The natural contact is quantized
	# at both the position and the sole, so it can drift within the stance.
	var previous_contact: Vector2 = track.get("contact", Vector2.INF) if not track.get("released", false) else Vector2.INF
	var solution: Dictionary = footing[id].solve_contact(heading, stance, natural, cell.layer, scale, previous_contact)
	track.merge({"heading": heading, "position": state.pos, "cycle_distance": cycle_distance,
		"frame": frame, "start": start, "stop": -1, "elapsed": 0.0, "stance": stance,
		"released": solution.released, "pose": cell}, true)
	track.erase("stop_shift")
	_render_support(id, track, solution.shift)
	active[id] = track

func _stop(id: String, state: Dictionary, track: Dictionary, delta: float) -> void:
	if track.is_empty() or Vector2(track.position).distance_squared_to(state.pos) > 0.01:
		active.erase(id)
		return
	track.elapsed += delta
	if track.elapsed >= STOP_TIMES.back():
		active.erase(id)
		return
	var stop := 0 if track.elapsed < STOP_TIMES[0] else (1 if track.elapsed < STOP_TIMES[1] else 2)
	if stop == track.stop:
		return
	var clip: Dictionary = actors[id][track.heading]
	var frames: Array = clip.stop[track.frame] if track.start < 0 else clip.start_stop[track.start]
	var shift: Vector2i = track.get("stop_shift", track.shift)
	track.stop_shift = shift
	track.stop = stop
	track.pose = Archive.pose(frames, stop)
	_render_support(id, track, shift if stop < 2 else Vector2i((Vector2(shift) * 0.28).round()))

func _render_support(id: String, track: Dictionary, shift: Vector2i) -> void:
	var cell: Dictionary = track.pose
	var visual := {}
	if shift != Vector2i.ZERO:
		if track.get("visual_layer", {}) == cell.layer and track.get("shift") == shift:
			visual = track.visual
		else:
			visual = footing[id].compose_layer(track.heading, cell.layer, shift)
		if int(visual.visible_pixels) == 0:
			# Let the body hide the boot without forgetting where it was planted.
			track.released = true
			shift = Vector2i.ZERO
			visual = {}
	track.shift = shift
	track.visual_layer = cell.layer
	track.visual = visual
	track.contact = project_contact(id, track.position, cell, shift)

func project_contact(id: String, at: Vector2, cell: Dictionary, shift: Vector2i = Vector2i.ZERO) -> Vector2:
	var scale := _display_scale(id)
	var margin := Vector2(Footing.MARGIN)
	var contact := Vector2(cell.contact[0], cell.contact[1])
	return (at - (PIVOT + margin) * scale).round() + ((contact + margin + Vector2(shift)) * scale).round()

func _display_scale(id: String) -> float:
	return float(_display_heights.get(id, DISPLAY_HEIGHT)) / native_height

func idle_pose(id: String, heading: String) -> Dictionary:
	var archive: Archive = _archives.get(id)
	if archive:
		return archive.idle(heading)
	var views: Dictionary = actors.get(id, {})
	return views.get(heading, {}).get("idle", {})

func pose(id: String) -> Dictionary:
	return active.get(id, {}).get("pose", {})
