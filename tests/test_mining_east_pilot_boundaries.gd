extends "res://tests/test_mining_east_pilot_flow.gd"
## Independent clock regression for the opt-in pilot. Expected keys come from
## literal nominal timestamps, never Pilot.key_for_elapsed or Main's own clock.

func _run() -> void:
	output_root="res://test-results/mining_east_pilot_boundaries"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--pilot-profile="): profile_path=argument.trim_prefix("--pilot-profile=")
	profile=Fixture.build()
	if not profile_path.is_empty():
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
		if not parsed is Dictionary: push_error("Boundary profile unavailable");quit(1);return
		profile=parsed
	var before: Dictionary=_boundary_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_east_boundaries_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start isolated boundary regression through title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish prologue with normal input")
	main.music.set_volume(0)
	var configured: Dictionary=main.configure_mining_east_pilot(profile)
	_check(configured.valid,"Validate explicit profile for independent Main clock proof")
	if configured.valid:
		_precision_window()
		for rate: int in [30,60,144]:
			await _rate_case(rate,false)
			await _rate_case(rate,true)
		await _literal_boundaries(false)
		await _literal_boundaries(true)
		await _separate_attack_lock()
	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Published420/210 and Actions.body_phase stay unchanged")
	var after: Dictionary=_boundary_hashes()
	_check(before==after,"Boundary test does not change runtime/profile/pixels/configuration")
	var report: Dictionary={"checks":checks,"failures":failures,"samples":observations,"profile_path":profile_path,"pilot_id":profile.get("pilot_id",""),"sources_before":before,"sources_after":after,"hashes_stable":before==after,
		"scope":"Independent nominal-time Main regression: integer update index/rate at30/60/144Hz and literal checkpoints100/140/180/400/475ms including1us-before samples. Expected key/event/idle are literal test policy, never the production selector or duration-timer result.1ns snap precision is separately bounded. Empty and naturally approached ore use real keyboard events; no actor/facing writes after declared spawn. Default synthetic fixture is logical only and accepts no artwork. Separate larger attack lock is preserved."}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release independent boundary scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write independent boundary evidence")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d independent pilot boundary checks; %d samples; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,observations.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _boundary_hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	result["res://tests/test_mining_east_pilot_boundaries.gd"]=FileAccess.get_sha256("res://tests/test_mining_east_pilot_boundaries.gd")
	return result

func _precision_window() -> void:
	for boundary: float in [0.0,0.100,0.140,0.180,0.400,0.475]:
		for noise: float in [-0.0000000005,0.0,0.0000000005]:
			_check(Pilot.snap_elapsed(boundary+noise)==boundary,"Only sub-nanosecond subtraction noise snaps to literal boundary")
		_check(Pilot.snap_elapsed(boundary-0.000000002)==boundary-0.000000002,"Two nanoseconds before boundary is not advanced")
		_check(Pilot.snap_elapsed(boundary+0.000000002)==boundary+0.000000002,"Two nanoseconds after boundary is not retimed")
	for sample: float in [0.099999,0.139999,0.179999,0.399999,0.474999]:
		_check(Pilot.snap_elapsed(sample)==sample,"Ordinary1us-before sample is unchanged")
		var expected: int=0 if sample<0.100 else 1 if sample<0.140 else 2 if sample<0.180 else 3 if sample<0.400 else 4
		_check(Pilot.key_for_elapsed(sample)==expected and Pilot.phase_for_elapsed(sample)==sample/0.475,"Phase and key retain the literal pre-boundary timestamp")
	for invalid: float in [INF,-INF,NAN]:
		_check(Pilot.phase_for_elapsed(invalid)==INF and Pilot.key_for_elapsed(invalid)==-1,"Invalid clock still cannot select a pose")

func _start_case(rate: int, ore: bool, label: String) -> Dictionary:
	var resource: Dictionary=await _arena(rate,0.47,ore,label)
	await driver.tap_key(KEY_SPACE)
	_check(main.active_mining_east_pilot!=null and main.tool_action_timer==0.475,"Real Space starts independent pilot case: "+label)
	return resource

func _rate_case(rate: int, ore: bool) -> void:
	var label: String="%dhz_%s"%[rate,"ore" if ore else "empty"]
	var resource: Dictionary=await _start_case(rate,ore,label)
	var feet: Vector2=main.hero
	var facing: Vector2=main.facing
	_sample(resource,ore,0.0,label,feet,facing)
	for tick: int in range(1,ceili(0.5*float(rate))+1):
		driver.step()
		# Integer quotient is independent of accumulating Game/Main time.
		_sample(resource,ore,float(tick)/float(rate),label,feet,facing)

func _literal_boundaries(ore: bool) -> void:
	var label: String="literal_%s"%["ore" if ore else "empty"]
	var resource: Dictionary=await _start_case(60,ore,label)
	var feet: Vector2=main.hero
	var facing: Vector2=main.facing
	var previous:=0.0
	_sample(resource,ore,0.0,label,feet,facing)
	for expected_time: float in [0.099999,0.100,0.139999,0.140,0.179999,0.180,0.399999,0.400,0.474999,0.475,0.476]:
		driver.dt=expected_time-previous;driver.step();previous=expected_time
		_sample(resource,ore,expected_time,label,feet,facing)

func _sample(resource: Dictionary, ore: bool, expected_time: float, label: String, feet: Vector2, facing: Vector2) -> void:
	var active: bool=expected_time<0.475
	var expected_key: int=-1 if not active else 0 if expected_time<0.100 else 1 if expected_time<0.140 else 2 if expected_time<0.180 else 3 if expected_time<0.400 else 4
	var contact_expected: bool=expected_time>=0.140
	var snapshot: Dictionary=main.motion_snapshot()
	var actual_key: int=-1
	_check((main.active_mining_east_pilot!=null)==active,"Capture/idle matches independent475ms endpoint: "+label+" t="+str(expected_time))
	if active:
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",float(snapshot.phase),47,0,true)
		_check(pose.get("valid",false),"Main provides complete captured sample: "+label)
		if pose.get("valid",false): actual_key=int(pose.sample.frame)
		_check(absf(float(snapshot.phase)-expected_time/0.475)<=0.000000003,"Phase matches independent raw nominal time: "+label)
	else:
		_check(snapshot.state=="idle" and main.tool_action_timer==0.0 and main.attack_timer==0.0,"Endpoint clears only tiny timer/attack residual and returns idle: "+label)
	_check(actual_key==expected_key,"Displayed key matches independent literal boundaries: "+label+" t="+str(expected_time))
	_check(main.pending_tool_action.is_empty()==contact_expected,"Cell event crosses independent140ms once: "+label)
	_check(resource.hp==(2 if ore and contact_expected else 3) and game.energy==(96.0 if ore and contact_expected else 100.0),"HP/cost match independent140ms and never repeat: "+label)
	_check(main.hero==feet and main.facing==facing,"Clock correction never changes world position or facing: "+label)
	observations.append({"case":label,"independent_nominal_seconds":expected_time,"expected_key":expected_key,"actual_key":actual_key,"actual_phase":snapshot.phase,"contact_expected":contact_expected,"pending_empty":main.pending_tool_action.is_empty(),"hp":resource.hp,"energy":game.energy,"tool_timer":main.tool_action_timer,"attack_timer":main.attack_timer})

func _separate_attack_lock() -> void:
	await _start_case(60,false,"larger_attack_lock")
	# Explicit adversarial lock state: the endpoint fix may only erase a tiny
	# residue, never a larger lock owned by another operation.
	main.attack_timer=1.0
	driver.dt=0.475;driver.step()
	_check(main.active_mining_east_pilot==null and main.tool_action_timer==0.0,"Pilot endpoint completes with a separate larger attack lock")
	_check(absf(float(main.attack_timer)-0.525)<0.000000001,"Larger attack lock survives the endpoint residual correction")
