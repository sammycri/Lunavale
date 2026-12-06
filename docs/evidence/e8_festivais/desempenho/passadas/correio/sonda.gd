extends "res://tests/fixtures/festival_campaign.gd"
## Measures the contributions to a slow campaign update in private trials.
var parts: Dictionary = {}

class TimedStride extends "res://scripts/e3_resident_stride.gd":
	var packs := {}
	var ms := 0.0

	func _load_pack(folder: String) -> bool:
		var start := Time.get_ticks_usec()
		var ok := super._load_pack(folder)
		packs[folder] = (Time.get_ticks_usec() - start) * .001
		return ok

	func update(states: Dictionary, region: String, delta: float, heading_for: Callable) -> void:
		packs = {}
		var start := Time.get_ticks_usec()
		super.update(states, region, delta, heading_for)
		ms = (Time.get_ticks_usec() - start) * .001

class TimedWork extends "res://scripts/e3_resident_work.gd":
	var ms := 0.0

	func update(delta: float, states: Dictionary, region: String, active: bool, awakened: bool, settling: Dictionary) -> void:
		var start := Time.get_ticks_usec()
		super.update(delta, states, region, active, awakened, settling)
		ms = (Time.get_ticks_usec() - start) * .001

var timed_stride := TimedStride.new()
var timed_work := TimedWork.new()

func _init() -> void:
	resident_stride = timed_stride
	resident_work = timed_work

func _process(delta: float) -> void:
	parts.clear()
	super._process(delta)
	parts["stride_ms"] = timed_stride.ms
	parts["work_ms"] = timed_work.ms
	parts["loads_ms"] = timed_stride.packs
	var track := music.get_node_or_null("FairMusic") as AudioStreamPlayer
	if track and track.stream:
		parts["music_path"] = track.stream.resource_path
		parts["music_playing"] = track.playing and not track.stream_paused
		parts["music_db"] = track.volume_db
		parts["audio_driver"] = AudioServer.get_driver_name()
	var arrival: Resource = resident_stride.get("_incoming")
	if arrival:
		parts["prepared"] = arrival.info.actor
		parts["ready"] = arrival.texture != null

func update_npcs(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super.update_npcs(delta)
	parts["routines_ms"] = (Time.get_ticks_usec() - t) * .001

func find_nearest() -> void:
	var t := Time.get_ticks_usec()
	super.find_nearest()
	parts["interactions_ms"] = (Time.get_ticks_usec() - t) * .001
