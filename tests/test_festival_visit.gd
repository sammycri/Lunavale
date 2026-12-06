extends SceneTree
## Exercise the campaign input path and each transaction. We seed the travel
## positions, then play the actual post game. No fabricated game results.
const FIXTURE := "res://tests/fixtures/festival_campaign.gd"
const PROMPT := Vector2(765,464)
const BOOTH := Vector2(272,528)
const TABLE := Vector2(128,511)
const SHELF := Vector2(306,247)
var app
var game
var checks := 0
var failures: Array[String]
var path: String
var directory: String


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var cls := load(FIXTURE) as Script
	if not cls or not cls.can_instantiate():
		quit(1)
		return
	game=root.get_node("Game")
	directory="user://festival-visit-%s-%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	app=cls.new()
	app.save_directory=directory
	root.add_child(app)
	path=game.save_override
	app.new_game()
	app.ui.close()
	app.ui.hud.show()
	# Dates and entrances are seeded. Actions after arrival use the ordinary
	# world target, viewport input, panel focus, game mechanics and save path.
	app.set_process(false)
	app.set_physics_process(false)
	if _invitation() and _market() and await _activity() and _revisit():
		_next_year()
	_cleanup()
	check(checks>=135,"All steps ran to completion")
	for msg in failures:
		push_error(msg)
	print("Festival visit · %d checks · %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)


func check(ok: bool, msg: String) -> bool:
	checks+=1
	if not ok:
		failures.append(msg)
	return ok


func _action(id: String, release: bool=true) -> void:
	var e:=InputEventAction.new()
	e.action=id
	e.pressed=true
	e.strength=1
	root.push_input(e,true)
	if release:
		e=e.duplicate()
		e.pressed=false
		e.strength=0
		root.push_input(e,true)


func _ok() -> void: _action("interact")
func _back() -> void: _action("pause")
func _right() -> void: _action("move_right")
func _view() -> Control: return app.ui.panel.get_child(0)
func _screen(id: String) -> bool:
	return check(app.ui.modal and app.ui.screen_id=="festival_"+id,"Expected screen %s, actual '%s' target %s" % [id,app.ui.screen_id,app.nearest.get("id","")])


func _go(region: String, at: Vector2) -> void:
	if app.world.region!=region:
		app.set_region(region,at,false)
	else:
		app.hero=at
	app.find_nearest()


func _days(count:int) -> void:
	var start: int=game.day
	for i in count: game.sleep_day()
	check(game.day==start+count,"Calendar advances")


func _invitation() -> bool:
	check(not app.ui.modal,"New story active")
	_go("farm",PROMPT)
	check(app.nearest.get("role")!="invite","Invitation still absent")
	var events: Array=app.social_calendar_festivals(0)
	check(events.any(func(row):return row.id=="post" and row.day==4),"Event announced on seasonal calendar")
	_days(2)
	_go("farm",PROMPT)
	check(app.nearest.get("role")=="invite","Tomorrow invitation by door")
	_ok()
	if not _screen("invite"):return false
	check(_view().snapshot().words.season.begins_with("Amanhã"),"Tomorrow invitation names day")
	var before: Dictionary=game.pack().duplicate(true)
	_back()
	check(before==game.pack(),"Reading invitation costs nothing")
	_go("town",TABLE)
	_ok()
	if not _screen("schedule"):return false
	check(_view().snapshot().words.kicker=="NO CALENDÁRIO","Mala identifies itself before the event")
	_back()
	_days(1)
	game.minutes=599
	_go("farm",PROMPT)
	_ok()
	if not _screen("invite"):return false
	check(_view().snapshot().words.season.begins_with("Hoje"),"Same-day invitation")
	_back()
	_go("town",TABLE)
	_ok()
	if not _screen("schedule"):return false
	check(_view().snapshot().words.kicker=="EM PREPARAÇÃO","Arrival one minute early")
	_back()
	return true


func _market() -> bool:
	game.minutes=600
	game.money=120
	_go("town",BOOTH)
	check(app.nearest.get("role")=="stall","Stall is reachable from roadside")
	check(not app.interact_at_pointer(Vector2(730,80)),"Pointer misses distant target")
	check(app.interact_at_pointer(BOOTH-Vector2(0,39)),"Using pointer on cart")
	if not _screen("market"):return false
	_ok()
	check(_view().snapshot().phase=="details" and game.money==120,"Inspect paper without payment")
	_back()
	check(_view().snapshot().phase=="market","Back to items")
	_ok()
	var old: int=_view().get_instance_id()
	var context: Dictionary=_view().data
	_ok()
	if not _screen("bought"):return false
	check(game.money==72 and game.festival_display("post").piece,"Purchase paper to keep")
	app._fair_answer({"action":"purchase","kind":"food"},old,context.session,context)
	check(game.money==72,"Obsolete callback ignored")
	_ok()
	if not _screen("market"):return false
	check(_view().snapshot().navigation==101,"Focus on remaining offer")
	_action("move_left")
	_ok()
	check(_view()._actions.size()==1 and not _view().data.reason.piece.is_empty(),"Owned piece inspectable")
	_back()
	_right()
	_ok()
	check(_view().snapshot().kind=="food","Choose food via right")
	check(str(_view().snapshot().words.tip).contains("saciedade"),"Food effect explained")
	game.save_override=path+".absent/save.json"
	_ok()
	game.save_override=path
	if not _screen("refused"):return false
	check(game.money==72 and game.count("post_food")==0,"Failed sale rolls back both sides")
	_ok()
	_ok()
	_ok()
	if not _screen("bought"):return false
	check(game.money==48 and game.count("post_food")==1 and game.festival_display("post").food_left==2,"One real snack delivered")
	_back()
	_ok()
	if not _screen("market"):return false
	_ok()
	game.minutes=960
	_ok()
	check(not app.ui.modal and game.count("post_food")==1 and game.money==48,"Stale attempt after closing")
	game.minutes=959
	return true


func _start() -> bool:
	_go("town",TABLE)
	_ok()
	if not _screen("game"):return false
	return check(_view().snapshot().phase=="welcome","Optional game landing")


func _step(panel: Control) -> void:
	for f in 75:
		if panel.snapshot().phase not in ["refused","sent","press"]:break
		panel.activity.advance_time(1.0/60.0)


func _choose(panel: Control, which: int) -> void:
	for i in 4:
		if panel.snapshot().navigation==which:break
		_right()
	check(panel.snapshot().navigation==which,"Navigation reaches object")
	_ok()
	_step(panel)


func _play(stamp: int, miss: bool=false) -> bool:
	var panel:=_view()
	_ok()
	for i in 6:
		if not check(panel.snapshot().phase=="sort","Sorting card %d" % i):return false
		var mark: Vector3i=panel.snapshot().card
		var destination: int=mark.x if mark.z else mark.y
		if i==0 and miss:
			_choose(panel,(destination+1)%3)
			check(panel.snapshot().index==0 and panel.snapshot().errors==1,"Wrong bag returns card")
		_choose(panel,destination)
	if not check(panel.snapshot().phase=="sign","Choose imprint after 6 sorted letters"):return false
	_choose(panel,stamp)
	if not check(panel.snapshot().phase=="review","Finished work preview"):return false
	_ok()
	return true


func _activity() -> bool:
	if not _start():return false
	var minutes: float=game.minutes
	app.set_process(true)
	app.set_physics_process(true)
	for i in 4:await process_frame
	app.set_process(false)
	app.set_physics_process(false)
	check(is_equal_approx(minutes,game.minutes) and app.hero==TABLE,"World time and hero held still")
	_ok()
	_back()
	check(_view().snapshot().confirming_leave,"Confirm before discarding round")
	_right()
	_ok()
	check(not app.ui.modal and not game.festival_display("post").has_keepsake,"Cancelled no award")
	if not _start():return false
	game.save_override=path+".absent/save.json"
	if not _play(0,true):return false
	game.save_override=path
	if not _screen("retry"):return false
	check(not game.festival_display("post").has_keepsake,"Failed result not published")
	_ok()
	if not _screen("receipt"):return false
	var state: Dictionary=game.festival_display("post")
	check(state.participated and state.work.stamp=="roof" and state.score==83,"First work + score kept")
	_right()
	_ok()
	if not _screen("game") or not _play(2):return false
	if not _screen("compare"):return false
	state=game.festival_display("post")
	check(state.work.stamp=="roof" and state.best_score==100,"Better result cannot replace own choice")
	_back()
	if not _screen("receipt"):return false
	check(game.festival_display("post").work.stamp=="roof","Declining exhibit keeps old mark")
	_right()
	_ok()
	if not _screen("game") or not _play(1):return false
	if not _screen("compare"):return false
	_right()
	_ok()
	if not _screen("receipt"):return false
	check(game.festival_display("post").work.stamp=="leaf","New work selected for shelf")
	check(game.festival_letters().is_empty(),"Playing never sends private letter")
	_ok()
	check(not app.ui.modal,"Return to free play")
	return true


func _revisit() -> bool:
	game.minutes=960
	_ok()
	if not _screen("schedule"):return false
	check(_view().snapshot().words.kicker=="POR HOJE, ENCERRADO","Exactly close")
	_back()
	_go("farm",PROMPT)
	check(app.nearest.get("role")!="invite","Door invitation removed after closing")
	_go("farm_house",SHELF)
	_ok()
	if not _screen("album"):return false
	check(_view().snapshot().work.stamp=="leaf","Actual selected work on physical shelf")
	_back()
	game.new_game()
	check(game.load_game(),"Reload saved campaign")
	check(game.day==4 and game.region=="town" and game.player_pos==TABLE,"Reload at festival stand")
	check(game.count("post_food")==1 and game.money==48 and game.festival_display("post").piece,"Both sales durable")
	check(game.festival_display("post").work.stamp=="leaf","Imprint durable")
	return true


func _next_year() -> void:
	_days(56)
	game.minutes=601
	if not _start():return
	check(_view().snapshot().previous_mark=="leaf","Last year's mark at the activity")
	if not _play(2) or not _screen("receipt"):return
	check(game.festival_display("post").work.returned and game.festival_history("post").size()==2,"New rules and two distinct editions")
	_ok()
	_go("farm_house",SHELF)
	_ok()
	if not _screen("album"):return
	check(_view().snapshot().edition==60 and _view().snapshot().work.stamp=="boat","Latest work at home")
	_back()


func _cleanup() -> void:
	app.ui.close()
	app.free()
	# As in the ledger test, only within this run's isolated directory.
	if directory.begins_with("user://festival-visit-") and directory.count("/")==2:
		for file in DirAccess.get_files_at(directory):
			DirAccess.remove_absolute(directory.path_join(file))
		DirAccess.remove_absolute(directory)
