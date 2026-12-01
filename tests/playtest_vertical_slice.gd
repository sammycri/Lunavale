extends SceneTree
## Opens the regular campaign with the E2 world and a dedicated save slot.

const SAVE_DIR := "user://playtests/e2_vertical_slice"
const INCURSION_SAVE_DIR := "user://playtests/e2_incursion"
const REVIEW_SAVE_DIR := "user://playtests/e2_slice_review"
const EXPANSION_SAVE_DIR := "user://playtests/e3_world"
const E5_PLAYTEST_DIR := "user://playtests/e5"
const E5_PROFILES := ["campanha-a", "campanha-b", "campanha-c", "vida-livre"]
const CELIA_REVIEW_SAVE_DIR := "user://playtests/e3_celia_review"
const BENTO_REVIEW_SAVE_DIR := "user://playtests/e3_bento_review"
const CELIA_SOURCE_STUDIES := ["--celia-turn-lock", "--celia-walk-family", "--celia-rear-family",
	"--celia-idle-family", "--celia-se-ground", "--celia-east-ground", "--celia-east-support", "--celia-se", "--celia-east"]

func _initialize() -> void:
	_start.call_deferred()

func _start() -> void:
	_open_preview()

func _stock_fixture_tools(slots: int, seeds: int = 0) -> void:
	# Focused cycle tests start after acquisition. The story test earns each tool.
	var game := root.get_node("Game")
	game.set_flag("e2_tool_mask",slots)
	if seeds > 0:
		game.inventory["seed"] = seeds

func _open_preview() -> void:
	var args := OS.get_cmdline_user_args()
	var directory := SAVE_DIR
	var expansion := "--e3-preview" in args
	var celia_review := expansion and "--celia-family-review" in args
	var bento_review := expansion and "--bento-review" in args
	var profile := ""
	var session_args := Array(args).filter(func(arg: String) -> bool: return arg.begins_with("--e5-playtest"))
	if not session_args.is_empty():
		profile = session_args[0].trim_prefix("--e5-playtest=")
		if session_args.size() != 1 or not expansion or profile not in E5_PROFILES or args.size() != 2:
			push_error("Use um único perfil de playtest E5 com a campanha da expansão.")
			quit(1)
			return
		directory = E5_PLAYTEST_DIR.path_join(profile)
	elif bento_review:
		directory = BENTO_REVIEW_SAVE_DIR
	elif celia_review:
		directory = CELIA_REVIEW_SAVE_DIR
	elif expansion:
		directory = EXPANSION_SAVE_DIR
	elif "--e2-review-playtest" in args:
		directory = REVIEW_SAVE_DIR
	elif "--e2-incursion-playtest" in args:
		directory = INCURSION_SAVE_DIR
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("Não foi possível criar o progresso separado da prévia.")
		quit(1)
		return

	var game: Node = root.get_node("Game")
	game.save_override = directory + "/state.json"
	root.title = "Lunavale · expansão do mundo" if expansion else "Lunavale · fatia vertical da E2"
	var campaign_path := "res://scripts/vertical_slice_main.gd"
	if celia_review:
		root.title = "Lunavale · revisão de Célia"
	elif bento_review:
		root.title = "Lunavale · revisão de Bento"
	if expansion:
		if "--celia-activities" in args:
			campaign_path = "res://tests/celia_activity_preview.gd"
		elif celia_review:
			campaign_path = "res://scripts/e3_celia_campaign.gd"
		elif not Array(args).any(func(argument: String) -> bool: return argument in CELIA_SOURCE_STUDIES):
			campaign_path = "res://scripts/e3_resident_campaign.gd"
	if not profile.is_empty():
		root.title = "Lunavale · playtest E5 · " + profile
	var campaign: Node = load(campaign_path).new()
	campaign.expanded_exteriors = expansion
	campaign.name = "Lunavale"
	root.add_child(campaign)
