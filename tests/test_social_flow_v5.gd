extends SceneTree
## UI/controller integration; fixtures isolate social branches from campaign progression.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
var game: Node
var main: Node
var directory: String
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _settle() -> void:
	for frame: int in range(5): await process_frame

func _click(prefix: String) -> void:
	for button: Node in main.ui.panel.find_children("*","Button",true,false):
		if button.text.begins_with(prefix) and not button.disabled:
			button.pressed.emit()
			return
	_check(false,"Active action missing: "+prefix)

func _named(id: String) -> Node: return main.ui.panel.find_child(id,true,false)

func _run() -> void:
	game=root.get_node("Game")
	directory="user://social_flow_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.music.set_volume(0)
	var celia: Dictionary=main._person("celia")
	var profile: Dictionary=main.Social.profile("celia")
	var loved: String=profile.loved[0]
	game.day=int(profile.birthday_season)*14+int(profile.birthday_day)
	# A seeded date fixture also owns its fresh exploration descriptors.
	game.dungeon_state=game.Explorations.empty(game.world_seed,game.day)
	game.inventory[loved]=3
	game.inventory.old_chip=1
	game.inventory.pet_token=1
	main.show_journal()
	_click("Moradores e aniversários")
	await _settle()
	_check(main.ui.screen_id=="social_directory","Journal opens functional resident directory")
	_check(_named("Person_clovis")==null,"Dormant Clovis is not prematurely exposed in the social directory")
	_check(_named("Person_celia")!=null and game.relations.is_empty(),"Reading profiles grants no remote friendship")
	var resident_button: Control=_named("Person_celia")
	_check(resident_button.get_parent().get_parent().get_global_rect().encloses(resident_button.get_global_rect()),"Selected first resident remains fully visible after deferred layout")
	_named("Person_bento").pressed.emit()
	_click("Calendário")
	await _settle()
	_check(main.ui.screen_id=="social_calendar","Directory opens calendar")
	main.ui.cancel_modal()
	_check(main.ui.screen_id=="social_directory" and main.social_view.selected=="bento","Returning from calendar preserves the currently selected resident")
	for season: int in range(4):
		main.show_social_calendar(season)
		await _settle()
		for day: int in range(1,15):
			var button: Control=_named("CalendarDay_%d"%day)
			_check(button!=null and main.ui.panel.get_global_rect().encloses(button.get_global_rect()),"All 14 dates fit the modal at the production viewport")
	main.show_npc(celia)
	var before: int=game.relations.celia
	_click("Escolher um presente")
	await _settle()
	_check(main.ui.screen_id=="social_gift","Conversation opens gift picker")
	_check(_named("Gift_old_chip")==null and _named("Gift_pet_token")==null,"Protected story items are excluded from gifts")
	_named("Gift_"+loved).pressed.emit()
	await _settle()
	var gift_button: Control=_named("Gift_"+loved)
	_check(gift_button.get_parent().get_parent().get_global_rect().encloses(gift_button.get_global_rect()),"Selected gift stays visible and focused after scrolling")
	_check(game.count(loved)==3 and game.relations.celia==before,"Selecting a gift does not consume it")
	_check(_named("ConfirmGift")!=null and not _named("ConfirmGift").disabled,"Owned present can be confirmed")
	_named("ConfirmGift").pressed.emit()
	await _settle()
	_check(main.ui.screen_id=="social_reaction" and game.count(loved)==2,"Confirmation delivers exactly one item and opens personal reaction")
	_check(game.relations.celia==mini(100,before+36),"Favorite birthday gift grants the authoritative doubled affinity")
	_check(game.gifted_today.has("celia") and game.load_game(),"Gift and daily limit were saved together")
	_click("Continuar a conversa")
	await _settle()
	var daily_button: Button=null
	for button: Node in main.ui.panel.find_children("*","Button",true,false):
		if button.text=="Presente de hoje já entregue": daily_button=button
	_check(daily_button!=null and daily_button.disabled,"Second present is visibly unavailable")
	var event: Dictionary=game.available_social_event("celia")
	_check(not event.is_empty(),"Friendship conversation becomes available after care")
	if not event.is_empty():
		main.show_social_scene(celia,event)
		await _settle()
		_check(main.ui.root.get_viewport().gui_get_focus_owner()!=null,"Dialogue is navigable with keyboard/controller")
		main.ui.cancel_modal()
		_check(not game.social_events.has(event.id),"Leaving unfinished dialogue does not complete it")
		main.show_social_scene(celia,event)
		for page: int in range(event.lines.size()):
			_click("Continuar")
			await _settle()
		var friendship: int=game.relations.celia
		_click(str(event.choices[1].label))
		await _settle()
		_check(main.ui.screen_id=="social_scene_response" and game.social_events.get(event.id,-1)==1,"Chosen branch is recorded before response")
		_check(game.load_game() and game.social_events.get(event.id,-1)==1,"Chosen memory survives a save/reload")
		main.show_people("celia")
		await _settle()
		_named("Replay_"+str(event.id)).pressed.emit()
		for page: int in range(event.lines.size()):
			_click("Continuar")
			await _settle()
		_check(game.relations.celia==friendship and game.social_events.size()==1,"Replaying memory grants no duplicate rewards or scene completion")
		_click("Voltar às lembranças")
		_check(main.ui.screen_id=="social_directory","Memory replay returns to the selected profile")
	game.sleep_day()
	main.show_npc(celia)
	_click("Escolher um presente")
	await _settle()
	_named("Gift_"+loved).pressed.emit()
	_check(not _named("ConfirmGift").disabled,"Sleeping refreshes the daily gift allowance")
	game.clovis=true
	game.flags.boss8=true
	main.show_people("clovis")
	await _settle()
	_check(_named("Person_clovis")!=null,"Repaired Clovis joins social directory")
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	_check(shutdown_result.released,"Scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override=""
	for file: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+file)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d social UI/controller checks; %d failures; isolated saves."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
