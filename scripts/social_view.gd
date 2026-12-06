class_name ValeSocialView
extends RefCounted
## Presentation consumes snapshots. Only the controller may mutate friendship/items.
const W = preload("res://scripts/ui_components.gd")
var host: CanvasLayer
var snapshot: Dictionary
var actions: Dictionary
var detail: VBoxContainer
var buttons: Array[Button] = []
var selected: String = ""

func _columns(ui: CanvasLayer, title: String, subtitle: String, id: String, callbacks: Dictionary) -> VBoxContainer:
	host=ui
	actions=callbacks
	ui._open_shell(title,subtitle,Vector2(890,500))
	ui.screen_id=id
	ui.screen_back=callbacks.get("close",Callable(ui,"close"))
	var columns:=W.horizontal(ui.screen_content,14)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var left:=W.vertical(columns,8)
	left.custom_minimum_size.x=270
	var right:=W.card(columns,Color("192e2b"),12)
	right.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reading:=W.scroll(right)
	detail=W.vertical(reading,10)
	return left

func show_directory(ui: CanvasLayer, data: Dictionary, callbacks: Dictionary) -> void:
	snapshot=data
	var left:=_columns(ui,"Pessoas do vale","Amizades, gostos e lembranças de quem vive aqui.","social_directory",callbacks)
	left.add_child(W.action(data.get("calendar_title", "Calendário de aniversários"),callbacks.calendar))
	var scroll:=W.scroll(left)
	var list:=W.vertical(scroll,6)
	for entry: Dictionary in data.people:
		var id: String=entry.id
		var button:=W.action(entry.name,func(): select_person(id),Vector2(252,48))
		button.name="Person_"+id
		button.icon=entry.portrait
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",32)
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode=true
		button.tooltip_text=entry.role
		list.add_child(button)
		buttons.append(button)
	if not data.people.is_empty():
		select_person(str(data.get("selected_id",data.people[0].id)))

func select_person(id: String) -> void:
	selected=id
	W.clear(detail)
	for button: Button in buttons:
		button.button_pressed=button.name=="Person_"+id
		if button.button_pressed: _focus_after_layout(button)
	var person: Dictionary={}
	for entry: Dictionary in snapshot.people:
		if entry.id==id: person=entry; break
	if person.is_empty(): return
	var title:=W.horizontal(detail,12)
	title.add_child(W.icon(person.portrait,64))
	var names:=W.vertical(title,3)
	names.add_child(W.label(person.name,23,W.GOLD))
	names.add_child(W.label(person.role,14,W.MUTED,true))
	detail.add_child(W.label("Amizade · %d / 100"%int(person.friendship),14,W.GREEN))
	var meter:=ProgressBar.new()
	meter.value=person.friendship
	meter.show_percentage=false
	meter.custom_minimum_size.y=9
	detail.add_child(meter)
	detail.add_child(W.label(person.location+" · "+person.activity,14,W.INK,true))
	detail.add_child(W.label("Aniversário · "+person.birthday,14,W.GOLD,true))
	detail.add_child(W.label(person.today,13,W.MUTED,true))
	for group: String in ["loved","liked","disliked"]:
		var row:=W.horizontal(detail,6)
		var label:=W.label({"loved":"Adora","liked":"Gosta","disliked":"Evita"}[group],13,W.MUTED)
		label.custom_minimum_size.x=44
		row.add_child(label)
		var item_names: Array[String]=[]
		for item: String in person[group]:
			var meta: Dictionary=host.item_metadata(item)
			row.add_child(W.icon(meta.get("icon"),24))
			item_names.append(str(meta.get("name",item)))
		row.add_child(W.label(", ".join(item_names),12,W.INK,true))
	detail.add_child(W.label("LEMBRANÇAS",12,W.GOLD))
	for memory: Dictionary in person.memories:
		var event_id: String=memory.id
		if memory.seen:
			var replay:=W.action("Relembrar · "+str(memory.title),func(): actions.replay.call(id,event_id))
			replay.name="Replay_"+event_id
			detail.add_child(replay)
		else:
			detail.add_child(W.label("Uma conversa espera por você. Encontre este morador." if memory.available else "Uma nova lembrança aos %d de amizade."%int(memory.friendship),13,W.MUTED,true))

func show_gifts(ui: CanvasLayer, data: Dictionary, callbacks: Dictionary) -> void:
	snapshot=data
	var left:=_columns(ui,"Um presente para "+str(data.name),"Um presente por morador a cada dia · escolha antes de entregar.","social_gift",callbacks)
	left.add_child(W.label("NA SUA MOCHILA",12,W.GOLD))
	var scroll:=W.scroll(left)
	var list:=W.vertical(scroll,6)
	for entry: Dictionary in data.items:
		var id: String=entry.id
		var meta: Dictionary=host.item_metadata(id)
		var button:=W.action("%s × %d"%[meta.get("name",id),int(entry.count)],func(): select_gift(id),Vector2(252,44))
		button.name="Gift_"+id
		button.clip_text=true
		button.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		button.icon=meta.get("icon")
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",28)
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode=true
		list.add_child(button)
		buttons.append(button)
	if data.items.is_empty():
		detail.add_child(W.label("Sua mochila não tem presentes disponíveis. Itens da história ficam guardados com você.",17,W.MUTED,true))
	else:
		select_gift(str(data.get("selected_id",data.items[0].id)))

func select_gift(id: String) -> void:
	selected=id
	W.clear(detail)
	for button: Button in buttons:
		button.button_pressed=button.name=="Gift_"+id
		if button.button_pressed: _focus_after_layout(button)
	var item: Dictionary={}
	for entry: Dictionary in snapshot.items:
		if entry.id==id: item=entry; break
	if item.is_empty(): return
	var meta: Dictionary=host.item_metadata(id)
	var top:=W.horizontal(detail)
	top.add_child(W.icon(meta.get("icon"),64))
	top.add_child(W.label(str(meta.get("name",id)),22,W.GOLD,true))
	detail.add_child(W.label(str(meta.get("description","")),14,W.MUTED,true))
	var status: Dictionary=item.status
	if bool(status.birthday): detail.add_child(W.label("Hoje é aniversário! O carinho vale em dobro.",16,W.GOLD,true))
	detail.add_child(W.label({"love":"Um dos seus favoritos","like":"Um presente de que gosta","neutral":"Um gesto de gentileza","dislike":"Prefere outros presentes"}.get(str(status.grade),""),17,W.INK,true))
	detail.add_child(W.label("Amizade +%d · será entregue 1 unidade"%int(status.points),14,W.GREEN,true))
	if not status.allowed: detail.add_child(W.label(str(status.reason),14,W.GOLD,true))
	var deliver:=W.action("Entregar "+str(meta.get("name",id)),func(): actions.give.call(id))
	deliver.name="ConfirmGift"
	deliver.disabled=not bool(status.allowed)
	detail.add_child(deliver)

func show_calendar(ui: CanvasLayer, data: Dictionary, callbacks: Dictionary) -> void:
	host=ui
	snapshot=data
	actions=callbacks
	var festivals: Array = data.get("festivals", [])
	var subtitle := "Aniversários se repetem a cada ano. Visite o morador para celebrar."
	if not festivals.is_empty():
		subtitle = "Veja a data, o horário e o local dos festivais e aniversários do vale."
	ui._open_shell("Calendário do vale",subtitle,Vector2(890,500))
	ui.screen_id="social_calendar"
	ui._refresh_toast_visibility()
	ui.screen_back=callbacks.close
	var heading:=W.horizontal(ui.screen_content,12)
	heading.add_child(W.action("‹ Estação",func(): callbacks.season.call(posmod(int(data.season)-1,4))))
	var title:=W.label(str(data.season_name),22,W.GOLD)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(W.action("Estação ›",func(): callbacks.season.call(posmod(int(data.season)+1,4))))
	var grid:=GridContainer.new()
	grid.columns=7
	grid.add_theme_constant_override("h_separation",7)
	grid.add_theme_constant_override("v_separation",7)
	ui.screen_content.add_child(grid)
	for day: int in range(1,15):
		var names: Array[String]=[]
		for person: Dictionary in data.people:
			if int(person.day)==day: names.append(person.name)
		var label: String="%02d"%day+(" · hoje" if day==int(data.today) else "")
		for festival: Dictionary in festivals:
			if festival.day == day:
				label += "\nFestival"
				break
		if not names.is_empty(): label+="\n"+"\n".join(names)
		var button:=W.action(label,func(): select_calendar_day(day),Vector2(112,64))
		button.name="CalendarDay_%d"%day
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",12)
		button.toggle_mode=true
		if day==int(data.today): button.add_theme_color_override("font_color",W.GOLD)
		buttons.append(button)
		grid.add_child(button)
	var reading:=W.scroll(ui.screen_content)
	detail=W.vertical(reading,5)
	select_calendar_day(maxi(1,int(data.today)))
	_focus_after_layout(buttons[maxi(0,int(data.today)-1)])

func _focus_after_layout(button: Control) -> void:
	# Focusing before containers settle can scroll the first row out of view.
	await host.get_tree().process_frame
	await host.get_tree().process_frame
	if not is_instance_valid(button) or not is_instance_valid(host.panel) or not host.panel.is_ancestor_of(button): return
	button.grab_focus()
	var parent: Node=button.get_parent()
	while parent!=host.panel:
		if parent is ScrollContainer:
			parent.ensure_control_visible(button)
			break
		parent=parent.get_parent()

func select_calendar_day(day: int) -> void:
	W.clear(detail)
	for button: Button in buttons: button.button_pressed=button.name=="CalendarDay_%d"%day
	var any:=false
	for festival: Dictionary in snapshot.get("festivals", []):
		if festival.day != day:
			continue
		any = true
		detail.add_child(W.label(festival.name, 18, W.GOLD, true))
		detail.add_child(W.label("%s · %s" % [festival.location, festival.hours], 14, W.INK, true))
		detail.add_child(W.label("Programa · " + str(festival.activity), 14, W.MUTED, true))
		if not festival.status.is_empty():
			detail.add_child(W.label(festival.status, 14, W.GREEN, true))
	for person: Dictionary in snapshot.people:
		if int(person.day)!=day: continue
		any=true
		var id: String=person.id
		detail.add_child(W.action("%s · %s"%[person.name,person.location],func(): actions.person.call(id)))
	if not any: detail.add_child(W.label("Dia %d · Um bom dia para visitar os amigos e cuidar da fazenda."%day,14,W.MUTED,true))
