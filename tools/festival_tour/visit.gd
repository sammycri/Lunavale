extends "res://scripts/release_campaign.gd"
## Scene for developer visits. No release path imports this script.

const TourGuide = preload("guide.gd")
const TourArchive = preload("archive.gd")
const TourMenu = preload("menu.gd")
const BASE_TITLE := "Lunavale · Passeio pelas festas"
var tour_id := "todos"
var preparing := false
var flash := ""


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--festival-tour="): tour_id=arg.trim_prefix("--festival-tour=")
	if not TourArchive.isolated() or (tour_id!="todos" and TourGuide.entry(tour_id).is_empty()):
		push_error("Abra uma festa disponível pelo lançador de passeios de Lunavale.")
		process_mode=Node.PROCESS_MODE_DISABLED
		get_tree().quit(2)
		return
	save_directory=TourArchive.BASE
	super._ready()


func preferences_path() -> String:
	return TourArchive.BASE.path_join("preferences.cfg")


func show_title() -> void:
	if preparing: return
	started=false
	super.show_title()
	get_window().title=BASE_TITLE
	var view:=TourMenu.new()
	_fair_mount(view,"festival_tour",TourMenu.PREFERRED)
	view.begin(tour_id,_fair_settings(),flash)
	flash=""
	view.finished.connect(_depart)
	view.cancelled.connect(func(): get_tree().quit())


func _depart(choice: Dictionary) -> void:
	if started or preparing: return
	preparing=true
	tour_id=choice.id
	var event:=TourGuide.entry(tour_id)
	var prior:int=choice.prior
	var resume:bool=choice.mode=="resume"
	var dir:=TourArchive.find_slot(tour_id,prior) if resume else TourArchive.create_slot(tour_id,prior)
	if not dir or event.is_empty():
		_failed("Falha ao abrir a pasta da visita.")
		return
	Game.save_override=dir.path_join("state.json")
	if not resume:
		if prior>0:
			if not Game.load_game():
				_failed("Falha ao recuperar a visita.")
				return
		else:
			Game.new_game()
			npc_states.clear()
			set_up_new_progress()
		var date:=TourGuide.upcoming(event,Game.day if prior>0 else 0)
		ui.open(event.name,"A caminho de %s…"%event.location,Callable())
		ui.screen_id="festival_departure"
		await get_tree().process_frame
		while Game.day<date:
			var before:=Game.day
			Game.sleep_day(false)
			if Game.day==before:
				_failed("Falha ao avançar o calendário.")
				return
			if Game.day%3==0: await get_tree().process_frame
		if tour_id=="light_night" and not has_tool_slot(5):
			if not _grant_starter_bundle("iara_rod",1 << 5).success:
				_failed("Falha ao guardar a vara.")
				return
		Game.minutes=event.opens
		npc_states.clear()
		set_region(event.region,event.game_pos+Vector2(0,23),false)
		Game.region=world.region
		Game.player_pos=hero
		if not Game.save_game() or not TourArchive.publish(tour_id,dir,date):
			_failed("Falha ao guardar a visita.")
			return
	preparing=false
	continue_game()
	if not started:
		_failed("Falha ao recuperar a visita.")
		return
	facing=Vector2.UP
	get_window().title=BASE_TITLE+" · "+str(event.name)
	ui.toast("Passeio · "+str(event.name))


func _input(event: InputEvent) -> void:
	if preparing: get_viewport().set_input_as_handled()
	else: super(event)


func _failed(reason: String) -> void:
	preparing=false
	flash=reason
	show_title()
