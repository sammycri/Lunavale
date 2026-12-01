extends "res://scripts/e3_celia_activity_view.gd"
## Retains the original gesture study for comparisons with the integrated resident.

const ArtSource := "res://docs/evidence/e3_bl025_celia_diagonal01/gestos01/"
const RestSource := "res://docs/evidence/e3_bl025_celia_diagonal01/repouso_familia01/"

func _load_activity_art() -> void:
	var sources: Array[String] = [ArtSource, RestSource]
	var pieces: Array[Dictionary] = []
	var textures: Array[ImageTexture] = []
	for directory: String in sources:
		var plan: Variant = JSON.parse_string(FileAccess.get_file_as_string(directory + "registro.json"))
		if not plan is Dictionary:
			return
		var sprite := Image.load_from_file(directory + str(plan.path))
		if sprite == null or sprite.is_empty():
			return
		pieces.append(plan)
		textures.append(ImageTexture.create_from_image(sprite))
	gestures = pieces[0].gestures
	resting = pieces[1].frames
	gesture_texture = textures[0]
	rest_texture = textures[1]
	for clip: Dictionary in gestures.values():
		var duration := 0.0
		for frame: Dictionary in clip.frames:
			duration += float(frame.seconds)
		clip["duration"] = duration
