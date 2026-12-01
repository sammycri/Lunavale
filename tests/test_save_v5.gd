extends SceneTree
## Game5 successor of immutable test_save_v4.gd; its gameplay/reward cases remain.
## Generator recovery cases explicitly use legacy V4/schema1 fixtures; schema2 unknown contexts strictly refuse.
## Uses a detached Game instance and unique disposable files; never a personal slot.
const State = preload("res://scripts/game_state.gd")
const Generator = preload("res://scripts/dungeon_generator.gd")
const Social = preload("res://scripts/social_catalog.gd")
const MAX_COUNT := 1000000000
var state: Node
var directory: String
var path: String
var checks := 0
var failures: Array[String] = []
var changes: Array[Dictionary] = []
var cases: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _on_changed() -> void:
	changes.append(state.pack().duplicate(true))

func _json_equal(left: Variant, right: Variant) -> bool:
	# JSON represents all numbers alike; compare the serialized domain rather
	# than Godot Dictionary key hashing of an int versus its parsed float.
	return JSON.parse_string(JSON.stringify(left))==JSON.parse_string(JSON.stringify(right))

func _fresh() -> void:
	state.new_game()
	changes.clear()

func _write(destination: String, contents: String) -> void:
	var file:=FileAccess.open(destination,FileAccess.WRITE)
	assert(file!=null,"Test fixture could not create its isolated file")
	file.store_string(contents)
	file.close()

func _clear_files() -> void:
	for entry: String in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory+"/"+entry)

func _run() -> void:
	directory="user://save_v5_spec_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	path=directory+"/state.json"
	state=State.new()
	state.save_override=path
	state.changed.connect(_on_changed)
	_fresh()
	_check(int(state.pack().version)==5,"New sessions use save schema5")
	_test_legacy_migration()
	_test_recovery_and_future()
	_test_write_failure()
	_test_checkpoint_boundary()
	_test_identity_and_partial_damage()
	_test_legacy_removal_projection()
	_test_combat_commit()
	_test_long_receipt_recovery()
	_test_same_version_layout_recovery()
	_test_fishing_persistence()
	_test_v5_corruption()
	_test_schema2_context_strict()
	_finish()

func _legacy(version: int) -> Dictionary:
	_fresh()
	state.money=345
	state.world_seed=-71427
	state.day=17
	state.minutes=733.5
	state.inventory.merge({"turnip":9,"seed_carrot":3,"old_chip":1,"pet_token":1},true)
	state.selected_seed="seed_carrot"
	state.storage={"farm_house":{"wood":7},"marsh_house":{}}
	state.plots={"2,3":{"tilled":true,"planted":true,"watered":true,"age":1,"crop_id":"carrot","regrowing":false}}
	state.relations={"celia":64,"clovis":24}
	state.talked_today={"celia":true,"clovis":true}
	state.flags={"talk_celia":true,"harvests":5,"current_floor":1,"endless_run":false}
	state.removed={"ore:17:1:false:0":true}
	state.gifted_today={"celia":true}
	state.social_events={str(Social.events("celia")[0].id):1}
	state.rng.state=-1234567890123456789
	var result: Dictionary=state.pack().duplicate(true)
	result.version=version
	for key: String in ["dungeon_state","pending_rewards","reward_receipts"]: result.erase(key)
	if version<3:
		result.erase("gifted_today")
		result.erase("social_events")
	if version==1:
		result.erase("selected_seed")
		result.erase("storage")
		result.plots["2,3"].erase("crop_id")
		result.plots["2,3"].erase("regrowing")
		result.plots["2,3"].age=19
	return result

func _test_legacy_migration() -> void:
	for version in [1,2,3]:
		_clear_files()
		var legacy:=_legacy(version)
		var serialized:=JSON.stringify(legacy)
		_write(path,serialized)
		_fresh()
		_check(state.has_save(),"Valid v%d slot offers Continue"%version)
		_check(state.load_game(),"Actual v%d file migrates"%version)
		var migrated: Dictionary=state.pack().duplicate(true)
		_check(int(migrated.version)==5,"v%d migration selects schema5"%version)
		_check(state.money==345 and state.count("turnip")==9 and state.count("old_chip")==1 and state.count("pet_token")==1,"v%d migration preserves economy and protected items"%version)
		_check(state.world_seed==-71427 and state.day==17 and is_equal_approx(state.minutes,733.5) and state.rng.state==-1234567890123456789,"v%d migration preserves seed, calendar and exact signed RNG state"%version)
		_check(state.relations.get("celia")==64 and state.relations.get("clovis")==24 and state.talked_today.get("clovis",false) and state.flag("talk_celia"),"v%d migration preserves prior social/campaign credit"%version)
		_check(state.removed.get("ore:17:1:false:0",false),"v%d migration retains original ordinal removal ID"%version)
		_check(migrated.has("dungeon_state") and migrated.has("pending_rewards") and migrated.has("reward_receipts"),"v%d migration initializes explicit v5 persistence containers"%version)
		if version<3:
			_check(state.gifted_today.is_empty() and state.social_events.is_empty(),"Pre-social save invents no scene/gift knowledge")
		else:
			_check(_json_equal(state.gifted_today,legacy.gifted_today) and _json_equal(state.social_events,legacy.social_events),"v3 preserves social choices and daily gift cap")
		if version==1:
			_check(state.selected_seed=="seed" and state.storage.farm_house.is_empty() and state.plots["2,3"].crop_id=="turnip" and state.plots["2,3"].age==2,"v1 preserves turnip migration and clamps old ripe age")
		else:
			_check(state.selected_seed=="seed_carrot" and state.storage.farm_house.get("wood")==7 and state.plots["2,3"].crop_id=="carrot","v%d preserves existing agriculture/storage contract"%version)
		_check(FileAccess.get_file_as_string(path)==serialized,"Loading legacy progress does not overwrite its original file")
		_check(state.save_game(),"Migrated v%d state writes successfully"%version)
		_fresh()
		_check(state.load_game() and _json_equal(state.pack(),migrated),"Migrated v%d actual file roundtrip is lossless"%version)
		cases.append({"case":"legacy_v%d"%version,"fixture":"Prior schema projected explicitly from valid authored gameplay fields; v1 lacks crop/storage, v1/v2 lack social fields; no newer fields included","legacy_sha256":serialized.sha256_text(),"output_version":state.pack().version})

func _test_recovery_and_future() -> void:
	_clear_files()
	_fresh()
	var live: Dictionary=state.pack().duplicate(true)
	_write(path,"{broken primary")
	_write(path+".bak","{broken backup")
	_check(not state.has_save(),"Corrupt primary and backup do not offer Continue")
	_check(not state.load_game() and state.pack()==live and changes.is_empty(),"Corrupt load preserves live state and emits no changed")
	_write(path+".bak",JSON.stringify(live))
	_check(state.has_save() and state.load_game(),"Corrupt primary recovers valid backup")
	_clear_files()
	_fresh()
	var future: Dictionary=state.pack().duplicate(true)
	future.version=6
	future.money=987
	var future_text:=JSON.stringify(future)
	_write(path,future_text)
	live=state.pack().duplicate(true)
	_check(not state.has_save() and not state.load_game(),"Future-only schema cannot be offered or loaded by current code")
	_check(state.pack()==live and changes.is_empty() and FileAccess.get_file_as_string(path)==future_text,"Rejected future schema preserves live state and original bytes")
	_write(path+".bak",JSON.stringify(live))
	_check(not state.has_save() and not state.load_game(),"Future primary is not silently rolled back to an older backup")
	_check(state.pack()==live and FileAccess.get_file_as_string(path)==future_text,"Future primary plus old backup remains untouched")
	_check(not state.save_game() and FileAccess.get_file_as_string(path)==future_text,"Ordinary save cannot overwrite a future-version primary")
	_write(path,JSON.stringify(live))
	_write(path+".bak",future_text)
	_check(state.has_save() and state.load_game(),"Supported primary remains readable when its backup has a future schema")
	_check(not state.save_game() and FileAccess.get_file_as_string(path+".bak")==future_text,"Saving cannot overwrite a future-version backup either")
	cases.append({"case":"corrupt_backup_future","fixture":"Unique primary/backup bytes; no personal save","policy":"Corrupt primary can recover supported backup; unsupported future primary requires explicit recovery instead of silent rollback"})

func _test_write_failure() -> void:
	_clear_files()
	_fresh()
	_check(state.save_game(),"Write-failure fixture creates valid primary")
	var primary:=FileAccess.get_file_as_string(path)
	DirAccess.make_dir_absolute(path+".tmp")
	state.money=765
	changes.clear()
	var live: Dictionary=state.pack().duplicate(true)
	_check(not state.save_game(),"Directory occupying temporary destination causes explicit write failure")
	_check(FileAccess.get_file_as_string(path)==primary and state.pack()==live and changes.is_empty(),"Failed write keeps prior file and current in-memory session")
	DirAccess.remove_absolute(path+".tmp")
	_check(state.save_game() and state.load_game() and state.money==765,"Session can save after the temporary destination obstruction is removed")
	cases.append({"case":"write_failure","fixture":"Directory at this test slot's .tmp path; removed immediately; no permission or disk-wide manipulation"})

func _namespace(seed: int, day: int, floor_index: int, endless: bool) -> String:
	return "g1:s%d:d%d:%s:f%d"%[seed+day*997,day,"endless" if endless else "story",floor_index]

func _test_checkpoint_boundary() -> void:
	_clear_files()
	_fresh()
	state.region="town"
	state.player_pos=Vector2(592,656)
	state.minutes=822.25
	var before: Dictionary=state.pack().duplicate(true)
	var result: Dictionary=state.checkpoint("application_paused")
	_check(result.success and result.reason_code=="saved" and result.trigger=="application_paused","Lifecycle checkpoint returns success only after the protected write")
	_check(state.pack()==before and changes.is_empty(),"Checkpoint itself does not move the player or advance simulation")
	_fresh()
	_check(state.load_game() and _json_equal(state.pack(),before),"Checkpoint restores exact caller-synchronized location and clock")
	DirAccess.make_dir_absolute(path+".tmp")
	result=state.checkpoint("application_focus_out")
	_check(not result.success and not str(result.reason_code).is_empty(),"Failed lifecycle checkpoint reports failure instead of claiming progress was saved")
	DirAccess.remove_absolute(path+".tmp")
	cases.append({"case":"checkpoint_boundary","fixture":"Detached Game checkpoint API, user:// override, explicit caller-synchronized location and temporary-write obstruction","limits":"No Android/iOS lifecycle, browser persistence quota or physical-device behavior is certified by this test"})

func _test_identity_and_partial_damage() -> void:
	var available:=true
	for method: String in ["register_dungeon_floor","current_dungeon_namespace","get_resource_hp","resource_action_result"]:
		_check(state.has_method(method),"BL008 persistence API exists: "+method)
		available=available and state.has_method(method)
	if not available:
		cases.append({"case":"generator_identity","status":"API_NOT_IMPLEMENTED","expected":"Generator1 legacy ordinal deltas live under effective-seed/day/mode/floor namespace, never under generator data.seed"})
		return
	_clear_files()
	_fresh()
	state.region="mine"
	state.flags={"current_floor":1,"endless_run":false}
	var data: Dictionary=Generator.generate(state.world_seed+state.day*997,1,false)
	var registration: Dictionary=state.call("register_dungeon_floor",data,1,false)
	var expected:=_namespace(state.world_seed,state.day,1,false)
	_check(registration.get("valid",false) and registration.get("namespace","")==expected,"Floor registration uses legacy effective seed in its explicit namespace")
	_check(state.call("current_dungeon_namespace")==expected,"Current floor helper matches registered identity")
	var id:="ore:1:1:false:0"
	var target:={"id":id,"kind":"copper","hp":2,"namespace":expected}
	changes.clear()
	var result: Dictionary=state.call("resource_action_result",target,1,4.0)
	_check(result.get("success",false) and int(result.get("remaining_hp",-1))==1 and not result.get("depleted",true),"One partial resource contact commits HP1 without rewarding destruction")
	_check(int(state.call("get_resource_hp",id,2))==1 and changes.size()==1,"Partial damage is authoritative and signaled once")
	var before_invalid: Dictionary=state.pack().duplicate(true)
	changes.clear()
	_check(not state.call("register_resource_damage",id,2) and not state.call("register_resource_damage",id,1000001),"Damage registration cannot heal an ore or exceed its original HP")
	var wrong_kind:=target.duplicate(true)
	wrong_kind.kind="crystal"
	var denied: Dictionary=state.call("resource_action_result",wrong_kind,1,4.0)
	_check(not denied.success and state.pack()==before_invalid and changes.is_empty(),"A real ore ID cannot be relabeled into a more valuable mineral")
	_check(state.save_game(),"Partial damage plus generator identity writes v5")
	var saved: Dictionary=state.pack().duplicate(true)
	_fresh()
	_check(state.load_game() and _json_equal(state.pack(),saved),"Identity and partial damage survive an actual v5 roundtrip")
	registration=state.call("register_dungeon_floor",data,1,false)
	_check(registration.get("valid",false) and int(state.call("get_resource_hp",id,2))==1,"Identical generated layout reapplies only its matching partial delta")
	var changed_layout: Dictionary=data.duplicate(true)
	var first_ore: Dictionary=changed_layout.ores[0]
	changed_layout.ores[0]=changed_layout.ores[1]
	changed_layout.ores[1]=first_ore
	var before_registration: Dictionary=state.pack().duplicate(true)
	registration=state.call("register_dungeon_floor",changed_layout,1,false)
	_check(not registration.get("valid",true) and state.pack()==before_registration,"Changed ordinal layout under same generator identity is refused without moving partial damage")
	if saved.get("dungeon_state",{}).get("instances",{}).has(expected):
		for invalid_hp: Variant in [-1,0.5,MAX_COUNT+1]:
			var wrong_hp: Dictionary=saved.duplicate(true)
			wrong_hp.dungeon_state.instances[expected].resource_hp[id]=invalid_hp
			_reject(wrong_hp,"invalid partial HP "+str(invalid_hp))
		var wrong_id: Dictionary=saved.duplicate(true)
		wrong_id.dungeon_state.instances[expected].resource_hp={"ore:2:1:false:0":1}
		_reject(wrong_id,"resource ordinal from another day")
		var hp_after_removal: Dictionary=saved.duplicate(true)
		hp_after_removal.dungeon_state.instances[expected].removed[id]=true
		_reject(hp_after_removal,"resource simultaneously removed and partially alive")
	state.flags.endless_run=true
	var endless_data: Dictionary=Generator.generate(state.world_seed+state.day*997,1,true)
	registration=state.call("register_dungeon_floor",endless_data,1,true)
	_check(registration.get("namespace","")!=expected and int(state.call("get_resource_hp",id,2))==2,"Same ordinal cannot leak from story into endless identity")
	# Incompatible generator fixture is based on a real saved damaged floor.
	var incompatible: Dictionary=_legacy_v4_snapshot(saved)
	if incompatible.get("dungeon_state") is Dictionary:
		incompatible.dungeon_state.generator_version=999
		_write(path,JSON.stringify(incompatible))
		if FileAccess.file_exists(path+".bak"): DirAccess.remove_absolute(path+".bak")
		var original_bytes:=FileAccess.get_file_as_string(path)
		_fresh()
		var recovery_destination:=path+".generator-recovery-"+FileAccess.get_sha256(path).substr(0,16)+".json"
		DirAccess.make_dir_absolute(recovery_destination)
		var before_recovery: Dictionary=state.pack().duplicate(true)
		_check(not state.load_game() and state.pack()==before_recovery and FileAccess.get_file_as_string(path)==original_bytes,"Generator recovery fails atomically when it cannot preserve the original copy")
		DirAccess.remove_absolute(recovery_destination)
		var loaded: bool=state.load_game()
		_check(loaded and state.region=="stone" and state.player_pos==Vector2(1184,312),"Unsupported generator recovers to declared safe surface arrival before any floor reroll")
		_check(int(state.call("get_resource_hp",id,2))==2,"Incompatible generator cannot apply the old ordinal delta")
		var preserved_copy:=false
		for file: String in DirAccess.get_files_at(directory):
			if file!="state.json" and FileAccess.get_file_as_string(directory+"/"+file)==original_bytes: preserved_copy=true
		_check(preserved_copy and FileAccess.get_file_as_string(path)==original_bytes,"Generator recovery preserves an exact original copy and does not overwrite primary during load")
		_check(state.count("seed")==int(saved.inventory.seed) and state.rng.state==int(saved.rng_state),"Generator recovery preserves inventory and RNG outside incompatible floor state")
	cases.append({"case":"generator_identity_partial_damage","fixture":"Real generator1 floor identity; one explicitly named ordinal deposit; direct authoritative resource contact; alternate mode; unsupported generator marker","scope":"Input, membership/LOS and portal recreation remain separate integration tests"})

func _test_legacy_removal_projection() -> void:
	if not state.has_method("register_dungeon_floor"): return
	var legacy:=_legacy(3)
	legacy.region="mine"
	legacy.flags.current_floor=1
	legacy.removed={"ore:17:1:false:0":true,"enemy:17:1:false:0":true,"chest:17:2:false:0":true,"forest:17:1":true}
	_fresh()
	_check(state.unpack(legacy),"Legacy removals across multiple floors migrate together")
	var first: Dictionary=Generator.generate(state.world_seed+state.day*997,1,false)
	state.call("register_dungeon_floor",first,1,false)
	_check(state.removed.get("ore:17:1:false:0",false) and state.removed.get("enemy:17:1:false:0",false) and not state.removed.has("chest:17:2:false:0") and state.removed.get("forest:17:1",false),"Flat removal view contains only current dungeon namespace plus exterior IDs")
	state.flags.current_floor=2
	state.call("register_dungeon_floor",Generator.generate(state.world_seed+state.day*997,2,false),2,false)
	_check(state.removed.get("chest:17:2:false:0",false) and not state.removed.has("ore:17:1:false:0"),"Changing floors restores the other migrated ordinal removals without leaking first floor state")
	state.flags.current_floor=1
	state.call("register_dungeon_floor",first,1,false)
	_check(state.removed.get("ore:17:1:false:0",false) and state.removed.get("enemy:17:1:false:0",false),"Returning to a prior floor retains its removal ledger")
	_check(state.save_game() and state.load_game(),"Migrated removal projection writes and reloads as valid v5")
	cases.append({"case":"legacy_removed_projection","fixture":"v3 legitimate IDs on two generated floors plus exterior ID","expected":"All prior removals retained in matching namespaces, only active floor projected"})

func _test_combat_commit() -> void:
	if not state.has_method("grant_reward"): return
	_clear_files()
	_fresh()
	state.region="mine"
	state.flags={"current_floor":4,"endless_run":false}
	var data: Dictionary=Generator.generate(state.world_seed+state.day*997,4,false)
	state.call("register_dungeon_floor",data,4,false)
	var namespace_id: String=state.call("current_dungeon_namespace")
	var id:="enemy:1:4:false:0"
	var receipt:="combat:"+namespace_id+":"+id
	state.money=MAX_COUNT
	state.inventory["crystal"]=MAX_COUNT
	var reward:={"source":"combat","items":{"crystal":4,"stew":2},"money":25,"removed_id":id,"xp":{"combat":45},"flags":{"boss4":true}}
	changes.clear()
	var result: Dictionary=state.call("grant_reward",receipt,reward,true)
	_check(result.success and result.pending and state.money==MAX_COUNT and state.skills.combat==45 and state.flag("boss4") and state.removed.get(id,false),"Guardian overflow retains loot while committing death, XP and campaign gate")
	_check(changes.size()==1 and changes[0]==state.pack(),"Kill observer sees receipt, pending loot, death, XP and boss flag in a single commit")
	var complete: Dictionary=state.pack().duplicate(true)
	state.call("grant_reward",receipt,reward,true)
	_check(state.pack()==complete and changes.size()==1,"Duplicate death callback cannot duplicate XP, flags or deferred loot")
	_check(state.save_game() and state.load_game(),"Killed guardian and its deferred rewards survive save/load")
	state.call("register_dungeon_floor",data,4,false)
	_check(state.removed.get(id,false) and state.flag("boss4") and state.skills.combat==45,"Re-entering saved guardian floor cannot resurrect the paid enemy")
	# A mismatch archives the unpaid receipt, so new ordinal0 can earn its own
	# reward without overwriting the old debt or crediting it to a new enemy.
	var stale: Dictionary=_legacy_v4_snapshot(state.pack())
	stale.dungeon_state.generator_version=999
	_write(path,JSON.stringify(stale))
	_fresh()
	_check(state.load_game() and state.region=="stone","Guardian save with stale generator returns to surface")
	_check(not state.removed.has(id) and not state.reward_receipts.has(receipt) and state.pending_rewards.size()==1,"Recovered layout cannot reuse old enemy removal or receipt identity; old loot is still owed")
	state.region="mine"
	state.flags.current_floor=4
	state.call("register_dungeon_floor",data,4,false)
	result=state.call("grant_reward",receipt,reward,true)
	_check(result.success and state.pending_rewards.size()==2 and state.skills.combat==90,"New exploration after recovery can grant its own reward without erasing preserved old debt")
	cases.append({"case":"combat_atomic_recovery","fixture":"Generated guardian identity; full currency and crystal; authoritative reward envelope with death/XP/flag; mismatch and new entry","scope":"Game transaction, separate real sword-input regression remains required"})

func _test_long_receipt_recovery() -> void:
	_clear_files()
	_fresh()
	state.region="mine"
	state.flags={"current_floor":1,"endless_run":false}
	state.register_dungeon_floor(Generator.generate(state.world_seed+state.day*997,1,false),1,false)
	state.money=MAX_COUNT
	state.inventory["copper"]=MAX_COUNT
	var first:="combat:"+"x".repeat(392)+"a"
	var second:="combat:"+"x".repeat(392)+"b"
	_check(first.length()==400 and second.length()==400,"Recovery fixture uses the actual maximum valid receipt length")
	for receipt: String in [first,second]:
		var result: Dictionary=state.grant_reward(receipt,{"source":"combat","items":{"copper":1},"money":5},true)
		_check(result.success and result.pending,"Maximum-length combat receipt creates a genuine pending reward")
	_check(state.save_game(),"Maximum-length pending receipts are valid in ordinary schema5")
	var stale: Dictionary=_legacy_v4_snapshot(state.pack())
	stale.dungeon_state.generator_version=999
	_write(path,JSON.stringify(stale))
	var original:=FileAccess.get_file_as_string(path)
	var original_hash:=FileAccess.get_sha256(path)
	_fresh()
	var loaded: bool=state.load_game()
	_check(loaded and state.region=="stone" and state.last_load_result.get("reason_code")=="generator_recovered","Long receipt cannot prevent safe recovery from an incompatible generator")
	if not loaded: return
	var preserved: String=state.last_load_result.get("preserved_path","")
	_check(FileAccess.get_file_as_string(path)==original and FileAccess.get_file_as_string(preserved)==original,"Recovery keeps complete original400-character identities in both unchanged primary and preserved copy")
	_check(state.pending_rewards.size()==2 and state.reward_receipts.size()==2,"Distinct long receipts preserve two separate debts after recovery")
	for receipt: String in [first,second]:
		var archived:="recovery:"+original_hash.substr(0,16)+":"+receipt.sha256_text()
		_check(archived.length()==90 and state.pending_rewards.has(archived) and state.reward_receipts.get(archived,false),"Recovered receipt is bounded while retaining collision-resistant source identity")
	_check(state._validate_save_data(state.pack()),"Recovered long-receipt state immediately satisfies schema5")
	state.money=MAX_COUNT-10
	state.inventory["copper"]=MAX_COUNT-2
	changes.clear()
	var claimed: Dictionary=state.claim_pending_rewards()
	_check(claimed.success and claimed.claimed==2 and state.money==MAX_COUNT and state.count("copper")==MAX_COUNT and state.pending_rewards.is_empty(),"Both preserved rewards can be claimed in full after capacity is available")
	_check(changes.size()==1 and changes[0]==state.pack(),"Recovery debt claim emits one fully paid state")
	_check(state.save_game() and state.load_game(),"Paid archived receipts survive another actual save/load")
	var complete: Dictionary=state.pack().duplicate(true)
	changes.clear()
	state.claim_pending_rewards()
	_check(state.pack()==complete and changes.is_empty(),"Repeated claim after recovery and reload cannot duplicate preserved loot")
	cases.append({"case":"maximum_receipt_generator_recovery","fixture":"Two distinct400-character combat receipts, each copper1+money5 pending, real generated floor and incompatible version999","expected":"Preserve original file; bounded90-character archival keys; safe surface load and exact one-time payout"})

func _reject(data: Dictionary, label: String) -> void:
	var live: Dictionary=state.pack().duplicate(true)
	changes.clear()
	_check(not state.unpack(data),"Malformed v5 rejected: "+label)
	_check(state.pack()==live and changes.is_empty(),"Malformed v5 rejection is atomic: "+label)

func _test_same_version_layout_recovery() -> void:
	if not state.has_method("register_dungeon_floor"): return
	_clear_files()
	_fresh()
	state.region="mine"
	state.flags={"current_floor":1,"endless_run":false}
	state.call("register_dungeon_floor",Generator.generate(state.world_seed+state.day*997,1,false),1,false)
	var namespace_id: String=state.call("current_dungeon_namespace")
	var old: Dictionary=_legacy_v4_snapshot(state.pack())
	old.dungeon_state.instances[namespace_id].layout_digest="a".repeat(64)
	old.dungeon_state.instances[namespace_id].resource_hp={"ore:1:1:false:999":75}
	old.dungeon_state.instances[namespace_id].removed={"chest:1:1:false:998":true}
	old.removed={"chest:1:1:false:998":true}
	_write(path,JSON.stringify(old))
	_fresh()
	_check(state.has_save() and state.load_game() and state.region=="stone","Same generator version with different digest still reaches safe recovery despite changed ordinal counts/HP")
	_check(state.dungeon_state.instances.is_empty() and not state.removed.has("chest:1:1:false:998"),"Old unknown ordinal and larger HP never attach to a new layout")
	_check(state.last_load_result.get("reason_code")=="generator_recovered" and FileAccess.file_exists(str(state.last_load_result.get("preserved_path",""))),"Digest recovery exposes the preserved original path and honest status")
	cases.append({"case":"same_version_digest_mismatch","fixture":"Structurally valid prior layout has 999th ore/998th chest and HP75, absent from current generator1; deliberately different64-character digest","expected":"Version equality alone cannot authorize ordinal replay; preserve original and return safely"})

func _test_fishing_persistence() -> void:
	_clear_files()
	_fresh()
	var species:="fish_lambari_cobre"
	state.inventory["fish"]=MAX_COUNT
	state.collection["fish"]=MAX_COUNT
	state.collection[species]=MAX_COUNT
	var session_id:="d%d:r%s"%[state.day,str(state.rng.state)]
	# Consume the launch draws as the controller does. The receipt uses the
	# previous persisted RNG position; no wall-clock or device ID is involved.
	state.rng.randi_range(0,3)
	state.rng.randi()
	changes.clear()
	var result: Dictionary=state.fishing_result(species,session_id)
	_check(result.success and result.pending and changes.size()==1 and changes[0]==state.pack(),"Successful full-bag fishing commits debt, species and XP in one observable state")
	_check(state.pending_rewards["fishing:"+session_id]=={"source":"fishing","items":{"fish":2},"money":0},"Fishing debt has explicit source and only the undelivered two items")
	var committed: Dictionary=state.pack().duplicate(true)
	_check(state.save_game(),"Fishing debt writes as valid schema5")
	_fresh()
	_check(state.load_game() and _json_equal(state.pack(),committed),"Fishing debt, capped statistics, XP and launch RNG roundtrip without loss")
	changes.clear()
	committed=state.pack().duplicate(true)
	result=state.fishing_result(species,session_id)
	_check(result.success and result.reason_code=="already_applied" and state.pack()==committed and changes.is_empty(),"A repeated fish finish after reload remains inert")
	state.inventory["fish"]=MAX_COUNT-2
	changes.clear()
	result=state.claim_pending_rewards()
	_check(result.success and state.count("fish")==MAX_COUNT and state.collection.fish==MAX_COUNT and state.collection[species]==MAX_COUNT and state.skills.fishing==20,"Claim can pay fish debt even when historical counters have no numerical room")
	_check(changes.size()==1 and changes[0]==state.pack() and state.pending_rewards.is_empty(),"Fishing claim emits only its complete paid state")
	_check(state.save_game(),"Paid fishing receipt remains saveable")
	_fresh()
	_check(state.load_game(),"Paid fishing receipt reloads")
	changes.clear()
	committed=state.pack().duplicate(true)
	state.fishing_result(species,session_id)
	state.claim_pending_rewards()
	_check(state.pack()==committed and changes.is_empty(),"Paid receipt cannot award fish or XP again after another reload")
	cases.append({"case":"fishing_debt_roundtrip","fixture":"Fish stack and historical counters at1e9; session identity uses day and pre-cast saved RNG state; two launch RNG calls; real isolated save/load","policy":"Earned items are pending, XP/species credited once, lifetime counters saturate; no timestamp/device dependence"})

func _test_v5_corruption() -> void:
	_fresh()
	var valid: Dictionary=state.pack().duplicate(true)
	if int(valid.version)!=5:
		_check(false,"v5 corruption corpus awaits implemented schema5; no mock validation is counted")
		return
	for field: String in ["dungeon_state","pending_rewards","reward_receipts"]:
		var absent: Dictionary=valid.duplicate(true)
		absent.erase(field)
		_reject(absent,"missing "+field)
		var wrong: Dictionary=valid.duplicate(true)
		wrong[field]=[]
		_reject(wrong,"wrong type "+field)
	for payload: Dictionary in [{"source":"combat","items":{"unknown_item":1},"money":0},{"source":"combat","items":{"copper":-1},"money":0},{"source":"combat","items":{"copper":1.5},"money":0},{"source":"combat","items":{},"money":MAX_COUNT+1},{"source":"combat","items":{},"money":-1}]:
		var wrong: Dictionary=valid.duplicate(true)
		wrong.pending_rewards={"combat:fixture":payload}
		_reject(wrong,"invalid pending payload "+str(payload))
	for payload: Dictionary in [{"source":"fishing","items":{"old_chip":1},"money":0},{"source":"fishing","items":{"fish":2},"money":1},{"source":"fishing","items":{"fish":1},"money":0},{"source":"fishing","items":{"fish":2},"money":0,"xp":{"fishing":20}},{"source":"fishing","items":{"fish":2},"money":0,"flags":{"boss8":true}}]:
		var wrong: Dictionary=valid.duplicate(true)
		wrong.pending_rewards={"fishing:d1:r123":payload}
		wrong.reward_receipts={"fishing:d1:r123":true}
		_reject(wrong,"invalid fishing debt cannot carry protected parts, extra currency, XP or flags: "+str(payload))
	var unknown_receipt: Dictionary=valid.duplicate(true)
	unknown_receipt.reward_receipts={"combat:fixture":"yes"}
	_reject(unknown_receipt,"nonboolean completed reward receipt")
	var wrong_namespace: Dictionary=valid.duplicate(true)
	wrong_namespace.dungeon_state.instances={"g1:s82424:d1:story:f1":{"seed":82425,"day":1,"floor":1,"endless":false,"layout_digest":"abc","resource_hp":{"ore:1:1:false:0":1},"removed":{}}}
	_reject(wrong_namespace,"namespace does not match instance identity")
	cases.append({"case":"v5_corruption","fixture":"Independent copies of valid current pack with one malformed field; state and changed count checked for every refusal"})


func _legacy_v4_snapshot(current: Dictionary) -> Dictionary:
	# Explicit old wire fixture for preserved legacy-recovery requirements.
	# This is not the actual native Game4 baseline; that exists independently
	# in legacy_v4_fixture01 and is verified by test_save_v5_compatibility.gd.
	assert(int(current.version)==5 and int(current.dungeon_state.schema_version)==2)
	for descriptor: Dictionary in current.dungeon_state.explorations.values():
		assert(int(descriptor.generator_version)==1)
	var result: Dictionary=current.duplicate(true)
	result.version=4
	result.dungeon_state={"schema_version":1,"generator_version":1,"instances":current.dungeon_state.instances.duplicate(true)}
	return result

func _test_schema2_context_strict() -> void:
	_clear_files()
	_fresh()
	state.region="mine"
	state.flags={"current_floor":1,"endless_run":false}
	var data: Dictionary=Generator.generate(state.world_seed+state.day*997,1,false)
	_check(state.register_dungeon_floor(data,1,false).valid,"Strict schema2 fixture uses actual registered floor")
	var valid: Dictionary=state.pack().duplicate(true)
	var key: String="s%d:d%d:story"%[state.world_seed+state.day*997,state.day]
	var namespace_id: String=state.current_dungeon_namespace()
	for defect: String in ["generator","digest","schema"]:
		var wrong: Dictionary=valid.duplicate(true)
		match defect:
			"generator": wrong.dungeon_state.explorations[key].generator_version=999
			"digest": wrong.dungeon_state.instances[namespace_id].layout_digest="a".repeat(64)
			"schema": wrong.dungeon_state.schema_version=999
		_reject(wrong,"unknown schema2 "+defect+" must reject, not recover by deleting deltas")
		_write(path,JSON.stringify(wrong))
		var source_bytes: String=FileAccess.get_file_as_string(path)
		var untouched: Dictionary=state.pack().duplicate(true)
		changes.clear()
		_check(not state.has_save() and not state.load_game(),"Unknown schema2 "+defect+" is neither offered nor recovered")
		_check(state.pack()==untouched and changes.is_empty() and FileAccess.get_file_as_string(path)==source_bytes,"Unknown schema2 "+defect+" preserves live state, signals and exact source bytes")
		_check(DirAccess.get_files_at(directory).size()==1,"Unknown schema2 "+defect+" creates no recovery copy or temporary file")
	cases.append({"case":"strict_schema2_context","fixture":"Generator999, incompatible digest and schema999 applied separately to a valid Game5 floor","expected":"Refuse atomically; preserve source/live state, never recover by erasing exploration. Legacy V4 recovery remains covered separately."})

func _finish() -> void:
	var report:={"captured_utc":Time.get_datetime_string_from_system(true),"engine":Engine.get_version_info().string,"checks":checks,"failures":failures,"cases":cases,"status":"PASS" if failures.is_empty() else "FAIL","meaning":"Executable BL008 specification, intentionally red until implementation; no replacement validator or mocked production APIs","personal_save_accessed":false,"gpu_used":false,"source_sha256":{}}
	for source: String in ["res://scripts/game_state.gd","res://scripts/dungeon_generator.gd","res://tests/test_save_v5.gd"]:
		report.source_sha256[source]=FileAccess.get_sha256(source)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	_write("res://test-results/save_v5_spec.json",JSON.stringify(report,"\t"))
	state.free()
	state=null
	_clear_files()
	DirAccess.remove_absolute(directory)
	for failure: String in failures: push_error(failure)
	print("%s: %d save-v5 specification checks; %d failures; isolated detached Game and files."%[report.status,checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
