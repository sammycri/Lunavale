extends SceneTree
## BL-008 regression candidates. Expected to fail until the E1 transaction/save
## contract is implemented. Fixtures are explicit; no personal save is accessed.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const WorkApproach = preload("res://tests/work_contact_approach.gd")
const MAX_COUNT := 1000000000
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var failures: Array[String] = []
var checks := 0
var observations: Array[Dictionary] = []
var fixtures: Array[Dictionary] = []
var change_snapshots: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)

func _run() -> void:
	game = root.get_node("Game")
	directory = "user://resource_transactions_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override = directory+"/state.json"
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	driver = Driver.new(main)
	await _resource_case("wood","wood",MAX_COUNT-1,false)
	await _resource_case("herb","herb",MAX_COUNT,false)
	await _resource_case("copper","copper",MAX_COUNT,false)
	await _resource_case("chest","relic",MAX_COUNT,false)
	await _resource_case("chest","stew",MAX_COUNT,false)
	await _resource_case("chest","money",MAX_COUNT-29,false)
	await _resource_case("wood","wood",MAX_COUNT-2,true)
	await _resource_case("copper","copper",MAX_COUNT-1,true)
	await _resource_case("chest","money",MAX_COUNT-30,true)
	_harvest_rng()
	_save_availability()
	await _partial_damage()
	_transaction_boundaries()
	_resource_api_rejections()
	_milestone_boundaries()
	_pending_reward_contract()
	_capture_transactions()
	_fishing_preflight_and_day_reset()
	_household_transactions()
	await _finish()

func _fixture(label: String, region: String = "forest", position: Vector2 = Vector2(800,544)) -> void:
	driver.release_all()
	main.ui.close()
	game.new_game()
	main.set_region(region,position,false)
	main.facing = Vector2.DOWN
	main.world.resources.clear()
	main.world.bugs.clear()
	main.enemies.clear()
	fixtures.append({"case":label,"setup":"Fresh in-memory state; region and hero position assigned; ambient resources, insects and enemies cleared; production collision and input retained","region":region,"position":[position.x,position.y]})

func _resource_snapshot(resource: Dictionary) -> Dictionary:
	return {"inventory":game.inventory.duplicate(true),"money":game.money,"removed":game.removed.duplicate(true),"skills":game.skills.duplicate(true),"energy":snappedf(game.energy,0.001),"rng":str(game.rng.state),"hp":resource.get("hp",-1)}

func _resource_case(kind: String, capped: String, initial: int, should_succeed: bool) -> void:
	var label := "%s_%s_%d"%[kind,capped,initial]
	_fixture(label)
	if capped=="money": game.money=initial
	else: game.inventory[capped]=initial
	var resource := {"id":"transaction_fixture_"+label,"kind":kind,"pos":main.hero+(Vector2(2,36) if kind=="copper" else Vector2(0,28))}
	if kind=="copper": resource.hp=1
	main.world.resources.append(resource)
	fixtures.append({"case":label,"setup":"One explicitly named resource; loose items28px ahead, copper offset(2,36) places its exposed face under Q25 and has1HP; target stack or money at declared boundary","resource":kind,"capacity_field":capped,"initial":initial})
	await driver.advance(1.0/60.0)
	var before := _resource_snapshot(resource)
	if kind=="copper":
		await driver.tap_key(KEY_4)
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.45)
	else:
		await driver.tap_key(KEY_E)
	var after := _resource_snapshot(resource)
	observations.append({"case":label,"expected":"Full grant exactly once" if should_succeed else "Reject atomically without removal, HP damage, cost, XP, inventory, money or RNG changes","before":before,"after":after,"save_valid":game._validate_save_data(game.pack())})
	if should_succeed:
		_check(game.removed.has(resource.id),label+": fitting reward collects resource")
		var expected: int = initial+(30 if capped=="money" else 2 if kind=="wood" else 1)
		_check((game.money if capped=="money" else game.count(capped))==expected,label+": exact-capacity reward is complete")
		var granted := _resource_snapshot(resource)
		await driver.tap_key(KEY_E)
		_check(_resource_snapshot(resource)==granted,label+": repeat interaction cannot duplicate reward")
	else:
		_check(after==before,label+": rejected reward preserves all transaction participants")
	_check(game._validate_save_data(game.pack()),label+": resulting state remains saveable")

func _harvest_rng() -> void:
	_fixture("harvest_rng_rollback","farm",Vector2(560,586))
	var cell := Vector2i(17,19)
	game.plots["17,19"]={"tilled":true,"planted":true,"watered":true,"age":2,"crop_id":"turnip","regrowing":false}
	game.skills.farming=1500
	# Locate a real RNG state with a two-item farming bonus, then rewind exactly.
	var candidate: int = game.rng.state
	while true:
		candidate = game.rng.state
		if game.rng.randf()<0.45: break
	game.rng.state=candidate
	game.inventory.turnip=MAX_COUNT-1
	var before: Dictionary = game.pack().duplicate(true)
	var result: Dictionary = game.farm_action_result(cell,0)
	_check(not result.success and result.reason_code=="harvest_full","Bonus harvest exceeding remaining capacity is refused")
	_check(game.pack()==before,"Refused bonus harvest preserves plot, inventory, XP and RNG")
	var rng_preserved: bool = game.rng.state==candidate
	game.inventory.turnip=MAX_COUNT-2
	result=game.farm_action_result(cell,0)
	_check(result.success and game.count("turnip")==MAX_COUNT,"Freeing capacity receives the same rolled bonus")
	observations.append({"case":"harvest_rng_rollback","fixture":"Ripe legacy turnip, farming level10, real RNG state selected for bonus, one then two free capacity slots; calls authoritative agricultural transaction directly","refusal_preserved_rng":rng_preserved,"retry_result":result,"final_count":game.count("turnip")})

func _clear_slot() -> void:
	for suffix: String in ["",".bak",".tmp"]:
		var path: String=directory+"/state.json"+suffix
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)

func _write(path: String, text: String) -> void:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _save_availability() -> void:
	_fixture("corrupt_save_availability")
	_clear_slot()
	var path:=directory+"/state.json"
	_write(path,"{invalid-primary")
	_write(path+".bak","{invalid-backup")
	var before: Dictionary=game.pack().duplicate(true)
	var offered: bool=game.has_save()
	var loaded: bool=game.load_game()
	var state_preserved: bool=game.pack()==before
	_check(not offered,"Continue is not offered when primary and backup are both corrupt")
	_check(not loaded and state_preserved,"Failed load is atomic and leaves live state unchanged")
	_write(path+".bak",JSON.stringify(before))
	_check(game.has_save() and game.load_game(),"A valid backup remains available behind a corrupt primary")
	observations.append({"case":"corrupt_save_availability","fixture":"Only the process-owned slot; invalid primary/backup, then valid backup","corrupt_primary_and_backup_offers_continue":offered,"corrupt_load_returned":loaded,"live_state_preserved":state_preserved})

func _partial_damage() -> void:
	_fixture("partial_damage_reload","mine",Vector2.ZERO)
	# Restore the generator's real resources for this case; remove only enemies
	# so the fixture isolates mining/reload rather than combat.
	main.set_region("mine",Vector2.ZERO,false,1,false)
	main.enemies.clear()
	main.world.portals.clear() # isolate save/contact from automatic floor travel
	driver.nav_key=""
	var ore: Dictionary={}
	var approach: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.kind!="copper": continue
		approach=WorkApproach.input_candidate(main,driver,candidate)
		if approach.is_empty(): continue
		ore=candidate
		break
	_check(not ore.is_empty(),"Generated floor offers an approachable copper deposit")
	if ore.is_empty(): return
	_check(await driver.walk_to(approach.feet),"Generated partial-damage fixture reaches exposed face by normal input")
	await driver.advance(1.0/60.0)
	await driver.tap_key(KEY_4)
	await driver.mouse_click_world(main.hero+Vector2(approach.heading)*60)
	await driver.advance(0.45)
	var remaining: int=int(ore.hp)
	var id: String=ore.id
	_check(remaining>0 and remaining<2,"Real input applies one non-final mining contact")
	await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Mining fixture saves through the real pause menu")
	_check(await driver.activate_button("Continuar"),"Mining fixture reloads through the real title")
	var restored_hp := -1
	for candidate: Dictionary in main.world.resources:
		if candidate.id==id: restored_hp=int(candidate.hp)
	_check(restored_hp==remaining,"Reload preserves partial damage on the same generated resource identity")
	observations.append({"case":"partial_damage_reload","fixture":"Real generated floor1 deposit; actor walks to an exposed Q25 face using normal input; combat/automatic portals omitted; mining/pause/continue by InputEvent","id":id,"hp_before_save":remaining,"hp_after_continue":restored_hp,"generated_version":main.world.data.get("generator_version"),"save_keys":game.pack().keys(),"scope_note":"Versioned identity and supported save semantics belong to E1; expanded dungeon content belongs to E4"})

func _observe_change() -> void:
	change_snapshots.append(game.pack().duplicate(true))

func _watch() -> void:
	_check(game._validate_save_data(game.pack()),"Transaction fixture is valid before observing its action")
	change_snapshots.clear()
	if not game.changed.is_connected(_observe_change): game.changed.connect(_observe_change)

func _unwatch() -> void:
	if game.changed.is_connected(_observe_change): game.changed.disconnect(_observe_change)

func _one_commit(label: String) -> void:
	_check(change_snapshots.size()==1,label+": emits one changed notification")
	if not change_snapshots.is_empty():
		_check(change_snapshots[0]==game.pack(),label+": observer sees the fully committed result")
	_check(game._validate_save_data(game.pack()),label+": committed result is saveable")
	if not game._validate_save_data(game.pack()): observations.append({"case":"invalid_commit_"+label,"state":game.pack().duplicate(true)})
	_unwatch()

func _transaction_boundaries() -> void:
	_fixture("API_unknown_ids_and_capacity")
	_watch()
	var before: Dictionary=game.pack().duplicate(true)
	game.add("missing_item",1)
	_check(game.pack()==before and change_snapshots.is_empty(),"Unknown add cannot create an unsaveable item")
	_unwatch()
	_fixture("consume_unknown_zero")
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.consume({"missing_item":0}),"Unknown zero-cost ingredient is refused")
	_check(game.pack()==before and change_snapshots.is_empty(),"Unknown zero-cost consumption has no mutation or signal")
	_unwatch()
	for item: String in ["old_chip","pet_token"]:
		_fixture("protected_buy_"+item)
		_watch()
		before=game.pack().duplicate(true)
		_check(not game.buy(item,1,0),"Shop API cannot mint protected narrative item: "+item)
		_check(game.pack()==before and change_snapshots.is_empty(),"Protected purchase rejection is atomic: "+item)
		_unwatch()
	_fixture("collection_capacity")
	game.collection["fish"]=MAX_COUNT
	_watch()
	before=game.pack().duplicate(true)
	game.add("fish",1)
	_check(game.pack()==before and change_snapshots.is_empty(),"Collection overflow rejects inventory grant as one transaction")
	_unwatch()
	_fixture("buy_collection_capacity")
	game.collection["fish"]=MAX_COUNT
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.buy("fish",1,10),"Purchase rejects an overflowing collection total")
	_check(game.pack()==before and change_snapshots.is_empty(),"Refused purchase preserves money as well as inventory and collection")
	_unwatch()
	_fixture("stack_exact_fit")
	game.inventory["wood"]=MAX_COUNT-1
	_watch()
	game.add("wood",1)
	_check(game.count("wood")==MAX_COUNT,"Add accepts exactly the final free stack slot")
	_one_commit("Exact stack fit")
	_watch()
	before=game.pack().duplicate(true)
	game.add("wood",1)
	_check(game.pack()==before and change_snapshots.is_empty(),"Full stack rejects add without notification")
	_unwatch()
	_fixture("upgrade_observer_atomicity")
	game.inventory.merge({"copper":5,"wood":4},true)
	game.money=100
	_watch()
	_check(game.upgrade() and game.equipment==1 and game.money==0 and game.count("copper")==0 and game.count("wood")==0,"Equipment upgrade commits exact materials and price")
	_one_commit("Equipment upgrade")
	_fixture("house_observer_atomicity")
	game.inventory.merge({"wood":10,"stone":6},true)
	game.money=150
	var initial_house: int=game.house_level
	_watch()
	_check(game.upgrade_house() and game.house_level==initial_house+1 and game.money==0,"House upgrade commits price and level")
	_one_commit("House upgrade")
	_fixture("adoption_observer_atomicity")
	game.flags["boss4"]=true
	game.inventory.merge({"wood":6,"fish":1},true)
	_watch()
	_check(game.adopt_pet() and game.pet and game.flag("pet") and game.count("pet_token")==1,"Adoption commits pet, protected token, flag and materials")
	_one_commit("Adoption")
	_fixture("repair_observer_atomicity")
	game.flags["boss8"]=true
	game.inventory.merge({"crystal":4,"iron":4,"fiber":6,"gear":1,"old_chip":1,"pet_token":1},true)
	_watch()
	_check(game.repair_clovis() and game.clovis and game.flag("clovis") and game.count("pet_token")==0,"Authored repair may consume protected parts")
	_one_commit("Clovis repair")
	_fixture("bulk_recipe_compatibility")
	game.inventory.merge({"iron":9,"wood":6},true)
	_watch()
	_check(game.craft("gear",3) and game.count("gear")==3 and game.count("iron")==0 and game.count("wood")==0 and game.skills.farming==15,"Bulk recipe preserves batches, ingredients and XP")
	_one_commit("Bulk recipe")
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.craft("gear",1) and game.pack()==before and change_snapshots.is_empty(),"Failed recipe remains atomic after resource refactor")
	_unwatch()
	_fixture("storage_capacity")
	game.storage.farm_house["wood"]=MAX_COUNT
	game.inventory["wood"]=1
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.transfer_storage("farm_house","wood",1,true) and game.pack()==before and change_snapshots.is_empty(),"Full storage rejects transfer without losing the carried item")
	_unwatch()
	observations.append({"case":"API_transaction_boundaries","fixture":"Fresh in-memory states with explicit stack, collection, material and currency boundaries; direct authoritative Game APIs; observers record every changed snapshot","scope":"No UI claim; recipe batches and authorized protected-part repair remain compatible"})

func _pending_money() -> int:
	var total:=0
	var entries: Variant=game.pack().get("pending_rewards",{})
	if entries is Dictionary:
		for reward: Variant in entries.values():
			if reward is Dictionary: total+=int(reward.get("money",0))
	return total

func _resource_api_rejections() -> void:
	if not game.has_method("resource_action_result"): return
	_fixture("resource_payload_rejections")
	for request: Array in [[{"id":"fixture","kind":"copper","hp":[]},1,4.0],[{"id":"fixture","kind":"copper","hp":2},0,4.0],[{"id":"fixture","kind":"copper","hp":2},1,-1.0],[{"id":"fixture","kind":"copper","hp":2},1,NAN],[{"id":"fixture","kind":"unknown","hp":2},1,4.0],[{"id":"","kind":"copper","hp":2},1,4.0]]:
		_watch()
		var before: Dictionary=game.pack().duplicate(true)
		var result: Dictionary=game.resource_action_result(request[0],request[1],request[2])
		_check(not result.success and game.pack()==before and change_snapshots.is_empty(),"Malformed resource contact is atomic: "+str(request))
		_unwatch()
	_fixture("daily_production_full_stack")
	game.animal=true
	game.animal_fed=true
	game.inventory["egg"]=MAX_COUNT
	_watch()
	game.sleep_day()
	_check(game.day==2 and not game.animal_fed and game.count("egg")==MAX_COUNT and game.pending_rewards.size()==1,"Full egg stack retains daily animal production as a pending package")
	_one_commit("Daily production with pending items")
	game.inventory["egg"]=MAX_COUNT-2
	var result: Dictionary=game.claim_pending_rewards()
	_check(result.success and game.count("egg")==MAX_COUNT and game.pending_rewards.is_empty(),"Daily overflow is delivered after capacity becomes available")

func _milestone_boundaries() -> void:
	_fixture("quest_currency_overflow")
	game.money=MAX_COUNT
	game.flags["talk_celia"]=true
	_watch()
	_check(game.complete_quest() and game.quest_index==1,"Ready first quest completes at currency ceiling")
	_check(game.money==MAX_COUNT and _pending_money()==40,"Quest40 coins remain recoverable without exceeding save limits")
	_one_commit("Quest milestone with pending currency")
	_check(game.save_game(),"Quest progress with pending reward can actually be saved")
	var before: Dictionary=game.pack().duplicate(true)
	_check(not game.complete_quest() and game.pack()==before,"Completed quest cannot duplicate its reward while next quest is unready")
	_fixture("side_currency_overflow")
	game.money=MAX_COUNT
	game.inventory["wood"]=2
	var request: Dictionary={"id":"test_delivery","item":"wood","amount":2,"reward":30,"npc":"bento","xp_skill":"mining"}
	_watch()
	_check(game.deliver_side(request) and game.completed_sides.get(request.id,false) and game.count("wood")==0,"Side delivery commits its authorized ingredients and completion")
	_check(game.money==MAX_COUNT and _pending_money()==30,"Side reward30 coins is pending instead of becoming unsaveable")
	_one_commit("Side quest with pending currency")
	before=game.pack().duplicate(true)
	_check(not game.deliver_side(request) and game.pack()==before,"Repeated delivery does not duplicate pending currency or reputation")
	observations.append({"case":"milestone_overflow","fixture":"Ready first quest or legacy-compatible side request, currency exactlyMAX; direct Game APIs","expected":"One atomic change, completion retained, complete unpaid currency recoverable exactly once"})

func _pending_reward_contract() -> void:
	var available: bool=game.has_method("grant_reward") and game.has_method("claim_pending_rewards")
	_check(available,"BL008 grant_reward/claim_pending_rewards APIs exist")
	if not available:
		observations.append({"case":"pending_reward_contract","status":"API_NOT_IMPLEMENTED","expected":"Combat receipt persists across full inventory, save/reload and duplicate callbacks; claim grants once"})
		return
	_fixture("invalid_reward_payloads")
	for malformed: Dictionary in [{"source":"combat","items":{"unknown_item":1},"money":0},{"source":"combat","items":{"copper":-1},"money":0},{"source":"combat","items":{"copper":1.5},"money":0},{"source":"combat","items":{},"money":-1},{"source":"combat","items":{},"money":MAX_COUNT+1}]:
		_watch()
		var invalid_before: Dictionary=game.pack().duplicate(true)
		var rejected: Dictionary=game.call("grant_reward","combat:invalid_payload",malformed,true)
		_check(not rejected.get("success",false) and game.pack()==invalid_before and change_snapshots.is_empty(),"Malformed reward cannot create a receipt, spend RNG or mutate state: "+str(malformed))
		_unwatch()
	_fixture("combat_reward_receipt")
	game.money=MAX_COUNT
	game.inventory["copper"]=MAX_COUNT
	var receipt:="combat:g1:s82424:d1:story:f1:enemy:1:1:false:0"
	var reward:={"source":"combat","items":{"copper":1},"money":25}
	_watch()
	var result: Dictionary=game.call("grant_reward",receipt,reward,true)
	_check(result.get("success",false) and game.money==MAX_COUNT and game.count("copper")==MAX_COUNT,"Unavoidable combat grant is retained when capacity is full")
	_check(_pending_money()==25,"Combat money is retained in pending reward")
	_one_commit("Combat reward pending")
	var before: Dictionary=game.pack().duplicate(true)
	result=game.call("grant_reward",receipt,reward,true)
	_check(result.get("success",false) and game.pack()==before,"Replayed combat receipt cannot duplicate a pending reward")
	_check(game.save_game() and game.load_game(),"Pending reward survives an actual isolated save roundtrip")
	before=game.pack().duplicate(true)
	result=game.call("claim_pending_rewards")
	_check(game.pack()==before,"Claim with no capacity preserves full pending reward")
	game.money=MAX_COUNT-25
	game.inventory["copper"]=MAX_COUNT-1
	_watch()
	result=game.call("claim_pending_rewards")
	_check(result.get("success",false) and game.money==MAX_COUNT and game.count("copper")==MAX_COUNT and _pending_money()==0,"Freed capacity receives all deferred loot exactly once")
	_one_commit("Claim pending reward")
	before=game.pack().duplicate(true)
	game.call("claim_pending_rewards")
	game.call("grant_reward",receipt,reward,true)
	_check(game.pack()==before,"Claim/replayed kill after claim cannot mint loot again")
	_check(game.save_game() and game.load_game(),"Claimed receipt survives reload")
	before=game.pack().duplicate(true)
	game.call("grant_reward",receipt,reward,true)
	_check(game.pack()==before,"Reload does not forget the completed combat receipt")
	observations.append({"case":"combat_reward_receipt","fixture":"Full coin and copper balances, explicit generator1 legacy enemy receipt; direct future API, no simulated combat kill","receipt_id":receipt,"scope":"Controller kill-contact route requires root integration coverage in addition to this transaction test"})

func _capture_transactions() -> void:
	var fish:="fish_lambari_cobre"
	var butterfly:="bug_borboleta_manteiga"
	_fixture("capture_invalid_and_refused")
	for request: Array in [["",butterfly],["ore:1:1:false:0",butterfly],["old_chip",butterfly],["insect_fixture","missing_species"],["insect_fixture",fish]]:
		_watch()
		var before: Dictionary=game.pack().duplicate(true)
		var result: Dictionary=game.catch_insect_result(request[0],request[1])
		_check(not result.success and game.pack()==before and change_snapshots.is_empty(),"Invalid insect target/species preserves all state: "+str(request))
		_unwatch()
	for boundary: String in ["inventory_full","low_energy"]:
		_fixture("insect_"+boundary)
		if boundary=="inventory_full": game.inventory["butterfly"]=MAX_COUNT
		else: game.energy=2.99
		_watch()
		var before: Dictionary=game.pack().duplicate(true)
		var result: Dictionary=game.catch_insect_result("insect_fixture",butterfly)
		_check(not result.success and result.reason_code==boundary and game.pack()==before and change_snapshots.is_empty(),"Insect refusal preserves target, XP, counters, RNG and energy: "+boundary)
		_unwatch()
	_fixture("insect_lifetime_saturation")
	game.collection["butterfly"]=MAX_COUNT
	game.collection[butterfly]=MAX_COUNT
	game.inventory["butterfly"]=MAX_COUNT-1
	game.energy=3
	_watch()
	var result: Dictionary=game.catch_insect_result("insect_fixture",butterfly)
	_check(result.success and game.count("butterfly")==MAX_COUNT and game.energy==0 and game.skills.nature==18 and game.removed.get("insect_fixture",false),"Insect contact commits one item, energy3, natureXP18 and removal together")
	_check(game.collection.butterfly==MAX_COUNT and game.collection[butterfly]==MAX_COUNT,"Lifetime species/category counters saturate without discarding the earned insect")
	_one_commit("Insect with saturated lifetime counters")
	_watch()
	var before: Dictionary=game.pack().duplicate(true)
	result=game.catch_insect_result("insect_fixture",butterfly)
	_check(not result.success and result.reason_code=="already_removed" and game.pack()==before and change_snapshots.is_empty(),"Repeated insect contact cannot charge or grant twice")
	_unwatch()
	_fixture("fish_invalid_payload")
	for species_id: String in ["missing_species",butterfly]:
		_watch()
		before=game.pack().duplicate(true)
		result=game.fishing_result(species_id,"d1:r123")
		_check(not result.success and game.pack()==before and change_snapshots.is_empty(),"Non-fish species cannot create a fishing receipt: "+species_id)
		_unwatch()
	_watch()
	before=game.pack().duplicate(true)
	result=game.fishing_result(fish,"")
	_check(not result.success and game.pack()==before and change_snapshots.is_empty(),"Empty fishing session cannot create a reward")
	_unwatch()
	_fixture("fish_complete_pending_package")
	game.collection["fish"]=MAX_COUNT
	game.collection[fish]=MAX_COUNT
	game.inventory["fish"]=MAX_COUNT-1
	var session_id:="d%d:r%s"%[game.day,str(game.rng.state)]
	_watch()
	result=game.fishing_result(fish,session_id)
	_check(result.success and result.pending and game.count("fish")==MAX_COUNT-1 and game.pending_rewards.size()==1,"One free slot retains both earned fish as one complete pending package")
	_check(game.collection.fish==MAX_COUNT and game.collection[fish]==MAX_COUNT and game.skills.fishing==20,"Fishing records capped lifetime progress and XP20 immediately, despite delayed item delivery")
	_one_commit("Pending fish with saturated counters")
	_watch()
	before=game.pack().duplicate(true)
	result=game.fishing_result(fish,session_id)
	_check(result.success and result.reason_code=="already_applied" and game.pack()==before and change_snapshots.is_empty(),"Repeated fishing callback cannot duplicate XP, species or pending items")
	_unwatch()
	_check(game.save_game() and game.load_game(),"Fishing debt and receipt survive an actual isolated save/load")
	game.inventory["fish"]=MAX_COUNT-2
	_watch()
	result=game.claim_pending_rewards()
	_check(result.success and game.count("fish")==MAX_COUNT and game.pending_rewards.is_empty() and game.collection.fish==MAX_COUNT and game.skills.fishing==20,"Claim delivers exactly two fish despite saturated lifetime statistics, without repeating XP")
	_one_commit("Claim saturated fishing reward")
	_watch()
	before=game.pack().duplicate(true)
	result=game.fishing_result(fish,session_id)
	_check(result.success and game.pack()==before and change_snapshots.is_empty(),"Claimed fishing receipt remains idempotent after reload")
	_unwatch()
	_fixture("fish_immediate_exact_fit")
	game.inventory["fish"]=MAX_COUNT-2
	game.collection["fish"]=MAX_COUNT-1
	_watch()
	result=game.fishing_result(fish,"d1:r123")
	_check(result.success and not result.pending and game.count("fish")==MAX_COUNT and game.collection.fish==MAX_COUNT and game.collection[fish]==1 and game.skills.fishing==20,"Immediate fish delivery fills exactly two slots and saturates only historical category count")
	_one_commit("Immediate fishing reward")
	observations.append({"case":"capture_atomicity","fixture":"Explicit inventory/energy/lifetime counter boundaries; Game APIs only, controller owns spatial and minigame eligibility","semantics":"Fishing queues all2 items if needed, credits species/XP once; insect refuses inventory/energy shortage; both capture lifetime counters saturate at1e9, separate from generic add behavior"})

func _fishing_preflight_and_day_reset() -> void:
	_fixture("fishing_preflight_receipt_capacity")
	game.inventory["fish"]=MAX_COUNT
	_watch()
	var before: Dictionary=game.pack().duplicate(true)
	_check(game.fishing_status().success and game.pack()==before and change_snapshots.is_empty(),"Pure preflight permits a full fish stack because earned fish can be pending")
	_unwatch()
	for index in range(100000): game.reward_receipts["fishing:d1:r%d"%index]=true
	_watch()
	before=game.pack().duplicate(true)
	var status: Dictionary=game.fishing_status()
	_check(not status.success and status.reason_code=="receipt_limit" and game.pack()==before and change_snapshots.is_empty(),"Pure preflight refuses exhausted receipt capacity before consuming energy, RNG or stats")
	_unwatch()
	game.reward_receipts.erase("fishing:d1:r99999")
	_check(game.fishing_status().success,"The final free receipt slot is usable")
	_fixture("fishing_day_reset_preserves_debt")
	game.inventory["fish"]=MAX_COUNT
	_check(game.fishing_result("fish_lambari_cobre","d1:r11").pending,"Day-reset fixture earns a genuine unpaid fishing package")
	game.inventory["fish"]=0
	var paid: Dictionary=game.fishing_result("fish_lambari_cobre","d1:r22")
	_check(paid.success and not paid.pending,"Day-reset fixture also earns a paid fishing package")
	_watch()
	game.sleep_day()
	_check(game.day==2 and game.reward_receipts.has("fishing:d1:r11") and game.pending_rewards.has("fishing:d1:r11"),"New day retains the entire unpaid fishing debt and its anti-replay receipt")
	_check(not game.reward_receipts.has("fishing:d1:r22"),"New day prunes only paid fishing receipts after controller sessions have ended")
	_one_commit("New day with fishing debt")
	_check(game.claim_pending_rewards().success and game.count("fish")==4 and game.skills.fishing==40,"Prior-day fishing debt remains claimable without repeating capture XP")
	observations.append({"case":"fishing_preflight_and_day_reset","fixture":"Exactly100000 valid receipt keys tests metadata capacity; separate day1 fixtures earn one unpaid and one paid fish package","expected":"Preflight is pure; paid receipts clear on new day; unpaid packages and receipts persist"})

func _household_transactions() -> void:
	_fixture("chicken_price_and_feed")
	game.money=89
	_watch()
	var before: Dictionary=game.pack().duplicate(true)
	_check(not game.buy_chicken_result().success and game.pack()==before and change_snapshots.is_empty(),"Chicken adoption refuses89 coins atomically")
	_unwatch()
	game.money=90
	_watch()
	_check(game.buy_chicken_result().success and game.animal and game.money==0,"Chicken adoption commits exact90 coins and ownership")
	_one_commit("Chicken adoption")
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.buy_chicken_result().success and game.pack()==before and change_snapshots.is_empty(),"Repeated adoption cannot charge again")
	_unwatch()
	game.inventory["seed"]=1
	_watch()
	_check(game.feed_chicken_result().success and game.animal_fed and game.count("seed")==0,"Feeding commits one seed and fed status together")
	_one_commit("Chicken feeding")
	_watch()
	before=game.pack().duplicate(true)
	_check(not game.feed_chicken_result().success and game.pack()==before and change_snapshots.is_empty(),"Repeated feeding cannot consume another seed")
	_unwatch()
	for setup: String in ["fresh","legacy_missing","already_carried"]:
		_fixture("computer_"+setup)
		game.flags["boss8"]=true
		if setup=="legacy_missing": game.flags["chip_taken"]=true
		if setup=="already_carried": game.inventory["old_chip"]=1
		_watch()
		_check(game.take_computer_chip_result().success and game.flag("chip_taken") and game.count("old_chip")==1,"Circuit and flag commit together without duplicate: "+setup)
		_one_commit("Computer "+setup)
		_watch()
		before=game.pack().duplicate(true)
		_check(game.take_computer_chip_result().success and game.pack()==before and change_snapshots.is_empty(),"Repeated computer interaction is an idempotent success: "+setup)
		_unwatch()
	for setup: String in ["boss_alive","clovis_repaired"]:
		_fixture("computer_"+setup)
		game.flags["boss8"]=setup=="clovis_repaired"
		game.clovis=setup=="clovis_repaired"
		_watch()
		before=game.pack().duplicate(true)
		_check(not game.take_computer_chip_result().success and game.pack()==before and change_snapshots.is_empty(),"Computer respects actual story ownership and authorized consumption: "+setup)
		_unwatch()

func _finish() -> void:
	failures.append_array(driver.failures)
	var sources: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/dungeon_generator.gd","res://scripts/world.gd","res://tests/test_resource_transactions.gd","res://tests/scene_shutdown.gd"]:
		sources[path]=FileAccess.get_sha256(path)
	var report := {"captured_utc":Time.get_datetime_string_from_system(true),"engine":Engine.get_version_info().string,"checks":checks,"failures":failures,"source_sha256":sources,"fixtures":fixtures,"observations":observations,"input_events":driver.event_count,"personal_save_accessed":false,"meaning":"Candidate regressions for E1; failing expectations are defects, not approved baseline behavior"}
	driver.release_all()
	driver.main=null
	driver.tree=null
	driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	if not teardown.released: failures.append("Scene/audio teardown: "+str(teardown.retained))
	report.teardown=teardown
	report.status="PASS" if failures.is_empty() else "FAIL"
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var file:=FileAccess.open("res://test-results/resource_transactions.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	game.save_override=""
	for entry: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+entry)
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print("%s: %d resource/persistence regression candidates; %d failures; isolated fixtures."%[report.status,checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
