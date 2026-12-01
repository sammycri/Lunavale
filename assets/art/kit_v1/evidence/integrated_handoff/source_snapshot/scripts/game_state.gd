extends Node
## Authoritative simulation. Presentation never owns inventory or quest state.
signal changed
signal notice(message: String)
signal milestone(title: String, lines: Array)

const Content = preload("res://scripts/content.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
const Recipes = preload("res://scripts/recipe_catalog.gd")
const ToolRules = preload("res://scripts/tool_action_rules.gd")
const Social = preload("res://scripts/social_catalog.gd")
const DungeonState = preload("res://scripts/dungeon_persistence.gd")
const Generator = preload("res://scripts/dungeon_generator.gd")
const SAVE_VERSION := 4
const MAX_COUNT := 1000000000
const MAX_DAY := 10000000
const SAVE_PATH := "user://lunavale_v1.json"
const SEASONS := ["Primavera", "Verão", "Outono", "Inverno"]
var world_seed: int = 81427
var day: int = 1
var minutes: float = 420.0
var money: int = 140
var hp: float = 100.0
var energy: float = 100.0
var hunger: float = 100.0
var quest_index: int = 0
var region: String = "farm"
var player_pos: Vector2 = Vector2(800, 700)
var inventory: Dictionary = {}
var skills: Dictionary = {}
var flags: Dictionary = {}
var relations: Dictionary = {}
var talked_today: Dictionary = {}
var gifted_today: Dictionary = {}
var social_events: Dictionary = {}
var plots: Dictionary = {}
var selected_seed: String = "seed"
var storage: Dictionary = {"farm_house":{},"marsh_house":{}}
var collection: Dictionary = {}
var completed_sides: Dictionary = {}
var removed: Dictionary = {}
var dungeon_state: Dictionary = DungeonState.empty()
var outdoor_resource_hp: Dictionary = {}
var pending_rewards: Dictionary = {}
var reward_receipts: Dictionary = {}
## Transient diagnostic status: never serialized or used as progression.
var last_load_result: Dictionary = {}
var last_save_result: Dictionary = {}
var _dungeon_ids_cache: Dictionary = {}
var _dungeon_kinds_cache: Dictionary = {}
var equipment: int = 0
var house_level: int = 0
var animal: bool = false
var animal_fed: bool = false
var pet: bool = false
var clovis: bool = false
var play_seconds: float = 0.0
var action_rest: float = 0.0
var food_buff: float = 0.0
var loaded: bool = false
## Optional isolated slot for QA runs; never serialized into player progress.
var save_override: String = ""
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	new_game()

func new_game() -> void:
	world_seed = 81427
	rng.seed = world_seed
	day = 1
	minutes = 420
	money = 140
	hp = 100
	energy = 100
	hunger = 100
	quest_index = 0
	region = "farm"
	player_pos = Vector2(800, 700)
	inventory = {"seed": 12, "herb": 5, "stew": 3}
	skills = {"combat": 0, "farming": 0, "mining": 0, "fishing": 0, "nature": 0}
	flags = {}
	relations = {}
	talked_today = {}
	gifted_today = {}
	social_events = {}
	plots = {}
	selected_seed = "seed"
	storage = {"farm_house":{},"marsh_house":{}}
	collection = {}
	completed_sides = {}
	removed = {}
	dungeon_state = DungeonState.empty()
	outdoor_resource_hp = {}
	pending_rewards = {}
	reward_receipts = {}
	last_load_result = {}
	last_save_result = {}
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	equipment = 0
	house_level = 0
	animal = false
	animal_fed = false
	pet = false
	clovis = false
	play_seconds = 0
	food_buff = 0
	action_rest = 0
	loaded = true
	changed.emit()

func tick(delta: float) -> void:
	play_seconds += delta
	minutes = minf(minutes + delta * 1.35, 1439.0)
	hunger = maxf(0, hunger - delta * 0.035)
	action_rest = maxf(0, action_rest - delta)
	food_buff = maxf(0, food_buff - delta)
	if action_rest <= 0:
		energy = minf(max_energy(), energy + delta * (6.0 if hunger >= 15 else 2.5))
	if region != "mine" and hunger > 15:
		hp = minf(max_hp(), hp + delta * 0.6)

func max_hp() -> float:
	return 100.0 + equipment * 20.0 + level("combat") * 4.0

func max_energy() -> float:
	return 100.0 + house_level * 15 + (20 if food_buff > 0 else 0)

func level(skill: String) -> int:
	return mini(10, int(sqrt(float(skills.get(skill, 0)) / 15.0)))

func xp(skill: String, amount: int) -> void:
	if amount <= 0: return
	_apply_xp(skill,amount)
	changed.emit()

func _apply_xp(skill: String, amount: int) -> void:
	var before := level(skill)
	skills[skill] = mini(MAX_COUNT,int(skills.get(skill, 0)) + amount)
	if level(skill) > before:
		notice.emit("Habilidade aprimorada: %s • nível %d" % [skill_name(skill), level(skill)])

func skill_name(skill: String) -> String:
	return {"combat":"Combate", "farming":"Cultivo", "mining":"Mineração", "fishing":"Pesca", "nature":"Natureza"}.get(skill, skill)

func damage() -> float:
	return (14.0 + equipment * 8 + level("combat") * 1.4 + (4 if food_buff > 0 else 0)) * (0.8 if hunger < 15 else 1.0)

func spend_energy(cost: float) -> bool:
	if not is_finite(cost) or cost < 0: return false
	if energy < cost:
		notice.emit("Respire um instante: a energia se recupera sozinha.")
		return false
	energy -= cost
	action_rest = 0.7
	return true

func count(item: String) -> int:
	return int(inventory.get(item, 0))

func _can_add(item: String, amount: int) -> bool:
	if not Content.ITEMS.has(item) or amount<=0 or amount>MAX_COUNT or count(item)>MAX_COUNT-amount: return false
	return item not in ["fish","butterfly","firefly","relic","flower"] or int(collection.get(item,0))<=MAX_COUNT-amount

func _add_unchecked(item: String, amount: int) -> void:
	inventory[item] = count(item) + amount
	if item in ["fish", "butterfly", "firefly", "relic", "flower"]:
		collection[item] = int(collection.get(item, 0)) + amount

func add(item: String, amount: int = 1) -> bool:
	if not _can_add(item,amount): return false
	_add_unchecked(item,amount)
	changed.emit()
	return true

func _can_consume(cost: Dictionary) -> bool:
	if cost.is_empty(): return false
	for item in cost:
		if not item is String or not Content.ITEMS.has(item) or not _valid_nonnegative_integer(cost[item]) or int(cost[item])<=0 or count(item) < int(cost[item]):
			return false
	return true

func _consume_unchecked(cost: Dictionary) -> void:
	for item in cost:
		inventory[item] = count(item) - int(cost[item])

func consume(cost: Dictionary) -> bool:
	if not _can_consume(cost): return false
	_consume_unchecked(cost)
	changed.emit()
	return true

func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value
	changed.emit()

func flag(key: String) -> bool:
	return bool(flags.get(key, false))

func item_name(item: String) -> String:
	return str(Content.ITEMS.get(item, {"name":item}).get("name", item))

func current_quest() -> Dictionary:
	if quest_index >= Content.QUESTS.size():
		return {"title":"Um lugar para ficar", "objective":"Cuide de Lunavale. O Abismo das Memórias está aberto.", "description":"A história continua nos pequenos gestos.", "condition":"done"}
	return Content.QUESTS[quest_index]

func quest_ready() -> bool:
	var key: String = current_quest().get("condition", "")
	match key:
		"return": return flag("talk_celia")
		"harvest": return int(flags.get("harvests", 0)) >= 3
		"rumors": return flag("talk_iara") and flag("talk_bento")
		"rony": return flag("talk_rony")
		"mine1": return int(flags.get("deepest", 0)) >= 1
		"mine4": return flag("boss4")
		"pet": return pet
		"mine8": return flag("boss8")
		"parts": return clovis
		"clovis": return flag("awake_talk")
		"leaves": return flag("shrine_leaves")
		"water": return flag("shrine_water")
		"echoes": return flag("shrine_echoes")
		"lineage": return flag("lineage")
		"meals": return flag("community")
		"mine12": return int(flags.get("deepest", 0)) >= 12
		"restore": return flag("restored")
		"home": return flag("home")
	return false

func complete_quest() -> bool:
	if not quest_ready() or quest_index >= Content.QUESTS.size():
		return false
	var q: Dictionary = current_quest()
	var receipt: String="quest:"+str(quest_index)
	var reward: Dictionary={"source":"quest","items":{},"money":40}
	if not _prepare_reward(receipt,reward,true).success: return false
	quest_index += 1
	_commit_reward(receipt,reward,true)
	milestone.emit(q.title, q.get("dialogue", []))
	changed.emit()
	save_game()
	return true

func talk(npc: String) -> void:
	if Social.profile(npc).is_empty(): return
	flags["talk_"+npc]=true
	# Visiting dormant Clóvis can advance investigation, never personal friendship.
	if (npc!="clovis" or clovis) and not talked_today.has(npc):
		talked_today[npc] = true
		relations[npc] = mini(100, int(relations.get(npc, 0)) + 8)
	if npc == "clovis" and clovis:
		flags["awake_talk"]=true
		if flag("shrine_leaves") and flag("shrine_water") and flag("shrine_echoes"):
			flags["lineage"]=true
	if npc == "celia" and flag("restored"):
		flags["home"]=true
	changed.emit()

func birthday(npc: String) -> bool:
	var profile: Dictionary=Social.profile(npc)
	return not profile.is_empty() and int(profile.birthday_season)==season_index() and int(profile.birthday_day)==((day-1)%14)+1

func gift_status(npc: String, item: String = "flower") -> Dictionary:
	var result: Dictionary={"allowed":false,"reason":"","grade":"","points":0,"birthday":false,"reaction":""}
	var profile: Dictionary=Social.profile(npc)
	if profile.is_empty():
		result.reason="Este morador não foi encontrado."
		return result
	if npc=="clovis" and not clovis:
		result.reason="Clóvis precisa despertar antes de receber presentes."
		return result
	result.birthday=birthday(npc)
	if not Content.ITEMS.has(item):
		result.reason="Esse presente não existe na mochila."
		return result
	if item in ["old_chip","pet_token"]:
		result.reason="Esse objeto tem um papel na história e não pode ser presenteado."
		return result
	if gifted_today.has(npc):
		result.reason="Você já entregou um presente a este morador hoje. Volte amanhã."
		return result
	if count(item)<1:
		result.reason="Você não possui esse item na mochila."
		return result
	var grade: String=Social.gift_grade(npc,item)
	var base: int={"love":18,"like":12,"neutral":6,"dislike":0}.get(grade,0)
	result.allowed=true
	result.grade=grade
	result.points=mini(maxi(0,100-int(relations.get(npc,0))),base*(2 if result.birthday else 1))
	result.reaction=str(profile.reactions.get(grade,"Obrigado pelo gesto."))
	return result

func gift(npc: String, item: String = "flower") -> bool:
	var status: Dictionary=gift_status(npc,item)
	if not status.allowed: return false
	# Commit item, affinity and daily limit before observers receive any signal.
	inventory[item]=count(item)-1
	relations[npc]=mini(100,int(relations.get(npc,0))+int(status.points))
	gifted_today[npc]=true
	changed.emit()
	notice.emit("%s%s" % [status.reaction," +%d amizade." % int(status.points) if int(status.points)>0 else ""])
	return true

func available_social_event(npc: String) -> Dictionary:
	if Social.profile(npc).is_empty() or (npc=="clovis" and not clovis): return {}
	for event: Dictionary in Social.events(npc):
		if social_events.has(str(event.id)): continue
		# Stop at the first unseen scene; a later scene may not skip this one.
		return event.duplicate(true) if int(relations.get(npc,0))>=int(event.friendship) else {}
	return {}

func complete_social_event(npc: String, event_id: String, choice: int) -> bool:
	var event: Dictionary=available_social_event(npc)
	if event.is_empty() or str(event.id)!=event_id or choice<0 or choice>=event.choices.size(): return false
	social_events[event_id]=choice
	changed.emit()
	return true

func buy(item: String, amount: int, price: int) -> bool:
	if price<0 or price>MAX_COUNT or money<price or item in ["old_chip","pet_token"] or not _can_add(item,amount): return false
	money -= price
	_add_unchecked(item,amount)
	changed.emit()
	return true

func sell(item: String, amount: int = 1) -> bool:
	if item in ["old_chip", "pet_token"] or amount<1 or amount>count(item): return false
	var price := int(Content.ITEMS.get(item, {}).get("price", 0))
	if price<=0 or amount>1000000000 or money>1000000000-price*amount: return false
	# Quantity and money are committed together, so observers never see half a sale.
	inventory[item] = count(item)-amount
	money += price*amount
	changed.emit()
	return true

func craftable_batches(recipe: String) -> int:
	var definition: Dictionary=Recipes.definition(recipe)
	if definition.is_empty(): return 0
	var output: String=definition.output_item
	var batches: int=int((MAX_COUNT-count(output))/int(definition.output_amount))
	for item: String in definition.ingredients:
		batches=mini(batches,int(count(item)/int(definition.ingredients[item])))
	return maxi(0,batches)

func craft(recipe: String, amount: Variant = 1) -> bool:
	if not _valid_nonnegative_integer(amount) or int(amount)<1: return false
	var definition: Dictionary=Recipes.definition(recipe)
	if definition.is_empty() or int(amount)>craftable_batches(recipe): return false
	var output: String=definition.output_item
	if not Content.ITEMS.has(output) or output in ["pet_token","old_chip"]: return false
	var batches:=int(amount)
	for item: String in definition.ingredients:
		if not Content.ITEMS.has(item) or item in ["pet_token","old_chip"]: return false
	# All requirements and output capacity are checked before any mutation or signal.
	for item: String in definition.ingredients:
		inventory[item]=count(item)-int(definition.ingredients[item])*batches
	inventory[output]=count(output)+int(definition.output_amount)*batches
	_apply_xp(str(definition.xp_skill),int(definition.xp)*batches)
	changed.emit()
	return true

func eat(item: String = "stew") -> bool:
	var food: Dictionary=Recipes.food(item)
	if food.is_empty() or count(item)<1: return false
	inventory[item] = count(item)-1
	food_buff=maxf(food_buff,float(food.buff_seconds))
	hunger = minf(100, hunger + float(food.hunger))
	hp = minf(max_hp(), hp + float(food.health))
	energy = minf(max_energy(), energy + float(food.energy))
	changed.emit()
	notice.emit("Uma boa refeição. Vida, energia e saciedade recuperadas.")
	return true

func upgrade() -> bool:
	if equipment >= 3: return false
	var costs: Array = [{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2}]
	var price: int = 100 + equipment * 100
	if money < price or not _can_consume(costs[equipment]): return false
	_consume_unchecked(costs[equipment])
	money -= price
	equipment += 1
	hp = max_hp()
	changed.emit()
	return true

func upgrade_house() -> bool:
	if house_level >= 2 or money < 150 or not _can_consume({"wood":10,"stone":6}): return false
	_consume_unchecked({"wood":10,"stone":6})
	money -= 150
	house_level += 1
	changed.emit()
	return true

func select_seed(seed_id: String) -> bool:
	if Crops.from_seed(seed_id).is_empty() or count(seed_id)<1: return false
	if selected_seed!=seed_id:
		selected_seed=seed_id
		changed.emit()
	return true

func _empty_plot(tilled: bool = false) -> Dictionary:
	return {"tilled":tilled,"planted":false,"watered":false,"age":0,"crop_id":"","regrowing":false}

func _normalized_plot(value: Dictionary) -> Dictionary:
	var result: Dictionary=value.duplicate(true)
	result.crop_id=str(result.get("crop_id","turnip" if result.get("planted",false) else ""))
	result.regrowing=bool(result.get("regrowing",false))
	return result

func plot_status(cell: Vector2i) -> Dictionary:
	var plot: Dictionary=_normalized_plot(plots.get("%d,%d" % [cell.x,cell.y],_empty_plot()))
	var crop: Dictionary=Crops.definition(str(plot.crop_id))
	var target: int=Crops.growth_target(plot)
	var ready: bool=bool(plot.planted) and target>0 and int(plot.age)>=target
	var dormant: bool=bool(plot.planted) and not ready and not Crops.in_season(str(plot.crop_id),season_index())
	plot.ready=ready
	plot.dormant=dormant
	plot.days_remaining=maxi(0,target-int(plot.age)) if plot.planted else 0
	plot.growth_days=target
	plot.growth_fraction=clampf(float(plot.age)/maxi(1,target),0.0,1.0)
	plot.effective_watered=bool(plot.watered) or is_raining()
	plot.phase="ready" if ready else "dormant" if dormant else "growing" if plot.planted else "empty"
	plot.crop=crop
	return plot

func farm_action(cell: Vector2i, tool: int, seed_id: String = "") -> String:
	return str(farm_action_result(cell,tool,seed_id).message)

func farm_action_result(cell: Vector2i, tool: int, seed_id: String = "") -> Dictionary:
	var request: Dictionary=ToolRules.farm_request(self,cell,tool,false,seed_id)
	var result: Dictionary={"success":false,"operation":request.operation,"reason_code":request.reason_code,"message":request.reason}
	if not request.allowed: return result
	var key := "%d,%d" % [cell.x, cell.y]
	var plot: Dictionary=_normalized_plot(plots.get(key,_empty_plot()))
	var status: Dictionary=plot_status(cell)
	if status.ready:
		var crop: Dictionary=status.crop
		var previous_rng:=rng.state
		var amount := 2 if rng.randf()<level("farming")*0.045 else 1
		var item: String=crop.harvest_item
		if count(item)>MAX_COUNT-amount:
			rng.state=previous_rng
			result.message="A pilha está cheia. Guarde ou venda parte da colheita."
			result.reason_code="harvest_full"
			return result
		inventory[item]=count(item)+amount
		if item=="turnip": flags["harvests"]=mini(MAX_COUNT,int(flags.get("harvests",0))+amount)
		if int(crop.regrow_days)>0:
			plot.age=0
			plot.regrowing=true
			plot.watered=false
		else:
			plot=_empty_plot(true)
		plots[key]=plot
		_apply_xp("farming",int(crop.harvest_xp))
		changed.emit()
		result.success=true
		result.message="+%d %s%s" % [amount,str(crop.name).to_lower()," • volta a produzir em %d dias regados" % int(crop.regrow_days) if int(crop.regrow_days)>0 else " • a terra agradece"]
		return result
	var planting: Dictionary=Crops.definition(str(request.crop_id)) if request.operation=="plant" else {}
	if not spend_energy(float(request.energy_cost)):
		result.message="Sem energia. Aguarde um pouco."
		result.reason_code="no_energy"
		return result
	match tool:
		0: plot.tilled=true
		1:
			inventory[planting.seed_item]=count(str(planting.seed_item))-1
			plot.planted=true
			plot.crop_id=planting.id
			plot.age=0
			plot.regrowing=false
		2: plot.watered=true
	plots[key]=plot
	changed.emit()
	result.success=true
	result.message="Semente plantada • %d dias regados" % int(planting.growth_days) if tool==1 else "Terra preparada" if tool==0 else "Terra regada"
	return result

func sleep_day() -> void:
	if day>=MAX_DAY:
		notice.emit("O calendário chegou ao limite desta jornada.")
		return
	var gifts: Dictionary={}
	if animal and animal_fed: gifts["egg"]=2
	if pet:
		gifts["herb"]=2
		if (day+1)%3==0: gifts["relic"]=1
	if (day+1)%7==0: gifts["seed"]=4
	if not gifts.is_empty() and not _prepare_reward("daily:"+str(day+1),{"source":"daily","items":gifts,"money":0},true).success:
		notice.emit("Receba suas recompensas pendentes antes de avançar para o próximo dia.")
		return
	for key in plots:
		var p: Dictionary = _normalized_plot(plots[key])
		if bool(p.get("planted", false)) and Crops.in_season(str(p.crop_id),season_index()) and (bool(p.get("watered", false)) or is_raining()):
			p.age = mini(Crops.growth_target(p),int(p.get("age", 0)) + 1)
		p.watered = false
		plots[key]=p
	day += 1
	minutes = 420
	hp = max_hp()
	energy = max_energy()
	hunger = maxf(35, hunger - 15)
	talked_today.clear()
	gifted_today.clear()
	removed.clear()
	dungeon_state= DungeonState.empty()
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	outdoor_resource_hp.clear()
	for receipt: String in reward_receipts.keys():
		if not pending_rewards.has(receipt) and (receipt.begins_with("combat:") or receipt.begins_with("daily:") or receipt.begins_with("fishing:")): reward_receipts.erase(receipt)
	animal_fed = false
	if day % 7 == 0:
		notice.emit("Dia da feira: Célia deixou 4 sementes na sua caixa de correio.")
	else:
		notice.emit("Dia %d • Um novo começo. %s" % [day, "Chuva: seus canteiros serão regados." if is_raining() else "O sol espreita entre as folhas."])
	if not gifts.is_empty(): _commit_reward("daily:"+str(day),{"source":"daily","items":gifts,"money":0},true)
	changed.emit()
	save_game()

func is_raining() -> bool:
	return day % 4 == 0

func season_name() -> String:
	return SEASONS[season_index()]

func season_index() -> int:
	return int((day-1)/14.0)%4

func transfer_storage(house_id: String, item: String, amount: Variant, deposit: bool) -> bool:
	if house_id not in ["farm_house","marsh_house"] or (house_id=="marsh_house" and not pet): return false
	if not Content.ITEMS.has(item) or not _valid_nonnegative_integer(amount) or int(amount)<1: return false
	if deposit and item in ["old_chip","pet_token"]: return false
	var quantity:=int(amount)
	var chest: Dictionary=storage[house_id]
	var source_count: int=count(item) if deposit else int(chest.get(item,0))
	var target_count: int=int(chest.get(item,0)) if deposit else count(item)
	if quantity>source_count or target_count>MAX_COUNT-quantity: return false
	if deposit:
		inventory[item]=source_count-quantity
		chest[item]=target_count+quantity
	else:
		chest[item]=source_count-quantity
		inventory[item]=target_count+quantity
	changed.emit()
	return true

func time_text() -> String:
	return "%02d:%02d" % [int(minutes) / 60, int(minutes) % 60]

func repair_clovis() -> bool:
	if clovis or not flag("boss8"): return false
	var cost: Dictionary={"crystal":4,"iron":4,"fiber":6,"gear":1,"pet_token":1,"old_chip":1}
	if not _can_consume(cost): return false
	_consume_unchecked(cost)
	clovis = true
	flags["clovis"]=true
	changed.emit()
	return true

func adopt_pet() -> bool:
	if pet: return false
	if not flag("boss4"):
		notice.emit("Ema guarda a chave. Investigue primeiro o guardião do piso 4.")
		return false
	if not _can_consume({"wood":6,"fish":1}): return false
	# A pre-existing narrative token already fulfils its unique story purpose.
	_consume_unchecked({"wood":6,"fish":1})
	pet = true
	if count("pet_token")==0: _add_unchecked("pet_token",1)
	flags["pet"]=true
	changed.emit()
	return true

func shrine(kind: String) -> bool:
	if not clovis or flag("shrine_" + kind): return false
	var costs: Dictionary = {"leaves":{"turnip":3,"flower":2}, "water":{"fish":2}, "echoes":{"gear":1,"crystal":2}}
	if not costs.has(kind) or not _can_consume(costs[kind]): return false
	_consume_unchecked(costs[kind])
	flags["shrine_"+kind]=true
	changed.emit()
	return true

func donate_meals() -> bool:
	if not flag("lineage") or flag("community") or not _can_consume({"stew":3}): return false
	_consume_unchecked({"stew":3})
	flags["community"]=true
	changed.emit()
	return true

func deliver_side(q: Dictionary) -> bool:
	if not q.get("id") is String or q.id.is_empty() or q.id.length()>160 or not q.get("item") is String or q.item in ["old_chip","pet_token"]: return false
	if not _valid_nonnegative_integer(q.get("amount")) or int(q.amount)<1 or not _valid_nonnegative_integer(q.get("reward")): return false
	if not q.get("npc") is String or Social.profile(q.npc).is_empty() or str(q.get("xp_skill","nature")) not in skills: return false
	var id: String = q.id
	var cost: Dictionary={str(q.item):int(q.amount)}
	var reward: Dictionary={"source":"side","items":{},"money":int(q.reward)}
	if completed_sides.has(id) or not _can_consume(cost) or not _prepare_reward("side:"+id,reward,true).success: return false
	_consume_unchecked(cost)
	completed_sides[id] = true
	_commit_reward("side:"+id,reward,true)
	_apply_xp(str(q.get("xp_skill", "nature")), 25)
	relations[q.npc] = mini(100, int(relations.get(q.npc, 0)) + 10)
	changed.emit()
	return true

func _action_result(success: bool, code: String = "", message: String = "") -> Dictionary:
	return {"success":success,"reason_code":code,"message":message,"pending":false}

func buy_chicken_result() -> Dictionary:
	if animal: return _action_result(false,"already_owned","A galinha já mora aqui.")
	if money<90: return _action_result(false,"insufficient_money","São necessários 90 ouros para acolher a galinha.")
	money-=90
	animal=true
	changed.emit()
	return _action_result(true,"adopted","Uma nova moradora na fazenda.")

func feed_chicken_result() -> Dictionary:
	if not animal: return _action_result(false,"no_chicken","Acolha uma galinha antes de alimentá-la.")
	if animal_fed: return _action_result(false,"already_fed","A galinha já comeu hoje.")
	if not _can_consume({"seed":1}): return _action_result(false,"missing_seed","Separe uma semente de nabo para a galinha.")
	_consume_unchecked({"seed":1})
	animal_fed=true
	changed.emit()
	return _action_result(true,"fed","Có! Ela parece satisfeita.")

func take_computer_chip_result() -> Dictionary:
	if not flag("boss8") or clovis: return _action_result(false,"story_locked","Este circuito ainda faz parte de outra etapa da história.")
	if count("old_chip")>0 and flag("chip_taken"): return _action_result(true,"already_applied","O circuito já está guardado na mochila.")
	# A legacy chip_taken flag without the actual part must not strand repair.
	# Clovis' completed repair is the only authorized consumer of this circuit.
	if count("old_chip")==0: _add_unchecked("old_chip",1)
	flags["chip_taken"]=true
	changed.emit()
	return _action_result(true,"chip_recovered","Uma parte do começo vai ajudar alguém a despertar.")

func _capture_species(species_id: String) -> Dictionary:
	for species: Dictionary in Content.SPECIES:
		if species.id==species_id: return species
	return {}

func _add_capture_unchecked(category: String, amount: int) -> void:
	# These are lifetime statistics, not inventory slots. Saturation keeps an
	# earned capture collectible even when its historical counter reached MAX.
	inventory[category]=count(category)+amount
	collection[category]=mini(MAX_COUNT,int(collection.get(category,0))+amount)

func catch_insect_result(id: String, species_id: String) -> Dictionary:
	var species:=_capture_species(species_id)
	if id.is_empty() or id.length()>200 or DungeonState.is_dungeon_id(id) or Content.ITEMS.has(id) or species.is_empty() or species.category not in ["butterfly","firefly"]:
		return _action_result(false,"invalid_capture","Este inseto não é um alvo válido.")
	if removed.has(id): return _action_result(false,"already_removed","Este inseto já foi recolhido.")
	if removed.size()>=100000: return _action_result(false,"capture_limit","Descanse antes de continuar a coleção.")
	var category: String=species.category
	if count(category)>=MAX_COUNT: return _action_result(false,"inventory_full","Guarde ou venda parte dos insetos na mochila antes de recolher outro.")
	if energy<3: return _action_result(false,"low_energy","Respire um instante: a energia se recupera sozinha.")
	energy-=3
	action_rest=0.7
	removed[id]=true
	_add_capture_unchecked(category,1)
	collection[species_id]=mini(MAX_COUNT,int(collection.get(species_id,0))+1)
	_apply_xp("nature",18)
	changed.emit()
	return _action_result(true,"captured",str(species.name)+" registrado no caderno de campo.")

func fishing_status() -> Dictionary:
	# Called before charging the cast or advancing RNG. A full bag is allowed:
	# the earned fish can be held in the existing pending-reward ledger.
	if reward_receipts.size()>=100000 or pending_rewards.size()>=100000:
		return _action_result(false,"receipt_limit","Recolha recompensas pendentes e descanse antes de lançar a linha novamente.")
	return _action_result(true,"ready","")

func fishing_result(species_id: String, session_id: String) -> Dictionary:
	var species:=_capture_species(species_id)
	if species.is_empty() or species.category!="fish" or session_id.is_empty() or session_id.length()>200:
		return _action_result(false,"invalid_capture","Esta captura não é válida.")
	# The controller captures day + persisted RNG state before casting. A
	# repeated finish callback has the same receipt and cannot grant twice.
	var result:=_commit_reward("fishing:"+session_id,{"source":"fishing","items":{"fish":2},"money":0,"xp":{"fishing":20}},true)
	if result.success and result.reason_code!="already_applied":
		collection[species_id]=mini(MAX_COUNT,int(collection.get(species_id,0))+1)
		result.reason_code="caught_pending" if result.pending else "caught"
		result.message=str(species.name)+("! Espécie registrada; dois peixes aguardam espaço na mochila." if result.pending else "! Dois peixes na mochila; espécie registrada.")
		changed.emit()
	return result

func _valid_reward(reward: Variant, pending: bool = false) -> bool:
	if not reward is Dictionary or not reward.get("source") is String or reward.source not in ["combat","quest","side","story","daily","fishing"]: return false
	if not reward.get("items") is Dictionary or reward.items.size()>Content.ITEMS.size() or not _valid_nonnegative_integer(reward.get("money")): return false
	if reward.source=="fishing" and (reward.items.size()!=1 or not reward.items.has("fish") or reward.items.fish!=2 or int(reward.money)!=0 or reward.has("removed_id") or reward.has("flags") or (reward.has("xp") and reward.xp!={"fishing":20})): return false
	for key: Variant in reward:
		if not key is String or key not in (["source","items","money"] if pending else ["source","items","money","removed_id","xp","flags"]): return false
	for item: Variant in reward.items:
		if not item is String or not Content.ITEMS.has(item) or not _valid_nonnegative_integer(reward.items[item]) or int(reward.items[item])<1: return false
		if item in ["old_chip","pet_token"] and reward.source!="story": return false
	if reward.has("removed_id") and (not reward.removed_id is String or not _valid_current_dungeon_id(reward.removed_id)): return false
	for group: String in ["xp","flags"]:
		if not reward.get(group,{}) is Dictionary: return false
		for key: Variant in reward.get(group,{}):
			if not key is String or key.is_empty() or key.length()>200: return false
			var value: Variant=reward[group][key]
			if group=="xp" and (key not in ["combat","farming","mining","fishing","nature"] or not _valid_nonnegative_integer(value)): return false
			if group=="flags" and not value is bool and not _valid_nonnegative_integer(value): return false
	return true

func _reward_fits(reward: Dictionary) -> bool:
	if money>MAX_COUNT-int(reward.money): return false
	for item: String in reward.items:
		if reward.source=="fishing":
			if count(item)>MAX_COUNT-int(reward.items[item]): return false
		elif not _can_add(item,int(reward.items[item])): return false
	return true

func _deliver_reward_items(reward: Dictionary) -> void:
	for item: String in reward.items:
		if reward.source=="fishing": _add_capture_unchecked(item,int(reward.items[item]))
		else: _add_unchecked(item,int(reward.items[item]))

func _prepare_reward(receipt_id: String, reward: Dictionary, allow_pending: bool) -> Dictionary:
	if receipt_id.is_empty() or receipt_id.length()>400 or not _valid_reward(reward): return _action_result(false,"invalid_reward","Esta recompensa não é válida.")
	if reward_receipts.has(receipt_id):
		var repeated:=_action_result(true,"already_applied","")
		repeated.pending=pending_rewards.has(receipt_id)
		return repeated
	if reward_receipts.size()>=100000: return _action_result(false,"receipt_limit","Salve e volte ao próximo dia antes de receber outra recompensa.")
	var fits:=_reward_fits(reward)
	if not fits and (not allow_pending or pending_rewards.size()>=100000): return _action_result(false,"inventory_full","Guarde ou venda itens para liberar espaço para a recompensa.")
	var result:=_action_result(true)
	result.pending=not fits
	return result

func _commit_reward(receipt_id: String, reward: Dictionary, allow_pending: bool) -> Dictionary:
	var result:=_prepare_reward(receipt_id,reward,allow_pending)
	if not result.success or result.reason_code=="already_applied": return result
	reward_receipts[receipt_id]=true
	if result.pending:
		pending_rewards[receipt_id]={"source":str(reward.source),"items":reward.items.duplicate(true),"money":int(reward.money)}
	else:
		_deliver_reward_items(reward)
		money+=int(reward.money)
	if reward.has("removed_id"): _mark_dungeon_removed(str(reward.removed_id))
	for skill: String in reward.get("xp",{}): _apply_xp(skill,int(reward.xp[skill]))
	for key: String in reward.get("flags",{}): flags[key]=reward.flags[key]
	return result

func grant_reward(receipt_id: String, reward: Dictionary, allow_pending: bool = true) -> Dictionary:
	var result:=_commit_reward(receipt_id,reward,allow_pending)
	if result.success and result.reason_code!="already_applied": changed.emit()
	return result

func claim_pending_rewards() -> Dictionary:
	var claimed:=0
	for receipt: String in pending_rewards.keys():
		var reward: Dictionary=pending_rewards[receipt]
		if not _reward_fits(reward): continue
		_deliver_reward_items(reward)
		money+=int(reward.money)
		pending_rewards.erase(receipt)
		claimed+=1
	if claimed>0: changed.emit()
	var result:=_action_result(claimed>0,"claimed" if claimed>0 else "inventory_full" if not pending_rewards.is_empty() else "nothing_pending","Recompensas guardadas na mochila." if claimed>0 else "Libere espaço na mochila e no saldo para receber o restante." if not pending_rewards.is_empty() else "Não há recompensas pendentes.")
	result["claimed"]=claimed
	result.pending=not pending_rewards.is_empty()
	return result

func current_dungeon_namespace() -> String:
	if region!="mine": return ""
	return DungeonState.identity(world_seed,day,int(flags.get("current_floor",1)),bool(flags.get("endless_run",false)))

func register_dungeon_floor(data: Dictionary, floor_index: int, endless: bool) -> Dictionary:
	var namespace_id:=DungeonState.identity(world_seed,day,floor_index,endless)
	var result: Dictionary={"valid":false,"namespace":namespace_id,"reason_code":"incompatible_floor","message":"Este piso mudou. Retorne à entrada para iniciar uma exploração segura."}
	if floor_index<1 or floor_index>1000000 or (not endless and floor_index>12): return result
	if int(data.get("generator_version",-1))!=Generator.GENERATOR_VERSION or int(dungeon_state.generator_version)!=Generator.GENERATOR_VERSION: return result
	var expected: Dictionary=Generator.generate(world_seed+day*997,floor_index,endless)
	if DungeonState.digest(data)!=DungeonState.digest(expected): return result
	var instances: Dictionary=dungeon_state.instances
	if instances.has(namespace_id) and instances[namespace_id].layout_digest!=DungeonState.digest(data): return result
	if not instances.has(namespace_id):
		if instances.size()>=DungeonState.MAX_INSTANCES:
			result.reason_code="instance_limit"
			result.message="Descanse antes de iniciar mais pisos nesta expedição."
			return result
		instances[namespace_id]=DungeonState.make_record(world_seed,day,floor_index,endless,data)
	_dungeon_ids_cache[namespace_id]=DungeonState.legacy_ids(data,day,floor_index,endless)
	_dungeon_kinds_cache[namespace_id]=DungeonState.resource_kinds(data,day,floor_index,endless)
	# Flat IDs remain a compatibility projection of this one namespace, never
	# the authority for a different seed/version/floor. Legacy conversion is
	# performed by the migration before projecting any floor.
	for id: String in removed.keys():
		if DungeonState.is_dungeon_id(id): removed.erase(id)
	for id: String in instances[namespace_id].removed: removed[id]=true
	result.valid=true
	result.reason_code=""
	result.message=""
	return result

func _valid_current_dungeon_id(id: String) -> bool:
	var namespace_id:=current_dungeon_namespace()
	if not dungeon_state.instances.has(namespace_id): return false
	if not _dungeon_ids_cache.has(namespace_id):
		var record: Dictionary=dungeon_state.instances[namespace_id]
		var data: Dictionary=Generator.generate(int(record.seed),int(record.floor),record.endless)
		_dungeon_ids_cache[namespace_id]=DungeonState.legacy_ids(data,int(record.day),int(record.floor),record.endless)
		_dungeon_kinds_cache[namespace_id]=DungeonState.resource_kinds(data,int(record.day),int(record.floor),record.endless)
	return _dungeon_ids_cache[namespace_id].has(id)

func _mark_dungeon_removed(id: String) -> void:
	var record: Dictionary=dungeon_state.instances[current_dungeon_namespace()]
	record.resource_hp.erase(id)
	record.removed[id]=true
	removed[id]=true

func mark_dungeon_removed(id: String) -> bool:
	if not _valid_current_dungeon_id(id): return false
	if removed.get(id,false): return true
	_mark_dungeon_removed(id)
	changed.emit()
	return true

func get_resource_hp(id: String, default_hp: int) -> int:
	if DungeonState.is_dungeon_id(id):
		var record: Dictionary=dungeon_state.instances.get(current_dungeon_namespace(),{})
		if record.get("removed",{}).get(id,false): return 0
		return int(record.get("resource_hp",{}).get(id,default_hp))
	if removed.get(id,false): return 0
	return int(outdoor_resource_hp.get(id,default_hp))

func _store_resource_hp(id: String, remaining_hp: int) -> void:
	if DungeonState.is_dungeon_id(id):
		if remaining_hp<=0: _mark_dungeon_removed(id)
		else: dungeon_state.instances[current_dungeon_namespace()].resource_hp[id]=remaining_hp
	else:
		if remaining_hp<=0:
			outdoor_resource_hp.erase(id)
			removed[id]=true
		else: outdoor_resource_hp[id]=remaining_hp

func register_resource_damage(id: String, remaining_hp: int) -> bool:
	if id.is_empty() or id.length()>200 or remaining_hp<0 or remaining_hp>1000000: return false
	var previous: int=int(outdoor_resource_hp.get(id,0))
	if DungeonState.is_dungeon_id(id):
		if not id.begins_with("ore:") or not _valid_current_dungeon_id(id): return false
		previous=get_resource_hp(id,int(_dungeon_ids_cache[current_dungeon_namespace()][id]))
	if previous<=0 or remaining_hp>=previous: return false
	_store_resource_hp(id,remaining_hp)
	changed.emit()
	return true

func resource_action_result(target: Dictionary, strength: int, energy_cost: float) -> Dictionary:
	var result:=_action_result(false,"invalid_resource","Este recurso não está disponível.")
	result["remaining_hp"]=0
	result["depleted"]=false
	result["rewards"]={}
	if not target.get("id") is String or target.id.is_empty() or target.id.length()>200 or not target.get("kind") is String: return result
	var id: String=target.id
	var kind: String=target.kind
	if kind not in ["wood","stone","fiber","herb","flower","copper","iron","crystal","chest"] or strength<1 or strength>1000000 or not is_finite(energy_cost) or energy_cost<0 or energy_cost>1000000: return result
	if not _valid_nonnegative_integer(target.get("hp",1),1000000) or int(target.get("hp",1))<1: return result
	result.remaining_hp=int(target.get("hp",1))
	if DungeonState.is_dungeon_id(id) and not _valid_current_dungeon_id(id): return result
	if DungeonState.is_dungeon_id(id) and _dungeon_kinds_cache[current_dungeon_namespace()].get(id,"")!=kind: return result
	var hp_before:=get_resource_hp(id,int(target.get("hp",1)))
	if hp_before<=0 or removed.get(id,false):
		result.reason_code="depleted_resource"
		return result
	var remaining_hp:=maxi(0,hp_before-strength)
	var rewards: Dictionary={"source":"story","items":{},"money":0}
	if remaining_hp==0:
		if kind=="chest": rewards.items={"relic":1,"stew":1}; rewards.money=30
		else: rewards.items[kind]=2 if kind in ["wood","stone","fiber"] else 1
		if not _reward_fits(rewards):
			result.reason_code="inventory_full"
			result.message="Libere espaço na mochila ou no saldo antes de recolher este recurso."
			return result
	if energy<energy_cost:
		result.reason_code="no_energy"
		result.message="Sem energia. Aguarde um pouco."
		return result
	energy-=energy_cost
	action_rest=0.7
	_store_resource_hp(id,remaining_hp)
	if remaining_hp==0:
		for item: String in rewards.items: _add_unchecked(item,int(rewards.items[item]))
		money+=int(rewards.money)
		if kind!="chest": _apply_xp("mining" if kind in ["stone","copper","iron","crystal"] else "nature",8)
	changed.emit()
	result.success=true
	result.reason_code=""
	result.message="Baú antigo • relíquia, ensopado e 30 ouros" if kind=="chest" else "Recurso recolhido." if remaining_hp==0 else ""
	result.remaining_hp=remaining_hp
	result.depleted=remaining_hp==0
	result.rewards=rewards if remaining_hp==0 else {}
	return result

func pack() -> Dictionary:
	var saved_plots: Dictionary={}
	for key: String in plots: saved_plots[key]=_normalized_plot(plots[key])
	return {"version":SAVE_VERSION,"world_seed":world_seed,"day":day,"minutes":minutes,"money":money,"hp":hp,"energy":energy,"hunger":hunger,"quest_index":quest_index,"region":region,"player_pos":[player_pos.x,player_pos.y],"inventory":inventory,"skills":skills,"flags":flags,"relations":relations,"talked_today":talked_today,"gifted_today":gifted_today,"social_events":social_events,"plots":saved_plots,"selected_seed":selected_seed,"storage":storage,"collection":collection,"completed_sides":completed_sides,"removed":removed,"dungeon_state":dungeon_state,"outdoor_resource_hp":outdoor_resource_hp,"pending_rewards":pending_rewards,"reward_receipts":reward_receipts,"equipment":equipment,"house_level":house_level,"animal":animal,"animal_fed":animal_fed,"pet":pet,"clovis":clovis,"play_seconds":play_seconds,"food_buff":food_buff,"rng_state":str(rng.state)}

func unpack(data: Dictionary) -> bool:
	if not _validate_save_data(data): return false
	# Validation completes before applying any field, so malformed saves are atomic.
	var migrated: Dictionary=_migrate_save_data(data)
	if not DungeonState.valid(migrated.dungeon_state,int(migrated.world_seed),int(migrated.day)) or not DungeonState.compatible(migrated.dungeon_state): return false
	var pos: Array = migrated.player_pos
	for key in ["world_seed","day","minutes","money","hp","energy","hunger","quest_index","region","inventory","skills","flags","relations","talked_today","gifted_today","social_events","plots","selected_seed","storage","collection","completed_sides","removed","dungeon_state","outdoor_resource_hp","pending_rewards","reward_receipts","equipment","house_level","animal","animal_fed","pet","clovis","play_seconds","food_buff"]:
		set(key,migrated[key].duplicate(true) if migrated[key] is Dictionary else migrated[key])
	player_pos = Vector2(float(pos[0]), float(pos[1]))
	rng.seed = world_seed
	rng.state = int(migrated.rng_state)
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	action_rest = 0.0
	loaded = true
	changed.emit()
	return true

func _migrate_save_data(data: Dictionary) -> Dictionary:
	var result: Dictionary=data.duplicate(true)
	var old_version:=int(result.version)
	if int(result.version)==1:
		result.selected_seed="seed"
		result.storage={"farm_house":{},"marsh_house":{}}
		for key: String in result.plots:
			var plot: Dictionary=_normalized_plot(result.plots[key])
			# Old ripe turnips could keep accumulating age while left in the soil.
			plot.age=mini(2,int(plot.age)) if plot.planted else 0
			result.plots[key]=plot
	if old_version<3:
		result.gifted_today={}
		result.social_events={}
	if old_version<4:
		result["dungeon_state"]=DungeonState.empty()
		result["outdoor_resource_hp"]={}
		result["pending_rewards"]={}
		result["reward_receipts"]={}
		for id: String in result.removed:
			if not DungeonState.is_dungeon_id(id) or not result.removed[id]: continue
			var parts:=id.split(":")
			if parts.size()!=5 or not parts[1].is_valid_int() or not parts[2].is_valid_int() or parts[3] not in ["true","false"] or not parts[4].is_valid_int(): continue
			var legacy_day:=int(parts[1])
			var legacy_floor:=int(parts[2])
			var legacy_endless: bool=parts[3]=="true"
			if legacy_day<1 or legacy_day>int(result.day) or legacy_floor<1 or legacy_floor>1000000 or (not legacy_endless and legacy_floor>12): continue
			var namespace_id:=DungeonState.identity(int(result.world_seed),legacy_day,legacy_floor,legacy_endless)
			var generated: Dictionary=Generator.generate(int(result.world_seed)+legacy_day*997,legacy_floor,legacy_endless)
			if not DungeonState.legacy_ids(generated,legacy_day,legacy_floor,legacy_endless).has(id): continue
			if not result.dungeon_state.instances.has(namespace_id): result.dungeon_state.instances[namespace_id]=DungeonState.make_record(int(result.world_seed),legacy_day,legacy_floor,legacy_endless,generated)
			result.dungeon_state.instances[namespace_id].removed[id]=true
	result.version=SAVE_VERSION
	if result.region=="marsh_house" and not result.pet:
		result.region="farm"
		result.player_pos=[800,700]
	return result

func _valid_number(value: Variant, minimum: float, maximum: float) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum

func _valid_nonnegative_integer(value: Variant, maximum: float = 1000000000.0) -> bool:
	return _valid_number(value, 0, maximum) and float(value) == floor(float(value))

func _validate_save_data(data: Dictionary) -> bool:
	for required: String in ["version","world_seed","day","minutes","money","hp","energy","hunger","quest_index","region","player_pos","inventory","skills","flags","relations","talked_today","plots","collection","completed_sides","removed","equipment","house_level","animal","animal_fed","pet","clovis","play_seconds","food_buff","rng_state"]:
		if not data.has(required): return false
	if not _valid_nonnegative_integer(data.get("version", -1)) or int(data.version) not in [1,2,3,SAVE_VERSION]:
		return false
	var version:=int(data.version)
	if version>=2:
		if not data.get("selected_seed") is String or Crops.from_seed(data.selected_seed).is_empty(): return false
		if not _valid_storage(data.get("storage")): return false
	var integer_bounds: Dictionary = {"world_seed":[-9007199254740991.0,9007199254740991.0], "day":[1,MAX_DAY], "money":[0,1000000000], "quest_index":[0,Content.QUESTS.size()], "equipment":[0,3], "house_level":[0,2]}
	for key: String in integer_bounds:
		if data.has(key):
			var limits: Array = integer_bounds[key]
			if not _valid_number(data[key], limits[0], limits[1]) or float(data[key]) != floor(float(data[key])):
				return false
	var float_bounds: Dictionary = {"minutes":[0,1440], "hp":[0,10000], "energy":[0,10000], "hunger":[0,100], "play_seconds":[0,1000000000], "food_buff":[0,1000000]}
	for key: String in float_bounds:
		if data.has(key) and not _valid_number(data[key], float_bounds[key][0], float_bounds[key][1]):
			return false
	for key: String in ["animal","animal_fed","pet","clovis"]:
		if data.has(key) and not data[key] is bool: return false
	if not data.region is String or data.region not in ["farm","farm_house","marsh_house","town","forest","lake","marsh","stone","grove","mine"]:
		return false
	var pos: Variant = data.get("player_pos", [800,700])
	if not pos is Array or pos.size() != 2 or not _valid_number(pos[0], 0, 1000000) or not _valid_number(pos[1], 0, 1000000):
		return false
	for group: String in ["inventory","skills","flags","relations","talked_today","plots","collection","completed_sides","removed"]:
		if not data.get(group, {}) is Dictionary: return false
		var entries: Dictionary = data.get(group, {})
		if entries.size() > 100000: return false
		for key: Variant in entries:
			if not key is String or key.length() > 200: return false
			var value: Variant = entries[key]
			match group:
				"inventory", "skills", "collection":
					if not _valid_nonnegative_integer(value): return false
					if group=="inventory" and not Content.ITEMS.has(key): return false
				"relations":
					if Social.profile(key).is_empty() or not _valid_nonnegative_integer(value, 100): return false
				"talked_today":
					if Social.profile(key).is_empty() or not value is bool: return false
				"completed_sides", "removed":
					if not value is bool: return false
				"flags":
					if not value is bool and not _valid_nonnegative_integer(value): return false
				"plots":
					var coordinates: PackedStringArray = key.split(",")
					if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int(): return false
					if key!="%d,%d" % [int(coordinates[0]),int(coordinates[1])]: return false
					if not _valid_nonnegative_integer(int(coordinates[0]),1000000) or not _valid_nonnegative_integer(int(coordinates[1]),1000000): return false
					if not _valid_plot(value,version): return false
	if version>=3 and not _valid_social_state(data): return false
	if version>=4 and not _valid_v4_state(data): return false
	if data.has("rng_state") and (not data.rng_state is String or not data.rng_state.is_valid_int()):
		return false
	var rng_text: String = data.rng_state
	var rng_digits: String = rng_text.substr(1) if rng_text.begins_with("-") else rng_text
	var rng_limit: String = "9223372036854775808" if rng_text.begins_with("-") else "9223372036854775807"
	if rng_digits.length() > 19 or (rng_digits.length() == 19 and rng_digits.casecmp_to(rng_limit) > 0): return false
	if str(int(data.rng_state)) != data.rng_state: return false
	return true

func _valid_v4_state(data: Dictionary) -> bool:
	if not DungeonState.valid(data.get("dungeon_state"),int(data.world_seed),int(data.day)): return false
	for field: String in ["outdoor_resource_hp","pending_rewards","reward_receipts"]:
		if not data.get(field) is Dictionary or data[field].size()>100000: return false
	for id: Variant in data.outdoor_resource_hp:
		if not id is String or id.is_empty() or id.length()>200 or DungeonState.is_dungeon_id(id) or data.removed.get(id,false): return false
		if not _valid_nonnegative_integer(data.outdoor_resource_hp[id],1000000) or int(data.outdoor_resource_hp[id])<1: return false
	for receipt: Variant in data.reward_receipts:
		if not receipt is String or receipt.is_empty() or receipt.length()>400 or not data.reward_receipts[receipt] is bool or not data.reward_receipts[receipt]: return false
	for receipt: Variant in data.pending_rewards:
		if not receipt is String or not data.reward_receipts.get(receipt,false) or not _valid_reward(data.pending_rewards[receipt],true): return false
		var reward: Dictionary=data.pending_rewards[receipt]
		if reward.items.is_empty() and int(reward.money)==0: return false
	return true

func _valid_social_state(data: Dictionary) -> bool:
	if not data.get("gifted_today") is Dictionary or not data.get("social_events") is Dictionary: return false
	if data.gifted_today.size()>Social.ids().size(): return false
	for npc: Variant in data.gifted_today:
		if not npc is String or Social.profile(npc).is_empty(): return false
		if not data.gifted_today[npc] is bool or not data.gifted_today[npc]: return false
		if npc=="clovis" and not data.clovis: return false
	var known_events: Dictionary={}
	for npc: String in Social.ids():
		var prior_completed:=true
		for event: Dictionary in Social.events(npc):
			var event_id: String=event.id
			known_events[event_id]=true
			if data.social_events.has(event_id):
				if not prior_completed or (npc=="clovis" and not data.clovis): return false
				if int(data.relations.get(npc,0))<int(event.friendship): return false
				if not _valid_nonnegative_integer(data.social_events[event_id],event.choices.size()-1): return false
			else:
				prior_completed=false
	if data.social_events.size()>known_events.size(): return false
	for event_id: Variant in data.social_events:
		if not event_id is String or not known_events.has(event_id): return false
	return true

func _valid_plot(value: Variant, version: int) -> bool:
	if not value is Dictionary: return false
	var fields: Array[String]=["tilled","planted","watered","age"]
	if version>=2: fields.append_array(["crop_id","regrowing"])
	if value.size()!=fields.size(): return false
	for field: String in fields:
		if not value.has(field): return false
	for field: String in ["tilled","planted","watered"]:
		if not value[field] is bool: return false
	if not _valid_nonnegative_integer(value.age): return false
	if not value.tilled and (value.planted or value.watered): return false
	if not value.planted and int(value.age)!=0: return false
	if version==1: return true
	if not value.crop_id is String or not value.regrowing is bool: return false
	if not value.planted: return value.crop_id.is_empty() and not value.regrowing
	var crop: Dictionary=Crops.definition(value.crop_id)
	if crop.is_empty(): return false
	if value.regrowing and int(crop.regrow_days)<=0: return false
	return int(value.age)<=Crops.growth_target(value)

func _valid_storage(value: Variant) -> bool:
	if not value is Dictionary or value.size()!=2: return false
	for house_id: String in ["farm_house","marsh_house"]:
		if not value.get(house_id) is Dictionary: return false
		var chest: Dictionary=value[house_id]
		if chest.size()>Content.ITEMS.size(): return false
		for item: Variant in chest:
			if not item is String or not Content.ITEMS.has(item) or item in ["pet_token","old_chip"]: return false
			if not _valid_nonnegative_integer(chest[item]): return false
	return true

func _read_save_data(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK: return {}
	return parser.data if parser.data is Dictionary else {}

func save_game(path: String = SAVE_PATH) -> bool:
	if path == SAVE_PATH and not save_override.is_empty(): path = save_override
	last_save_result=_action_result(false,"write_failed","Não foi possível salvar: verifique espaço e permissão.")
	if _future_save(_read_save_data(path)) or _future_save(_read_save_data(path+".bak")):
		last_save_result=_action_result(false,"future_version","Este progresso foi criado por uma versão mais recente. O arquivo foi preservado.")
		notice.emit(last_save_result.message)
		return false
	# Validate exactly the JSON representation that will reach the filesystem.
	# Native StringName dictionary keys serialize to ordinary JSON object keys;
	# a stricter in-memory key-type check would reject otherwise valid old callers.
	var encoded:=JSON.stringify(pack(),"",true,true)
	var snapshot: Dictionary=JSON.parse_string(encoded)
	if not _validate_save_data(snapshot) or not DungeonState.compatible(snapshot.dungeon_state):
		last_save_result=_action_result(false,"invalid_state","O progresso atual não pôde ser validado. Seu arquivo anterior foi preservado.")
		notice.emit(last_save_result.message)
		return false
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		notice.emit("Não foi possível salvar: verifique espaço e permissão.")
		return false
	file.store_string(encoded)
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK or not _validate_save_data(_read_save_data(temp)):
		notice.emit("Salvamento incompleto. Seu progresso anterior foi preservado.")
		return false
	# Never replace a good recovery copy with an already corrupted primary.
	if FileAccess.file_exists(path) and _validate_save_data(_read_save_data(path)):
		if DirAccess.copy_absolute(path, path + ".bak") != OK:
			notice.emit("Não foi possível preservar a cópia de segurança.")
			return false
	var err := DirAccess.rename_absolute(temp, path)
	if err != OK:
		notice.emit("Falha ao concluir salvamento. A cópia anterior foi preservada.")
		return false
	last_save_result=_action_result(true,"saved","Progresso salvo.")
	return true

func checkpoint(reason: String = "manual") -> Dictionary:
	# Uses Godot's platform user filesystem. The scene owns pose synchronization
	# and lifecycle notifications; this boundary performs no desktop-only calls.
	save_game()
	var result: Dictionary=last_save_result.duplicate(true)
	result["trigger"]=reason
	return result

func _future_save(data: Dictionary) -> bool:
	return _valid_nonnegative_integer(data.get("version",-1)) and int(data.version)>SAVE_VERSION

func _recover_generator(data: Dictionary, source_path: String) -> Dictionary:
	var original_hash:=FileAccess.get_sha256(source_path)
	var preserved:=source_path+".generator-recovery-"+original_hash.substr(0,16)+".json"
	if DirAccess.dir_exists_absolute(preserved): return {}
	if FileAccess.file_exists(preserved):
		if FileAccess.get_sha256(preserved)!=original_hash: return {}
	elif DirAccess.copy_absolute(source_path,preserved)!=OK or FileAccess.get_sha256(preserved)!=original_hash:
		return {}
	var recovered:=data.duplicate(true)
	recovered.region="stone"
	recovered.player_pos=[1184,312]
	recovered.flags["current_floor"]=1
	recovered.flags["endless_run"]=false
	recovered.dungeon_state=DungeonState.empty()
	for id: String in recovered.removed.keys():
		if DungeonState.is_dungeon_id(id): recovered.removed.erase(id)
	for receipt: String in recovered.reward_receipts.keys():
		if not receipt.begins_with("combat:"): continue
		recovered.reward_receipts.erase(receipt)
		if recovered.pending_rewards.has(receipt):
			# The source receipt already permits400characters. Hash it rather than
			# lengthening it past the schema limit during an otherwise safe load.
			var archived:="recovery:"+original_hash.substr(0,16)+":"+receipt.sha256_text()
			recovered.pending_rewards[archived]=recovered.pending_rewards[receipt]
			recovered.pending_rewards.erase(receipt)
			recovered.reward_receipts[archived]=true
	last_load_result=_action_result(true,"generator_recovered","O formato da mina mudou. Seu arquivo foi preservado e você voltou à entrada com seus itens e progresso.")
	last_load_result["preserved_path"]=preserved
	return recovered

func load_game(path: String = SAVE_PATH) -> bool:
	if path == SAVE_PATH and not save_override.is_empty(): path = save_override
	last_load_result=_action_result(false,"invalid_save","Não foi possível carregar este progresso.")
	for candidate in [path, path + ".bak"]:
		if not FileAccess.file_exists(candidate): continue
		var parsed: Dictionary = _read_save_data(candidate)
		if _future_save(parsed):
			last_load_result=_action_result(false,"future_version","Este progresso precisa de uma versão mais recente do jogo. Nenhum arquivo foi alterado.")
			notice.emit(last_load_result.message)
			return false
		if not _validate_save_data(parsed): continue
		var migrated:=_migrate_save_data(parsed)
		if not DungeonState.valid(migrated.dungeon_state,int(migrated.world_seed),int(migrated.day)): continue
		if not DungeonState.compatible(migrated.dungeon_state):
			migrated=_recover_generator(migrated,candidate)
			if migrated.is_empty():
				last_load_result=_action_result(false,"recovery_failed","Não foi possível preservar o arquivo original. Libere espaço antes de recuperar esta exploração.")
				notice.emit(last_load_result.message)
				return false
		if unpack(migrated):
			if last_load_result.reason_code!="generator_recovered": last_load_result=_action_result(true,"backup_recovered" if candidate!=path else "loaded","Progresso recuperado da cópia de segurança." if candidate!=path else "Progresso carregado.")
			if last_load_result.reason_code!="loaded": notice.emit(last_load_result.message)
			return true
	return false

func has_save() -> bool:
	var path: String = save_override if not save_override.is_empty() else SAVE_PATH
	for candidate: String in [path,path+".bak"]:
		var data:=_read_save_data(candidate)
		if _future_save(data): return false
		if _validate_save_data(data): return true
	return false
