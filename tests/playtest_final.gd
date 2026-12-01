extends SceneTree
## Opens the distribution scene with an isolated profile for each final session.

const SAVE_ROOT := "user://playtests/e7"
const PROFILES := ["campanha-a", "campanha-b", "campanha-c", "vida-livre", "descoberta", "fatia"]
const CAMPAIGN_SCENE := "res://scenes/release.tscn"

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	_open_session(OS.get_cmdline_user_args())

func _open_session(args: PackedStringArray) -> Node:
	if args.size() != 1 or args[0] not in PROFILES:
		push_error("Escolha um perfil de playtest da E7.")
		quit(2)
		return null
	var profile := args[0]
	var scene := load(CAMPAIGN_SCENE) as PackedScene
	if scene == null:
		push_error("Não foi possível abrir a campanha da E7.")
		quit(1)
		return null
	var campaign := scene.instantiate()
	campaign.save_directory = SAVE_ROOT.path_join(profile)
	root.title = "Lunavale · revisão final · " + profile
	root.add_child(campaign)
	return campaign
