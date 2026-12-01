extends SceneTree
## Native CPU transaction timings, not rendering/FPS or device certification.
const State=preload("res://scripts/game_state.gd")
var output_root:=""
var failures: Array[String]=[]
var cases: Array[Dictionary]=[]
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("One evidence root required");quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):push_error("Fresh bounded evidence required");quit(2);return
	var before:=_hashes()
	for version: int in [1,2]:
		for count: int in [1,6,12]:
			_run_case(version,count)
	var after:=_hashes()
	if before!=after:failures.append("Sources changed during benchmark")
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file==null:push_error("Evidence unavailable");quit(2);return
	file.store_string(JSON.stringify({"cases":cases,"failures":failures,"passed":failures.is_empty(),"sources_before":before,"sources_after":after,"engine":Engine.get_version_info().string,"scope":"Detached real Game.resource_action_result CPU wall timings after 1/6/12 registered floors, eight different partial ore transactions each. Warm cache, energy10000 fixture; no gameplay input/rendering, real save I/O, mobile or performance universal claim."},"\t",true,true));file.close()
	for row: Dictionary in cases:print("G%d floors%d hit median=%.3fms max=%.3fms"%[row.generator_version,row.registered_floors,row.median_us/1000.0,row.max_us/1000.0])
	quit(0 if failures.is_empty() else 1)
func _run_case(version: int,count: int) -> void:
	var state=State.new();state.new_game();state.save_override="user://tests/save5_transaction_benchmark_only.json"
	if version==2:
		var selected: Dictionary=state.select_dungeon_generation(2,["copper/1x1","copper/2x2","iron/1x1","iron/2x2","crystal/1x1","crystal/2x2"],[Vector2i.ONE,Vector2i(2,2)],false)
		if not selected.valid:failures.append("Selection failed");state.free();return
	state.region="mine";state.energy=10000.0
	var first: Dictionary={}
	var setup_start:=Time.get_ticks_usec()
	for level: int in range(1,count+1):
		state.flags.current_floor=level;state.flags.endless_run=false
		var prepared: Dictionary=state.prepare_dungeon_floor(level,false)
		if not prepared.valid:failures.append("Registration failed:"+str(prepared.reason_code));state.free();return
		if level==1:first=prepared
	state.flags.current_floor=1
	var prepared: Dictionary=state.prepare_dungeon_floor(1,false)
	if not prepared.valid:failures.append("Warm floor failed");state.free();return
	var setup_us:=Time.get_ticks_usec()-setup_start
	var durations: Array[int]=[]
	for index: int in range(8):
		var ore: Dictionary=first.data.ores[index]
		var id: String="ore:1:1:false:"+str(index)
		var start:=Time.get_ticks_usec()
		var result: Dictionary=state.resource_action_result({"id":id,"kind":ore.kind,"hp":int(ore.hp)},1,4.0)
		durations.append(Time.get_ticks_usec()-start)
		if not result.success or int(result.remaining_hp)!=int(ore.hp)-1:failures.append("Real partial transaction failed:"+id)
	durations.sort()
	cases.append({"generator_version":version,"registered_floors":count,"setup_us":setup_us,"hit_durations_us":durations,"median_us":(durations[3]+durations[4])/2.0,"max_us":durations[-1]})
	state.free()
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/game_state.gd","res://scripts/generation/dungeon_exploration_state.gd","res://scripts/generation/dungeon_layout_codec.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/generation/dungeon_generator_v2.gd","res://tests/benchmark_dungeon_save5_transactions.gd"]:result[path]=FileAccess.get_sha256(path)
	return result
