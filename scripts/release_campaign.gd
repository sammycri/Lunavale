extends "res://scripts/landscape/rooms/campaign.gd"
## Opens the complete campaign directly in distribution builds.

const MobilePresentation := preload("res://scripts/interface/mobile_presentation.gd")
const CAMPAIGN_DIR := "user://campaign"
const WebSymbols := preload("res://scripts/e6_web_symbols.gd")
const CampaignSound := preload("res://scripts/audio/campaign_sound.gd")

var save_directory := CAMPAIGN_DIR

func _ready() -> void:
	var directory_error := DirAccess.make_dir_recursive_absolute(save_directory)
	if directory_error != OK:
		push_error("Não foi possível preparar o progresso de Lunavale: " + error_string(directory_error))
		get_tree().quit(1)
		return
	Game.save_override = save_directory.path_join("state.json")
	expanded_exteriors = true
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		var presentation := MobilePresentation.new()
		presentation.handle_android_back = OS.get_name() == "Android"
		add_child(presentation)
	if OS.has_feature("web"):
		WebSymbols.install()
	super._ready()

func supports_window_preferences() -> bool:
	return true


func uses_crafted_interface()->bool:
	return true

func create_soundscape() -> Node:
	return CampaignSound.new()

func show_title() -> void:
	if music is CampaignSound:
		music.leave_world()
	super.show_title()

func _process(delta: float) -> void:
	super._process(delta)
	if not music is CampaignSound:
		return
	if not started or ui.screen_id == "intro_film":
		music.leave_world()
		return
	music.sync_world_audio(delta, world, hero, Game.minutes, Game.weather_kind(), Game.day,
		_fair_sound_screen(), bool(preferences.values.reduced_effects))

