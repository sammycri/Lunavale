extends Node
## Authoritative simulation. Presentation never owns inventory or quest state.
signal changed
signal notice(message: String)
signal milestone(title: String, lines: Array)

const Content = preload("res://scripts/content.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
const Recipes = preload("res://scripts/recipe_catalog.gd")
const FarmSupplies := preload("res://scripts/farm_supplies.gd")
const Farmstead := preload("res://scripts/e3_farmstead.gd")
const Woodland := preload("res://scripts/woodland.gd")
const FarmHen := preload("res://scripts/farm_hen.gd")
const ValeWeather := preload("res://scripts/vale_weather.gd")
const FieldExhibits := preload("res://scripts/e4_field_exhibits.gd")
const HomeDecor := preload("res://scripts/e4_home_decor.gd")
const FestivalLedger := preload("res://scripts/festivals/ledger.gd")
const ToolRules = preload("res://scripts/tool_action_rules.gd")
const Social = preload("res://scripts/social_catalog.gd")
const DungeonState = preload("res://scripts/dungeon_persistence.gd")
const Generator = preload("res://scripts/generation/dungeon_generator_v1.gd")
const Explorations = preload("res://scripts/generation/dungeon_exploration_state.gd")
const FloorView = preload("res://scripts/generation/dungeon_floor_view.gd")
const BlueChamber := preload("res://scripts/aurora_blue_chamber.gd")
const Waters := preload("res://scripts/e4_water_shrine.gd")
const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const Leaves := preload("res://scripts/e4_leaves_shrine.gd")
const AuroraCore := preload("res://scripts/aurora_core.gd")
const SAVE_VERSION := 5
const SKILL_LEVEL_CAP := 10
const XP_LEVEL_SCALE := 15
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
var farm_sprinklers: Dictionary = {}
var woodland_trees: Dictionary = {}
var _irrigated_cells: Dictionary = {}
var selected_seed: String = "seed"
var storage: Dictionary = {"farm_house":{},"marsh_house":{}}
var collection: Dictionary = {}
var completed_sides: Dictionary = {}
var removed: Dictionary = {}
var dungeon_state: Dictionary = Explorations.empty(world_seed,day)
var outdoor_resource_hp: Dictionary = {}
var pending_rewards: Dictionary = {}
## Physical piles reference the same receipt and reserved inventory quantities.
var ground_reward_locations: Dictionary = {}
var preview_resident_positions: Dictionary = {}
const GROUND_REWARD_REGIONS := ["farm","town","forest","lake","marsh","stone","grove","mine"]
const GROUND_PICKUP_RADIUS := 26.0
var reward_receipts: Dictionary = {}
## Transient diagnostic status: never serialized or used as progression.
var last_load_result: Dictionary = {}
var last_save_result: Dictionary = {}
var _dungeon_ids_cache: Dictionary = {}
var _dungeon_kinds_cache: Dictionary = {}
var _dungeon_context_cache: Dictionary = {}
# Deep private attestation of the last fully validated dungeon state.
var _validated_dungeon_state: Dictionary = {}
var equipment: int = 0
var equipment_levels: Dictionary = {}
var inventory_order: Array = []
var house_level: int = 0
var home_decor: Dictionary = {}
var _festival_book := FestivalLedger.new()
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
## Additional region IDs supplied by an isolated preview.
var preview_save_regions := PackedStringArray()
const CLOVIS_REPAIR_COST := {"crystal": 4, "iron": 4, "fiber": 6, "gear": 1, "pet_token": 1, "old_chip": 1}
const DEFAULT_SHORTCUTS := ["hoe", "seed", "watering", "pickaxe", "sword", "rod", "net"]
const GEAR_UPGRADES := {
	"pickaxe": [
		{"items": {"copper": 2, "wood": 2}, "money": 40},
		{"items": {"iron": 3, "wood": 2}, "money": 80},
		{"items": {"crystal": 3, "gear": 1}, "money": 120},
	],
	"sword": [
		{"items": {"copper": 2, "wood": 1}, "money": 35},
		{"items": {"iron": 2, "wood": 2}, "money": 70},
		{"items": {"crystal": 3, "gear": 1}, "money": 105},
	],
	"protection": [
		{"items": {"copper": 1, "fiber": 2}, "money": 25},
		{"items": {"iron": 1, "fiber": 4}, "money": 50},
		{"items": {"crystal": 2, "fiber": 6}, "money": 75},
	],
}
const PREVIEW_RESIDENT_AREAS := {
	"celia": ["town", "celia_house"],
	"bento": ["town", "bento_workshop", "stone"],
	"iara": ["lake", "iara_shop", "lake_sisters_home"],
	"nilo": ["town", "nilo_shop"],
	"flora": ["grove", "flora_conservatory"],
	"otavio": ["stone", "otavio_station", "quarry_boarding_house"],
	"rony": ["marsh", "rony_shelter", "forest", "town", "stone"],
	"ema": ["marsh", "marsh_house", "ema_home"],
	"dora": ["town", "dora_kitchen", "forest", "marsh"],
	"mara": ["stone", "mara_workshop"],
	"amelia": ["town", "amelia_archive", "amelia_home"],
	"lia": ["forest", "lia_field_room", "grove"],
	"nara": ["lake", "lake_boat_workshop", "lake_sisters_home"],
	"gaspar": ["lake", "lake_boat_workshop", "lake_tavern"],
	"sora": ["lake", "sora_observatory"],
	"davi": ["marsh", "davi_workshop"],
	"joana": ["marsh", "joana_post"],
	"rui": ["stone", "rui_depot", "quarry_boarding_house"],
	"caio": ["grove", "verdelume_apiary"],
	"ines": ["grove", "verdelume_apiary", "ines_home"],
	"teo": ["town", "community_school", "amelia_archive", "dora_kitchen"],
	"sol": ["forest", "sol_shelter", "town", "lake", "grove"],
	"baltazar": ["town", "lunavale_post", "lake"],
	"clovis": ["stone", "clovis_workshop"],
}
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
	farm_sprinklers = {}
	woodland_trees = {}
	_irrigated_cells.clear()
	selected_seed = "seed"
	storage = {"farm_house":{},"marsh_house":{}}
	collection = {}
	completed_sides = {}
	removed = {}
	dungeon_state = Explorations.empty(world_seed,day)
	outdoor_resource_hp = {}
	pending_rewards = {}
	ground_reward_locations = {}
	preview_resident_positions.clear()
	reward_receipts = {}
	last_load_result = {}
	last_save_result = {}
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	_dungeon_context_cache.clear()
	_validated_dungeon_state=dungeon_state.duplicate(true)
	equipment = 0
	equipment_levels = {}
	inventory_order = []
	house_level = 0
	home_decor = {}
	_festival_book.install({})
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
	return 100.0 + gear_tier("protection") * 20.0 + combat_life_bonus()

func max_energy() -> float:
	return 100.0 + house_level * 15 + (20 if food_buff > 0 else 0)

func level(skill: String) -> int:
	return mini(SKILL_LEVEL_CAP, int(sqrt(float(skills.get(skill, 0)) / XP_LEVEL_SCALE)))

func skill_progress(skill: String) -> Dictionary:
	var rank := level(skill)
	var threshold := XP_LEVEL_SCALE * rank * rank
	var target := XP_LEVEL_SCALE * (rank + 1) * (rank + 1)
	return {"name":skill_name(skill), "level":rank, "xp":int(skills.get(skill, 0)) - threshold,
		"next_xp":target - threshold if rank < SKILL_LEVEL_CAP else 0}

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
	return (14.0 + gear_tier("sword") * 8 + combat_damage_bonus() + (4 if food_buff > 0 else 0)) * (0.8 if hunger < 15 else 1.0)

func combat_damage_bonus() -> float:
	return level("combat") * 1.4

func combat_life_bonus() -> int:
	return level("combat") * 4

func extra_crop_chance() -> float:
	return level("farming") * 0.045

func mining_force() -> int:
	return 1 + gear_tier("pickaxe") + mining_force_bonus()

func mining_force_bonus() -> int:
	return floori(level("mining") / 3.0)

func forage_bonus() -> int:
	return floori(level("nature") / 4.0)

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
		"mine8": return clovis_workshop_ready()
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

const QUEST_REWARD_MONEY := 40
const LINEAGE_LEAD := "e3_lineage_lead"
const COMMUNITY_PORTIONS := 3
const COMMUNITY_PORTIONS_FLAG := "e3_community_portions"
const SIDE_REQUEST_XP := 25

func complete_quest(show_dialogue: bool = true) -> bool:
	if not quest_ready() or quest_index >= Content.QUESTS.size():
		return false
	var q: Dictionary = current_quest()
	var receipt: String="quest:"+str(quest_index)
	var reward: Dictionary={"source":"quest","items":{},"money":QUEST_REWARD_MONEY}
	if not _prepare_reward(receipt,reward,true).success: return false
	quest_index += 1
	_commit_reward(receipt,reward,true)
	if show_dialogue:
		var lines: Array = q.get("dialogue", [])
		if q.condition == "mine8" and flags.has(BlueChamber.PHASE_FLAG):
			lines = ["O guincho levou Clóvis à Oficina de Reparos de Pedra Clara.",
				"A placa da Câmara o chamava de mediador. A bancada vai ajudar a descobrir o que ele ainda lembra."]
		milestone.emit(q.title, lines)
	changed.emit()
	save_game()
	return true

func has_restored_shrines() -> bool:
	return flag("shrine_leaves") and flag("shrine_water") and flag("shrine_echoes")

func lineage_pending() -> bool:
	return clovis and has_restored_shrines() and current_quest().condition == "lineage" and not flag("lineage")

func accept_lineage() -> bool:
	if not lineage_pending() or not flag(LINEAGE_LEAD):
		return false
	set_flag("lineage")
	return true

func homecoming_pending() -> bool:
	return flag("restored") and current_quest().condition == "home" and not flag("home")

func accept_homecoming() -> bool:
	if not homecoming_pending():
		return false
	set_flag("home")
	return true

func talk(npc: String, allow_legacy_outcomes: bool = true) -> void:
	if Social.profile(npc).is_empty(): return
	flags["talk_"+npc]=true
	# Visiting dormant Clóvis can advance investigation, never personal friendship.
	if (npc!="clovis" or clovis) and not talked_today.has(npc):
		talked_today[npc] = true
		relations[npc] = mini(100, int(relations.get(npc, 0)) + 8)
	if npc == "clovis" and clovis:
		flags["awake_talk"]=true
		if allow_legacy_outcomes and has_restored_shrines():
			flags["lineage"]=true
	if npc == "celia" and allow_legacy_outcomes and flag("restored"):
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

func purchase_block_reason(item: String, amount: int, price: int) -> String:
	if price < 0 or price > MAX_COUNT or amount <= 0 or amount > MAX_COUNT \
			or not Content.ITEMS.has(item) or item in ["old_chip", "pet_token"]:
		return "Esta oferta está indisponível."
	if money < price:
		var missing := price - money
		return "Falta 1 ouro." if missing == 1 else "Faltam %d ouros." % missing
	if not _can_add(item, amount):
		return "A pilha não comporta este lote."
	return ""

func buy(item: String, amount: int, price: int) -> bool:
	if not purchase_block_reason(item, amount, price).is_empty():
		return false
	money -= price
	_add_unchecked(item,amount)
	changed.emit()
	return true

func sellable_units(item:String) -> int:
	if item in ["old_chip","pet_token"]: return 0
	var price := int(Content.ITEMS.get(item, {}).get("price", 0))
	if price<=0:return 0
	return clampi(int((MAX_COUNT-money)/price),0,mini(MAX_COUNT,count(item)))

func sell(item: String, amount: int = 1) -> bool:
	if amount<1 or amount>sellable_units(item):return false
	var price := int(Content.ITEMS[item].price)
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

# All display/history queries are public. Letter queries are separate so a
# stage, companion or market never receives the player's private reply.
func festival_display(id: String, date: int = -1) -> Dictionary:
	return _festival_book.display(id, day if date < 0 else mini(date, day))

func festival_history(id: String) -> Array[Dictionary]:
	return _festival_book.history(id)

func festival_letter(edition: int, viewer: String = "player") -> Dictionary:
	return _festival_book.letter(edition, viewer)

func festival_last_letter(before_day: int, viewer: String = "player") -> Dictionary:
	return _festival_book.last_letter(before_day, viewer)

func festival_letters(viewer: String = "player") -> Array[Dictionary]:
	return _festival_book.letters(viewer)

func festival_echo_seen(id: String, edition: int, key: String) -> bool:
	return _festival_book.echo_seen(id, edition, key)

func festival_purchase_reason(id: String, edition: int, kind: String) -> String:
	return _festival_book.purchase_reason(self, id, edition, kind)

func festival_buy(id: String, edition: int, kind: String, expected_left: int = -1) -> Dictionary:
	return _festival_book.buy(self, id, edition, kind, expected_left)

func festival_record(id: String, edition: int, result: Dictionary, exhibit: bool = false) -> Dictionary:
	return _festival_book.record(self, id, edition, result, exhibit)

func festival_write_letter(edition: int, intent: String) -> Dictionary:
	return _festival_book.write_letter(self, edition, intent)

func festival_read_echo(id: String, edition: int, key: String) -> Dictionary:
	return _festival_book.read_echo(self, id, edition, key)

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

func gear_tier(piece: String) -> int:
	return maxi(equipment, int(equipment_levels.get(piece, 0)))

func shortcut_ids() -> Array:
	var order := DEFAULT_SHORTCUTS if inventory_order.is_empty() else inventory_order
	return order.slice(0, DEFAULT_SHORTCUTS.size())

func inventory_positions() -> Array:
	var positions := DEFAULT_SHORTCUTS.duplicate() if inventory_order.is_empty() else inventory_order.duplicate()
	var products: Array = inventory.keys()
	products.sort()
	for item: String in products:
		if count(item) == 0 or positions.has(item):
			continue
		var empty := positions.find("", DEFAULT_SHORTCUTS.size())
		if empty >= 0:
			positions[empty] = item
		else:
			positions.append(item)
	var columns := DEFAULT_SHORTCUTS.size()
	# The satchel begins with three usable rows under its shortcut strap.
	# More pockets remain available when the collection outgrows this spread.
	var rounded:=positions.size()+columns-posmod(positions.size(),columns)
	positions.resize(clampi(rounded,columns*4,Content.ITEMS.size()+columns*2))
	for index in range(positions.size()):
		if positions[index] == null:
			positions[index] = ""
	return positions

func move_inventory_stack(source: int, destination: int) -> bool:
	var positions := inventory_positions()
	if source < 0 or source >= positions.size() or destination < 0 or destination >= positions.size() \
			or source == destination or positions[source] == "":
		return false
	var item: String = positions[source]
	positions[source] = positions[destination]
	positions[destination] = item
	while positions.size() > DEFAULT_SHORTCUTS.size() and positions.back() == "":
		positions.pop_back()
	inventory_order = positions
	changed.emit()
	return true

func gear_offer(piece: String) -> Dictionary:
	var tier := gear_tier(piece)
	if not GEAR_UPGRADES.has(piece) or tier >= GEAR_UPGRADES[piece].size():
		return {}
	var offer: Dictionary = GEAR_UPGRADES[piece][tier].duplicate(true)
	offer["available"] = money >= offer.money and _can_consume(offer.items)
	offer["tier"] = tier + 1
	return offer

func upgrade_gear(piece: String) -> bool:
	var offer := gear_offer(piece)
	if offer.is_empty() or not offer.available:
		return false
	var old_max := max_hp()
	_consume_unchecked(offer.items)
	money -= int(offer.money)
	equipment_levels[piece] = offer.tier
	if piece == "protection":
		hp = minf(max_hp(), hp + max_hp() - old_max)
	changed.emit()
	return true

const HOUSE_COST:={"wood":10,"stone":6}
const HOUSE_FEE:=150
func can_upgrade_house()->bool:
	return house_level<2 and money>=HOUSE_FEE and _can_consume(HOUSE_COST)

func upgrade_house() -> bool:
	if not can_upgrade_house():return false
	_consume_unchecked(HOUSE_COST)
	money -= HOUSE_FEE
	house_level += 1
	changed.emit()
	return true

func place_house_item(slot: String, item: String) -> Dictionary:
	if item not in HomeDecor.PIECES or not HomeDecor.slots_for(region, house_level).has(slot) or (region == "marsh_house" and not pet):
		return _action_result(false, "invalid_decoration", "Escolha uma peça e um lugar disponível em casa.")
	var placements: Dictionary = home_decor.get(region, {})
	if placements.has(slot) or not _can_consume({item:1}):
		return _action_result(false, "decoration_unavailable", "O encaixe precisa estar livre e a peça na mochila.")
	_consume_unchecked({item:1})
	placements[slot] = item
	home_decor[region] = placements
	changed.emit()
	return _action_result(true, "decoration_set", "%s colocado." % item_name(item))

func recover_house_item(slot: String) -> Dictionary:
	var placements: Dictionary = home_decor.get(region, {})
	var item: String = placements.get(slot, "")
	if item.is_empty() or not _can_add(item, 1):
		return _action_result(false, "decoration_recover_failed", "Escolha uma peça e libere espaço para guardá-la.")
	placements.erase(slot)
	if placements.is_empty():
		home_decor.erase(region)
	_add_unchecked(item, 1)
	changed.emit()
	return _action_result(true, "decoration_recovered", "%s na mochila." % item_name(item))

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

func _refresh_irrigation() -> void:
	_irrigated_cells.clear()
	for id: String in farm_sprinklers:
		var cell := FarmSupplies.cell_from_key(id)
		for offset: Vector2i in FarmSupplies.watered_offsets(farm_sprinklers[id]):
			_irrigated_cells[cell + offset] = true

func is_plot_watered(cell: Vector2i, plot: Dictionary) -> bool:
	return bool(plot.get("watered", false)) or is_raining() or _irrigated_cells.has(cell)

func _water_covered_plots() -> void:
	for cell: Vector2i in _irrigated_cells:
		var plot: Dictionary = plots.get(FarmSupplies.key(cell), {})
		if plot.get("tilled", false):
			plot.watered = true

func apply_farm_supply(cell: Vector2i, item: String) -> Dictionary:
	if region != "farm" or item not in FarmSupplies.ITEMS or not FarmSupplies.CULTIVATION_BOUNDS.has_point(cell):
		return _action_result(false, "invalid_field_supply", "Escolha uma célula da fazenda.")
	var id := FarmSupplies.key(cell)
	if not _can_consume({item: 1}):
		return _action_result(false, "missing_field_supply", "Esse material acabou.")
	var message: String
	if item == FarmSupplies.COMPOST:
		var plot: Dictionary = plots.get(id, {})
		if not plot.get("tilled", false):
			return _action_result(false, "not_tilled", "Prepare a terra antes de aplicar composto.")
		if plot.get("fertilized", false):
			return _action_result(false, "already_fertilized", "Este canteiro já recebeu composto.")
		plot["fertilized"] = true
		message = "Composto aplicado para a próxima colheita."
	else:
		if plots.has(id) or farm_sprinklers.has(id):
			return _action_result(false, "field_cell_occupied", "Deixe uma célula livre para o aspersor.")
		farm_sprinklers[id] = item
		_refresh_irrigation()
		_water_covered_plots()
		message = "%s instalado." % item_name(item)
	_consume_unchecked({item: 1})
	changed.emit()
	return _action_result(true, "field_supply_applied", message)

func recover_sprinkler(cell: Vector2i) -> Dictionary:
	var id := FarmSupplies.key(cell)
	var item: String = farm_sprinklers.get(id, "")
	if region != "farm" or item.is_empty():
		return _action_result(false, "missing_sprinkler", "Esta célula está livre.")
	if not _can_add(item, 1):
		return _action_result(false, "inventory_full", "Libere espaço na mochila para recolher o aspersor.")
	farm_sprinklers.erase(id)
	_refresh_irrigation()
	_add_unchecked(item, 1)
	changed.emit()
	return _action_result(true, "sprinkler_recovered", "%s guardado na mochila." % item_name(item))

func orchard_status(tree: int) -> Dictionary:
	if tree < 0 or tree >= Farmstead.ORCHARD_SITES.size():
		return _action_result(false, "unknown_tree", "Esta árvore não faz parte do pomar.")
	if season_index() not in Farmstead.APPLE_SEASONS:
		return _action_result(false, "orchard_out_of_season", "As macieiras dão frutos no verão e no outono.")
	var last_pick := int(flags.get(Farmstead.orchard_harvest_flag(tree), 0))
	var remaining := last_pick + Farmstead.APPLE_REGROW_DAYS - day
	if last_pick > 0 and remaining > 0:
		return _action_result(false, "apples_green", "Próxima maçã em %d %s." % [remaining, "dia" if remaining == 1 else "dias"])
	return _action_result(true, "apples_ripe", "Há uma maçã madura no pomar.")

func harvest_orchard(tree: int) -> Dictionary:
	var status := orchard_status(tree)
	if region != "farm" or not status.success:
		return status if region == "farm" else _action_result(false, "not_orchard", "Procure o pomar na fazenda.")
	if not _can_add(Farmstead.APPLE_ITEM, 1):
		return _action_result(false, "inventory_full", "Guarde ou venda algumas maçãs antes de recolher mais.")
	_add_unchecked(Farmstead.APPLE_ITEM, 1)
	flags[Farmstead.orchard_harvest_flag(tree)] = day
	_apply_xp("farming", 6)
	changed.emit()
	return _action_result(true, "apple_harvested", "Maçã do pomar recolhida.")

func woodland_branches_ready(tree: int) -> bool:
	if tree < 0 or tree >= Farmstead.WOODLAND_SITES.size():
		return false
	var foot: Vector2 = Farmstead.WOODLAND_SITES[tree] - Vector2(0, 16)
	var site := Woodland.id_for("farm", Woodland.Grid.cell_at(foot))
	if woodland_trees.has(site) and (int(woodland_trees[site].hp) == 0 or int(woodland_trees[site].planted) > 0):
		return false
	var last := int(flags.get(Farmstead.woodland_harvest_flag(tree), 0))
	return last == 0 or day - last >= Farmstead.BRANCH_REGROW_DAYS

func gather_woodland_branches(tree: int) -> Dictionary:
	if region != "farm" or not woodland_branches_ready(tree):
		return _action_result(false, "branches_unavailable", "Galhos caem de novo em até três dias.")
	if not _can_add("wood", 2):
		return _action_result(false, "inventory_full", "Libere espaço para a madeira.")
	flags[Farmstead.woodland_harvest_flag(tree)] = day
	_add_unchecked("wood", 2)
	_apply_xp("nature", 6)
	changed.emit()
	return _action_result(true, "branches_gathered", "Você juntou dois galhos secos.")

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
	plot.effective_watered=is_plot_watered(cell, plot)
	plot.phase="ready" if ready else "dormant" if dormant else "growing" if plot.planted else "empty"
	plot.crop=crop
	return plot

func plant_woodland(cell: Vector2i) -> Dictionary:
	var key := FarmSupplies.key(cell)
	var id := Woodland.id_for(region, cell)
	if region != "farm" or not Woodland.valid_id(id) or plots.has(key) or farm_sprinklers.has(key) \
			or (woodland_trees.has(id) and int(woodland_trees[id].hp) > 0):
		return _action_result(false, "tree_occupied", "Escolha solo livre e sem arar na fazenda.")
	if count(Woodland.Seed) < 1:
		return _action_result(false, "missing_tree_seed", "A bolsa de bolotas está vazia.")
	inventory[Woodland.Seed] = count(Woodland.Seed) - 1
	woodland_trees[id] = {"planted":day, "hp":Woodland.HIT_POINTS}
	changed.emit()
	return _action_result(true, "", "Bolota plantada.")

func cut_woodland(id: String, cost: float, drop: Vector2) -> Dictionary:
	if not Woodland.valid_id(id) or not id.begins_with(region + ":") or count(Woodland.Axe) < 1:
		return _action_result(false, "invalid_tree", "")
	var site: Dictionary = woodland_trees.get(id, {"planted":0, "hp":Woodland.HIT_POINTS})
	var remaining := int(site.hp) - 1
	if remaining < 0 or Woodland.growth(int(site.planted), day) < 1.0:
		return _action_result(false, "immature_tree", "A árvore jovem ainda está crescendo.")
	if energy < cost:
		return _action_result(false, "no_energy", "Sem energia. Aguarde um pouco.")
	var receipt := ""
	if remaining == 0:
		var location := _ground_location(drop)
		if location.is_empty():
			return _action_result(false, "invalid_tree_drop", "Aproxime-se por um caminho livre.")
		receipt = "ground-resource:%d:woodland:%s" % [day, id]
		var reward: Dictionary = {"source":"story", "items":{
			"wood":5 + forage_bonus(), Woodland.Seed:1}, "money":0, "xp":{"nature":8}}
		var awarded := _commit_reward(receipt, reward, true, location)
		if not awarded.success or awarded.reason_code == "already_applied":
			return _action_result(false, "invalid_tree_drop", awarded.message)
	woodland_trees[id] = {"planted":int(site.planted), "hp":remaining}
	energy -= cost
	action_rest = 0.7
	changed.emit()
	return {"success":true, "message":"", "remaining_hp":remaining, "depleted":remaining == 0, "receipt":receipt}

func farm_action(cell: Vector2i, tool: int, seed_id: String = "") -> String:
	return str(farm_action_result(cell,tool,seed_id).message)

func farm_action_result(cell: Vector2i, tool: int, seed_id: String = "") -> Dictionary:
	var key := FarmSupplies.key(cell)
	if tool == ToolRules.PICKAXE and region != "farm":
		return {"success":false, "operation":"", "reason_code":"outside_farm", "message":"Escolha um canteiro vazio na fazenda."}
	if farm_sprinklers.has(key):
		return {"success":false, "operation":"", "reason_code":"sprinkler_cell", "message":"Esta célula tem um aspersor."}
	var request: Dictionary=ToolRules.farm_request(self,cell,tool,false,seed_id)
	var result: Dictionary={"success":false,"operation":request.operation,"reason_code":request.reason_code,"message":request.reason}
	if not request.allowed: return result
	var plot: Dictionary=_normalized_plot(plots.get(key,_empty_plot()))
	var status: Dictionary=plot_status(cell)
	if status.ready:
		var crop: Dictionary=status.crop
		var previous_rng:=rng.state
		var bonus := extra_crop_chance() + (FarmSupplies.COMPOST_BONUS if plot.get("fertilized", false) else 0.0)
		var amount := 2 if rng.randf() < bonus else 1
		var item: String=crop.harvest_item
		if count(item)>MAX_COUNT-amount:
			rng.state=previous_rng
			result.message="A pilha está cheia. Guarde ou venda parte da colheita."
			result.reason_code="harvest_full"
			return result
		inventory[item]=count(item)+amount
		if item=="turnip": flags["harvests"]=mini(MAX_COUNT,int(flags.get("harvests",0))+amount)
		if int(crop.regrow_days)>0:
			plot.erase("fertilized")
			plot.age=0
			plot.regrowing=true
			plot.watered=_irrigated_cells.has(cell)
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
	if request.operation == "untill":
		plots.erase(key)
		changed.emit()
		result.success = true
		result.message = "Canteiro desfeito. Terra livre."
		return result
	match tool:
		0:
			plot.tilled = true
			plot.watered = _irrigated_cells.has(cell)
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

## Bulk calendar preparation for an unpublished tour saves once at arrival.
func sleep_day(persist: bool = true) -> void:
	if day>=MAX_DAY:
		notice.emit("O calendário chegou ao limite desta jornada.")
		return
	var gifts: Dictionary={}
	var eggs_to_nest := animal and animal_fed and flag(FarmHen.NEST_MODE)
	if eggs_to_nest and eggs_in_nest() > MAX_COUNT - 2:
		notice.emit("Recolha os ovos do galinheiro antes de dormir.")
		return
	if animal and animal_fed and not eggs_to_nest: gifts["egg"]=2
	if pet:
		gifts["herb"]=2
		if (day+1)%3==0: gifts["relic"]=1
	if (day+1)%7==0: gifts["seed"]=4
	if not gifts.is_empty() and not _prepare_reward("daily:"+str(day+1),{"source":"daily","items":gifts,"money":0},true).success:
		notice.emit("Receba suas recompensas pendentes antes de avançar para o próximo dia.")
		return
	var next_dungeons: Dictionary
	if abyss_expedition().is_empty():
		next_dungeons = Explorations.empty(world_seed, day + 1)
	else:
		var advanced: Dictionary = Explorations.advance_abyss_day(dungeon_state, world_seed, day)
		if not advanced.valid:
			notice.emit("A expedição não pôde ser preservada. O dia continua.")
			return
		next_dungeons = advanced.state
	for key in plots:
		var p: Dictionary = _normalized_plot(plots[key])
		if bool(p.get("planted", false)) and Crops.in_season(str(p.crop_id),season_index()) \
				and is_plot_watered(FarmSupplies.cell_from_key(key), p):
			p.age = mini(Crops.growth_target(p),int(p.get("age", 0)) + 1)
		p.watered = bool(p.get("tilled", false)) and _irrigated_cells.has(FarmSupplies.cell_from_key(key))
		plots[key]=p
	day += 1
	minutes = 420
	hp = max_hp()
	energy = max_energy()
	hunger = maxf(35, hunger - 15)
	talked_today.clear()
	gifted_today.clear()
	removed.clear()
	_install_explorations(next_dungeons)
	outdoor_resource_hp.clear()
	# Only retired floors release their physical loot to reserved rewards.
	for receipt: String in ground_reward_locations.keys():
		var location: Dictionary = ground_reward_locations[receipt]
		if location.region == "mine" and not dungeon_state.instances.has(location.floor):
			ground_reward_locations.erase(receipt)
	for receipt: String in reward_receipts.keys():
		if not pending_rewards.has(receipt) and (receipt.begins_with("combat:") or receipt.begins_with("daily:") or receipt.begins_with("fishing:") or receipt.begins_with("ground-resource:")): reward_receipts.erase(receipt)
	animal_fed = false
	if eggs_to_nest:
		flags[FarmHen.NEST_EGGS] = eggs_in_nest() + 2
	if day % 7 == 0:
		notice.emit("Dia da feira: Célia deixou 4 sementes na sua caixa de correio.")
	else:
		var forecast := {"rain": "Chuva: seus canteiros serão regados.", "snow": "Flocos cobrem as beiradas dos caminhos.",
			"wind": "As copas balançam com as rajadas.", "clear": "O sol espreita entre as folhas."}
		notice.emit("Dia %d • Um novo começo. %s" % [day, forecast[weather_kind()]])
	if not gifts.is_empty(): _commit_reward("daily:"+str(day),{"source":"daily","items":gifts,"money":0},true)
	changed.emit()
	if persist: save_game()

func is_raining() -> bool:
	return weather_kind() == "rain"

func weather_kind() -> String:
	return ValeWeather.kind_for_day(day)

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

func clovis_workshop_ready() -> bool:
	return flag("boss8") and BlueChamber.phase(flags) == BlueChamber.Phase.SENT

func begin_clovis_recovery() -> void:
	if not flags.has(BlueChamber.PHASE_FLAG) and not flag("boss8"):
		flags[BlueChamber.PHASE_FLAG] = BlueChamber.Phase.SEALED

func advance_clovis_recovery(next: BlueChamber.Phase) -> bool:
	if region != "mine" or flag("endless_run") or int(flags.get("current_floor", 1)) != BlueChamber.FLOOR:
		return false
	if not flag("boss8") or next != int(BlueChamber.phase(flags)) + 1:
		return false
	set_flag(BlueChamber.PHASE_FLAG, next)
	return true

func repair_clovis() -> bool:
	if clovis or not clovis_workshop_ready(): return false
	if not _can_consume(CLOVIS_REPAIR_COST): return false
	_consume_unchecked(CLOVIS_REPAIR_COST)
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

func alter_leaf_shrine_control(index: int) -> bool:
	if region != Leaves.AREA or not clovis or flag(Leaves.SIGNAL) or index < 0 or index >= Leaves.CONTROL_IDS.size():
		return false
	set_flag(Leaves.CONTROL_FLAG, Leaves.mask(flags) ^ (1 << index))
	return true

func restore_leaf_shrine() -> bool:
	if region != Leaves.AREA or not Leaves.crossing_ready(Leaves.mask(flags)):
		return false
	return shrine("leaves")

func alter_water_shrine_control(control: int) -> bool:
	if region != Waters.AREA or not clovis or flag(Waters.SIGNAL):
		return false
	var state := Waters.mask(flags)
	if control == Waters.RETURN and not (state & Waters.LOW):
		return false
	if control not in [Waters.LOW, Waters.RETURN]:
		return false
	set_flag(Waters.CONTROL_FLAG, state ^ control)
	return true

func restore_water_shrine() -> bool:
	if region != Waters.AREA or not Waters.crossing_ready(Waters.mask(flags)):
		return false
	return shrine("water")

func record_echo(index: int) -> bool:
	if region != Echoes.AREA or not clovis or flag(Echoes.SIGNAL) or index < 0 or index >= Echoes.GLYPHS.size():
		return false
	var known := Echoes.recorded(flags)
	if known & (1 << index):
		return false
	set_flag(Echoes.READ_FLAG, known | (1 << index))
	return true

func answer_echo(index: int) -> int:
	var progress := Echoes.chord(flags)
	if region != Echoes.AREA or not clovis or Echoes.recorded(flags) != Echoes.ALL_READ:
		return -1
	if index < 0 or index >= Echoes.GLYPHS.size() or progress == Echoes.GLYPHS.size():
		return -1
	var next := progress + 1 if Echoes.ECHO_COUNTS[index] == progress + 1 else 0
	set_flag(Echoes.CHORD_FLAG, next)
	return next

func restore_echo_shrine() -> bool:
	if region != Echoes.AREA or Echoes.chord(flags) != Echoes.GLYPHS.size():
		return false
	return shrine("echoes")

func shrine(kind: String) -> bool:
	if not clovis or flag("shrine_" + kind): return false
	var costs: Dictionary = {"leaves":{"turnip":3,"flower":2}, "water":{"fish":2}, "echoes":{"gear":1,"crystal":2}}
	if not costs.has(kind) or not _can_consume(costs[kind]): return false
	_consume_unchecked(costs[kind])
	flags["shrine_"+kind]=true
	changed.emit()
	return true

func community_portions_served() -> int:
	if flag("community"):
		return COMMUNITY_PORTIONS
	return clampi(int(flags.get(COMMUNITY_PORTIONS_FLAG, 0)), 0, COMMUNITY_PORTIONS - 1)

func community_meal_pending() -> bool:
	return current_quest().condition == "meals" and flag("lineage") and not flag("community")

func community_ingredients_missing() -> Dictionary:
	var missing := {}
	var remaining := maxi(0, COMMUNITY_PORTIONS - community_portions_served() - count("stew"))
	for item: String in ["turnip", "herb"]:
		var amount := remaining - count(item)
		if amount > 0:
			missing[item] = amount
	return missing

func serve_community_meal() -> bool:
	var meal := {"stew": 1}
	if region != "town" or not community_meal_pending() or not _can_consume(meal):
		return false
	var served := community_portions_served() + 1
	_consume_unchecked(meal)
	flags[COMMUNITY_PORTIONS_FLAG] = served
	if served == COMMUNITY_PORTIONS:
		flags["community"] = true
	changed.emit()
	return true

func donate_meals() -> bool:
	if not flag("lineage") or flag("community") or not _can_consume({"stew":3}): return false
	_consume_unchecked({"stew":3})
	flags["community"]=true
	changed.emit()
	return true

func core_channels() -> int:
	if flag("restored"):
		return AuroraCore.ALL_CHANNELS
	return int(flags.get(AuroraCore.CHANNEL_FLAG, 0)) & AuroraCore.ALL_CHANNELS

func core_can_connect() -> bool:
	return region == "mine" and not flag("endless_run") and int(flags.get("current_floor", 1)) == AuroraCore.FLOOR \
		and flag("boss12") and flag("community") and clovis and not flag("restored")

func connect_core_channel(index: int) -> bool:
	if index < 0 or index >= AuroraCore.CHANNEL_IDS.size() or not core_can_connect():
		return false
	var channel := 1 << index
	var current := core_channels()
	if current & channel:
		return false
	set_flag(AuroraCore.CHANNEL_FLAG, current | channel)
	return true

func stabilize_aurora_core() -> bool:
	if not core_can_connect() or core_channels() != AuroraCore.ALL_CHANNELS:
		return false
	set_flag("restored")
	return true

func deliver_side(q: Dictionary) -> bool:
	if not q.get("id") is String or q.id.is_empty() or q.id.length()>160 or not q.get("item") is String or q.item in ["old_chip","pet_token"]: return false
	if not _valid_nonnegative_integer(q.get("amount")) or int(q.amount)<1 or not _valid_nonnegative_integer(q.get("reward")): return false
	if not q.get("npc") is String or Social.profile(q.npc).is_empty() or str(q.get("xp_skill","nature")) not in skills: return false
	var id: String = q.id
	var receipt := "side:" + id
	var cost: Dictionary = {str(q.item): int(q.amount)}
	var skill: String = q.get("xp_skill", "nature")
	var reward: Dictionary = {"source": "side", "items": {}, "money": int(q.reward), "xp": {skill: SIDE_REQUEST_XP}}
	if completed_sides.has(id) or reward_receipts.has(receipt) or not _can_consume(cost):
		return false
	if not _prepare_reward(receipt, reward, true).success:
		return false
	_consume_unchecked(cost)
	completed_sides[id] = true
	_commit_reward(receipt, reward, true)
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

func feed_chicken_result(use_nest: bool = false) -> Dictionary:
	if not animal: return _action_result(false,"no_chicken","Acolha uma galinha antes de alimentá-la.")
	if animal_fed: return _action_result(false,"already_fed","A galinha já comeu hoje.")
	if not _can_consume({"seed":1}): return _action_result(false,"missing_seed","Separe uma semente de nabo para a galinha.")
	_consume_unchecked({"seed":1})
	animal_fed=true
	if use_nest:
		flags[FarmHen.NEST_MODE] = true
	changed.emit()
	return _action_result(true,"fed","Có! Ela parece satisfeita.")

func eggs_in_nest() -> int:
	return int(flags.get(FarmHen.NEST_EGGS, 0))

func collect_nest_eggs() -> Dictionary:
	var available := eggs_in_nest()
	if region != "farm" or not animal or available < 1:
		return _action_result(false, "nest_empty", "O ninho está vazio.")
	var amount := mini(available, MAX_COUNT - count("egg"))
	if amount <= 0:
		return _action_result(false, "inventory_full", "Libere espaço para recolher os ovos.")
	flags[FarmHen.NEST_EGGS] = available - amount
	_add_unchecked("egg", amount)
	changed.emit()
	return _action_result(true, "eggs_collected", "%d ovos recolhidos." % amount)

func care_for_chicken() -> Dictionary:
	if region != "farm" or not animal:
		return _action_result(false, "no_chicken", "Ainda não há galinha no galinheiro.")
	if int(flags.get(FarmHen.LAST_CARE, 0)) == day:
		return _action_result(false, "already_cared", "Ela está tranquila depois do carinho de hoje.")
	flags[FarmHen.LAST_CARE] = day
	flags[FarmHen.CARE_LEVEL] = mini(10, int(flags.get(FarmHen.CARE_LEVEL, 0)) + 1)
	changed.emit()
	return _action_result(true, "hen_cared", "A galinha se ajeitou e fechou os olhos.")

func take_computer_chip_result() -> Dictionary:
	if not clovis_workshop_ready() or clovis: return _action_result(false,"story_locked","Este circuito ainda faz parte de outra etapa da história.")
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

func archive_exhibit_status(series: String) -> Dictionary:
	if not FieldExhibits.SERIES.has(series):
		return _action_result(false, "unknown_exhibit", "Esta exposição não existe.")
	if reward_receipts.has(FieldExhibits.receipt(series)):
		return _action_result(false, "exhibited", "Em exposição no arquivo.")
	if series == "memory":
		if count("relic") > 0:
			return _action_result(true, "ready_to_exhibit", "Uma relíquia disponível.")
		return _action_result(false, "missing_relic", "Leve uma relíquia na mochila.")
	var insects := 0
	var fish := 0
	var waters := {}
	for species: Dictionary in Content.SPECIES:
		if int(collection.get(species.id, 0)) < 1:
			continue
		if species.category == "fish":
			fish += 1
			waters[species.region] = true
		else:
			insects += 1
	if series == "wings":
		return _action_result(insects >= 3, "wings_records", "%d espécies de inseto registradas." % insects)
	return _action_result(fish >= 4 and waters.has("lake") and waters.has("marsh"), "waters_records",
		"%d espécies de peixe registradas em %d habitats." % [fish, waters.size()])

func archive_exhibit(series: String) -> Dictionary:
	if region != "amelia_archive":
		return _action_result(false, "wrong_archive", "Visite o Arquivo de Amélia para expor essa coleção.")
	var status := archive_exhibit_status(series)
	if not status.success:
		return status
	var receipt := FieldExhibits.receipt(series)
	var reward := {"source":"story", "items":{}, "money":FieldExhibits.SERIES[series].money}
	var prepared := _prepare_reward(receipt, reward, true)
	if not prepared.success:
		return prepared
	if series == "memory":
		_consume_unchecked({"relic":1})
	var result := _commit_reward(receipt, reward, true)
	result.message = "Exposição aberta. A recompensa está guardada na mochila." if result.pending else "Exposição aberta. Amélia entregou %d ouros." % int(reward.money)
	changed.emit()
	return result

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

func _commit_reward(receipt_id: String, reward: Dictionary, allow_pending: bool, location: Dictionary = {}) -> Dictionary:
	var result:=_prepare_reward(receipt_id,reward,allow_pending)
	if not result.success or result.reason_code=="already_applied": return result
	if not location.is_empty() and pending_rewards.size()>=100000:
		return _action_result(false,"ground_reward_limit","Recolha as recompensas da região antes de continuar.")
	if reward.has("removed_id") and not _mark_dungeon_removed(str(reward.removed_id)):
		return _action_result(false,"invalid_reward","Esta recompensa não pertence ao piso atual.")
	reward_receipts[receipt_id]=true
	if not location.is_empty():
		_store_ground_reward(receipt_id,reward,location)
		result.pending=true
		result.ground=true
	elif result.pending:
		pending_rewards[receipt_id]={"source":str(reward.source),"items":reward.items.duplicate(true),"money":int(reward.money)}
	else:
		_deliver_reward_items(reward)
		money+=int(reward.money)
	for skill: String in reward.get("xp",{}): _apply_xp(skill,int(reward.xp[skill]))
	for key: String in reward.get("flags",{}): flags[key]=reward.flags[key]
	return result

func grant_reward(receipt_id: String, reward: Dictionary, allow_pending: bool = true) -> Dictionary:
	var result:=_commit_reward(receipt_id,reward,allow_pending)
	if result.success and result.reason_code!="already_applied": changed.emit()
	return result

func grant_ground_reward(receipt: String, reward: Dictionary, position: Vector2) -> Dictionary:
	var location:=_ground_location(position)
	if location.is_empty() or region!="mine" or not _valid_reward(reward) or reward.source!="combat" or (reward.items.is_empty() and int(reward.money)==0):
		return _action_result(false,"invalid_ground_reward","Este saque não tem um ponto seguro para cair.")
	var result:=_commit_reward(receipt,reward,true,location)
	if result.success and result.reason_code!="already_applied": changed.emit()
	return result

func _ground_location(position: Vector2) -> Dictionary:
	var location: Dictionary={"region":region,"floor":current_dungeon_namespace(),"point":[position.x,position.y]}
	return location if _valid_ground_location(location) else {}

func _valid_ground_location(location: Variant) -> bool:
	if not location is Dictionary or location.size()!=3 or not location.get("region") in GROUND_REWARD_REGIONS: return false
	if not location.get("floor") is String or str(location.floor).length()>200: return false
	if location.floor.is_empty() != (location.region!="mine"): return false
	var point: Variant=location.get("point")
	return point is Array and point.size()==2 and _valid_number(point[0],0,1000000) and _valid_number(point[1],0,1000000)

func _store_ground_reward(receipt: String, reward: Dictionary, location: Dictionary) -> void:
	reward_receipts[receipt]=true
	pending_rewards[receipt]={"source":str(reward.source),"items":reward.items.duplicate(true),"money":int(reward.money)}
	ground_reward_locations[receipt]=location

func _ground_reward_is_here(location: Dictionary, floor_key: String) -> bool:
	return location.region==region and location.floor==floor_key

func visible_ground_rewards() -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if ground_reward_locations.is_empty(): return result
	var floor_key:=current_dungeon_namespace()
	for receipt: String in ground_reward_locations:
		var location: Dictionary=ground_reward_locations[receipt]
		if not _ground_reward_is_here(location,floor_key): continue
		var reward: Dictionary=pending_rewards[receipt]
		result.append({"id":receipt,"position":Vector2(location.point[0],location.point[1]),"items":reward.items.duplicate(),"money":int(reward.money)})
	return result

func collect_ground_reward(receipt: String) -> Dictionary:
	if not ground_reward_locations.has(receipt): return _action_result(false,"missing_drop","")
	var location: Dictionary=ground_reward_locations[receipt]
	var point:=Vector2(location.point[0],location.point[1])
	if not _ground_reward_is_here(location,current_dungeon_namespace()) or not player_pos.is_finite() or player_pos.distance_to(point)>GROUND_PICKUP_RADIUS:
		return _action_result(false,"out_of_reach","")
	var reward: Dictionary=pending_rewards[receipt]
	var collected: Dictionary={}
	for item: String in reward.items.keys():
		var capacity:=MAX_COUNT-count(item)
		if item in ["fish","butterfly","firefly","relic","flower"]:
			capacity=mini(capacity,MAX_COUNT-int(collection.get(item,0)))
		var taken:=mini(capacity,int(reward.items[item]))
		if taken<=0: continue
		_add_unchecked(item,taken)
		collected[item]=taken
		reward.items[item]-=taken
		if int(reward.items[item])==0: reward.items.erase(item)
	var coins:=mini(MAX_COUNT-money,int(reward.money))
	if coins>0:
		money+=coins
		reward.money-=coins
	if collected.is_empty() and coins==0: return _action_result(false,"inventory_full","Mochila ou saldo sem espaço. O restante fica no chão.")
	var empty: bool=reward.items.is_empty() and int(reward.money)==0
	if empty:
		pending_rewards.erase(receipt)
		ground_reward_locations.erase(receipt)
	changed.emit()
	return {"success":true,"items":collected,"money":coins,"depleted":empty}

func reserved_rewards() -> Dictionary:
	var result := {}
	for receipt: String in pending_rewards:
		if not ground_reward_locations.has(receipt):
			result[receipt]=pending_rewards[receipt]
	return result

func claim_pending_rewards() -> Dictionary:
	var claimed:=0
	for receipt: String in reserved_rewards():
		var reward: Dictionary=pending_rewards[receipt]
		if not _reward_fits(reward): continue
		_deliver_reward_items(reward)
		money+=int(reward.money)
		pending_rewards.erase(receipt)
		claimed+=1
	if claimed>0: changed.emit()
	var still_reserved:=not reserved_rewards().is_empty()
	var result:=_action_result(claimed>0,"claimed" if claimed>0 else "inventory_full" if still_reserved else "nothing_pending","Recompensas guardadas na mochila." if claimed>0 else "Libere espaço na mochila e no saldo para receber o restante." if still_reserved else "Não há recompensas pendentes.")
	result["claimed"]=claimed
	result.pending=still_reserved
	return result

func current_dungeon_namespace() -> String:
	if region!="mine": return ""
	return Explorations.floor_identity(dungeon_state,world_seed,day,int(flags.get("current_floor",1)),bool(flags.get("endless_run",false)))

func _install_explorations(state: Dictionary) -> void:
	dungeon_state = state
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	_dungeon_context_cache.clear()
	_validated_dungeon_state = state.duplicate(true)

func abyss_expedition() -> Dictionary:
	var key: String = Explorations.active_exploration_key(dungeon_state, world_seed, day, true)
	var descriptor: Dictionary = dungeon_state.get("explorations", {}).get(key, {})
	return descriptor.duplicate(true) if int(descriptor.get("generator_version", 0)) == 3 else {}

func abyss_entry_floor() -> int:
	var deepest := 1
	var expedition := abyss_expedition()
	if expedition.is_empty():
		return deepest
	var prefix := "g3:s%s:d%d:endless:f" % [expedition.effective_seed, int(expedition.day)]
	for floor_id: String in dungeon_state.instances:
		if floor_id.begins_with(prefix):
			deepest = maxi(deepest, int(dungeon_state.instances[floor_id].spec.floor))
	return deepest

func prepare_abyss_expedition() -> Dictionary:
	if region != "stone" or quest_index < Content.QUESTS.size() or not flag("home"):
		return {"valid": false, "reason_code": "abyss_locked"}
	if not abyss_expedition().is_empty():
		return {"valid": true, "reason_code": ""}
	var result: Dictionary = Explorations.select_new(dungeon_state, world_seed, day, true, 3)
	if result.valid:
		_install_explorations(result.state)
		return {"valid": true, "reason_code": ""}
	# A saved legacy expedition is kept until the player explicitly replaces it.
	if result.reason_code in ["exploration_already_registered", "exploration_descriptor_locked"]:
		return {"valid": true, "reason_code": "legacy_abyss"}
	return result

func restart_abyss_expedition() -> Dictionary:
	if region != "stone" or quest_index < Content.QUESTS.size() or not flag("home"):
		return {"valid": false, "reason_code": "abyss_locked"}
	var result: Dictionary = Explorations.restart_abyss(dungeon_state, world_seed, day)
	if not result.valid:
		return result
	var previous := dungeon_state
	var previous_locations := ground_reward_locations
	ground_reward_locations = previous_locations.duplicate(true)
	for receipt: String in ground_reward_locations.keys():
		var location: Dictionary = ground_reward_locations[receipt]
		if location.region == "mine" and ":endless:" in str(location.floor):
			ground_reward_locations.erase(receipt)
	_install_explorations(result.state)
	if not save_game():
		_install_explorations(previous)
		ground_reward_locations = previous_locations
		return {"valid": false, "reason_code": last_save_result.reason_code, "message": last_save_result.message}
	changed.emit()
	return {"valid": true, "reason_code": ""}

func select_dungeon_generation(version: int, capabilities: Array = [], sizes: Array = [], endless: bool = false) -> Dictionary:
	# Explicit experimental capability selection only. The ordinary game always
	# starts V1; unapproved large mineral art cannot activate V2 in a personal slot.
	if region=="mine" or action_rest>0:
		return {"valid":false,"reason_code":"exploration_busy"}
	if version==2 and save_override.is_empty():
		return {"valid":false,"reason_code":"isolated_review_slot_required"}
	var selected: Dictionary=Explorations.select_new(dungeon_state,world_seed,day,endless,version,capabilities,sizes)
	if not selected.valid: return selected
	_install_explorations(selected.state)
	return {"valid":true,"reason_code":""}

func prepare_dungeon_floor(floor_index: int, endless: bool) -> Dictionary:
	var prepared: Dictionary=Explorations.resolve_floor(dungeon_state,world_seed,day,floor_index,endless)
	if not prepared.valid: return _floor_error(str(prepared.reason_code))
	if int(prepared.spec.generator_version)==2 and save_override.is_empty():
		return _floor_error("isolated_review_slot_required")
	var state := dungeon_state
	if not state.instances.has(prepared.namespace):
		if state.instances.size() >= Explorations.MAX_INSTANCES:
			return _floor_error("instance_limit")
		state = state.duplicate(true)
		state.instances[prepared.namespace] = prepared.record.duplicate(true)
	return _install_dungeon_floor(prepared, state)

func _floor_error(code: String) -> Dictionary:
	return {"valid":false,"namespace":"","reason_code":code,"message":"Este piso não pôde ser retomado com segurança. Seu progresso foi preservado.","data":{},"view":{}}

func register_dungeon_floor(data: Dictionary, floor_index: int, endless: bool) -> Dictionary:
	var registered: Dictionary=Explorations.register_floor(dungeon_state,world_seed,day,floor_index,endless,data)
	if not registered.valid: return _floor_error(str(registered.reason_code))
	return _install_dungeon_floor(registered, registered.state)

func _install_dungeon_floor(registered: Dictionary, state: Dictionary) -> Dictionary:
	var view: Dictionary=FloorView.prepare(registered.envelope,registered.spec,int(registered.context.day))
	if not view.valid: return _floor_error(str(view.reason_code))
	var bound: Dictionary=Explorations.prepare_delta_binding(registered)
	if not bound.valid: return _floor_error(str(bound.reason_code))
	# Prepare every family and private delta binding before publishing authority.
	dungeon_state=state
	_cache_dungeon_floor(registered,bound.binding,view)
	_validated_dungeon_state=dungeon_state.duplicate(true)
	for id: String in removed.keys():
		if DungeonState.is_dungeon_id(id): removed.erase(id)
	for id: String in registered.record.removed: removed[id]=true
	return {"valid":true,"namespace":registered.namespace,"reason_code":"","message":"","data":registered.data,"view":view}

func _cache_dungeon_floor(prepared: Dictionary,binding: Dictionary,view: Dictionary = {}) -> void:
	var name: String=prepared.namespace
	_dungeon_ids_cache[name]=prepared.ids.duplicate(true)
	_dungeon_kinds_cache[name]=prepared.resource_kinds.duplicate(true)
	var key: String=Explorations.active_exploration_key(dungeon_state,world_seed,day,bool(prepared.spec.endless))
	var rewards := {}
	if int(prepared.spec.generator_version) == 3:
		var canonical: Dictionary = view if not view.is_empty() else FloorView.prepare(
			prepared.envelope, prepared.spec, int(prepared.context.day))
		for resource: Dictionary in canonical.get("resources", []):
			if resource.kind == "chest" and resource.has("reward"):
				rewards[resource.id] = resource.reward.duplicate(true)
	_dungeon_context_cache[name]={"context":prepared.context.duplicate(true),"descriptor":dungeon_state.explorations.get(key,{}).duplicate(true),"binding":binding.duplicate(true),"chest_rewards":rewards}

func _attest_dungeon_state() -> bool:
	# Every external/public mutation must re-enter the strict regenerating
	# validator. A valid replacement still invalidates ALL private bindings.
	if dungeon_state==_validated_dungeon_state: return true
	if not Explorations.valid(dungeon_state,world_seed,day): return false
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	_dungeon_context_cache.clear()
	_validated_dungeon_state=dungeon_state.duplicate(true)
	return true

func _valid_current_dungeon_id(id: String) -> bool:
	if not _attest_dungeon_state(): return false
	var name:=current_dungeon_namespace()
	if name.is_empty() or not dungeon_state.instances.has(name): return false
	var record: Dictionary=dungeon_state.instances[name]
	var key: String=Explorations.active_exploration_key(dungeon_state,world_seed,day,bool(flags.get("endless_run",false)))
	var cached: Dictionary=_dungeon_context_cache.get(name,{})
	var digest: String=str(record.get("layout_digest",record.get("native_layout_digest","")))
	if cached.is_empty() or cached.descriptor!=dungeon_state.explorations.get(key,{}) or cached.context.native_layout_digest!=digest:
		var prepared: Dictionary=Explorations.resolve_floor(dungeon_state,world_seed,day,int(flags.get("current_floor",1)),bool(flags.get("endless_run",false)))
		if not prepared.valid: return false
		var bound: Dictionary=Explorations.prepare_delta_binding(prepared)
		if not bound.valid: return false
		_cache_dungeon_floor(prepared,bound.binding)
	return _dungeon_ids_cache.get(name,{}).has(id)

func _commit_dungeon_delta(id: String, remaining_hp: int) -> bool:
	if not _valid_current_dungeon_id(id): return false
	var name:=current_dungeon_namespace()
	var record: Dictionary=dungeon_state.instances[name]
	var hp: Dictionary=record.resource_hp.duplicate(true)
	var gone: Dictionary=record.removed.duplicate(true)
	if remaining_hp<=0:
		hp.erase(id)
		gone[id]=true
	else:
		hp[id]=remaining_hp
	var cache: Dictionary=_dungeon_context_cache[name]
	if not Explorations.binding_matches_context(cache.binding,cache.context): return false
	# Common native records compare in C++; loaded JSON may represent integral
	# fields as floats. The schema-domain comparison is exact and read-only.
	if cache.binding.record!=record and not Explorations._same_json(record,cache.binding.record): return false
	var changed_record: Dictionary=Explorations.apply_verified_floor_deltas(cache.binding,hp,gone)
	if not changed_record.valid: return false
	# Replace only the validated record; private attestation and binding own
	# separate deep copies. No layout/ID mutation or regeneration occurs here.
	dungeon_state.instances[name]=changed_record.record
	_validated_dungeon_state.instances[name]=changed_record.record.duplicate(true)
	cache.binding.record=changed_record.record.duplicate(true)
	if remaining_hp<=0: removed[id]=true
	return true

func _mark_dungeon_removed(id: String) -> bool:
	return _commit_dungeon_delta(id,0)

func mark_dungeon_removed(id: String) -> bool:
	if not _valid_current_dungeon_id(id): return false
	if removed.get(id,false): return true
	if not _mark_dungeon_removed(id): return false
	changed.emit()
	return true

func get_resource_hp(id: String, default_hp: int) -> int:
	if DungeonState.is_dungeon_id(id):
		var record: Dictionary=dungeon_state.instances.get(current_dungeon_namespace(),{})
		if record.get("removed",{}).get(id,false): return 0
		return int(record.get("resource_hp",{}).get(id,default_hp))
	if removed.get(id,false): return 0
	return int(outdoor_resource_hp.get(id,default_hp))

func _store_resource_hp(id: String, remaining_hp: int) -> bool:
	if DungeonState.is_dungeon_id(id):
		return _commit_dungeon_delta(id,remaining_hp)
	if remaining_hp<=0:
		outdoor_resource_hp.erase(id)
		removed[id]=true
	else:
		outdoor_resource_hp[id]=remaining_hp
	return true

func register_resource_damage(id: String, remaining_hp: int) -> bool:
	if id.is_empty() or id.length()>200 or remaining_hp<0 or remaining_hp>1000000: return false
	var previous: int=int(outdoor_resource_hp.get(id,0))
	if DungeonState.is_dungeon_id(id):
		if not id.begins_with("ore:") or not _valid_current_dungeon_id(id): return false
		previous=get_resource_hp(id,int(_dungeon_ids_cache[current_dungeon_namespace()][id]))
	if previous<=0 or remaining_hp>=previous: return false
	if not _store_resource_hp(id,remaining_hp): return false
	changed.emit()
	return true

func resource_action_result(target: Dictionary, strength: int, energy_cost: float, ground_point: Vector2 = Vector2.INF) -> Dictionary:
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
	var floor_namespace := current_dungeon_namespace() if DungeonState.is_dungeon_id(id) else ""
	var abyss := floor_namespace.begins_with("g3:")
	var receipt: String = "ground-resource:%s:%s" % [floor_namespace,id] if abyss else "ground-resource:%d:%s" % [day,id]
	var location: Dictionary={}
	if remaining_hp==0:
		if kind=="chest":
			if abyss:
				var prize: Dictionary = _dungeon_context_cache.get(floor_namespace,{}).get("chest_rewards",{}).get(id,{})
				if prize.is_empty():
					return result
				rewards.items = prize.items.duplicate(true)
				rewards.money = prize.money
			else:
				rewards.items={"relic":1,"stew":1}
				rewards.money=30
		else:
			rewards.items[kind]=2 if kind in ["wood","stone","fiber"] else 1
			if kind in ["wood","fiber","herb","flower"]:
				rewards.items[kind] += forage_bonus()
		if ground_point.is_finite() and (kind in ["stone","copper","iron","crystal"] or (abyss and kind=="chest")):
			location=_ground_location(ground_point)
			if location.is_empty() or reward_receipts.has(receipt) or pending_rewards.size()>=100000 or reward_receipts.size()>=100000:
				result.reason_code="invalid_ground_reward"
				result.message="Não há espaço seguro para deixar outra recompensa."
				return result
		elif not _reward_fits(rewards):
			result.reason_code="inventory_full"
			result.message="Libere espaço na mochila ou no saldo antes de recolher este recurso."
			return result
	if energy<energy_cost:
		result.reason_code="no_energy"
		result.message="Sem energia. Aguarde um pouco."
		return result
	if not _store_resource_hp(id,remaining_hp): return result
	energy-=energy_cost
	action_rest=0.7
	if remaining_hp==0:
		if location.is_empty():
			_deliver_reward_items(rewards)
			money+=int(rewards.money)
		else:
			_store_ground_reward(receipt,rewards,location)
			result.ground=true
		if kind!="chest": _apply_xp("mining" if kind in ["stone","copper","iron","crystal"] else "nature",8)
	changed.emit()
	result.success=true
	result.reason_code=""
	if kind == "chest":
		result.message = "Baú do Abismo aberto." if abyss else "Baú antigo • relíquia, ensopado e 30 ouros"
	else:
		result.message = "Recurso recolhido." if remaining_hp == 0 else ""
	result.remaining_hp=remaining_hp
	result.depleted=remaining_hp==0
	result.rewards=rewards if remaining_hp==0 else {}
	return result

func pack() -> Dictionary:
	var saved_plots: Dictionary={}
	for key: String in plots: saved_plots[key]=_normalized_plot(plots[key])
	var snapshot: Dictionary={"version":SAVE_VERSION,"world_seed":world_seed,"day":day,"minutes":minutes,"money":money,"hp":hp,"energy":energy,"hunger":hunger,"quest_index":quest_index,"region":region,"player_pos":[player_pos.x,player_pos.y],"inventory":inventory,"skills":skills,"flags":flags,"relations":relations,"talked_today":talked_today,"gifted_today":gifted_today,"social_events":social_events,"plots":saved_plots,"selected_seed":selected_seed,"storage":storage,"collection":collection,"completed_sides":completed_sides,"removed":removed,"dungeon_state":dungeon_state,"outdoor_resource_hp":outdoor_resource_hp,"pending_rewards":pending_rewards,"reward_receipts":reward_receipts,"equipment":equipment,"house_level":house_level,"animal":animal,"animal_fed":animal_fed,"pet":pet,"clovis":clovis,"play_seconds":play_seconds,"food_buff":food_buff,"rng_state":str(rng.state)}
	if not ground_reward_locations.is_empty(): snapshot["ground_reward_locations"]=ground_reward_locations
	if not equipment_levels.is_empty():
		snapshot["equipment_levels"] = equipment_levels
	if not inventory_order.is_empty():
		snapshot["inventory_order"] = inventory_order
	if not farm_sprinklers.is_empty():
		snapshot["farm_sprinklers"] = farm_sprinklers
	if not woodland_trees.is_empty():
		snapshot["woodland_trees"] = woodland_trees.duplicate(true)
	if not home_decor.is_empty():
		snapshot["home_decor"] = home_decor
	var book := _festival_book.pack()
	if not book.is_empty():
		snapshot["festival_book"] = book
	if not preview_save_regions.is_empty() and not preview_resident_positions.is_empty():
		snapshot["preview_resident_positions"] = preview_resident_positions
	return snapshot

func unpack(data: Dictionary) -> bool:
	if not _validate_save_data(data): return false
	return _install_validated_save(data)

func _install_validated_save(data: Dictionary) -> bool:
	# The current schema has passed Explorations.valid above. Legacy migration
	# validates the upgraded dungeon before this function assigns any field.
	var migrated: Dictionary = _migrate_save_data(data)
	if migrated.is_empty(): return false
	var pos: Array = migrated.player_pos
	for key in ["world_seed","day","minutes","money","hp","energy","hunger","quest_index","region","inventory","skills","flags","relations","talked_today","gifted_today","social_events","plots","selected_seed","storage","collection","completed_sides","removed","dungeon_state","outdoor_resource_hp","pending_rewards","reward_receipts","equipment","house_level","animal","animal_fed","pet","clovis","play_seconds","food_buff"]:
		set(key,migrated[key].duplicate(true) if migrated[key] is Dictionary else migrated[key])
	ground_reward_locations=migrated.get("ground_reward_locations",{}).duplicate(true)
	equipment_levels = migrated.get("equipment_levels", {}).duplicate(true)
	inventory_order = migrated.get("inventory_order", []).duplicate()
	farm_sprinklers = migrated.get("farm_sprinklers", {}).duplicate()
	woodland_trees = migrated.get("woodland_trees", {}).duplicate(true)
	home_decor = migrated.get("home_decor", {}).duplicate(true)
	_festival_book.install(migrated.get("festival_book", {}))
	_refresh_irrigation()
	preview_resident_positions = migrated.get("preview_resident_positions",{}).duplicate(true)
	player_pos = Vector2(float(pos[0]), float(pos[1]))
	rng.seed = world_seed
	rng.state = int(migrated.rng_state)
	_dungeon_ids_cache.clear()
	_dungeon_kinds_cache.clear()
	_dungeon_context_cache.clear()
	_validated_dungeon_state=dungeon_state.duplicate(true)
	action_rest = 0.0
	loaded = true
	changed.emit()
	return true

func _migrate_save_data(data: Dictionary) -> Dictionary:
	if int(data.version)==SAVE_VERSION:
		var current: Dictionary=data.duplicate(true)
		# Location recovery is a current gameplay rule, not only a legacy schema
		# migration. A locked marsh house must still resume at the safe farm.
		if current.region=="marsh_house" and not current.pet:
			current.region="farm"
			current.player_pos=[800,700]
		return current
	var result:=_legacy_migrate_save_data(data)
	var upgraded: Dictionary=Explorations.upgrade_v1(result.dungeon_state,int(result.world_seed),int(result.day))
	if not upgraded.valid: return {}
	result.dungeon_state=upgraded.state
	result.version=SAVE_VERSION
	return result

func _legacy_migrate_save_data(data: Dictionary) -> Dictionary:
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
	result.version=4
	if result.region=="marsh_house" and not result.pet:
		result.region="farm"
		result.player_pos=[800,700]
	return result

func _valid_number(value: Variant, minimum: float, maximum: float) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum

func _valid_nonnegative_integer(value: Variant, maximum: float = 1000000000.0) -> bool:
	return _valid_number(value, 0, maximum) and float(value) == floor(float(value))

func _valid_inventory_order(positions: Variant) -> bool:
	if not positions is Array or positions.size() < DEFAULT_SHORTCUTS.size() \
			or positions.size() > Content.ITEMS.size() + DEFAULT_SHORTCUTS.size() * 2:
		return false
	var seen := {}
	for item: Variant in positions:
		if not item is String:
			return false
		if item == "":
			continue
		if seen.has(item) or not (Content.ITEMS.has(item) or item in DEFAULT_SHORTCUTS):
			return false
		seen[item] = true
	return true

func _validate_save_data(data: Dictionary) -> bool:
	for required: String in ["version","world_seed","day","minutes","money","hp","energy","hunger","quest_index","region","player_pos","inventory","skills","flags","relations","talked_today","plots","collection","completed_sides","removed","equipment","house_level","animal","animal_fed","pet","clovis","play_seconds","food_buff","rng_state"]:
		if not data.has(required): return false
	if not _valid_nonnegative_integer(data.get("version", -1)) or int(data.version) not in [1,2,3,4,SAVE_VERSION]:
		return false
	var version:=int(data.version)
	if data.has("inventory_order") and (version < SAVE_VERSION or not _valid_inventory_order(data.inventory_order)):
		return false
	if data.has("equipment_levels"):
		var levels: Variant = data.equipment_levels
		if version < SAVE_VERSION or not levels is Dictionary or levels.size() > GEAR_UPGRADES.size():
			return false
		for piece: Variant in levels:
			if not piece is String or not GEAR_UPGRADES.has(piece) or not _valid_nonnegative_integer(levels[piece], 3):
				return false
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
	if not data.region is String:
		return false
	if data.region not in ["farm","farm_house","marsh_house","town","forest","lake","marsh","stone","grove","mine"]:
		if save_override.is_empty() or data.region not in preview_save_regions:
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
	if data.has("farm_sprinklers") and (version < SAVE_VERSION or not _valid_farm_sprinklers(data.farm_sprinklers, data.plots)):
		return false
	if data.has("woodland_trees") and (version < SAVE_VERSION or not _valid_woodland(data.woodland_trees, int(data.day))):
		return false
	if data.has("home_decor") and (version < SAVE_VERSION or not _valid_home_decor(data.home_decor, int(data.house_level), bool(data.pet))):
		return false
	if data.has("festival_book") and (version < SAVE_VERSION or not FestivalLedger.Records.valid(data.festival_book, int(data.day))):
		return false
	for tree in range(Farmstead.ORCHARD_SITES.size()):
		if not _valid_nonnegative_integer(data.flags.get(Farmstead.orchard_harvest_flag(tree), 0), int(data.day)):
			return false
	for tree in range(Farmstead.WOODLAND_SITES.size()):
		if not _valid_nonnegative_integer(data.flags.get(Farmstead.woodland_harvest_flag(tree), 0), int(data.day)):
			return false
	if not _valid_nonnegative_integer(data.flags.get(FarmHen.LAST_CARE, 0), int(data.day)) \
			or not _valid_nonnegative_integer(data.flags.get(FarmHen.CARE_LEVEL, 0), 10) \
			or not _valid_nonnegative_integer(data.flags.get(FarmHen.NEST_EGGS, 0), MAX_COUNT):
		return false
	if data.has("ground_reward_locations") and (version<SAVE_VERSION or not _valid_saved_ground_rewards(data)): return false
	if data.has("preview_resident_positions") and not _valid_preview_resident_positions(data): return false
	if data.has("rng_state") and (not data.rng_state is String or not data.rng_state.is_valid_int()):
		return false
	var rng_text: String = data.rng_state
	var rng_digits: String = rng_text.substr(1) if rng_text.begins_with("-") else rng_text
	var rng_limit: String = "9223372036854775808" if rng_text.begins_with("-") else "9223372036854775807"
	if rng_digits.length() > 19 or (rng_digits.length() == 19 and rng_digits.casecmp_to(rng_limit) > 0): return false
	if str(int(data.rng_state)) != data.rng_state: return false
	return true

func _valid_woodland(sites: Variant, saved_day: int) -> bool:
	if not sites is Dictionary or sites.size() > 4096:
		return false
	for id: Variant in sites:
		if not id is String or not Woodland.valid_id(id):
			return false
		var tree: Variant = sites[id]
		if not tree is Dictionary or tree.size() != 2:
			return false
		if not _valid_nonnegative_integer(tree.get("planted"), saved_day) \
				or not _valid_nonnegative_integer(tree.get("hp"), Woodland.HIT_POINTS):
			return false
		if int(tree.planted) > 0 and not id.begins_with("farm:"):
			return false
	return true

func _valid_preview_resident_positions(data: Dictionary) -> bool:
	var residents: Variant = data.preview_resident_positions
	if preview_save_regions.is_empty() or not residents is Dictionary or residents.size() > PREVIEW_RESIDENT_AREAS.size():
		return false
	for id: Variant in residents:
		var areas: Array = PREVIEW_RESIDENT_AREAS.get(id, [])
		var state: Variant = residents[id]
		if areas.is_empty() or not state is Dictionary or state.size() != 4:
			return false
		# The second entry is the resident's interior when an exterior precedes it.
		var required_area: String = areas[1] if areas.size() > 1 else areas[0]
		if required_area not in preview_save_regions:
			return false
		if state.get("area") not in areas or not _valid_nonnegative_integer(state.get("day"),int(data.day)):
			return false
		if state.area == "marsh_house" and not data.pet:
			return false
		for axis: String in ["x","y"]:
			var coordinate: Variant = state.get(axis)
			if typeof(coordinate) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(coordinate)):
				return false
			if float(coordinate) < 0.0 or float(coordinate) > 4096.0:
				return false
	return true

func _valid_v4_state(data: Dictionary) -> bool:
	if int(data.version)<5:
		if not DungeonState.valid(data.get("dungeon_state"),int(data.world_seed),int(data.day)): return false
	elif not Explorations.valid(data.get("dungeon_state"),int(data.world_seed),int(data.day)): return false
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

func _valid_saved_ground_rewards(data: Dictionary) -> bool:
	var locations: Variant=data.ground_reward_locations
	if not locations is Dictionary or locations.size()>data.pending_rewards.size(): return false
	for receipt: Variant in locations:
		if not receipt is String or not data.pending_rewards.has(receipt) or not _valid_ground_location(locations[receipt]): return false
		var location: Dictionary=locations[receipt]
		var source: String=data.pending_rewards[receipt].source
		if location.region=="mine" and not data.dungeon_state.instances.has(location.floor): return false
		if source=="combat":
			if location.region!="mine" or not receipt.begins_with("combat:"+str(location.floor)+":"): return false
		elif source!="story" or not receipt.begins_with("ground-resource:"): return false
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

func _valid_home_decor(value: Variant, level: int, adopted: bool) -> bool:
	if not value is Dictionary or value.size() > HomeDecor.SLOTS.size():
		return false
	for house in value:
		if not house is String or not HomeDecor.SLOTS.has(house) or (house == "marsh_house" and not adopted):
			return false
		var slots := HomeDecor.slots_for(house, level)
		if not value[house] is Dictionary or value[house].size() > slots.size():
			return false
		for slot in value[house]:
			if not slot is String or not slots.has(slot) or value[house][slot] not in HomeDecor.PIECES:
				return false
	return true

func _valid_farm_sprinklers(values: Variant, saved_plots: Dictionary) -> bool:
	if not values is Dictionary or values.size() > FarmSupplies.CULTIVATION_BOUNDS.get_area():
		return false
	for id: Variant in values:
		if not id is String or id.length() > 10 or not values[id] is String or not FarmSupplies.is_sprinkler(values[id]):
			return false
		var cell := FarmSupplies.cell_from_key(id)
		if id != FarmSupplies.key(cell) or not FarmSupplies.CULTIVATION_BOUNDS.has_point(cell) or saved_plots.has(id):
			return false
	return true

func _valid_plot(value: Variant, version: int) -> bool:
	if not value is Dictionary: return false
	var fields: Array[String]=["tilled","planted","watered","age"]
	if version>=2: fields.append_array(["crop_id","regrowing"])
	if version >= SAVE_VERSION and value.has("fertilized"):
		if not value.fertilized is bool or not value.get("tilled", false):
			return false
		fields.append("fertilized")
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
	var previous_primary:=_read_save_data(path)
	var previous_backup:=_read_save_data(path+".bak")
	if _future_save(previous_primary) or _future_save(previous_backup):
		last_save_result=_action_result(false,"future_version","Este progresso foi criado por uma versão mais recente. O arquivo foi preservado.")
		notice.emit(last_save_result.message)
		return false
	if _unsupported_dungeon_save(previous_primary) or _unsupported_dungeon_save(previous_backup):
		last_save_result=_action_result(false,"unsupported_dungeon_format","Este progresso usa um formato de exploração não suportado. O arquivo foi preservado.")
		notice.emit(last_save_result.message)
		return false
	# Validate exactly the JSON representation that will reach the filesystem.
	# Native StringName dictionary keys serialize to ordinary JSON object keys;
	# a stricter in-memory key-type check would reject otherwise valid old callers.
	var encoded:=JSON.stringify(pack(),"",true,true)
	var snapshot: Dictionary=JSON.parse_string(encoded)
	if not _validate_save_data(snapshot):
		last_save_result=_action_result(false,"invalid_state","O progresso atual não pôde ser validado. Seu arquivo anterior foi preservado.")
		notice.emit(last_save_result.message)
		return false
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		notice.emit("Não foi possível salvar: verifique espaço e permissão.")
		return false
	var encoded_bytes := encoded.to_utf8_buffer()
	file.store_buffer(encoded_bytes)
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	# Read back the exact bytes of the validated snapshot.
	if write_error != OK or FileAccess.get_file_as_bytes(temp) != encoded_bytes:
		notice.emit("Salvamento incompleto. Seu progresso anterior foi preservado.")
		return false
	# Stage the backup beside the save so an incomplete copy stays out of recovery.
	if _validate_save_data(previous_primary):
		var backup := path + ".bak"
		var backup_temp := backup + ".tmp"
		if DirAccess.copy_absolute(path, backup_temp) != OK or DirAccess.rename_absolute(backup_temp, backup) != OK:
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
	for receipt: String in recovered.get("ground_reward_locations",{}).keys():
		if recovered.ground_reward_locations[receipt].region=="mine":
			recovered.ground_reward_locations.erase(receipt)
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
		if _unsupported_dungeon_save(parsed):
			last_load_result=_action_result(false,"unsupported_dungeon_format","Este progresso usa um formato de exploração não suportado. O arquivo foi preservado.")
			notice.emit(last_load_result.message)
			return false
		if not _validate_save_data(parsed): continue
		var migrated: Dictionary=parsed
		if int(parsed.version)<5:
			migrated=_legacy_migrate_save_data(parsed)
			if not DungeonState.valid(migrated.dungeon_state,int(migrated.world_seed),int(migrated.day)): continue
			if not DungeonState.compatible(migrated.dungeon_state):
				migrated=_recover_generator(migrated,candidate)
				if migrated.is_empty():
					last_load_result=_action_result(false,"recovery_failed","Não foi possível preservar o arquivo original. Libere espaço antes de recuperar esta exploração.")
					notice.emit(last_load_result.message)
					return false
		# Legacy recovery can produce a different snapshot. Keep its full
		# rescreening while applying the already validated current snapshot once.
		var applied := unpack(migrated) if int(parsed.version) < SAVE_VERSION else _install_validated_save(migrated)
		if applied:
			if last_load_result.reason_code!="generator_recovered": last_load_result=_action_result(true,"backup_recovered" if candidate!=path else "loaded","Progresso recuperado da cópia de segurança." if candidate!=path else "Progresso carregado.")
			if last_load_result.reason_code!="loaded": notice.emit(last_load_result.message)
			return true
	return false

func _unsupported_dungeon_save(data: Dictionary) -> bool:
	if not _valid_nonnegative_integer(data.get("version",-1)) or int(data.version)!=5 or not data.get("dungeon_state") is Dictionary: return false
	var value: Dictionary=data.dungeon_state
	if value.has("schema_version") and (not _valid_nonnegative_integer(value.schema_version) or int(value.schema_version)!=2): return true
	if value.get("explorations") is Dictionary:
		for descriptor: Variant in value.explorations.values():
			if not descriptor is Dictionary: continue
			if descriptor.has("generator_version") and (not _valid_nonnegative_integer(descriptor.generator_version) or int(descriptor.generator_version) not in [1,2,3]): return true
			if descriptor.has("generator_version") and int(descriptor.generator_version)==2:
				if not descriptor.get("placement_policy_id") is String or not descriptor.get("terrain_source_sha256") is String: return true
				if descriptor.placement_policy_id!=Explorations.Dispatch.V2.PLACEMENT_POLICY_ID or descriptor.terrain_source_sha256!=Explorations.Dispatch.V1_SOURCE_SHA256: return true
				if descriptor.get("capability_keys") is Array:
					for capability: Variant in descriptor.capability_keys:
						if capability is String and capability not in Explorations.Dispatch.V2.CAPABILITY_ORDER: return true
				if descriptor.get("requested_sizes") is Array:
					for size: Variant in descriptor.requested_sizes:
						if size is Array and size.size()==2 and _valid_nonnegative_integer(size[0],1000000) and _valid_nonnegative_integer(size[1],1000000):
							if Vector2i(int(size[0]),int(size[1])) not in Explorations.Dispatch.V2.SIZES: return true
	if value.get("instances") is Dictionary:
		for record: Variant in value.instances.values():
			if record is Dictionary and record.has("codec_schema") and (not record.codec_schema is String or record.codec_schema!=Explorations.Codec.SCHEMA): return true
	return false

func has_save() -> bool:
	var path: String = save_override if not save_override.is_empty() else SAVE_PATH
	for candidate: String in [path,path+".bak"]:
		var data:=_read_save_data(candidate)
		if _future_save(data) or _unsupported_dungeon_save(data): return false
		if _validate_save_data(data): return true
	return false
