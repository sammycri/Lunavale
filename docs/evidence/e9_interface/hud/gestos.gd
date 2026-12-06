extends "vistas.gd"
## Gestos no viewport privado. Seleção, mochila e agenda passam pelo
## encaminhamento normal dos eventos da campanha.
var details:Array
var channel: String
var mode: String
var found: Dictionary
var checks:=0
var _env:=0

func run()->void:
	if not await initialize():quit(2);return
	if not ui.field_instruments:
		push_error("Ative a candidata para testar os gestos.")
		quit(1)
		return
	for variant in [[960,540,false,false],[640,360,true,false],[540,320,true,true],[480,280,false,true],[1040,450,true,true]]:
		var dims:=Vector2i(variant[0],variant[1])
		var touch:bool=variant[2]
		var large:bool=variant[3]
		mode="%dpx-%s"%[dims.x,"toque" if touch else "mesa"]
		channel="toque" if touch else "mouse"
		game.new_game()
		app.set_up_new_progress()
		app.hotbar_position=-1
		app.tool=-1
		ui.close()
		app.set_region("farm",Vector2(790,546),false)
		await arrange(dims,touch)
		ui.large_story_text=large
		alert_free()
		drive()
		await settle()
		check(not ui.tools_row.visible,"estojo guardado antes de escolher um atalho")
		var origin:Vector2=app.hero
		for i in 7:
			var v:=InputEventKey.new()
			v.keycode=KEY_1+i
			v.physical_keycode=KEY_1+i
			v.pressed=true
			root.push_input(v,true)
			v=v.duplicate()
			v.pressed=false
			root.push_input(v,true)
			drive()
			check(not ui.toast_label.visible and not ui.tool_caption.visible and app.hotbar_position==i,"atalho vazio %d silencioso"%i)
		var note:Button=ui.field_instruments._note._tab
		var plate:Button=ui.field_instruments._place._agenda
		var pocket:Button=ui.field_instruments._vitals._wallet
		for probe in [[note,"story_journal"],[plate,"social_calendar"],[pocket,"inventory"]]:
			var button:Button=probe[0]
			var page:String=probe[1]
			var at:=button.get_global_rect().get_center()
			await gesture(at,at+Vector2(0,88))
			check(not ui.modal,"arrastar desde "+page+" cancela a pressão")
			await close()
			await gesture(at,at)
			check(ui.screen_id==page and ui.modal,"abrir "+page+" pelo instrumento",str(ui.screen_id))
			await close()
			check(not ui.modal and app.hero==origin and game.day==1,"retornar de "+page)
		if touch:
			for probe in [["inventory","inventory"],["journal","story_journal"],["pause","pause"]]:
				var at:Vector2=app.touch_controls.control_rect(probe[0]).get_center()
				await gesture(at,at)
				check(ui.modal and ui.screen_id==probe[1],"abrir "+probe[1]+" pelo comando de toque",str(ui.screen_id))
				await close()
		else:
			var at:Vector2=ui.pause_button.get_global_rect().get_center()
			await gesture(at,at)
			check(ui.modal and ui.screen_id=="pause","pausa pelo botão entalhado",str(ui.screen_id))
			await close()
		game.set_flag("e2_tool_mask",127)
		game.add("seed",4)
		drive()
		check(ui.tools_row.visible,"estojo se abre com o primeiro item")
		for i in [0,3,1,4,6,2,5]:
			var k:Button=ui.tools_row.get_child(i)
			var at:=k.get_global_rect().get_center()
			await gesture(at,at)
			check(app.hotbar_position==i and ui._hud_selected_tool==i,"seleção de %d"%i,str(app.hotbar_position))
			check(ui.tool_icons[i].texture!=null,"arte no espaço %d"%i)
		check(game.move_inventory_stack(0,3),"trocar enxada com picareta na mochila")
		drive()
		var first:Button=ui.tools_row.get_child(0)
		var tap:=first.get_global_rect().get_center()
		await gesture(tap,tap)
		check(app.tool==3 and str(ui.tool_caption.text)=="Picareta","primeiro atalho após troca contém picareta",str(ui.tool_caption.text))
		var previous:Rect2=ui._actor_on_screen
		var suspect:Rect2=ui.quest_label.get_global_rect()
		ui.keep_actor_visible(suspect,1.0,true)
		check(ui.quest_label.modulate.a<.4,"pessoa passa na frente do bilhete")
		ui.keep_actor_visible(previous,1.0,true)
		check(ui.quest_label.modulate.a>.9,"bilhete recupera visibilidade")
		_env+=1
		print(mode," / ",checks)
	var file:=FileAccess.open(output.path_join("gestos.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":checks,"cases":details,"failures":issues,"sets":_env,"method":"root.push_input","version":Engine.get_version_info().string},"  "))
	file.close()
	await finish()

func drive()->void:
	app._process(1.0/60.0)

func close()->void:
	if not ui.modal:return
	var escape:=InputEventAction.new()
	escape.action="pause"
	escape.pressed=true
	root.push_input(escape,true)
	escape=escape.duplicate()
	escape.pressed=false
	root.push_input(escape,true)
	if ui.modal:
		issues.append(mode+" · fechar página pelo controle de pausa")
		ui.close()
	drive()
	await process_frame

func gesture(start:Vector2,stop:Vector2)->void:
	if channel=="toque":
		finger(start,true)
		if start!=stop:
			var drag:=InputEventScreenDrag.new()
			drag.index=0
			drag.position=stop
			drag.relative=stop-start
			root.push_input(drag,true)
		finger(stop,false)
	else:
		pointer(start,false)
		click(start,true)
		if start!=stop:pointer(stop,true)
		click(stop,false)
	await process_frame
	drive()
	await process_frame

func pointer(at:Vector2,pressed:bool)->void:
	var e:=InputEventMouseMotion.new()
	e.position=at
	e.global_position=at
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(e,true)

func click(at:Vector2,pressed:bool)->void:
	var e:=InputEventMouseButton.new()
	e.position=at
	e.global_position=at
	e.pressed=pressed
	e.button_index=MOUSE_BUTTON_LEFT
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(e,true)

func finger(at:Vector2,pressed:bool)->void:
	var e:=InputEventScreenTouch.new()
	e.index=0
	e.position=at
	e.pressed=pressed
	root.push_input(e,true)

func check(success:bool,topic:String,obs:String="")->void:
	checks+=1
	details.append({"tela":mode,"gesto":topic,"passou":success,"observado":obs})
	if not success:
		var descr:=mode+" · "+topic+" · "+obs
		issues.append(descr)
