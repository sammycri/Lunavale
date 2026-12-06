extends "res://scripts/social_view.gd"
## Slides in a field album. Choosing a resident or a present only changes this
## view. A transaction lives behind the distinct hand-in button.
const I=preload("res://scripts/interface/escrita/ink.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const Almanac=preload("res://scripts/interface/escrita/almanac.gd")
const A=I.A
var _reader:ScrollContainer
var _list:VBoxContainer
var _confirm:Button
var _photo:PanelContainer
var _leaf:PanelContainer

func _split(ui:CanvasLayer,title:String,identifier:String,callbacks:Dictionary)->VBoxContainer:
	host=ui
	actions=callbacks
	host._open_shell(title,"",Vector2(750,486 if identifier=="social_directory" else 360),true,"people")
	host.screen_id=identifier
	I.notices(host)
	host.screen_back=callbacks.get("close",Callable(host,"close"))
	var columns:=W.horizontal(host.screen_content,9)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var list:=W.vertical(columns,6)
	_leaf=I.surface(columns)
	_leaf.size_flags_stretch_ratio=2.18
	var setup:=W.vertical(_leaf,7)
	_reader=W.scroll(setup)
	_reader.name="AlbumReading"
	_reader.accessibility_name="Ler ficha"
	detail=W.vertical(_reader,7)
	host.panel.resized.connect(_fit)
	_fit()
	return list

func _fit()->void:
	if not is_instance_valid(_leaf) or not is_instance_valid(host.panel):return
	var small:bool=host.panel.size.x<590
	_leaf.add_theme_stylebox_override("panel",A.frame(&"paper",9 if small else 13))
	if is_instance_valid(_photo):_photo.get_node("Background").custom_minimum_size=Vector2.ONE*(50 if small else 68)
	if is_instance_valid(_list):
		for b:Button in _list.get_children():b.custom_minimum_size.y=36 if small else 41

func _columns_button(label_:String,identity:String,texture:Texture2D,hint:String,select:Callable)->void:
	var button:=W.action(label_,select,Vector2(0,41))
	button.name=identity
	button.icon=texture
	button.expand_icon=true
	button.add_theme_constant_override("icon_max_width",29)
	button.add_theme_constant_override("h_separation",6)
	button.add_theme_font_size_override("font_size",15)
	button.toggle_mode=true
	button.alignment=HORIZONTAL_ALIGNMENT_LEFT
	button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	button.clip_text=true
	button.tooltip_text=hint
	_list.add_child(button)
	button.focus_neighbor_right=button.get_path_to(_reader)
	buttons.append(button)

func show_directory(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	snapshot=data
	var left:=_split(ui,"Pessoas do vale","social_directory",callbacks)
	var agenda:=W.action(data.get("calendar_title","Calendário de aniversários"),callbacks.calendar)
	I.stamp(agenda,&"calendar",22)
	agenda.alignment=HORIZONTAL_ALIGNMENT_CENTER
	ui.header_actions.add_child(agenda)
	agenda.custom_minimum_size.x=167
	var scroll:=W.scroll(left)
	scroll.accessibility_name="Índice de moradores"
	_list=W.vertical(scroll,4)
	for p:Dictionary in data.people:
		_columns_button(p.name,"Person_"+str(p.id),p.portrait,str(p.role),select_person.bind(str(p.id)))
	if not data.people.is_empty():
		select_person(str(data.get("selected_id",data.people[0].id)))
	_fit()

func _activate(tag:String,id:String)->void:
	selected=id
	W.clear(detail)
	_reader.scroll_vertical=0
	for b:Button in buttons:
		var active:=b.name==tag+id
		b.set_pressed_no_signal(active)
		if active:
			_reader.focus_neighbor_left=_reader.get_path_to(b)
			_focus_after_layout(b)

func select_person(id:String)->void:
	_activate("Person_",id)
	var person:Dictionary={}
	for p:Dictionary in snapshot.people:
		if p.id==id:person=p;break
	if person.is_empty():return
	var top:=W.horizontal(detail,10)
	_photo=Photo.frame(top,id,person.portrait,[],"ResidentPortrait",68)
	var names:=W.vertical(top,3)
	names.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	I.title(names,person.name,host._story_font(24))
	I.body(names,person.role,host._story_font(14),I.FADED)
	var line:=W.horizontal(names,6)
	I.icon(line,I.token(&"heart"),17)
	I.code(line,"Amizade · %d / 100"%int(person.friendship),host._story_font(14))
	var friendship:=ProgressBar.new()
	friendship.value=float(person.friendship)
	friendship.show_percentage=false
	friendship.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	friendship.custom_minimum_size.y=7
	friendship.accessibility_name="Amizade"
	friendship.add_theme_stylebox_override("background",A.flat(Color("dfc49e"),Color("a48763")))
	friendship.add_theme_stylebox_override("fill",A.flat(Color("ba6a42"),I.RED))
	names.add_child(friendship)
	I.rule(detail)
	var notes:=W.vertical(detail,2)
	I.code(notes,"NESTE MOMENTO",host._story_font(12))
	I.body(notes,person.location+" · "+person.activity,host._story_font(15))
	I.body(notes,person.today,host._story_font(14),I.FADED)
	var birthday:=W.horizontal(notes,6)
	I.icon(birthday,I.token(&"cake"),18)
	I.code(birthday,"Aniversário · "+str(person.birthday),host._story_font(14),I.MOSS)
	I.rule(detail)
	var tastes:=W.vertical(detail,2)
	for group:String in ["loved","liked","disliked"]:
		var row:=W.horizontal(tastes,4)
		var tag:=I.code(row,{"loved":"Adora","liked":"Gosta","disliked":"Evita"}[group],host._story_font(13))
		tag.custom_minimum_size.x=44
		tag.size_flags_horizontal=Control.SIZE_FILL
		var items:=PackedStringArray()
		for item:String in person[group]:
			var meta:Dictionary=host.item_metadata(item)
			I.icon(row,meta.get("icon"),20)
			items.append(str(meta.get("name",item)))
		I.body(row,", ".join(items),host._story_font(14))
	if person.memories:
		I.rule(detail)
		I.code(detail,"LEMBRANÇAS",host._story_font(12))
	for memory:Dictionary in person.memories:
		if memory.seen:
			var replay:=W.action("Relembrar · "+str(memory.title),actions.replay.bind(id,str(memory.id)))
			replay.name="Replay_"+str(memory.id)
			I.stamp(replay,&"journal")
			detail.add_child(replay)
			W.keep_focus_visible(_reader,replay)
		else:
			I.body(detail,"Uma conversa espera por você. Encontre este morador." if memory.available else "Uma nova lembrança aos %d de amizade."%int(memory.friendship),host._story_font(14),I.FADED)
	_fit()

func show_gifts(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	snapshot=data
	var title:="Um presente para "+str(data.name)
	if data.items.is_empty():
		preload("res://scripts/interface/escrita/archive.gd").empty(ui,title,"NA SUA MOCHILA","Sua mochila não tem presentes disponíveis.","Itens da história ficam guardados com você.",I.token(&"gift"),"Voltar",callbacks.close)
		ui.screen_id="social_gift"
		return
	var left:=_split(ui,title,"social_gift",callbacks)
	host.set_header_emblem(I.token(&"gift"))
	var scroll:=W.scroll(left)
	scroll.accessibility_name="Presentes na mochila"
	_list=W.vertical(scroll,4)
	for item:Dictionary in data.items:
		var id:String=item.id
		var meta:Dictionary=host.item_metadata(id)
		var text:="%s × %d"%[meta.get("name",id),int(item.count)]
		_columns_button(text,"Gift_"+id,meta.get("icon"),text,select_gift.bind(id))
	_confirm=W.action("",_send)
	_confirm.name="ConfirmGift"
	_confirm.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	A.action_key(_confirm,&"keyAmber")
	_reader.get_parent().add_child(_confirm)
	select_gift(str(data.get("selected_id",data.items[0].id)))
	_fit()

func select_gift(id:String)->void:
	_activate("Gift_",id)
	var item:Dictionary={}
	for entry:Dictionary in snapshot.items:
		if entry.id==id:item=entry;break
	if item.is_empty():return
	var meta:Dictionary=host.item_metadata(id)
	var top:=W.horizontal(detail,11)
	I.icon(top,meta.get("icon"),55)
	var caption:=W.vertical(top,2)
	caption.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	I.code(caption,"DA SUA MOCHILA",host._story_font(12))
	I.title(caption,str(meta.get("name",id)),host._story_font(22))
	I.body(detail,str(meta.get("description","")),host._story_font(15),I.FADED)
	I.rule(detail)
	var status:Dictionary=item.status
	if bool(status.birthday):
		I.code(detail,"Hoje é aniversário! O carinho vale em dobro.",host._story_font(15))
	I.title(detail,{"love":"Um dos seus favoritos","like":"Um presente de que gosta","neutral":"Um gesto de gentileza","dislike":"Prefere outros presentes"}.get(str(status.grade),""),host._story_font(20))
	I.body(detail,"Amizade +%d · será entregue 1 unidade"%int(status.points),host._story_font(15),I.MOSS)
	if not status.allowed:I.code(detail,str(status.reason),host._story_font(15))
	else:I.body(detail,"Um presente por morador a cada dia.",host._story_font(14),I.FADED)
	_confirm.disabled=not bool(status.allowed)
	_confirm.text="Entregar "+str(meta.get("name",id))

func _send()->void:
	if is_instance_valid(_confirm) and not _confirm.disabled:actions.give.call(selected)

func show_calendar(ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	Almanac.present(self,ui,data,callbacks)

func select_calendar_day(day:int)->void:
	Almanac.pick(self,day)
