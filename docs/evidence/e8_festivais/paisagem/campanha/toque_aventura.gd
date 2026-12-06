extends "percurso.gd"
const Touch=preload("res://tests/test_e2_touch_story.gd")
func _family()->String:return "InputEventScreen"
class DriverTouch extends Touch.TouchRoute:
	func activate_button(prefix:String)->bool:
		await settle()
		if is_instance_valid(main.ui.panel):
			for button:Button in main.ui.panel.find_children("*","Button",true,false):
				if button.is_visible_in_tree() and not button.disabled and button.text.begins_with(prefix):
					if not await make_visible(button):return false
					break
		return await super.activate_button(prefix)
	func make_visible(button:Button)->bool:
		var p:=button.get_parent()
		while p and not p is ScrollContainer:p=p.get_parent()
		if not p:return true
		for attempt in 15:
			var back:Rect2=p.get_global_rect()
			var center:=button.get_global_rect().get_center()
			if back.has_point(center):return true
			var bar:VScrollBar=p.get_v_scroll_bar()
			if not bar.is_visible_in_tree():return fail("Lista inacessível "+button.text)
			var amount:float=signf(center.y-back.get_center().y)*minf(back.size.y*.68,absf(center.y-back.get_center().y))
			var old:int=p.scroll_vertical
			await swipe(_screen(back.get_center()+Vector2(0,amount*.5)),_screen(back.get_center()-Vector2(0,amount*.5)))
			if not is_instance_valid(button):return fail("A rolagem acionou um botão")
			if absi(old-p.scroll_vertical)>4:
				mark("swipe",{"pixels":p.scroll_vertical-old})
				continue
			mark("tap_scrollbar",{"old":old})
			var track:=bar.get_global_rect()
			var turn:=Vector2(track.get_center().x,track.position.y+12 if center.y<back.position.y else track.end.y-12)
			await mouse_click(_screen(turn))
			await settle(8)
		return fail("Rolagem incompleta "+button.text)
	func swipe(start:Vector2,end:Vector2)->void:
		_send_touch(BUTTON_FINGER,start,true)
		var previous:=start
		for i in range(1,9):
			var drag:=InputEventScreenDrag.new()
			drag.position=start.lerp(end,i/8.)
			drag.index=BUTTON_FINGER
			drag.relative=drag.position-previous
			drag.screen_relative=drag.relative
			Input.parse_input_event(drag)
			Input.flush_buffered_events()
			event_count+=1
			previous=drag.position
			await settle(2)
		await settle(8)
		_send_touch(BUTTON_FINGER,end,false)
		await settle(10)
	func tap_key(key:int)->void:
		if key==KEY_Q:
			await meal()
			return
		if key==KEY_M:
			await super.tap_key(KEY_ESCAPE)
			await activate_button("Mapa")
			return
		var extra:String={KEY_J:"journal",KEY_I:"inventory",KEY_SHIFT:"run",KEY_CTRL:"dash"}.get(key,"")
		if not extra:
			await super.tap_key(key)
			return
		var box:Rect2=main.touch_controls.control_rect(extra)
		if not box.has_area():
			fail("Botão indisponível "+extra)
			return
		var at:Vector2=main.touch_controls.get_global_transform_with_canvas()*box.get_center()
		await mouse_click(_screen(at))
	func meal()->void:
		var game:=tree.root.get_node("Game")
		var before:int=game.count("stew")
		if before<1:return
		await tap_key(KEY_I)
		if not is_instance_valid(main.ui.panel):
			fail("Sem mochila ao procurar a refeição")
			return
		var target:Button=main.ui.panel.find_child("Item_stew",true,false)
		if not target:
			for button:Button in main.ui.panel.find_children("*","Button",true,false):
				if button.tooltip_text.begins_with("Ensopado"):target=button
		if not target or not await make_visible(target):
			fail("Ensopado não encontrado ao toque")
			await tap_key(KEY_ESCAPE)
			return
		await mouse_click(_screen(target.get_global_rect().get_center()))
		await activate_button("Consumir 1")
		if game.count("stew")!=before-1:fail("A refeição da mochila não foi consumida")
		await tap_key(KEY_ESCAPE)
	func mouse_click_world(at:Vector2,_which:int=MOUSE_BUTTON_LEFT)->void:
		steer(at-Vector2(main.hero))
		step()
		release_all()
		await tap_key(KEY_SPACE)
	func press_key(key:int)->void:
		fail("Tecla de teclado no roteiro de toque "+str(key))
	func release_key(_key:int)->void:release_all()
func _route_driver(scene:Node)->RefCounted:
	root.size=Vector2i(960,540)
	root.content_scale_size=Vector2i(960,540)
	Input.emulate_mouse_from_touch=true
	scene.change_preference("touch_controls","on")
	scene.touch_controls.configure({"safe_insets":Vector4(22,10,20,12)})
	scene._sync_safe_ui()
	return DriverTouch.new(scene)
func _select_named(driver:RefCounted,id:String)->bool:
	return await _click_named(driver,id)
