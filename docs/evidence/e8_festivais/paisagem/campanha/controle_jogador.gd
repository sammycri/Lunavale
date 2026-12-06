extends "res://tests/real_input_driver.gd"
const FIELD={KEY_E:JOY_BUTTON_A,KEY_SPACE:JOY_BUTTON_X,KEY_I:JOY_BUTTON_Y,KEY_J:JOY_BUTTON_BACK,KEY_ENTER:JOY_BUTTON_A,KEY_SHIFT:JOY_BUTTON_LEFT_STICK,KEY_CTRL:JOY_BUTTON_B}
const PAD:=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN]
var stick:=Vector2.ZERO
func steer(direction:Vector2)->void:
	var x:=signf(direction.x) if absf(direction.x)>.15 else 0.
	var y:=signf(direction.y) if absf(direction.y)>.15 else 0.
	if x!=stick.x:axis(JOY_AXIS_LEFT_X,x)
	if y!=stick.y:axis(JOY_AXIS_LEFT_Y,y)
	stick=Vector2(x,y)
func emit_input(event:InputEvent)->void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event_count+=1
func axis(slot:JoyAxis,value:float)->void:
	var event:=InputEventJoypadMotion.new()
	event.axis=slot
	event.axis_value=value
	emit_input(event)
func press_key(key:int)->void:
	var dirs:={KEY_A:Vector2.LEFT,KEY_D:Vector2.RIGHT,KEY_W:Vector2.UP,KEY_S:Vector2.DOWN}
	if key in dirs:
		steer(dirs[key])
	elif key in FIELD:
		held[key]=true
		set_joy(FIELD[key],true)
	else:
		fail("Tecla sem equivalente no controle "+OS.get_keycode_string(key))
func release_key(key:int)->void:
	if key in held:
		set_joy(FIELD[key],false)
		held.erase(key)
	else:
		steer(Vector2.ZERO)
func release_all()->void:
	for key:int in held.keys():release_key(key)
	steer(Vector2.ZERO)
func tap_key(key:int)->void:
	if key==KEY_M:
		await pulse(JOY_BUTTON_START)
		await activate_button("Mapa")
	elif key==KEY_Q:
		await pulse(JOY_BUTTON_LEFT_SHOULDER)
	elif key==KEY_ESCAPE:
		await pulse(JOY_BUTTON_B if main.ui.modal else JOY_BUTTON_START)
	elif key>=KEY_1 and key<=KEY_7:
		for attempt in range(9):
			if main.tool==key-KEY_1:return
			await pulse(JOY_BUTTON_RIGHT_SHOULDER)
		fail("Não chegou à ferramenta "+str(key-KEY_1))
	elif key in FIELD:
		await pulse(FIELD[key])
	else:
		press_key(key)
		await settle()
		release_key(key)
		await settle()
func set_joy(button:JoyButton,pressed:bool)->void:
	var event:=InputEventJoypadButton.new()
	event.button_index=button
	event.pressed=pressed
	emit_input(event)
func pulse(button:JoyButton)->void:
	set_joy(button,true)
	await settle(2)
	set_joy(button,false)
	await settle(2)
func activate_button(prefix:String)->bool:
	await settle()
	if prefix.begins_with("Abrir a porta") and not await skip_opening_film():return false
	if main.ui.panel:
		for item:Button in main.ui.panel.find_children("*","Button",true,false):
			if item.is_visible_in_tree() and not item.disabled and item.text.begins_with(prefix):
				return await confirm(item)
	return fail("Sem opção de controle "+prefix+" · tela "+str(main.ui.screen_id))
func confirm(target:Button)->bool:
	for attempt in 60:
		if not is_instance_valid(target):return fail("Opção de controle desapareceu")
		var start:=tree.root.gui_get_focus_owner()
		if start==target:
			mark("controller_button",{"label":target.text,"moves":attempt})
			await pulse(JOY_BUTTON_A)
			return true
		if not start:
			await pulse(JOY_BUTTON_DPAD_DOWN)
			continue
		var key:=toward(start,target)
		if key<0:return fail("Foco sem caminho de %s até %s"%( [start.name,target.text] ))
		await pulse(key)
	return fail("O direcional não alcançou "+target.text)
func toward(start:Control,target:Control)->int:
	var seen:Dictionary={start:true}
	var items:Array[Control]=[start]
	var signs:Array[int]=[-1]
	for id in 120:
		if id>=items.size():break
		for i in 4:
			var candidate:Control=items[id].find_valid_focus_neighbor(i)
			if not candidate or candidate in seen:continue
			var sign_value:int=signs[id] if id else PAD[i]
			if candidate==target:return sign_value
			seen[candidate]=true
			items.append(candidate)
			signs.append(sign_value)
	return -1
func mouse_click_world(at:Vector2,_which:int=MOUSE_BUTTON_LEFT)->void:
	# Shared route asks to aim the rod beyond the end of a pier.
	# Point the character there using the stick and cast with X.
	var heading:Vector2=(at-Vector2(main.hero)).normalized()
	steer(heading)
	step()
	release_all()
	await pulse(JOY_BUTTON_X)

func mouse_click(_at:Vector2,_which:int=MOUSE_BUTTON_LEFT)->void:
	fail("A rota pediu um clique do mouse durante o controle.")
