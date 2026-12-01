extends "res://tests/playtest_mining_family_v3_tiers.gd"
## Real graphical InputEvents exercise the exact isolated human launcher/helper.
## Headless remains refused by the unchanged parent; never fake window focus.
const DriverTest=preload("res://tests/real_input_driver.gd")
var test_driver: RefCounted
var test_checks:=0
var test_rows: Array[Dictionary]=[]
var test_output:=""
var test_focus_lost:=false
var test_monitor_armed:=false
var test_profile: Dictionary={}

func _test_check(ok: bool,message: String) -> void:
	test_checks+=1
	if not ok:failures.append(message);push_error(message)

func _start() -> void:
	await super._start()
	if closing or not is_instance_valid(main) or not is_instance_valid(game):return
	main.set_process(false)
	test_profile=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	for source: String in ["res://tests/test_mining_v3_human_tiers.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/game_state.gd"]:frozen[source]=FileAccess.get_sha256(source)
	test_output="res://test-results/mining_v3_human_tiers_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(test_output) or DirAccess.make_dir_recursive_absolute(test_output)!=OK:_abort_review("Fresh control evidence directory unavailable.");return
	DisplayServer.window_move_to_foreground()
	var start: int=Time.get_ticks_msec();var stable:=0
	while stable<5 and Time.get_ticks_msec()-start<3000:
		await create_timer(0.05).timeout
		stable=stable+1 if DisplayServer.window_is_focused() else 0
	_test_check(stable==5,"Actual window acquires five consecutive focus samples")
	if stable!=5:await _finish();return
	test_monitor_armed=true
	root.focus_exited.connect(func() -> void:
		if test_monitor_armed:test_focus_lost=true)
	test_driver=DriverTest.new(main)
	var title_tier: int=game.equipment
	for key: int in REVIEW_KEYS:await test_driver.tap_key(key)
	_test_check(game.equipment==title_tier,"F1-F4 do not mutate equipment while title modal is open")
	_test_check(await test_driver.activate_button("Nova história"),"Actual title keyboard starts isolated campaign")
	_test_check(await test_driver.activate_button("Abrir a porta"),"Actual prologue keyboard enters world")
	main.music.set_volume(0)
	await test_driver.tap_key(KEY_4);await test_driver.advance(0.6)
	_test_check(game.level("mining")==0,"Fresh isolated campaign has declared initial mining level")
	for tier: int in range(4):
		if closing or test_focus_lost:break
		await test_driver.tap_key(REVIEW_KEYS[tier])
		_test_check(game.equipment==tier,"Actual F-key chooses tier:"+str(tier))
		await test_driver.tap_key(KEY_SPACE)
		if main.active_mining_family==null:_test_check(false,"Normal Space must capture selected real tier");break
		var captured: Dictionary=main.active_mining_family.snapshot()
		var captured_id: int=main.active_mining_family.get_instance_id()
		_test_check(main.active_work_intent.tier==tier and main.pending_tool_action.strength==1+tier,"Normal capture and real strength use selected tier")
		await _test_frame("captured_"+str(tier),tier)
		var next: int=(tier+1)%4
		await test_driver.tap_key(REVIEW_KEYS[next])
		await test_driver.tap_key(KEY_SPACE)
		_test_check(game.equipment==next and main.active_mining_family.get_instance_id()==captured_id and main.active_mining_family.snapshot()==captured,"Actual F-key/repeated Space changes next tier while active token stays immutable")
		await _test_frame("next_changed_during_"+str(tier),tier)
		await test_driver.advance(0.5)
		_test_check(main.active_mining_family==null and main.pending_tool_action.is_empty(),"Captured gesture finishes and releases lock")
		await test_driver.tap_key(KEY_SPACE)
		_test_check(main.active_mining_family!=null and main.active_work_intent.tier==next and main.pending_tool_action.strength==1+next,"Following normal gesture captures newly selected tier and strength")
		await _test_frame("following_"+str(next),next)
		await test_driver.advance(0.5)
	# Two real held keys prove no per-frame reapplication of the earlier key.
	await test_driver.tap_key(KEY_F1)
	test_driver.press_key(KEY_F2);await test_driver.settle(3)
	_test_check(game.equipment==1,"Fresh F2 press selects copper")
	await test_driver.tap_key(KEY_F3);await test_driver.settle(3)
	_test_check(game.equipment==2,"Held F2 does not overwrite later F3 selection")
	test_driver.release_key(KEY_F2);await test_driver.settle(3)
	await test_driver.tap_key(KEY_ESCAPE)
	var paused_tier: int=game.equipment
	test_driver.press_key(KEY_F4);await test_driver.settle(3)
	_test_check(main.ui.modal and game.equipment==paused_tier,"Modal blocks F4 tier mutation")
	await test_driver.tap_key(KEY_ESCAPE);await test_driver.settle(3)
	_test_check(not main.ui.modal and game.equipment==paused_tier,"Key held through modal dismissal is not queued as a fresh edge")
	test_driver.release_key(KEY_F4);await test_driver.settle(3)
	await test_driver.tap_key(KEY_F4)
	_test_check(game.equipment==3,"Fresh post-modal F4 edge selects lunar")
	await _test_frame("final_controls",-1)
	_test_check(str(game.save_override)==owned_save,"All F-keys remain inside exclusive inherited progress slot")
	_test_check(not test_focus_lost,"Sticky focus never exited during real control test")
	await _finish()

func _test_frame(stage: String,expected_tier: int) -> void:
	main._process(0.0);main.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
	var row: Dictionary={"stage":stage,"sequence":test_rows.size(),"game_tier":game.equipment,"selected_slot":main.tool,"active":main.active_mining_family!=null,"modal":main.ui.modal,"owned_slot":str(game.save_override)==owned_save}
	if main.active_mining_family!=null:
		var snapshot: Dictionary=main.active_mining_family.snapshot()
		var motion: Dictionary=main.motion_snapshot()
		var direction: String=snapshot.direction
		var heading: Vector2=main.tool_action_facing
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,heading,"pickaxe",float(motion.phase),47,int(motion.equipment_tier),true)
		_test_check(pose.get("valid",false),"Captured normal Main resolves actual body/equipment:"+stage)
		row["captured_tier"]=snapshot.intent.tier;row["rendered_tier"]=motion.equipment_tier;row["direction"]=direction
		if pose.get("valid",false):
			var tier_name: String=["starter","copper","iron","lunar"][expected_tier]
			var expected: Dictionary=test_profile.equipment[tier_name][str(pose.sample.tool.view_id)]
			_test_check(snapshot.intent.tier==expected_tier and motion.equipment_tier==expected_tier and pose.equipment.path==expected.path and pose.equipment.id==expected.id,"Actual renderer keeps correct captured material source:"+stage)
			row["body_key"]=pose.sample.frame;row["equipment_path"]=pose.equipment.path;row["equipment_id"]=pose.equipment.id
	var image: Image=root.get_texture().get_image()
	_test_check(image.get_size()==Vector2i(960,540),"Read original full960x540 human control viewport")
	var hash:=HashingContext.new();hash.start(HashingContext.HASH_SHA256);hash.update(image.get_data())
	row["readback_pixel_sha256"]=hash.finish().hex_encode();row["readback_format"]=int(image.get_format())
	var target: String=test_output+"/frame_%03d_%s.png"%[test_rows.size(),stage]
	_test_check(image.save_png(target)==OK,"Save unmodified human control viewport")
	var decoded:=Image.new();var decoded_ok: bool=decoded.load_png_from_buffer(FileAccess.get_file_as_bytes(target))==OK
	if decoded_ok:decoded.convert(image.get_format())
	_test_check(decoded_ok and decoded.get_size()==image.get_size() and decoded.get_data()==image.get_data(),"Saved control PNG equals original readback")
	row["path"]=target;row["PNG_sha256"]=FileAccess.get_sha256(target)
	if not DisplayServer.window_is_focused():test_focus_lost=true
	row["sticky_focus_lost"]=test_focus_lost;test_rows.append(row)

func _finish() -> void:
	if closing:return
	if test_driver!=null:
		for message: String in test_driver.failures:_test_check(false,"Input driver:"+message)
		test_driver.release_all();test_driver.main=null;test_driver.tree=null;test_driver=null
	if not test_output.is_empty():
		var report: Dictionary={"schema":"mining_v3_human_tier_controls01","profile":fixture_path,"profile_sha256":fixture_sha,"checks":test_checks,"failures_before_teardown":failures,"frames":test_rows,"sources_before":frozen,"exclusive_slot":directory,"sticky_focus_lost":test_focus_lost,"post_teardown_receipt":directory+"/review_session.json","publication":false,"scope":"Real InputEvents exercise exact human helper and unchanged Main; synthetic fixed simulation steps only, no fake WorkIntent/focus/strength. Parent review_session.json is authoritative for final source stability, teardown and restored save override. No human art approval."}
		var file:=FileAccess.open(test_output+"/timeline.json",FileAccess.WRITE)
		if file:file.store_string(JSON.stringify(report,"	",true,true));file.close()
		print("V3 HUMAN TIER CONTROLS | evidence="+test_output+" | checks="+str(test_checks)+" | failures="+str(failures.size()))
	test_monitor_armed=false
	await super._finish()
