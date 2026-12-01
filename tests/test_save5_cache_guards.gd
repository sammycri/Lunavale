extends SceneTree
## Independent faults against the verified hot-path cache; never a personal slot.
const State = preload("res://scripts/game_state.gd")
const Exp = preload("res://scripts/generation/dungeon_exploration_state.gd")
const CAPS := ["copper/1x1", "copper/2x2"]
const SIZES := [Vector2i.ONE, Vector2i(2,2)]
const ID := "ore:1:1:false:1"
var state: Node
var checks := 0
var failures: Array[String] = []
var changed := 0
var output_root := ""
var prepared: Dictionary = {}
var name := ""
var other := ""

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)
func _signal() -> void: changed += 1
func _same(a: Variant,b: Variant) -> bool: return JSON.parse_string(JSON.stringify(a)) == JSON.parse_string(JSON.stringify(b))
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty(): output_root=arg.trim_prefix("--evidence-root=")
		else: push_error("One fresh evidence root required"); quit(2); return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use fresh bounded test-results directory"); quit(2); return
	var before: Dictionary=_hashes()
	if State.SAVE_VERSION != 5: push_error("Requires actual Game5"); quit(2); return
	for fault: String in ["public_hp","other_floor_digest","foreign_binding","forged_roster","binding_layout","binding_delta","binding_type"]:
		_warm()
		var cache: Dictionary=state.get("_dungeon_context_cache")
		var target: Dictionary={"id":ID,"kind":"copper","hp":2}
		match fault:
			"public_hp": state.dungeon_state.instances[name].resource_hp[ID]=999
			"other_floor_digest": state.dungeon_state.instances[other].native_layout_digest="0".repeat(64)
			"foreign_binding":
				var selected: Dictionary=Exp.select_new(Exp.empty(81427,1),81427,1,false,2,["stone/1x1","copper/1x1","copper/2x2"],SIZES)
				var foreign: Dictionary=Exp.resolve_floor(selected.state,81427,1,1,false)
				var bound: Dictionary=Exp.prepare_delta_binding(foreign)
				_check(bound.valid and bound.binding.context.identity==name and bound.binding.context.native_layout_digest!=cache[name].context.native_layout_digest,"Foreign binding is genuine, same identity and different canonical context")
				cache[name].binding=bound.binding
			"forged_roster":
				target.id="ore:1:1:false:999"
				cache[name].binding.ids[target.id]=2
			"binding_layout": cache[name].binding.record.layout.tiles[0][0]=1
			"binding_delta": cache[name].binding.record.resource_hp[ID]=1
			"binding_type": cache[name].binding=[]
		var unchanged: Dictionary=state.pack().duplicate(true)
		changed=0
		var hit: Dictionary=state.resource_action_result(target,1,4.0)
		_check(not hit.success and _same(state.pack(),unchanged) and changed==0,"Fault refuses resource effect before HP, energy, items, XP or signal: "+fault)
		var kill: Dictionary=state.grant_reward("combat:cache_guard:"+fault,{"source":"combat","items":{"copper":1},"money":1,"removed_id":"enemy:1:1:false:0","xp":{"combat":7}},true)
		# A forged *ore-only* roster entry does not corrupt a genuine enemy's
		# authority. Other faults must prevent the reward/removal transaction.
		if fault!="forged_roster": _check(not kill.success and _same(state.pack(),unchanged) and changed==0,"Fault refuses reward before receipt, pending loot, removal or XP: "+fault)
	_aliases()
	_valid_replacement()
	var after: Dictionary=_hashes()
	_check(before==after,"All executed and protected sources remain byte-identical")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report: Dictionary={"schema":"lv_save5_private_cache_guards_1","passed":failures.is_empty(),"checks":checks,"failures":failures,"fault_cases":7,"hashes_before":before,"hashes_after":after,"scope":"Detached normal Game APIs and deliberate private-cache test faults. No Main input, renderer, file migration, arbitrary-code sandbox security or personal save."}
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file==null: push_error("Cannot write evidence"); quit(2); return
	file.store_string(JSON.stringify(report,"\t",true,true)+"\n"); file.close()
	if state!=null: state.free()
	print("Save5 cache guards: %d checks, %d failures"%[checks,failures.size()]); quit(0 if failures.is_empty() else 1)

func _warm() -> void:
	if state!=null: state.free()
	state=State.new(); state.new_game()
	state.save_override="user://tests/save5_cache_guards/%d/state.json"%OS.get_process_id()
	_check(state.select_dungeon_generation(2,CAPS,SIZES,false).valid,"Explicit isolated V2 selection")
	state.region="mine"; state.flags={"current_floor":1,"endless_run":false}
	prepared=state.prepare_dungeon_floor(1,false)
	_check(prepared.valid,"Warm canonical first floor and private binding")
	name=prepared.namespace
	state.flags.current_floor=2
	var second: Dictionary=state.prepare_dungeon_floor(2,false)
	_check(second.valid,"Warm second floor for whole-state attestation control")
	other=second.namespace; state.flags.current_floor=1
	state.changed.connect(_signal); changed=0

func _aliases() -> void:
	_warm()
	var before: Dictionary=state.pack().duplicate(true)
	prepared.data.ores[1].hp=999
	prepared.view.resources[1].hp=999
	prepared.view.data.ores.clear()
	_check(_same(state.pack(),before),"Returned data and World view cannot alias authoritative state/shadow")
	var hit: Dictionary=state.resource_action_result({"id":ID,"kind":"copper","hp":2},1,4.0)
	_check(hit.success and hit.remaining_hp==1 and state.energy==96 and state.count("copper")==0 and state.skills.mining==0,"Legitimate hit remains HP2-to1, one cost and no premature reward after return-value mutations")

func _valid_replacement() -> void:
	_warm()
	var old: Dictionary=state.dungeon_state.duplicate(true)
	var cache: Dictionary=state.get("_dungeon_context_cache")
	var replacement: Dictionary=Exp.replace_deltas(old,81427,1,1,false,cache[name].context,{ID:1},{})
	_check(replacement.valid,"Replacement is independently validated and canonical")
	state.dungeon_state=replacement.state
	cache[other].binding={"poison":true}
	var ids: Dictionary=state.get("_dungeon_ids_cache"); ids["sentinel"]={}
	var hit: Dictionary=state.resource_action_result({"id":ID,"kind":"copper","hp":2},1,4.0)
	_check(hit.success and hit.depleted and state.energy==96 and state.count("copper")==1 and state.skills.mining==8 and changed==1,"Valid public replacement is rebound and then depleted exactly once with legitimate reward")
	var current_cache: Dictionary=state.get("_dungeon_context_cache")
	_check(current_cache.size()==1 and current_cache.has(name) and not state.get("_dungeon_ids_cache").has("sentinel"),"Valid external replacement clears ALL stale/private caches before rebuilding current floor")
	_check(_same(state.dungeon_state.instances[other],old.instances[other]),"Rebinding/depletion leaves other floor record untouched")
	_check(state.dungeon_state==state.get("_validated_dungeon_state") and _same(current_cache[name].binding.record,state.dungeon_state.instances[name]),"After success, public authority, detached shadow and private record agree")

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://tests/test_save5_cache_guards.gd","res://scripts/game_state.gd","res://scripts/generation/dungeon_exploration_state.gd","res://scripts/generation/dungeon_layout_codec.gd","res://scripts/main.gd","res://scripts/world.gd","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	return result
