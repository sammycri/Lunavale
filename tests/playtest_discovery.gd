extends SceneTree
## Human discovery session: title and unmodified campaign, no route, flag,
## equipment or position fixtures. This persistent playtest slot is separate
## from the user's campaign and from automated ephemeral test slots.
func _initialize() -> void: _start.call_deferred()

func _start() -> void:
	var game: Node=root.get_node("Game")
	var directory := "user://playtests/e1_discovery_20261020"
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:
		push_error("Não foi possível criar o slot separado do playtest.")
		quit(1)
		return
	game.save_override=directory+"/state.json"
	root.title="Lunavale · teste de descoberta · progresso separado"
	root.add_child(load("res://scenes/main.tscn").instantiate())
