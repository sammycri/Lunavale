extends SceneTree
## Runs on the distribution campaign with native viewport events and an isolated save.

const Driver := preload("res://tests/real_input_driver.gd")
const TouchRoute := preload("res://tests/test_e2_touch_story.gd").TouchRoute
const Shutdown := preload("res://tests/scene_shutdown.gd")
const PLACES := ["farm","town","stone","lake","grove","forest","marsh","mine"]
const LONG_PLACES := ["farm","town","stone","lake","marsh"]

var main: Node
var keyboard: RefCounted
var touch: RefCounted
var failures: PackedStringArray
var layouts := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_ATLAS_PROFILE").replace("\\","/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\","/").simplify_path().begins_with(isolated + "/"):
		push_error("Use um perfil temporário.")
		quit(2)
		return
	var campaign_dir := "user://atlas_test"
	if FileAccess.file_exists(campaign_dir.path_join("state.json")):
		push_error("Use um perfil de teste vazio.")
		quit(2)
		return
	main = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	main.save_directory = campaign_dir
	root.add_child(main)
	main.set_process(false)
	keyboard = Driver.new(main)
	touch = TouchRoute.new(main)
	await keyboard.activate_button("Nova história")
	await keyboard.activate_button("Abrir a porta")
	await keyboard.advance(5.0)
	_check(main.started and main.world.region == "farm" and main.expanded_exteriors,"A campanha abriu na fazenda.")
	await _size(Vector2i(960,540))
	main.ui.toast("Dia 20 · Chuva: seus canteiros serão regados.")
	_check(main.ui.toast_label.is_visible_in_tree(),"O aviso do mundo aparece na fazenda.")
	await keyboard.tap_key(KEY_M)
	_check(main.ui.screen_id == "vale_map","M abre o mapa do vale.")
	_check(not main.ui.toast_label.is_visible_in_tree() and main.ui.screen_footer.is_visible_in_tree(),
		"O aviso da fazenda deixa a legenda de navegação legível ao abrir a carta.")
	await _select_all_keyboards()
	await keyboard.activate_button("Lunavale")
	await _capture("01-lunavale-960")
	await _size(Vector2i(640,360))
	_check(_node("Place_town").has_focus() and _node("Place_town").button_pressed,
		"Redimensionar durante a leitura preserva destino e foco.")
	_check_layout("Lunavale a 640 × 360")
	await keyboard.tap_key(KEY_ESCAPE)

	await _size(Vector2i(960,540))
	await _controller_route()

	main.change_preference("large_story_text",true)
	main.change_preference("touch_controls","on")
	main.touch_controls.configure({"safe_insets":Vector4(42,22,38,22)})
	main._sync_safe_ui()
	await keyboard.tap_key(KEY_M)
	await keyboard.activate_button("Lunavale")
	_check_layout("Lunavale a 960 × 540 com margens e texto ampliado")
	await keyboard.tap_key(KEY_ESCAPE)
	await _size(Vector2i(640,360))
	await _large_touch_route()
	for failure: String in failures + PackedStringArray(keyboard.failures) + PackedStringArray(touch.failures):
		push_error(failure)
	var shutdown := await Shutdown.shutdown(self,main)
	var ok: bool = failures.is_empty() and keyboard.failures.is_empty() and touch.failures.is_empty() and shutdown.released
	print("%s: BL-076, %d verificações de layout, teclado, controle e toque." % ["PASS" if ok else "FAIL",layouts])
	quit(0 if ok else 1)

func _select_all_keyboards() -> void:
	for id: String in PLACES:
		var button: Button = _node("Place_" + id)
		await keyboard.activate_button(button.text)
		_check(button.button_pressed,"Teclado seleciona " + id)
		_check_layout(id + " a 960 × 540")

func _controller_route() -> void:
	await _press_joy(JOY_BUTTON_START)
	_check(main.ui.screen_id == "pause","Start abre a pausa.")
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(JOY_BUTTON_DPAD_DOWN)
	await _press_joy(JOY_BUTTON_A)
	_check(main.ui.screen_id == "vale_map","Direcional e A abrem a carta do vale pelo menu.")
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(JOY_BUTTON_A)
	_check(_node("Place_town").button_pressed,"Direcional e A selecionam Lunavale.")
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	var scroll: ScrollContainer = _node("ValeDetailsScroll")
	_check(scroll.has_focus(),"Controle alcança a ficha pela carta.")
	if scroll.get_v_scroll_bar().visible:
		await _press_joy(JOY_BUTTON_DPAD_DOWN)
		_check(scroll.scroll_vertical > 0,"Direcional rola a ficha sem mudar o destino.")
	await _press_joy(JOY_BUTTON_B)
	_check(main.ui.screen_id == "pause" and _node("Action_map").has_focus(),"B devolve foco ao botão mapa na pausa.")
	await _press_joy(JOY_BUTTON_B)

func _large_touch_route() -> void:
	Input.emulate_mouse_from_touch = true
	Input.emulate_touch_from_mouse = true
	await keyboard.settle(6)
	await touch.tap_key(KEY_ESCAPE)
	await touch.activate_button("Mapa")
	_check(main.ui.screen_id == "vale_map","Toque abre o mapa pela pausa.")
	var scroll: ScrollContainer = _node("ValeDetailsScroll")
	_check(_node("MapPlaceDescription").get_theme_font_size("font_size") == 17,"A ficha segue a preferência de ampliar texto.")
	for id: String in LONG_PLACES:
		var button: Button = _node("Place_" + id)
		await touch.activate_button(button.text)
		_check(button.button_pressed and scroll.scroll_vertical == 0,"Toque seleciona " + id + " e mostra o começo da ficha.")
		_check_layout(id + " a 640 × 360 com margens e texto ampliado")
	await touch.activate_button("Lunavale")
	await _capture("02-lunavale-640-ampliado")
	await _swipe_details(scroll)
	_check(scroll.scroll_vertical > 0,"Gesto de rolagem do sistema lê a ficha.")
	# Keyboard and controller still navigate with touch UI active. Read to the
	# bottom with the directional keys and check that the route fits when reached.
	for _index in range(12):
		if scroll.has_focus():
			break
		await keyboard.tap_key(KEY_TAB)
	_check(scroll.has_focus(),"Tab alcança a ficha com controles de toque ativos.")
	for _index in range(25):
		if scroll.scroll_vertical >= scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page:
			break
		await keyboard.tap_key(KEY_DOWN)
	var connections: Label = _node("MapConnections")
	_check(scroll.get_global_rect().end.y >= connections.get_global_rect().end.y
		and scroll.scroll_vertical >= scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page,
		"A rolagem alcança o fim das conexões de Lunavale.")
	await _capture("03-lunavale-640-rotas")
	for id: String in ["grove","forest","marsh"]:
		var button: Button = _node("Place_" + id)
		await touch.activate_button(button.text)
		_check(button.button_pressed,"Toque alcança o destino inferior " + id)
	await _size(Vector2i(520,360))
	var atlas: ScrollContainer = _node("ValeAtlasScroll")
	_check(atlas.get_v_scroll_bar().visible,"Espaço estreito empilha carta e ficha.")
	await keyboard.activate_button("Lunavale")
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	await _press_joy(JOY_BUTTON_DPAD_RIGHT)
	_check(scroll.has_focus() and atlas.scroll_vertical > 0,"Controle alcança a ficha empilhada e acompanha seu foco.")
	await _size(Vector2i(640,360))
	await touch.tap_key(KEY_ESCAPE)
	_check(main.ui.screen_id == "pause" and _node("Action_map").has_focus(),"Toque em × volta ao botão mapa da pausa.")
	var game := root.get_node("Game")
	game.set_flag("visited_town")
	await touch.activate_button("Mapa")
	await touch.activate_button("Lunavale")
	_check_layout("Lunavale visitada a 640 × 360")
	_check(_node("TravelToPlace").is_visible_in_tree(),"O destino visitado oferece viagem.")
	await touch.activate_button("Viajar para cá")
	_check(main.world.region == "town" and not main.ui.modal,"Viajar chega ao destino e fecha o mapa.")

func _swipe_details(scroll: ScrollContainer) -> void:
	var bounds := scroll.get_global_rect()
	var tip := bounds.get_center() + Vector2(0,bounds.size.y * 0.33)
	var point := root.get_final_transform() * tip
	touch._send_touch(7,point,true)
	await touch.settle(2)
	for index in range(5):
		var next := root.get_final_transform() * (tip - Vector2(0,(index + 1) * bounds.size.y * 0.13))
		var event := InputEventScreenDrag.new()
		event.index = 7
		event.position = next
		event.relative = next - point
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		point = next
		await touch.settle(2)
	touch._send_touch(7,point,false)
	await touch.settle(4)

func _press_joy(button: int) -> void:
	for pressed: bool in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await keyboard.settle(2)

func _size(dimensions: Vector2i) -> void:
	root.content_scale_size = dimensions
	root.size = dimensions
	await keyboard.settle(10)
	_check(Vector2i(root.get_visible_rect().size) == dimensions,"Viewport lógico " + str(dimensions))

func _node(id: String) -> Control:
	return main.ui.panel.find_child(id,true,false)

func _check_layout(label: String) -> void:
	var panel: Rect2 = main.ui.panel.get_global_rect()
	var chart: Control = _node("ValeChart")
	var chart_bounds := chart.get_global_rect()
	var sidebar: Rect2 = _node("ValeDetails").get_global_rect()
	var footer: Rect2 = main.ui.screen_footer.get_global_rect()
	_check(main.ui.safe_ui_rect().encloses(panel),"Moldura na área segura · " + label)
	_check(panel.encloses(footer) and panel.encloses(sidebar) and not footer.intersects(sidebar),"Ficha e rodapé na moldura · " + label)
	_check(panel.encloses(chart_bounds) and not chart_bounds.intersects(sidebar),"Carta dentro da área útil · " + label)
	_check(panel.encloses(_node("CloseScreen").get_global_rect()),"Voltar disponível · " + label)
	var marker_bounds: Array[Rect2] = []
	for id: String in PLACES:
		var bounds := _node("Place_" + id).get_global_rect()
		_check(chart_bounds.encloses(bounds),"Marcador %s dentro da carta · %s" % [id,label])
		_check(not marker_bounds.any(func(other: Rect2) -> bool: return other.intersects(bounds)),
			"Marcador %s com área de toque própria · %s" % [id,label])
		marker_bounds.append(bounds)
	var travel := _node("TravelToPlace")
	if travel.is_visible_in_tree():
		_check(sidebar.encloses(travel.get_global_rect()) and not travel.get_global_rect().intersects(_node("ValeDetailsScroll").get_global_rect()),
			"Viajar fora da rolagem · " + label)
	layouts += 1

func _capture(id: String) -> void:
	var output := OS.get_environment("LUNAVALE_ATLAS_CAPTURE")
	if output.is_empty():
		return
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	_check(image != null and not image.is_empty() and image.save_png(output.path_join(id + ".png")) == OK,"Captura de " + id)

func _check(condition: bool, label: String) -> void:
	if not condition:
		failures.append(label)
