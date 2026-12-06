extends "res://scripts/vertical_slice_sound.gd"
## Start with the captured valley sounds, preserving all routing and mix
## rules of the ordinary scene. Keep the procedural versions as the source
## of the next rebuild. Loading starts with the campaign, outside the title.

const Bank := preload("res://scripts/audio/vale_bank.gd")
const BANK := "res://assets/audio/vale/sons_do_vale.res"
var _clips: Dictionary[String,AudioStreamWAV] = {}


func start() -> void:
	if not is_instance_valid(_music):
		var source := load(BANK) as Bank
		if source:
			_clips = source.unpack()
	super.start()


func _compose_music() -> AudioStreamWAV:
	return _clips["melody"] if _clips.has("melody") else super._compose_music()


func _compose_effect(kind: String) -> AudioStreamWAV:
	return _clips[kind] if _clips.has(kind) else super._compose_effect(kind)


func _cue(kind: String) -> AudioStreamWAV:
	return _clips[kind] if _clips.has(kind) else super._cue(kind)


func _texture(kind: String) -> AudioStreamWAV:
	var key := "room_"+kind
	return _clips[key] if _clips.has(key) else super._texture(kind)


func _echo_effect(count: int) -> AudioStreamWAV:
	var key := "echo_pulse_%d" % count
	return _clips[key] if _clips.has(key) else super._echo_effect(count)

