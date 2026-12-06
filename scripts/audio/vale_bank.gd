extends Resource
## Lossless storage for the 22,050 Hz mono valley sounds. One compressed
## payload allows repeated phrases to share bytes even across clip boundaries.
## Entry layout is (offset in bytes, size in bytes, loop begin, loop end).
@export_storage var payload: PackedByteArray
@export_storage var size: int
@export_storage var layout: Dictionary[String,Vector4i] = {}

func unpack() -> Dictionary[String,AudioStreamWAV]:
	var pcm := payload.decompress(size, FileAccess.COMPRESSION_ZSTD)
	if pcm.size() != size or layout.is_empty():
		push_error("Os sons do vale não puderam ser carregados.")
		return {}
	var clips: Dictionary[String,AudioStreamWAV]
	for key: String in layout:
		var r := layout[key]
		if r.x < 0 or r.y <= 0 or r.x + r.y > size:
			push_error("Faixa fora do arquivo de som do vale.")
			return {}
		var track := AudioStreamWAV.new()
		track.format = AudioStreamWAV.FORMAT_16_BITS
		track.mix_rate = 22050
		track.stereo = false
		track.data = pcm.slice(r.x, r.x + r.y)
		if r.w > 0:
			track.loop_mode = AudioStreamWAV.LOOP_FORWARD
			track.loop_begin = r.z
			track.loop_end = r.w
		clips[key] = track
	return clips

