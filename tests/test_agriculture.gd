extends SceneTree
## Behavioral simulation tests. Every save goes to a disposable, unique slot.
const State = preload("res://scripts/game_state.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
const Recipes = preload("res://scripts/recipe_catalog.gd")
const Content = preload("res://scripts/content.gd")
const CELL := Vector2i(2,3)
const KEY := "2,3"
const CROP_CASES := [
	["turnip","seed",[0,1,2,3],2,0,12],
	["carrot","seed_carrot",[0,2],3,0,16],
	["tomato","seed_tomato",[1],4,2,18],
	["corn","seed_corn",[1,2],5,3,20],
	["pumpkin","seed_pumpkin",[2],5,0,24],
	["moonberry","seed_moonberry",[3],4,3,22]
]
const RECIPE_CASES := {
	"stew":{"ingredients":{"turnip":1,"herb":1},"output":"stew","quantity":1},
	"gear":{"ingredients":{"iron":3,"wood":2},"output":"gear","quantity":1},
	"seed":{"ingredients":{"turnip":1},"output":"seed","quantity":3},
	"carrot_soup":{"ingredients":{"carrot":1,"herb":1},"output":"carrot_soup","quantity":1},
	"grilled_fish":{"ingredients":{"fish":1,"corn":1},"output":"grilled_fish","quantity":1},
	"omelet":{"ingredients":{"egg":1,"milk":1,"herb":1},"output":"omelet","quantity":1}
}

var state: Node
var checks := 0
var failures: Array[String] = []
var changed_count := 0
var last_observed: Dictionary = {}
var directory: String

func _initialize() -> void:
	directory="user://agriculture_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	state=State.new()
	state.save_override=directory+"/state.json"
	state.changed.connect(_on_changed)
	_test_catalogues()
	_test_planting_seasons()
	_test_growth_and_regrowth()
	_test_season_edges()
	_test_farming_transactions()
	_test_recipes()
	_test_food()
	_test_storage()
	_test_persistence()
	_test_invalid_saves()
	state.free()
	for name: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(directory+"/"+name): DirAccess.remove_absolute(directory+"/"+name)
	DirAccess.remove_absolute(directory)
	if failures.is_empty():
		print("PASS: %d agriculture checks; six crops, seasons/dormancy/regrowth, food, atomic batch recipes/storage, v1 migration and v2 persistence. Saves isolated." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		print("FAIL: %d / %d agriculture checks" % [failures.size(),checks])
		quit(1)

func _on_changed() -> void:
	changed_count+=1
	last_observed=_snapshot()

func _check(condition: bool, label: String) -> void:
	checks+=1
	if not condition: failures.append(label)

func _reset() -> void:
	state.new_game()
	changed_count=0
	last_observed={}

func _snapshot() -> Dictionary:
	# JSON represents all numbers as floats and property syntax may create StringName
	# keys in fixtures. Compare the actual serialized contract, not Variant subtypes.
	return JSON.parse_string(JSON.stringify(state.pack()))

func _plant(crop_case: Array) -> void:
	state.day=1+14*int(crop_case[2][0])
	state.inventory[crop_case[1]]=10
	state.farm_action(CELL,0)
	state.select_seed(crop_case[1])
	state.farm_action(CELL,1)

func _water_night() -> void:
	state.farm_action(CELL,2)
	state.sleep_day()

func _test_catalogues() -> void:
	_check(Crops.ids().size()==6,"Exactly six crops are available")
	for id: String in RECIPE_CASES:
		_check(Recipes.ids().has(id), "Agriculture recipe is available: " + id)
	for row: Array in CROP_CASES:
		var def: Dictionary=Crops.definition(row[0])
		_check(not def.is_empty(),"Crop is defined: "+row[0])
		_check(def.seed_item==row[1] and def.harvest_item==row[0],"Crop identity: "+row[0])
		_check(def.growth_days==row[3] and def.regrow_days==row[4],"Crop timing: "+row[0])
		_check(Content.ITEMS.has(def.seed_item) and Content.ITEMS.has(def.harvest_item),"Crop uses real inventory items: "+row[0])
		_check(def.seed_buy_price>int(Content.ITEMS[def.seed_item].price),"Seed buy/sell has no immediate profit: "+row[0])
		def.seasons.clear()
		_check(not Crops.definition(row[0]).seasons.is_empty(),"Crop metadata cannot mutate source: "+row[0])
	for id: String in Recipes.ids():
		var def: Dictionary=Recipes.definition(id)
		_check(Content.ITEMS.has(def.output_item),"Recipe output exists: "+id)
		for item: String in def.ingredients:
			_check(Content.ITEMS.has(item) and int(def.ingredients[item])>0,"Recipe ingredient valid: "+id+"/"+item)
		def.ingredients.clear()
		_check(not Recipes.definition(id).ingredients.is_empty(),"Recipe metadata cannot mutate source: "+id)
	_check(Crops.definition("unknown").is_empty() and Crops.from_seed("carrot").is_empty(),"Unknown crops and produce cannot become seeds")
	_check(Recipes.definition("old_chip").is_empty() and Recipes.food("seed_carrot").is_empty(),"Quest item cannot be crafted and seed cannot be eaten")
	for id: String in ["carrot_soup","grilled_fish","omelet"]:
		var def: Dictionary=Recipes.definition(id)
		var purchase_floor:=0.0
		for item: String in def.ingredients: purchase_floor+=float(Content.ITEMS[item].price)*1.5*int(def.ingredients[item])
		_check(float(Content.ITEMS[def.output_item].price)<purchase_floor,"New meal cannot profit from buying then crafting then selling: "+id)

func _test_planting_seasons() -> void:
	for row: Array in CROP_CASES:
		for season in range(4):
			_reset()
			state.day=1+season*14
			state.inventory[row[1]]=1
			state.farm_action(CELL,0)
			_check(state.select_seed(row[1]),"Own seed can be selected: "+row[1])
			var before:=_snapshot()
			changed_count=0
			var reply: String=state.farm_action(CELL,1)
			if season in row[2]:
				_check(state.plot_status(CELL).crop_id==row[0] and state.plot_status(CELL).planted,"Allowed planting %s season%d" % [row[0],season])
				_check(state.count(row[1])==0 and state.energy==float(before.energy)-3,"Planting spends one seed and action energy")
				_check(state.selected_seed==row[1] and changed_count==1,"Last seed stays selected and plant commits once")
				var planted:=_snapshot()
				state.farm_action(CELL,1)
				_check(_snapshot()==planted,"Duplicate plant is inert")
			else:
				_check(_snapshot()==before and changed_count==0,"Out-of-season planting is atomic: %s season%d" % [row[0],season])
				_check(reply.contains("Plantio") and reply.contains("nabo"),"Out-of-season rejection explains crop season and all-season alternative")
	_reset()
	var before:=_snapshot()
	_check(not state.select_seed("seed_carrot") and not state.select_seed("turnip") and not state.select_seed("unknown"),"Selection needs owned known seed")
	_check(_snapshot()==before,"Failed selection does not mutate progress")
	state.inventory.seed_carrot=1
	state.farm_action(CELL,0)
	state.farm_action(CELL,1,"seed_carrot")
	_check(state.plot_status(CELL).crop_id=="carrot" and state.selected_seed=="seed","Captured seed argument plants that crop without silently changing toolbar selection")

func _test_growth_and_regrowth() -> void:
	for row: Array in CROP_CASES:
		_reset()
		_plant(row)
		# A sunny night without irrigation must never advance growth.
		if state.is_raining(): state.day+=1
		state.sleep_day()
		_check(state.plot_status(CELL).age==0,"Dry night cannot grow "+row[0])
		for night in range(int(row[3])):
			_water_night()
			var status: Dictionary=state.plot_status(CELL)
			_check(status.age==night+1 and not status.watered,"Exactly one growth step per watered night: "+row[0])
			_check(status.ready==(night+1==int(row[3])),"Maturity threshold: "+row[0])
			_check(status.days_remaining==int(row[3])-night-1,"Remaining growth nights: "+row[0])
		state.sleep_day()
		_check(state.plot_status(CELL).age==int(row[3]),"Ripe age stays bounded: "+row[0])
		var before_count: int=state.count(row[0])
		var before_xp: int=state.skills.farming
		changed_count=0
		state.farm_action(CELL,0)
		_check(state.count(row[0])==before_count+1,"Initial unskilled harvest produces one: "+row[0])
		_check(state.skills.farming==before_xp+int(row[5]) and changed_count==1,"Harvest and XP commit together: "+row[0])
		_check(int(state.flags.get("harvests",0))==(1 if row[0]=="turnip" else 0),"Only turnips advance the three-turnip campaign")
		if int(row[4])>0:
			_check(state.plot_status(CELL).planted and state.plot_status(CELL).regrowing and not state.plot_status(CELL).ready,"Regrowing plant survives harvest: "+row[0])
			_check(state.plot_status(CELL).age==0 and state.plot_status(CELL).days_remaining==int(row[4]),"Regrowth resets correct timer: "+row[0])
			var seeds_left: int=state.count(row[1])
			state.farm_action(CELL,0)
			_check(state.count(row[0])==before_count+1,"Immediate second harvest cannot duplicate yield")
			for night in range(int(row[4])): _water_night()
			_check(state.plot_status(CELL).ready,"Regrowth becomes harvestable: "+row[0])
			state.farm_action(CELL,0)
			_check(state.count(row[0])>=before_count+2 and state.count(row[1])==seeds_left,"Repeat yield needs no new seed: "+row[0])
		else:
			_check(not state.plot_status(CELL).planted and state.plot_status(CELL).tilled and state.plot_status(CELL).crop_id.is_empty(),"One-shot harvest leaves reusable soil: "+row[0])
	_reset()
	_plant(CROP_CASES[0])
	state.day=4
	var energy: float=state.energy
	state.farm_action(CELL,2)
	_check(state.energy==energy and state.plot_status(CELL).effective_watered,"Rain does not charge redundant watering")
	state.sleep_day()
	_check(state.plot_status(CELL).age==1,"Rain grows crop without manual irrigation")

func _test_season_edges() -> void:
	_reset()
	_plant(CROP_CASES[1])
	state.day=14
	state.farm_action(CELL,2)
	state.sleep_day()
	_check(state.season_index()==1 and state.plot_status(CELL).age==1,"Last spring night grows before summer starts")
	_check(state.plot_status(CELL).dormant and state.plot_status(CELL).phase=="dormant","Carrot announces summer dormancy")
	var before:=_snapshot()
	var text: String=state.farm_action(CELL,2)
	_check(_snapshot()==before and text.contains("dormência"),"Dormant watering preserves energy and explains paused growth")
	for night in range(14): state.sleep_day()
	_check(state.season_index()==2 and state.plot_status(CELL).age==1 and not state.plot_status(CELL).dormant,"Carrot resumes in autumn after all summer without losing growth")
	_water_night()
	_water_night()
	_check(state.plot_status(CELL).ready,"Dormant crop completes after remaining watered nights")
	state.day=43
	_check(state.plot_status(CELL).ready and not state.plot_status(CELL).dormant,"Ripe produce remains harvestable outside its planting season")
	state.farm_action(CELL,0)
	_check(state.count("carrot")==1,"Harvest outside season succeeds")
	_reset()
	_plant(CROP_CASES[3])
	state.day=28
	_water_night()
	_check(state.season_index()==2 and not state.plot_status(CELL).dormant and state.plot_status(CELL).age==1,"Corn continues across summer/autumn")
	_reset()
	_plant(CROP_CASES[5])
	state.day=56
	_water_night()
	_check(state.season_index()==0 and state.plot_status(CELL).age==1 and state.plot_status(CELL).dormant,"Winter crop survives new-year transition dormant")
	state.day=99
	_check(state.season_index()==3 and not state.plot_status(CELL).dormant,"Winter crop resumes next winter")

func _test_farming_transactions() -> void:
	_reset()
	var before:=_snapshot()
	for tool in [1,2,3,4,5,6,-1,7]: state.farm_action(CELL,tool)
	state.farm_action(Vector2i(-1,3),0)
	_check(_snapshot()==before and changed_count==0,"Invalid soil actions neither spend energy nor create plots")
	state.energy=2
	before=_snapshot()
	state.farm_action(CELL,0)
	_check(_snapshot()==before,"Exhausted tilling is atomic")
	state.energy=100
	_plant(CROP_CASES[0])
	state.farm_action(CELL,2)
	before=_snapshot()
	state.farm_action(CELL,2)
	_check(_snapshot()==before,"Same-day duplicate water costs nothing")
	_water_night()
	_water_night()
	state.inventory.turnip=1000000000
	before=_snapshot()
	changed_count=0
	state.farm_action(CELL,0)
	_check(_snapshot()==before and changed_count==0,"Full harvest stack preserves crop, XP, flags and RNG")
	var novice_total:=0
	var skilled_total:=0
	for seed_value in range(100):
		for skilled in [false,true]:
			_reset()
			state.plots[KEY]={"tilled":true,"planted":true,"watered":false,"age":2,"crop_id":"turnip","regrowing":false}
			state.skills.farming=1500 if skilled else 0
			state.rng.seed=seed_value
			state.farm_action(CELL,0)
			var yield_amount: int=state.count("turnip")
			_check(yield_amount>=1 and yield_amount<=2,"Yield is bounded at both skill extremes")
			if skilled: skilled_total+=yield_amount
			else: novice_total+=yield_amount
	_check(novice_total==100 and skilled_total>120 and skilled_total<175,"Cultivation skill materially improves yield over deterministic trials")

func _test_recipes() -> void:
	for id: String in RECIPE_CASES:
		_reset()
		state.inventory={}
		var fixture: Dictionary=RECIPE_CASES[id]
		for item: String in fixture.ingredients: state.inventory[item]=int(fixture.ingredients[item])*3
		_check(state.craftable_batches(id)==3,"Available recipe batches: "+id)
		changed_count=0
		_check(state.craft(id,3),"Three complete batches craft: "+id)
		_check(state.count(fixture.output)==3*int(fixture.quantity),"Batch output count: "+id)
		for item: String in fixture.ingredients: _check(state.count(item)==0,"All exact batch ingredients consumed: "+id+"/"+item)
		_check(state.skills.farming==15 and changed_count==1,"Batch crafting applies all XP with one change signal: "+id)
		_check(last_observed==_snapshot(),"Recipe observer sees committed inventory and XP: "+id)
		var before:=_snapshot()
		_check(not state.craft(id) and _snapshot()==before,"Missing ingredients do not partially craft: "+id)
	_reset()
	state.inventory={"carrot":99,"herb":99}
	for amount: Variant in [0,-1,1.5,true,"2",NAN,INF,1000000001]:
		var before:=_snapshot()
		_check(not state.craft("carrot_soup",amount) and _snapshot()==before,"Malformed craft amount is inert: "+str(amount))
	var before:=_snapshot()
	_check(not state.craft("old_chip",1) and not state.craft("unknown",1) and _snapshot()==before,"Unknown/protected recipes cannot be fabricated")
	state.inventory={"egg":5,"milk":0,"herb":5}
	before=_snapshot()
	_check(not state.craft("omelet",5) and _snapshot()==before,"Missing middle ingredient preserves every other ingredient")
	state.inventory={"turnip":10,"seed":999999998}
	before=_snapshot()
	_check(state.craftable_batches("seed")==0 and not state.craft("seed") and _snapshot()==before,"Three-output seed recipe cannot overflow by accepting a partial output")
	state.inventory={"turnip":10,"seed":999999997}
	_check(state.craftable_batches("seed")==1 and state.craft("seed") and state.count("seed")==1000000000,"Exact output capacity is allowed")

func _test_food() -> void:
	var foods: Dictionary={"stew":50,"turnip":15,"fish":15,"herb":15,"egg":15,"milk":15,"carrot":15,"tomato":15,"corn":15,"pumpkin":15,"moonberry":15,"carrot_soup":35,"grilled_fish":60,"omelet":45}
	for item: String in foods:
		_reset()
		state.inventory={item:1}
		state.hp=10
		state.energy=10
		state.hunger=10
		changed_count=0
		_check(state.eat(item),"Food is actually usable: "+item)
		_check(state.hp==10+foods[item] and state.energy==10+foods[item] and state.hunger==10+foods[item],"Food restores documented amounts: "+item)
		_check(state.count(item)==0 and changed_count==1,"Eating consumes exactly one with atomic update: "+item)
		_check(state.food_buff==(180 if item=="stew" else 0),"Food buff matches actual recipe: "+item)
		var before:=_snapshot()
		_check(not state.eat(item) and _snapshot()==before,"No free second serving: "+item)
	_reset()
	state.food_buff=140
	state.inventory.carrot_soup=1
	state.hp=state.max_hp()-1
	state.energy=state.max_energy()-1
	state.hunger=99
	state.eat("carrot_soup")
	_check(state.food_buff==140 and state.hp==state.max_hp() and state.energy==state.max_energy() and state.hunger==100,"Soup preserves existing buff and clamps all resources")
	var before:=_snapshot()
	_check(not state.eat("seed") and not state.eat("old_chip") and _snapshot()==before,"Inedible inventory cannot restore resources")

func _test_storage() -> void:
	_reset()
	state.inventory.wood=20
	_check(state.transfer_storage("farm_house","wood",12,true),"Deposit into farm house")
	_check(state.count("wood")==8 and state.storage.farm_house.wood==12 and changed_count==1,"Deposit preserves total and emits once")
	_check(last_observed==_snapshot(),"Storage observer never sees half-transfer")
	_check(state.transfer_storage("farm_house","wood",5,false),"Withdraw from farm house")
	_check(state.count("wood")==13 and state.storage.farm_house.wood==7,"Withdrawal preserves total")
	var before:=_snapshot()
	_check(not state.transfer_storage("marsh_house","wood",1,true) and _snapshot()==before,"Second house requires adoption")
	state.pet=true
	_check(state.transfer_storage("marsh_house","wood",4,true),"Unlocked second house accepts deposits")
	_check(state.storage.marsh_house.wood==4 and state.storage.farm_house.wood==7 and state.count("wood")==9,"House storage remains separate")
	for amount: Variant in [0,-1,1.5,true,"1",NAN,INF,1000000001]:
		before=_snapshot()
		_check(not state.transfer_storage("farm_house","wood",amount,true) and not state.transfer_storage("farm_house","wood",amount,false) and _snapshot()==before,"Invalid storage amount preserves both stores: "+str(amount))
	before=_snapshot()
	_check(not state.transfer_storage("unknown","wood",1,true) and not state.transfer_storage("farm_house","unknown",1,true) and _snapshot()==before,"Unknown storage target/item rejected")
	_check(not state.transfer_storage("farm_house","wood",99,true) and not state.transfer_storage("farm_house","wood",99,false) and _snapshot()==before,"Insufficient storage or inventory is atomic")
	for item: String in ["old_chip","pet_token"]:
		state.inventory[item]=1
		before=_snapshot()
		_check(not state.transfer_storage("farm_house",item,1,true) and _snapshot()==before,"Narrative item remains on player: "+item)
	state.storage.farm_house.wood=1000000000
	before=_snapshot()
	_check(not state.transfer_storage("farm_house","wood",1,true) and _snapshot()==before,"Storage overflow rejected atomically")
	state.storage.farm_house.wood=1
	state.inventory.wood=1000000000
	before=_snapshot()
	_check(not state.transfer_storage("farm_house","wood",1,false) and _snapshot()==before,"Withdrawal overflow rejected atomically")

func _test_persistence() -> void:
	_reset()
	_plant(CROP_CASES[2])
	for night in range(4): _water_night()
	state.farm_action(CELL,0)
	_water_night()
	state.inventory.seed_tomato=0
	state.pet=true
	state.inventory.wood=5
	state.transfer_storage("farm_house","wood",2,true)
	state.transfer_storage("marsh_house","wood",1,true)
	state.region="marsh_house"
	state.player_pos=Vector2(432,321)
	state.farm_action(CELL,2)
	var saved:=_snapshot()
	_check(state.save_game(),"v2 regrowing crop and two house chests save")
	state.new_game()
	_check(state.load_game(),"v2 file reload succeeds")
	_check(_snapshot()==saved,"Reload preserves exact growth, selected empty seed, chest items, region, RNG and water")
	state.sleep_day()
	_check(state.plot_status(CELL).ready and state.plot_status(CELL).regrowing,"Reloaded regrowth completes its pending watered night")
	_check(state.region=="marsh_house" and state.player_pos==Vector2(432,321),"Sleeping in marsh house does not teleport the player")
	var legacy: Dictionary=saved.duplicate(true)
	legacy.version=1
	legacy.erase("selected_seed")
	legacy.erase("storage")
	legacy.region="farm"
	legacy.plots={KEY:{"tilled":true,"planted":true,"watered":true,"age":7},"1,1":{"tilled":true,"planted":false,"watered":false,"age":0}}
	legacy.flags["harvests"]=8
	var old_file:=FileAccess.open(state.save_override,FileAccess.WRITE)
	old_file.store_string(JSON.stringify(legacy))
	old_file.close()
	_check(state.load_game(),"Authentic v1 file with four-field plots migrates")
	_check(state.plot_status(CELL).crop_id=="turnip" and state.plot_status(CELL).age==2 and state.plot_status(CELL).ready,"Old overripe crop becomes ready turnip at capped age")
	_check(state.pack().version==state.SAVE_VERSION and state.selected_seed=="seed" and state.storage=={"farm_house":{},"marsh_house":{}},"Migration adds current safe defaults")
	_check(state.inventory==legacy.inventory and state.skills==legacy.skills and state.flags.harvests==8,"Migration does not erase economy or campaign progress")
	_check(not legacy.plots[KEY].has("crop_id") and legacy.version==1,"Migration does not mutate caller's backup")
	_check(state.save_game(),"Migrated v1 writes a valid v2 slot")
	var migrated:=_snapshot()
	state.new_game()
	_check(state.load_game() and _snapshot()==migrated,"Migrated v2 reload is lossless")
	var locked: Dictionary=migrated.duplicate(true)
	locked.pet=false
	locked.region="marsh_house"
	_check(state.unpack(locked) and state.region=="farm" and state.player_pos==Vector2(800,700),"Locked marsh interior restores player safely to farm")
	locked.region="farm_house"
	locked.player_pos=[350,450]
	_check(state.unpack(locked) and state.region=="farm_house" and state.player_pos==Vector2(350,450),"Farm interior persists without adoption")
	state.sleep_day()
	_check(state.region=="farm_house" and state.player_pos==Vector2(350,450),"Sleeping in farm house does not teleport the player")

func _reject_save(candidate: Dictionary, label: String) -> void:
	var before:=_snapshot()
	changed_count=0
	_check(not state.unpack(candidate),"Invalid save rejected: "+label)
	_check(_snapshot()==before and changed_count==0,"Invalid save is atomic: "+label)

func _test_invalid_saves() -> void:
	_reset()
	_plant(CROP_CASES[0])
	var valid:=_snapshot()
	var altered: Dictionary
	for field: String in ["crop_id","regrowing"]:
		altered=valid.duplicate(true)
		altered.plots[KEY].erase(field)
		_reject_save(altered,"missing v2 "+field)
	for value: Variant in ["unknown",15,null]:
		altered=valid.duplicate(true)
		altered.plots[KEY].crop_id=value
		_reject_save(altered,"invalid crop id "+str(value))
	for value: Variant in [-1,1.5,3,true,INF]:
		altered=valid.duplicate(true)
		altered.plots[KEY].age=value
		_reject_save(altered,"invalid growth age "+str(value))
	altered=valid.duplicate(true)
	altered.plots[KEY].regrowing=true
	_reject_save(altered,"turnip cannot regrow")
	altered=valid.duplicate(true)
	altered.plots[KEY].tilled=false
	_reject_save(altered,"crop on untilled soil")
	altered=valid.duplicate(true)
	altered.plots[KEY].planted=false
	_reject_save(altered,"empty soil retains crop id")
	for value: Variant in ["fake","turnip",1,null]:
		altered=valid.duplicate(true)
		altered.selected_seed=value
		_reject_save(altered,"invalid selected seed "+str(value))
	for key: String in ["-1,3","2,03","x,y","1000001,3"]:
		altered=valid.duplicate(true)
		altered.plots[key]=altered.plots[KEY]
		_reject_save(altered,"invalid cell "+key)
	for group: Variant in [{},[],{"farm_house":{},"marsh_house":{},"fake":{}},{"farm_house":{},"marsh_house":[]},{"farm_house":{"old_chip":1},"marsh_house":{}},{"farm_house":{"wood":1000000001},"marsh_house":{}},{"farm_house":{"wood":1.2},"marsh_house":{}},{"farm_house":{"unknown":1},"marsh_house":{}}]:
		altered=valid.duplicate(true)
		altered.storage=group
		_reject_save(altered,"malformed storage "+str(group))
	altered=valid.duplicate(true)
	altered.inventory.fake_crop=1
	_reject_save(altered,"unknown inventory item")
	altered=valid.duplicate(true)
	altered.version=1
	altered.erase("selected_seed")
	altered.erase("storage")
	_reject_save(altered,"v2 plot smuggled into v1 migration")
