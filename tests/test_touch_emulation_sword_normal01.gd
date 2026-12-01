extends SceneTree
## Exact normal scene with the staged touch adapter and automatic mouse emulation.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const NORMAL := "res://scripts/main.gd"
const NORMAL_SHA := "a40672cf1a2b7fa3bab95fda50d009609a7bccbb57c3a2b73f8a21a564fef4a9"
const ADAPTER := "res://scripts/touch_controls.gd"
const ADAPTER_SHA := "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
const ROD := "res://assets/art/rod_actions_v1/publication.json"
const ROD_SHA := "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const NET := "res://assets/art/net_actions_v1/publication.json"
const NET_SHA := "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de"
const PROFILE := "res://assets/art/net_actions_v1/vertical_retake_candidate03.json"
const PROFILE_SHA := "83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6"
const NET_LOCK := "res://test-results/net_retake03_publication.lock"
const SWORD_POINTER := "res://assets/art/rigid_actions_v1/sword/publication.json"
const SWORD_POINTER_SHA := "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91"
const SWORD_PROFILE_SHA := "2aa5f1ebff6d7dbfa498ac31fc6158ac50a95c0c6c40bd4f32c51d00bde944da"
const INSETS := Vector4(42,28,36,24)

class InputReadback extends Node:
	var rows: Array[Dictionary] = []
	func _input(event: InputEvent) -> void:
		record("input",event)
	func _unhandled_input(event: InputEvent) -> void:
		record("unhandled_input",event)
	func record(phase: String, event: InputEvent) -> void:
		if event is InputEventMouseButton:
			rows.append({"kind":"mouse","phase":phase,"device":event.device,"position":event.position,
				"pressed":event.pressed,"button":event.button_index})
		elif event is InputEventScreenTouch:
			rows.append({"kind":"touch","phase":phase,"device":event.device,"position":event.position,
				"pressed":event.pressed,"index":event.index})
		elif event is InputEventAction and event.action in [&"move_down",&"use_tool",&"pause"]:
			rows.append({"kind":"action","phase":phase,"action":str(event.action),"pressed":event.pressed,
				"strength":event.strength})

var main: Node
var game: Node
var driver: RefCounted
var observer: InputReadback
var capture := false
var focus_lost := false
var output := ""
var owned_save := ""
var original: Dictionary = {}
var before_sources: Dictionary = {}
var readbacks: Dictionary = {}
var images: Array[Dictionary] = []
var failures: Array[String] = []
var checks := 0
var saved_emulation := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> bool:
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)
	return ok

func sources() -> Dictionary:
	return {"main":FileAccess.get_sha256(NORMAL),"touch":FileAccess.get_sha256(ADAPTER),
		"rod":FileAccess.get_sha256(ROD),"net":FileAccess.get_sha256(NET),"net_profile":FileAccess.get_sha256(PROFILE),
		"project":FileAccess.get_sha256("res://project.godot"),"sword_pointer":FileAccess.get_sha256(SWORD_POINTER),
		"rehearsal_lock":FileAccess.file_exists(NET_LOCK)}

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:
			capture=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():
			output=arg.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or output.contains(char(92)) or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	if (capture and DisplayServer.get_name()=="headless") or DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	saved_emulation=Input.emulate_mouse_from_touch
	if await setup():
		await automatic_order()
	await finish()

func setup() -> bool:
	before_sources=sources()
	var pointer: Variant=JSON.parse_string(FileAccess.get_file_as_string(NET))
	if not check(before_sources.main==NORMAL_SHA and before_sources.touch==ADAPTER_SHA
		and before_sources.rod==ROD_SHA and before_sources.net==NET_SHA and before_sources.net_profile==PROFILE_SHA
		and not before_sources.rehearsal_lock and before_sources.sword_pointer==SWORD_POINTER_SHA and pointer is Dictionary
		and pointer.get("schema")=="lv_net_motion_publication01" and pointer.get("review_status")=="approved"
		and pointer.get("path")==PROFILE and pointer.get("sha256")==PROFILE_SHA,
		"Exact normal Main, proposed touch adapter and published net03 after the release transaction"):
		return false
	game=root.get_node("Game")
	if not check(str(game.save_override).is_empty(),"Exclusive private progress"):
		return false
	original=game.pack().duplicate(true)
	var path := "user://touch_emulation_normal_net03_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not check(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_recursive_absolute(path)==OK,"Fresh isolated save"):
		return false
	owned_save=path
	game.save_override=path+"/state.json"
	var preferences:=ConfigFile.new()
	preferences.set_value("preferences","touch_controls","on")
	preferences.set_value("preferences","music",0.0)
	preferences.set_value("preferences","sfx",0.0)
	if not check(preferences.save(path+"/preferences.cfg")==OK,"Touch preferences only in the private slot"):
		return false
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	root.title="Lunavale | toque e rede03 no Main normal"
	var scene: PackedScene=load("res://scenes/main.tscn") as PackedScene
	main=scene.instantiate()
	root.add_child(main)
	main.set_process(false)
	if not check(main.get_script().resource_path==NORMAL and main.touch_controls.get_script().resource_path==ADAPTER
		and main._rod_selected and main._rod_presentation!=null and main._net_selected and main._net_motion!=null
		and main._net_motion._textures.size()==88 and main._sword_selected and main._sword_family!=null
		and main.sword_action_status.get("profile_sha256")==SWORD_PROFILE_SHA,"The scene loads sword, rod and the 88 net03 sources"):
		return false
	driver=Driver.new(main)
	if capture and not await focus_window():
		return false
	if not check(await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"),"Actual normal title and prologue"):
		return false
	main.touch_controls.configure({"mode":"on","safe_insets":INSETS})
	main._sync_safe_ui()
	driver.steer(Vector2.DOWN)
	driver.step()
	driver.release_all()
	await driver.tap_key(KEY_5)
	return check(main.tool==4 and main.started and not main.ui.modal and main.touch_controls.enabled()
		and main.facing==Vector2.DOWN and main.attack_timer==0.0,"Actual slot input and south facing before touch")

func focus_window() -> bool:
	var stable := 0
	for tick: int in range(120):
		if tick%30==0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:
			root.focus_exited.connect(func(): focus_lost=true)
			return true
	return check(false,"Stable native focus unavailable")

func touch_point(id: String, offset: Vector2 = Vector2.ZERO) -> Vector2:
	var rect: Rect2=main.touch_controls.control_rect(id)
	return main.touch_controls.get_global_transform_with_canvas()*(rect.get_center()+offset)

func raw_touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index=index
	event.position=position
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func game_state() -> Dictionary:
	return {"energy":game.energy,"timer":main.attack_timer,"facing":main.facing,"sword_facing":main.sword_facing,
		"sword_pending":main.sword_pending,"sword_active":main.sword_active,"touch":main.touch_controls.snapshot()}

func automatic_order() -> void:
	observer=InputReadback.new()
	root.add_child(observer)
	Input.emulate_mouse_from_touch=true
	var stick_box: Rect2=main.touch_controls.control_rect("joystick")
	var stick:=touch_point("joystick",Vector2(0,stick_box.size.y*.20))
	var use:=touch_point("use_tool")
	var before: float=game.energy
	readbacks["before"]=game_state()
	await photo("normal_before_touch")
	raw_touch(31,stick,true)
	await process_frame
	readbacks["joystick_only"]=game_state()
	check(game.energy==before and not main.sword_active and main.attack_timer==0.0
		and main.facing==Vector2.DOWN,"First automatic joystick MouseDown never swings or re-aims")
	raw_touch(32,use,true)
	await process_frame
	readbacks["both_fingers"]=game_state()
	var held: Dictionary=main.touch_controls.snapshot().owners
	check(held.get(31)=="joystick" and held.get(32)=="use_tool","Two native touch owners held simultaneously")
	check(main.sword_active and main.sword_pending and main.sword_facing==Vector2.DOWN
		and main.attack_timer==.34 and game.energy==before-5.0,"Only the Usar finger starts one paid south sword")
	await photo("normal_both_fingers")
	raw_touch(32,use,false)
	raw_touch(31,stick,false)
	await driver.advance(.40)
	readbacks["recovered"]=game_state()
	check(not main.sword_active and game.energy<=before-5.0+.001 and game.energy>=before-5.0-.001
		and main.touch_controls.snapshot().owners.is_empty() and not Input.is_action_pressed("move_down")
		and not Input.is_action_pressed("use_tool"),"No repeated sword charge or held action on release")
	var mouse_first := -1
	var finger_first := -1
	var leaked := false
	for index: int in range(observer.rows.size()):
		var row: Dictionary=observer.rows[index]
		if (row.kind=="mouse" and row.device==InputEvent.DEVICE_ID_EMULATION and row.button==MOUSE_BUTTON_LEFT
			and row.pressed and Vector2(row.position).distance_to(stick)<.1):
			if row.phase=="input" and mouse_first<0:
				mouse_first=index
			if row.phase=="unhandled_input":
				leaked=true
		elif row.kind=="touch" and row.phase=="input" and row.pressed and row.index==31 and finger_first<0:
			finger_first=index
	readbacks["event_order"]={"emulated_mouse_down_index":mouse_first,"screen_touch_index":finger_first,
		"mouse_down_reached_unhandled":leaked}
	check(mouse_first>=0 and finger_first>mouse_first and not leaked,"Automatic device -1 MouseDown precedes finger and is stopped at native Main input")

	var physical_before: float=game.energy
	Input.emulate_mouse_from_touch=false
	await driver.mouse_click_world(main.hero+Vector2(40,0))
	check(main.sword_active and main.actor_direction(main.sword_facing)=="right" and game.energy==physical_before-5.0,
		"Ordinary mouse still aims and swings after recovery")
	readbacks["ordinary_mouse"]=game_state()
	await driver.advance(.40)
	Input.emulate_mouse_from_touch=true
	var pause:=touch_point("pause")
	raw_touch(33,stick,true)
	raw_touch(34,pause,true)
	await process_frame
	readbacks["pause"]=game_state()
	check(main.ui.modal and not main.touch_controls.enabled() and main.touch_controls.snapshot().owners.is_empty()
		and not Input.is_action_pressed("move_down") and not Input.is_action_pressed("use_tool"),
		"Touch pause releases both gameplay actions")
	await photo("normal_touch_pause")
	raw_touch(34,pause,false)
	raw_touch(33,stick,false)
	check(main.touch_controls.snapshot().owners.is_empty(),"Neither pause release acquires another touch")

func photo(stage: String) -> void:
	if not capture:
		return
	main.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	if not check(not focus_lost and DisplayServer.window_is_focused(),stage+" actual focused frame"):
		return
	var path:=output+"/"+stage+".png"
	var image: Image=root.get_texture().get_image()
	if check(image.get_size()==Vector2i(960,540) and image.save_png(path)==OK,stage+" actual original"):
		images.append({"stage":stage,"path":path,"sha256":FileAccess.get_sha256(path)})

func finish() -> void:
	var raw: Array[Dictionary]=[]
	if is_instance_valid(observer):
		raw=observer.rows.duplicate(true)
		observer.queue_free()
		observer=null
	if driver!=null:
		driver.release_all()
		for failure: String in driver.failures:
			check(false,failure)
		driver.main=null
		driver.tree=null
		driver=null
	if is_instance_valid(main):
		var teardown: Dictionary=await Shutdown.shutdown(self,main)
		check(teardown.released,"Normal scene and audio release")
		main=null
	Input.emulate_mouse_from_touch=saved_emulation
	var restored := false
	if not owned_save.is_empty():
		restored=game.unpack(original)
		game.save_override=""
		for filename: String in DirAccess.get_files_at(owned_save):
			check(DirAccess.remove_absolute(owned_save+"/"+filename)==OK,"Remove only owned isolated progress")
		check(restored and DirAccess.remove_absolute(owned_save)==OK,"Restore original in-memory progress")
	var after:=sources()
	check(before_sources==after,"Main, pointer, adapter and project remain unchanged across the run")
	if capture:
		check(images.size()==3 and not focus_lost,"Three actual focused native originals")
	var report: Dictionary={"schema":"lv_touch_emulation_normal_net03_rehearsal01","passed":failures.is_empty(),
		"checks":checks,"failures":failures,"source_before":before_sources,"source_after":after,"readbacks":readbacks,
		"input_order":raw,"images":images,"focus_lost":focus_lost,"progress_restored":restored,
		"normal_scene":true,"private_sword_loaded":true,"automatic_mouse_emulation":true,"personal_save_accessed":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(report,"\t",true,true))
		file.close()
	print(JSON.stringify({"passed":report.passed,"checks":checks,"failures":failures.size(),"images":images.size()}))
	quit(0 if report.passed else 1)
