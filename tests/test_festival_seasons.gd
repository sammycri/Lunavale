extends SceneTree
## Multi-season persistence, sample boundary values and malformed data.
## The season visit tests validate the results produced by actual play.
## Here the receipts are fixtures so that invalid/extreme ones can be probed.
const Trial:=preload("res://tests/fixtures/festival_trial.gd")
const Catalog:=preload("res://scripts/festivals/catalog.gd")
const Records:=preload("res://scripts/festivals/records.gd")
const GameState:=preload("res://scripts/game_state.gd")
const Recipes:=preload("res://scripts/recipe_catalog.gd")
const Content:=preload("res://scripts/content.gd")
var game: GameState
var directory:= ""
var checks:=0
var bad:=0
var visited:=0
var sales:=0
var states:=0
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var reports:Array[Dictionary]


func expect(ok: bool, label: String) -> bool:
	checks+=1
	if not ok:
		bad+=1
		push_error(label)
	return ok


func _initialize() -> void:
	if not Trial.from_args():quit(1);return
	_run.call_deferred()


func _run() -> void:
	game=GameState.new()
	directory="user://festival-seasons-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:
		quit(1)
		return
	game.save_override=directory.path_join("state.json")
	game.new_game()
	game.money=700
	var calendar:Array[String]=Catalog.ids().duplicate()
	calendar.sort_custom(func(a:String,b:String):
		return Catalog.date_in_year(Catalog.get_event(a))<Catalog.date_in_year(Catalog.get_event(b)))
	for year: int in [1,2,3]:
		for id: String in calendar:
			var event:=Catalog.get_event(id)
			var date:=Catalog.YEAR_DAYS*(year-1)+Catalog.date_in_year(event)
			_probe(id,date,year)
			var ok:=_visit(id,date,year)
			expect(ok,"Journey complete %s %s" % [id,date])
			if not ok:break
	_check_history()
	expect(visited==Catalog.ids().size()*3,"All cases ran")
	game.free()
	for file in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file))
	DirAccess.remove_absolute(directory)
	if not output.is_empty():
		var file:=FileAccess.open(output.path_join("registro.json"),FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify({"visits":reports,"checks":checks,"failures":bad,"sales":sales},"  ")+"\n")
			file.close()
	print("Festival seasons · %d editions · %d sales · %d rejected results · %d checks · %d failures" % [visited,sales,states,checks,bad])
	quit(0 if bad==0 else 1)


static func _sample(id: String, year: int, rare:=true) -> Dictionary:
	var work: Dictionary
	var score:=100
	match id:
		"post":
			work={"stamp":"leaf" if rare else "roof","clean":6 if rare else 0,"returned":year>1}
			if not rare:score=0
		"linen":
			work={"motifs":[2 if year==1 else 3,0] if rare else [0,0],
					"cells":[8,0] if rare else [2,5]}
		"boats":
			work={"course":(year-1)%2,"gates":15 if rare else 3,"grounded":0 if rare else 17,
					"wake":[-100,35,21,87] if rare else [-100,25,42,100]}
			if not rare:score=50
		"stones":
			work={"notes":[2,3,1,0] if rare else [2,0,2,2],"echo":4 if rare else 3}
			if not rare:score=75
		"broth":
			work={"exact":3 if rare else 2,"vessel":2 if rare else 0,"level":4 if rare else 1,"topping":2 if rare else 0}
			if not rare:score=67
	return {"work":work,"score":score,"distinction":rare}


func _reject(id: String, day: int, result: Dictionary) -> void:
	states+=1
	expect(not Records.valid_result(id,day,result),"Rejected malformed %s result %s" % [id,str(result)])


func _reject_field(id: String, day:int, field:String, values:Array) -> void:
	for value in values:
		var entry:=_sample(id,Catalog.year(day))
		entry.work[field]=value
		_reject(id,day,entry)


func _probe(id:String, day:int, year:int) -> void:
	for better:bool in [false,true]:
		var data:=_sample(id,year,better)
		expect(Records.valid_result(id,day,data),"Good receipt")
		var encoded: Variant=JSON.parse_string(JSON.stringify(data))
		expect(Records.valid_result(id,day,encoded),"JSON receipt")
		expect(Records.normalized(encoded)==data,"Native values restored")
		_reject(id,day+1,data)
		var malformed:=data.duplicate(true)
		malformed.distinction=not better
		_reject(id,day,malformed)
		malformed=data.duplicate(true)
		malformed.score=(int(malformed.score)+1)%101
		_reject(id,day,malformed)
		_reject_field(id,day,"private_note",["never public"])
	match id:
		"post":
			_reject_field(id,day,"stamp",["unknown",99,null])
			_reject_field(id,day,"clean",[true,"6",6.01,7,-1])
			_reject_field(id,day,"returned",[0,not(year>1)])
		"linen":
			_reject_field(id,day,"motifs",[{},[null,1],[1.25,1],[4,0],[-1,1],[1,3,2],[]])
			if year==1:
				_reject_field(id,day,"motifs",[[3,0]])
			_reject_field(id,day,"cells",[[0,0],[-1,2],[false,2],[3,NAN],[8,9],null])
		"boats":
			_reject_field(id,day,"course",[year%2,null,"0"])
			_reject_field(id,day,"gates",[-1,16,2.5])
			_reject_field(id,day,"grounded",[-1,32,null,2.5])
			_reject_field(id,day,"wake",["","","xyz",[0,0,0],[-101,0,0,0],[0,0,0,101],[0,true,0,0]])
		"stones":
			_reject_field(id,day,"notes",[[1,2,3,1],[0,0,1,2],[1,2,4,0],[1,2,-1,0],[3,1,2,false],[0,2,1],""])
			_reject_field(id,day,"echo",[true,null,-1,5])
		"broth":
			_reject_field(id,day,"exact",[-1,4,[],true])
			_reject_field(id,day,"vessel",[-1,3,{},INF])
			_reject_field(id,day,"level",[0,5,"1",null])
			_reject_field(id,day,"topping",[-1,3,null,[2]])


func _visit(id:String, day:int, year:int) -> bool:
	var event:=Catalog.get_event(id)
	while game.day<day:
		var was:=game.day
		game.sleep_day()
		if game.day!=was+1:return false
	if game.day!=day:return false
	var prior:=game.festival_display(id)
	expect(not prior.participated and prior.food_left==3, "Fresh edition")
	expect(prior.had_previous==(year!=1) and prior.has_keepsake==(year!=1), "Previous years kept")
	if year>1:
		expect(prior.previous_day==day-Catalog.YEAR_DAYS,"Previous year")
		expect(prior.previous_work==_sample(id,year-1).work,"Visible prior work")
		expect(game.festival_echo_seen(id,prior.previous_day,Records.PUBLIC_ECHO[id]),"Read echo persisted")
	game.minutes=event.opens
	game.region="farm"
	var usual:=_sample(id,year,false)
	var rare:=_sample(id,year,true)
	var key:String=Records.PUBLIC_ECHO[id]
	expect(not game.festival_record(id,day,usual).success,"Wrong location denied")
	game.region=event.region
	game.minutes=event.opens-1
	expect(not game.festival_record(id,day,usual).success,"Too early denied")
	game.minutes=event.opens
	var before:=game.pack().duplicate(true)
	var real:=game.save_override
	game.save_override=real+".absent/state.json"
	var attempt:=game.festival_record(id,day,usual)
	game.save_override=real
	expect(not attempt.success and game.pack()==before,"Failed record leaves prior book intact")
	var first:=game.festival_record(id,day,usual)
	if not expect(first.success and first.first,"Sample first work"):return false
	var again:=game.festival_record(id,day,rare)
	expect(again.success and not again.first,"Improvement available")
	var current:=game.festival_display(id)
	expect(current.work==usual.work and current.best_distinction and current.best_score==100, "Do not silently replace")
	var place:=game.festival_record(id,day,rare,true)
	expect(place.success,"Explicitly exhibit")
	var hash:=FileAccess.get_sha256(real)
	expect(game.festival_record(id,day,rare,true).reason_code=="unchanged" and FileAccess.get_sha256(real)==hash, "Idempotent")
	expect(not game.festival_read_echo(id,day,key).success,"Echo unavailable same day")
	if id!="post":
		expect(not game.festival_write_letter(day,"coffee").success, "No private letter outside the post")
	var now:=game.festival_display(id)
	expect(now.work==rare.work and now.award_day==day and now.year==year,"Current encounter")
	if not _buy(event,day,year):return false
	game.minutes=event.closes
	expect(not game.festival_record(id,day,usual).success,"Closed")
	expect(not game.festival_buy(id,day,"food").success,"Stall closed")
	if not expect(game.load_game(),"Readable after save"):return false
	now=game.festival_display(id)
	expect(now.work==rare.work and now.best_score==100 and now.piece, "Piece and receipt restored")
	expect(now.piece_day==Catalog.date_in_year(event),"Only first purchase")
	var history:=game.festival_history(id)
	expect(history.size()==year, "Annual history grows")
	expect(not now.has("letter") and not history[0].has("echoes"),"Public display excludes private data")
	game.sleep_day()
	if not expect(game.festival_read_echo(id,day,key).success,"Next-day public echo"):return false
	expect(game.festival_read_echo(id,day,key).reason_code=="unchanged","Echo can be reread")
	reports.append({"id":id,"day":day,"work":now.work,"balance":game.money,"piece_day":now.piece_day,
			"echo":key,"best":now.best_score,"food_left":now.food_left})
	visited+=1
	return true


func _buy(event:Dictionary,day:int,year:int) -> bool:
	var id:String=event.id
	var cost:=Catalog.PIECE_PRICE
	var purse:=game.money
	if year==1:
		if not expect(game.festival_buy(id,day,"piece").success,"Bought piece"):return false
		sales+=1
		expect(game.money==purse-cost,"One charge")
	expect(not game.festival_buy(id,day,"piece").success,"Single permanent purchase")
	# Goods under design may be probed before every atlas is ready.
	var item:String=event.market.food
	if not Content.ITEMS.has(item):return true
	purse=game.money
	var prior:=game.count(item)
	var state:=game.festival_display(id)
	expect(state.food_left==3,"Stock resets at next edition")
	if not expect(game.festival_buy(id,day,"food",3).success,"Snack purchased"):return false
	sales+=1
	expect(not game.festival_buy(id,day,"food",3).success,"Stale receipt cannot charge")
	expect(game.count(item)==prior+1 and game.money==purse-Catalog.FOOD_PRICE,"Quantity and price")
	game.hp=9
	game.energy=10
	game.hunger=11
	var nutrition:=Recipes.food(item)
	expect(game.eat(item),"Snack edible")
	expect(game.hp==9+nutrition.health and game.energy==10+nutrition.energy and game.hunger==11+nutrition.hunger,"Effects real")
	expect(nutrition.health+nutrition.energy+nutrition.hunger==54,"Equal overall food strength")
	game.save_game()
	return true


func _check_history() -> void:
	if not expect(game.load_game(),"All seasons share one healthy save"):return
	for id:String in Catalog.ids():
		var history:=game.festival_history(id)
		if not expect(history.size()==3,"Three editions of "+id):continue
		for row:Dictionary in history:
			expect(row.work==_sample(id,row.year).work,"Year-specific work intact")
			expect(game.festival_echo_seen(id,row.day,Records.PUBLIC_ECHO[id]),"Matching resident reaction")
			for old_id:String in Catalog.ids():
				if old_id!=id:
					expect(not game.festival_echo_seen(old_id,row.day,Records.PUBLIC_ECHO[old_id]),"No mismatched public echo")
