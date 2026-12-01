extends SceneTree
## Mirrors the full-screen playback component; the movie writer advances at 24 fps.
const Film := preload("res://scripts/intro_film.gd")
func _initialize() -> void:
	start.call_deferred()

func start() -> void:
	if not Engine.get_write_movie_path().ends_with(".avi") or DisplayServer.get_name() != "X11":
		push_error("Use a gravação Godot em uma tela privada.")
		quit(2)
		return
	root.content_scale_size = Vector2i(960,540)
	root.size = Vector2i(960,540)
	var player := Film.new()
	player.presentation_only = true
	player.set_audio_levels(1.0,0.9)
	root.add_child(player)
	player.finished.connect(func(skipped: bool) -> void: quit(1 if skipped else 0))

