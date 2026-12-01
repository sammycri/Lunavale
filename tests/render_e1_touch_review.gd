extends SceneTree
## GPU evidence of the genuine HUD and controls, with named state fixtures.
## Not a native-phone test, gameplay walkthrough, or legacy-art approval.
const Shutdown = preload("res://tests/scene_shutdown.gd")
const OUTPUT := "res://docs/evidence/e1_touch_review"
var main: Node
var game: Node
var directory := ""
var sources_before: Dictionary = {}
var captures: Array[Dictionary] = []
var failures: Array[String] = []

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("GPU renderer is required for this visual evidence.")
		quit(1)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	sources_before=_hashes()
	game=root.get_node("Game")
	directory="user://e1_touch_review_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	var preferences:=ConfigFile.new()
	preferences.set_value("preferences","touch_controls","on")
	preferences.set_value("preferences","music",0.0)
	preferences.set_value("preferences","sfx",0.0)
	preferences.save(directory+"/preferences.cfg")
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	# Explicit state setup, never presented as earned progression or input flow.
	main.new_game()
	main.ui.close()
	main.set_region("forest",Vector2(800,544),false)
	main.camera.position_smoothing_enabled=false
	main.ui.toast_timer=0
	main.ui.toast_label.hide()
	main.touch_controls.configure({"mode":"on","safe_insets":Vector4.ZERO})
	main._refresh_touch_layout()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	await _capture("fixture_forest_normal","Fresh in-memory story; forest spawn800,544; touch preference on; zero safe insets.")
	main.touch_controls.configure({"safe_insets":Vector4(40,24,28,20)})
	main._refresh_touch_layout()
	await _capture("fixture_forest_safe","Same forest fixture; manual logical safe insets(left40,top24,right28,bottom20). This is not a measured physical notch.")
	main.show_inventory()
	if main.ui.screen_id!="inventory": failures.append("Inventory fixture did not construct the inventory screen")
	await _capture("fixture_inventory_safe","Same inset fixture; main.show_inventory constructs the genuine menu for layout inspection. This is explicit state setup, not an input test.")
	main.show_options(false)
	if main.ui.screen_id!="settings": failures.append("Options fixture did not construct the settings screen")
	await _capture("fixture_settings_safe","Same inset fixture; main.show_options constructs the genuine options menu; saved touch preference is Sempre visíveis. No input route claimed.")
	var selector: OptionButton=main.ui.panel.find_child("TouchControlsMode",true,false) if is_instance_valid(main.ui.panel) else null
	if selector!=null:
		selector.show_popup()
		await _capture("fixture_settings_selector_safe","Real touch-mode OptionButton.show_popup invoked as a layout fixture; all three options must remain visible. No input route claimed.")
	else: failures.append("TouchControlsMode selector missing")
	var teardown: Dictionary=await Shutdown.shutdown(self,main)
	main=null
	if not teardown.released: failures.append("Scene/audio teardown retained resources")
	var native_pixels:=DisplayServer.window_get_size()
	var report: Dictionary={"scope":"GPU captures of real main/UI/touch controls using explicit state fixtures, no input injection. Fixture labels are attached here and in review.md, not painted over the HUD. Functional input evidence is separate in test_touch_input_flow. No physical Android/iOS, no artistic approval of legacy scenery.","engine":Engine.get_version_info(),"display_server":DisplayServer.get_name(),"renderer":ProjectSettings.get_setting("rendering/renderer/rendering_method"),"render_device":RenderingServer.get_video_adapter_name(),"requested_window_pixels":[960,540],"logical_resolution":[960,540],"native_window_pixels":[native_pixels.x,native_pixels.y],"touch_events":0,"mouse_events":0,"keyboard_events":0,"captures":captures,"source_before":sources_before,"source_after":_hashes(),"failures":failures,"teardown":teardown,"personal_save_accessed":false}
	report.captured_at_utc=Time.get_datetime_string_from_system(true)
	var output:=FileAccess.open(OUTPUT+"/manifest.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("Touch HUD GPU fixture evidence: %d images; %d failures; no input injection."%[captures.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _capture(name: String, fixture: String) -> void:
	main._process(0.0)
	for frame: int in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var image: Image=root.get_texture().get_image()
	var path:=OUTPUT+"/"+name+".png"
	var error:=image.save_png(path)
	if error!=OK: failures.append("Cannot save "+name)
	var snapshot: Dictionary=main.touch_controls.snapshot()
	var controls: Dictionary={}
	for id: String in snapshot.controls: controls[id]=_rect(snapshot.controls[id])
	var ui: Dictionary={"safe":_rect(main.ui.safe_ui_rect()),"location":_rect(main.ui._location_panel.get_global_rect()),"stats":_rect(main.ui._stats_panel.get_global_rect()),"quest":_rect(main.ui.quest_label.get_global_rect()),"hotbar":_rect(main.ui.tools_row.get_global_rect()),"hint":_rect(main.ui.hint_label.get_global_rect())}
	if is_instance_valid(main.ui.panel): ui.panel=_rect(main.ui.panel.get_global_rect())
	captures.append({"file":name+".png","sha256":FileAccess.get_sha256(path),"fixture":fixture,"image_pixels":[image.get_width(),image.get_height()],"touch_visible":main.touch_controls.enabled(),"touch_safe":_rect(snapshot.safe_rect),"touch_controls":controls,"ui":ui,"screen_id":main.ui.screen_id})
	print("Captured "+name)

func _rect(value: Rect2) -> Array:
	return [value.position.x,value.position.y,value.size.x,value.size.y]

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/main.gd","res://scripts/interface.gd","res://scripts/touch_controls.gd","res://scripts/game_state.gd","res://scripts/player_preferences.gd","res://scripts/inventory_view.gd","res://scripts/ui_components.gd","res://scenes/main.tscn","res://project.godot","res://tests/render_e1_touch_review.gd"]: result[path]=FileAccess.get_sha256(path)
	return result
