extends SceneTree
## Real simulation transactions and migration; no player save is read or written.
const State = preload("res://scripts/game_state.gd")
const Social = preload("res://scripts/social_catalog.gd")
const Content = preload("res://scripts/content.gd")
const POINTS := {"love":18,"like":12,"neutral":6,"dislike":0}
var state: Node
var directory: String
var checks:=0
var failures: Array[String]=[]
var change_count:=0
var notice_count:=0
var observed: Dictionary={}

func _initialize() -> void:
	directory="user://social_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	state=State.new()
	state.save_override=directory+"/state.json"
	state.changed.connect(_changed)
	state.notice.connect(func(_message: String): notice_count+=1)
	_test_talk()
	_test_gifts()
	_test_invalid_requests()
	_test_events()
	_test_persistence()
	_test_migration()
	_test_corruption()
	state.free()
	for name: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(directory+"/"+name): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	if failures.is_empty():
		print("PASS: %d social-state checks; preferences, birthday/daily caps, atomic gifts, ordered scenes, v1/v2/v3 save migration and corruption. Saves isolated." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		print("FAIL: %d / %d social-state checks" % [failures.size(),checks])
		quit(1)

func _check(condition: bool, label: String) -> void:
	checks+=1
	if not condition: failures.append(label)

func _snapshot() -> Dictionary:
	return JSON.parse_string(JSON.stringify(state.pack()))

func _changed() -> void:
	change_count+=1
	observed=_snapshot()

func _reset() -> void:
	state.new_game()
	change_count=0
	notice_count=0
	observed={}

func _birthday_day(npc: String) -> int:
	var profile: Dictionary=Social.profile(npc)
	return int(profile.birthday_season)*14+int(profile.birthday_day)

func _item_for(npc: String, grade: String) -> String:
	var profile: Dictionary=Social.profile(npc)
	if grade=="love": return str(profile.loved[0])
	if grade=="like": return str(profile.liked[0])
	if grade=="dislike": return str(profile.disliked[0])
	for item: String in Content.ITEMS:
		if item not in ["old_chip","pet_token"] and item not in profile.loved and item not in profile.liked and item not in profile.disliked: return item
	return ""

func _test_talk() -> void:
	for npc: String in Social.ids():
		_reset()
		state.clovis=true
		state.talk(npc)
		_check(state.flag("talk_"+npc) and int(state.relations.get(npc,0))==8,"First talk records campaign flag and +8: "+npc)
		_check(change_count==1 and observed==_snapshot(),"Talk signals committed state once: "+npc)
		state.talk(npc)
		_check(int(state.relations.get(npc,0))==8,"Same-day talk cannot farm affinity: "+npc)
		state.sleep_day()
		state.talk(npc)
		_check(int(state.relations.get(npc,0))==16,"Talk is available the next day: "+npc)
		state.relations[npc]=98
		state.talked_today.clear()
		state.talk(npc)
		_check(state.relations[npc]==100,"Talk respects friendship cap: "+npc)
	_reset()
	var before:=_snapshot()
	state.talk("unknown")
	_check(_snapshot()==before and change_count==0,"Unknown talk cannot create flags or friendship")
	state.talk("clovis")
	_check(state.flag("talk_clovis") and not state.flag("awake_talk"),"Dormant Clóvis visit records investigation only")
	_check(not state.relations.has("clovis") and not state.talked_today.has("clovis"),"Dormant Clóvis earns no affinity and does not consume awake conversation")
	state.clovis=true
	state.talk("clovis")
	_check(state.flag("awake_talk") and state.relations.get("clovis",0)==8,"Awakened Clóvis can talk on the same day")
	state.flags["shrine_leaves"]=true
	state.flags["shrine_water"]=true
	state.flags["shrine_echoes"]=true
	state.talk("clovis")
	_check(state.flag("lineage") and state.relations.get("clovis",0)==8,"Repeated talk still triggers campaign conditions without extra friendship")
	state.flags["restored"]=true
	state.talk("celia")
	_check(state.flag("home"),"Célia retains final campaign trigger")

func _test_gifts() -> void:
	_check(Social.ids().size()==Content.NPCS.size(),"Social simulation includes every existing NPC")
	for npc: String in Social.ids():
		var birthday_day:=_birthday_day(npc)
		for year in range(3):
			_reset()
			state.day=birthday_day+year*56
			_check(state.birthday(npc),"Birthday repeats once per year: %s/%d" % [npc,year])
			state.day+=1
			_check(not state.birthday(npc),"Birthday does not leak into next day: "+npc)
		for grade: String in POINTS:
			var item:=_item_for(npc,grade)
			_check(not item.is_empty(),"Each reaction grade has an actual test item: "+npc+"/"+grade)
			for is_birthday in [false,true]:
				_reset()
				state.clovis=true
				state.day=birthday_day if is_birthday else birthday_day+1
				state.inventory[item]=2
				var before:=_snapshot()
				var status: Dictionary=state.gift_status(npc,item)
				var expected: int=POINTS[grade]*(2 if is_birthday else 1)
				_check(_snapshot()==before and change_count==0,"Gift preview is read-only")
				_check(status.allowed and status.grade==grade and status.points==expected and status.birthday==is_birthday,"Gift preview agrees with preference/birthday: "+npc+"/"+grade)
				_check(not str(status.reaction).is_empty(),"Allowed gift has a written reaction: "+npc)
				_check(state.gift(npc,item),"Owned allowed gift succeeds: "+npc+"/"+grade)
				_check(state.count(item)==1 and state.relations.get(npc,0)==expected and state.gifted_today.get(npc,false),"Gift consumes one and commits exact effective points/daily mark")
				_check(change_count==1 and observed==_snapshot(),"Gift observer sees inventory/points/daily cap together")
				before=_snapshot()
				_check(not state.gift(npc,item) and _snapshot()==before and change_count==1,"A second gift never consumes another item")
		_reset()
		state.clovis=true
		state.day=birthday_day
		state.relations[npc]=95
		var loved:=_item_for(npc,"love")
		state.inventory[loved]=2
		_check(state.gift_status(npc,loved).points==5,"Preview reports actual capped affinity delta: "+npc)
		state.gift(npc,loved)
		_check(state.relations[npc]==100,"Birthday gift cannot exceed friendship100: "+npc)
		state.sleep_day()
		_check(state.gift_status(npc,loved).allowed and state.gift_status(npc,loved).points==0,"Max friendship still permits one heartfelt gift per day")
		state.gift(npc,loved)
		_check(state.count(loved)==0 and state.relations[npc]==100,"Gift at max consumes once without overflow")
	_reset()
	state.inventory["flower"]=3
	state.gift("celia")
	_check(state.count("flower")==2 and state.gifted_today.get("celia",false),"Legacy gift(npc) defaults to flower")
	_check(state.gift("bento","flower") and state.count("flower")==1,"Daily limit is per NPC, not global")
	state.sleep_day()
	_check(state.gifted_today.is_empty() and state.gift("celia","flower"),"Sleeping resets all daily gifts")
	state.day=10000000
	var before:=_snapshot()
	state.sleep_day()
	_check(_snapshot()==before,"Calendar cap cannot reset gift limit without advancing day or corrupt save")

func _test_invalid_requests() -> void:
	_reset()
	state.inventory={"flower":1,"old_chip":1,"pet_token":1,"fake_item":1}
	for request: Array in [["unknown","flower"],["celia","unknown"],["celia","fake_item"],["celia","old_chip"],["celia","pet_token"],["celia","carrot"],["clovis","flower"]]:
		var before:=_snapshot()
		var status: Dictionary=state.gift_status(request[0],request[1])
		_check(not status.allowed and not str(status.reason).is_empty() and status.points==0,"Invalid gift has actionable reason and no points: "+str(request))
		_check(not state.gift(request[0],request[1]) and _snapshot()==before and change_count==0,"Invalid gift cannot change any progress: "+str(request))
		_check(str(status.reaction).is_empty(),"Rejected gift exposes no reaction")
	_check(not state.birthday("unknown"),"Unknown NPC has no birthday")
	state.inventory.erase("fake_item")
	state.clovis=true
	_check(state.gift("clovis","flower"),"Awakening unlocks gift acceptance")
	var before:=_snapshot()
	state.inventory["herb"]=4
	before=_snapshot()
	_check(not state.gift("clovis","herb") and _snapshot()==before,"Switching items cannot bypass same NPC daily cap")

func _test_events() -> void:
	for npc: String in Social.ids():
		_reset()
		state.clovis=true
		var events: Array=Social.events(npc)
		_check(events.size()==2,"NPC has two ordered friendship scenes: "+npc)
		if events.size()!=2: continue
		_check(state.available_social_event(npc).is_empty(),"Stranger cannot inspect upcoming scene: "+npc)
		var before:=_snapshot()
		_check(not state.complete_social_event(npc,events[0].id,0) and _snapshot()==before,"Scene cannot be completed before friendship threshold")
		state.relations[npc]=39
		_check(state.available_social_event(npc).is_empty(),"First threshold remains locked at39")
		state.relations[npc]=40
		var available: Dictionary=state.available_social_event(npc)
		_check(not available.is_empty() and available.id==events[0].id,"First scene unlocks at40: "+npc)
		available.lines.clear()
		_check(not state.available_social_event(npc).lines.is_empty(),"Caller cannot mutate authored scene source")
		before=_snapshot()
		_check(not state.complete_social_event(npc,events[1].id,0) and not state.complete_social_event(npc,events[0].id,-1) and not state.complete_social_event(npc,events[0].id,events[0].choices.size()) and _snapshot()==before,"Wrong scene and invalid choices fail atomically")
		state.relations[npc]=100
		_check(state.available_social_event(npc).id==events[0].id,"High friendship cannot skip the first scene")
		var inventory_before: Dictionary=state.inventory.duplicate(true)
		var money_before: int=state.money
		var skills_before: Dictionary=state.skills.duplicate(true)
		change_count=0
		_check(state.complete_social_event(npc,events[0].id,1),"Second dialogue branch is selectable")
		_check(state.social_events[events[0].id]==1 and change_count==1 and observed==_snapshot(),"Chosen branch persists with one atomic change")
		_check(state.inventory==inventory_before and state.money==money_before and state.skills==skills_before and state.relations[npc]==100,"Scene choice grants no hidden inventory, money, skill or affinity reward")
		before=_snapshot()
		_check(not state.complete_social_event(npc,events[0].id,0) and _snapshot()==before,"Completed scene and choice cannot be overwritten")
		state.relations[npc]=79
		_check(state.available_social_event(npc).is_empty(),"Second scene remains hidden below80")
		state.relations[npc]=80
		_check(state.available_social_event(npc).id==events[1].id,"Second scene requires first completion plus80")
		_check(state.complete_social_event(npc,events[1].id,0) and state.available_social_event(npc).is_empty(),"First branch completes final scene once")
		state.sleep_day()
		_check(state.social_events.size()==2 and state.available_social_event(npc).is_empty(),"Sleep preserves all scenes and branch choices")
	_reset()
	state.relations["clovis"]=100
	_check(state.available_social_event("clovis").is_empty(),"Dormant Clóvis scenes remain hidden even with legacy affinity")
	_check(state.available_social_event("unknown").is_empty() and not state.complete_social_event("unknown","fake",0),"Unknown NPC/event cannot expose content or make progress")

func _test_persistence() -> void:
	_reset()
	state.relations["celia"]=40
	var first: Dictionary=Social.events("celia")[0]
	state.complete_social_event("celia",first.id,1)
	state.inventory["flower"]=3
	state.gift("celia")
	state.talk("bento")
	var before:=_snapshot()
	_check(state.save_game(),"v3 social save is written")
	state.new_game()
	_check(state.load_game() and _snapshot()==before,"v3 roundtrip preserves scenes, choices, friendship and daily limits")
	_check(not state.gift("celia") and not state.complete_social_event("celia",first.id,0),"Reload does not reset daily gift or duplicate completed scene")
	state.sleep_day()
	_check(state.gifted_today.is_empty() and state.talked_today.is_empty() and state.social_events.get(first.id,-1)==1,"Day reset only clears daily social limits")
	_check(state.gift("celia"),"Next-day gift works after reload")
	_check(state.save_game(),"New-day social progress saves")
	var primary:=FileAccess.open(state.save_override,FileAccess.WRITE)
	primary.store_string("{corrupt")
	primary.close()
	_check(state.load_game() and state.social_events.get(first.id,-1)==1,"Backup recovery keeps authored scene choice")

func _test_migration() -> void:
	for version in [1,2]:
		_reset()
		state.money=345
		state.inventory["turnip"]=9
		state.relations={"celia":64,"clovis":24}
		state.talked_today={"celia":true,"clovis":true}
		state.flags={"talk_celia":true,"harvests":5}
		state.storage={"farm_house":{"wood":7},"marsh_house":{}}
		state.inventory["seed_carrot"]=2
		state.selected_seed="seed_carrot"
		state.plots={"2,3":{"tilled":true,"planted":true,"watered":true,"age":1,"crop_id":"carrot","regrowing":false}}
		var legacy:=_snapshot()
		legacy.version=version
		legacy.erase("gifted_today")
		legacy.erase("social_events")
		if version==1:
			legacy.erase("storage")
			legacy.erase("selected_seed")
			legacy.plots["2,3"].erase("crop_id")
			legacy.plots["2,3"].erase("regrowing")
		var file:=FileAccess.open(state.save_override,FileAccess.WRITE)
		file.store_string(JSON.stringify(legacy))
		file.close()
		state.new_game()
		_check(state.load_game(),"Actual legacy save file loads: v%d" % version)
		_check(state.pack().version==5 and state.gifted_today.is_empty() and state.social_events.is_empty(),"Migration adds empty social state without inventing knowledge")
		_check(state.money==345 and state.count("turnip")==9 and state.relations.get("celia")==64 and state.relations.get("clovis")==24 and state.flags.get("harvests")==5,"Migration preserves old economy, affinity and campaign, including dormant legacy Clóvis")
		_check(state.talked_today.get("celia",false) and state.talked_today.get("clovis",false),"Migration cannot grant a second same-day conversation")
		if version==1:
			_check(state.selected_seed=="seed" and state.storage.farm_house.is_empty() and state.plot_status(Vector2i(2,3)).crop_id=="turnip","v1 retains previous agriculture migration")
		else:
			_check(state.selected_seed=="seed_carrot" and state.storage.farm_house.get("wood")==7 and state.plot_status(Vector2i(2,3)).crop_id=="carrot","v2 keeps crop selection, chests and planted crop")
		var migrated:=_snapshot()
		_check(state.save_game(),"Migrated v%d writes valid v4" % version)
		state.new_game()
		_check(state.load_game() and _snapshot()==migrated,"Migrated v%d roundtrip is lossless" % version)

func _reject(data: Dictionary, label: String) -> void:
	var before:=_snapshot()
	change_count=0
	_check(not state.unpack(data),"Corrupt save rejected: "+label)
	_check(_snapshot()==before and change_count==0,"Corrupt save rejected atomically: "+label)

func _test_corruption() -> void:
	_reset()
	state.relations["celia"]=100
	var valid:=_snapshot()
	var event0: Dictionary=Social.events("celia")[0]
	var event1: Dictionary=Social.events("celia")[1]
	var altered: Dictionary
	for field: String in ["gifted_today","social_events"]:
		altered=valid.duplicate(true)
		altered.erase(field)
		_reject(altered,"missing v3 "+field)
		altered=valid.duplicate(true)
		altered[field]=[]
		_reject(altered,"invalid "+field+" container")
	for value: Variant in [false,1,"yes",null]:
		altered=valid.duplicate(true)
		altered.gifted_today={"celia":value}
		_reject(altered,"invalid daily gift mark "+str(value))
	for field: String in ["relations","talked_today","gifted_today"]:
		altered=valid.duplicate(true)
		altered[field]["unknown"]=1 if field=="relations" else true
		_reject(altered,"unknown NPC in "+field)
	altered=valid.duplicate(true)
	altered.gifted_today={"clovis":true}
	_reject(altered,"dormant Clóvis gifted mark")
	for value: Variant in [-1,2,1.5,true,"1",NAN,INF]:
		altered=valid.duplicate(true)
		altered.social_events={event0.id:value}
		_reject(altered,"invalid event choice "+str(value))
	altered=valid.duplicate(true)
	altered.social_events={"fake_event":0}
	_reject(altered,"unknown scene")
	altered=valid.duplicate(true)
	altered.social_events={event1.id:0}
	_reject(altered,"later scene without earlier choice")
	altered=valid.duplicate(true)
	altered.relations.celia=39
	altered.social_events={event0.id:0}
	_reject(altered,"scene without required friendship")
	altered=valid.duplicate(true)
	altered.relations={"clovis":100}
	altered.social_events={Social.events("clovis")[0].id:0}
	_reject(altered,"dormant Clóvis scene")
	for value: Variant in [0,10000001,1.5,true]:
		altered=valid.duplicate(true)
		altered.day=value
		_reject(altered,"invalid current day "+str(value))
	altered=valid.duplicate(true)
	altered.version=999
	_reject(altered,"future save version")
