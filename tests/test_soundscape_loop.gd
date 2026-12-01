extends SceneTree

func _initialize() -> void:
	var soundscape := preload("res://scripts/soundscape.gd").new()
	var original := PackedByteArray()
	var cycle := [24000, 18000, 12000, 6000]
	original.resize(cycle.size() * 2)
	for index in range(cycle.size()):
		original.encode_s16(index * 2, cycle[index])

	var loop := soundscape._wav(original, true)
	var effect := soundscape._wav(original, false)
	soundscape.free()

	# Match rates so the mixer crosses exact PCM sample boundaries.
	loop.mix_rate = int(AudioServer.get_mix_rate())
	var playback := loop.instantiate_playback()
	playback.start()
	# The resampler starts with two frames of history.
	var frames := playback.mix_audio(1.0, cycle.size() * 5 + 2).slice(2)
	var expected: Array[int] = []
	var observed: Array[int] = []
	for index in range(cycle.size() * 5):
		expected.append(cycle[index % cycle.size()])
	for frame in frames:
		observed.append(roundi(frame.x * 32767.0))

	if loop.loop_end != cycle.size() or observed != expected:
		push_error("Loop changed its sample pattern. Expected %s, got %s." % [str(expected), str(observed)])
		quit(1)
		return
	if effect.loop_mode != AudioStreamWAV.LOOP_DISABLED or effect.data != original or original.size() != cycle.size() * 2:
		push_error("WAV loop protection changed the non-looping effect or its input.")
		quit(1)
		return

	print("Soundscape WAV loop repeated five times and preserved one-shot PCM.")
	quit()

