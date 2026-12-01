extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Preferences := preload("res://scripts/player_preferences.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

var failures: Array[String] = []

func _start() -> void:
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/preferences.cfg"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	if DisplayServer.get_name() == "headless":
		push_error("Este teste precisa de uma janela desktop.")
		quit(1)
		return
	_open_preview()
	var scene := root.get_node("Lunavale")
	var driver := Driver.new(scene)
	_check(scene.can_configure_desktop_window(),"E2 playtest must expose desktop display choices")
	await _startup_preferences(scene)
	await _preview_sizes(driver)
	await _native_options(driver)
	var teardown := await Shutdown.shutdown(self,scene)
	if teardown.released and failures.is_empty():
		print("PASS: E2 window coverage, mouse and touch mapping, settings and saved display preferences.")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _startup_preferences(scene: Node) -> void:
	var prefs := Preferences.new()
	var legacy := ConfigFile.new()
	var path: String = scene.preferences_path().get_base_dir() + "/legacy.cfg"
	legacy.set_value("preferences","music",0.25)
	_check(legacy.save(path) == OK,"Legacy preference setup")
	prefs.load_from(path)
	_check(prefs.values.window_size == Vector2i.ZERO and is_equal_approx(prefs.values.music,0.25),"Older preference files use automatic window sizing")
	legacy.set_value("preferences","window_size",Vector2i(450,960))
	_check(legacy.save(path) == OK,"Invalid preference setup")
	prefs.load_from(path)
	_check(prefs.values.window_size == Vector2i.ZERO,"Invalid saved dimensions fall back to automatic")

func _preview_sizes(driver: RefCounted) -> void:
	root.mode = Window.MODE_MAXIMIZED
	await driver.settle(12)
	var aspect := root.content_scale_aspect
	var stretch := root.content_scale_stretch
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER
	await driver.settle()
	var old_area := _projected_content()
	print("Integer control: client=%s, projected=%s" % [root.size,old_area])
	root.content_scale_aspect = aspect
	root.content_scale_stretch = stretch
	await driver.settle()
	_expect_fill("maximized")
	if root.size.y > 700 and root.size.y < 1080:
		_check(old_area.size.y < root.size.y - 100,"Integer control must reproduce the reported bars")

	root.mode = Window.MODE_WINDOWED
	for dimensions: Vector2i in [Vector2i(1280,720),Vector2i(1280,800),Vector2i(1680,720),Vector2i(800,450)]:
		root.size = dimensions
		await driver.settle(10)
		_check(root.size == dimensions,"Native client size %s" % dimensions)
		_expect_fill(str(dimensions))
		var options := _button(driver.main.ui.panel,"Opções")
		if options == null:
			_check(false,"Options button in title at %s" % dimensions)
			continue
		await driver.mouse_click(_screen_point(options))
		_check(driver.main.ui.screen_id == "settings","Mouse opens settings at %s" % dimensions)
		await driver.tap_key(KEY_ESCAPE)
		_check(driver.main.ui.screen_id == "title","Escape returns with title focus at %s" % dimensions)
	root.size = Vector2i(1320,560)
	await driver.settle(10)
	Input.emulate_mouse_from_touch = true
	driver.main.change_preference("touch_controls","on")
	driver.main.touch_controls.configure({"safe_insets":Vector4(54,18,33,24)})
	driver.main._sync_safe_ui()
	await driver.settle()
	var options := _button(driver.main.ui.panel,"Opções")
	if options != null:
		await _touch_at(_screen_point(options))
	_check(driver.main.ui.screen_id == "settings","Touch opens Options from the safe area")
	_check(driver.main.ui.safe_ui_rect().encloses(driver.main.ui.panel.get_global_rect()),"Options stays inside the safe area")
	var panel_rect: Rect2 = driver.main.ui.panel.get_global_rect()
	_check(panel_rect.encloses(driver.main.ui.screen_footer.get_global_rect()),"Options footer stays inside the panel")
	var back := _button(driver.main.ui.panel,"Voltar")
	_check(back != null and panel_rect.encloses(back.get_global_rect()),"Back stays inside the panel")

func _native_options(driver: RefCounted) -> void:
	var scene: Node = driver.main
	var resolution := scene.ui.panel.find_child("WindowResolution",true,false) as OptionButton
	var fullscreen := scene.ui.panel.find_child("Fullscreen",true,false) as CheckButton
	if resolution == null or fullscreen == null:
		_check(false,"Native display settings in E2")
		return
	var selected := Vector2i(800,450)
	if not await _select(driver,resolution,"800 × 450"):
		return
	_check(root.size == selected,"Selecting a size resizes the client")
	await driver.mouse_click(_screen_point(fullscreen))
	await driver.settle(12)
	_check(root.mode == Window.MODE_FULLSCREEN and resolution.disabled,"Fullscreen disables window sizing")
	_expect_fill("fullscreen")
	await driver.mouse_click(_screen_point(fullscreen))
	await driver.settle(12)
	_check(root.mode == Window.MODE_WINDOWED and root.size == selected and not resolution.disabled,"Returning to windowed restores the selected size")
	var prefs := Preferences.new()
	prefs.load_from(scene.preferences_path())
	_check(prefs.values.window_size == selected and not prefs.values.fullscreen,"Reloading restores the selected size")
	if not await _capture("02_opcoes_800x450"):
		_check(false,"Save options capture")
	if not await _select(driver,resolution,"Automático"):
		return
	prefs.load_from(scene.preferences_path())
	_check(prefs.values.window_size == Vector2i.ZERO and root.size == Vector2i(960,540),"Automatic restores the default size")
	await driver.tap_key(KEY_ESCAPE)
	if await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta"):
		root.mode = Window.MODE_MAXIMIZED
		await driver.settle(12)
		if not await _capture("01_fazenda_maximizada"):
			_check(false,"Save farm capture")
		await _world_pointer(driver)
	else:
		_check(false,"Open the game from the settings roundtrip")

func _world_pointer(driver: RefCounted) -> void:
	var scene: Node = driver.main
	scene.change_preference("touch_controls","off")
	_stock_fixture_tools(1)
	await driver.tap_key(KEY_1)
	var target: Vector2 = scene.hero + Vector2(32,0)
	var motion := InputEventMouseMotion.new()
	motion.position = root.get_final_transform() * (scene.get_global_transform_with_canvas() * target)
	motion.global_position = motion.position
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	await driver.settle()
	var current: Vector2 = scene.pointer_work_point
	_check(current.distance_to(target) <= 1.5,"World aim stays under the pointer in a maximized landscape window")

func _select(driver: RefCounted, option: OptionButton, caption: String) -> bool:
	var item := -1
	for index in option.item_count:
		if option.get_item_text(index) == caption:
			item = index
	if item == -1:
		_check(false,"Resolution option %s is missing" % caption)
		return false
	await driver.mouse_click(_screen_point(option))
	var popup := option.get_popup()
	_check(popup.visible,"Resolution popup opens by mouse")
	popup.set_focused_item(item)
	await driver.tap_key(KEY_ENTER)
	await driver.settle(12)
	var selected := option.selected == item and not popup.visible
	_check(selected,"An option can be activated by keyboard")
	return selected

func _expect_fill(label: String) -> void:
	var area := _projected_content()
	var scale := root.get_final_transform().get_scale()
	print("%s: client=%s, projected=%s, scale=%s" % [label,root.size,area,scale])
	_check(area.position.length() <= 2.0 and (area.size-Vector2(root.size)).abs().length() <= 2.0,label + " fills the display")
	_check(absf(scale.x-scale.y) < 0.006,label + " preserves the art aspect ratio")

func _projected_content() -> Rect2:
	return root.get_final_transform() * root.get_visible_rect()

func _screen_point(control: Control) -> Vector2:
	return root.get_final_transform() * control.get_global_rect().get_center()

func _touch_at(point: Vector2) -> void:
	for pressed: bool in [true,false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame
		await process_frame

func _button(panel: Control, caption: String) -> Button:
	for button: Button in panel.find_children("*","Button",true,false):
		if button.text.begins_with(caption) and not button.disabled:
			return button
	return null

func _capture(label: String) -> bool:
	var directory := OS.get_environment("LUNAVALE_E2_PHOTOS")
	if directory.is_empty():
		return true
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return not image.is_empty() and image.save_png(directory.path_join(label + ".png")) == OK

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

