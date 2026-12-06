extends SceneTree
## The same fixture runs on all supported exports (docs/evidence/e8_festivais/
## carregamento_audio). Running here compares production PCM with its source.
const Score = preload("res://scripts/audio/prepared_vale.gd")

func _initialize()->void:
	var data = load(Score.BANK)
	if not data or data.unpack().size() != 36:
		push_error("O banco não está completo. A síntese de emergência esconderia o problema.")
		quit(1)
		return
	root.add_child.call_deferred(preload("res://tests/fixtures/audio_bank.gd").new())
