extends RefCounted
## Four illustrated leaves with a fourteen-day grid. The active date and the
## real current date are independent. One printed mark per kind of appointment.
const I=preload("res://scripts/interface/escrita/ink.gd")
const A=I.A
const W=I.W
const Post=I.Press
const Photo=preload("res://scripts/interface/escrita/photograph.gd")

static func present(view:RefCounted,ui:CanvasLayer,data:Dictionary,callbacks:Dictionary)->void:
	view.host=ui
	view.snapshot=data
	view.actions=callbacks
	ui._open_shell("Calendário do vale","",Vector2(736,432),true,"calendar")
	ui.screen_id="social_calendar"
	ui.screen_back=callbacks.close
	ui._refresh_toast_visibility()
	var margin:Control=ui.screen_content
	var heading:=W.horizontal(margin,6)
	var left:=W.action("‹ Estação",func(): callbacks.season.call(posmod(int(data.season)-1,4)),Vector2(81,32))
	left.accessibility_name="Estação anterior"
	heading.add_child(left)
	var picture:=Control.new()
	picture.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	picture.clip_contents=true
	heading.add_child(picture)
	Post.mount(picture,Post.choose({"region":"town","season":data.season}))
	var season:=A.title(W.label(data.season_name,22,A.INK))
	season.name="Season"
	picture.add_child(season)
	season.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	season.offset_left=11
	season.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	var right:=W.action("Estação ›",func(): callbacks.season.call(posmod(int(data.season)+1,4)),Vector2(81,32))
	right.accessibility_name="Próxima estação"
	heading.add_child(right)
	var grid:=GridContainer.new()
	grid.name="Days"
	grid.columns=7
	grid.add_theme_constant_override("h_separation",4)
	grid.add_theme_constant_override("v_separation",4)
	for day:int in range(1,15):
		var descriptions:=PackedStringArray(["Dia %d de %s"%[day,data.season_name]])
		if data.today==day:descriptions.append("Hoje")
		var birthday:=false
		for p:Dictionary in data.people:
			if p.day!=day:continue
			birthday=true
			descriptions.append("Aniversário de "+str(p.name))
		var festival:=false
		for e:Dictionary in data.get("festivals",[]):
			if e.day!=day:continue
			festival=true
			descriptions.append(e.name)
		var button:=W.action("%02d"%day,view.select_calendar_day.bind(day))
		button.toggle_mode=true
		button.name="CalendarDay_%d"%day
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_font_override("font",A.heading_font())
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.tooltip_text="\n".join(descriptions)
		button.accessibility_name=", ".join(descriptions)
		A.action_key(button,&"keyPaper",5)
		grid.add_child(button)
		var marks:=W.horizontal(button,0)
		marks.name="Marks"
		marks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		marks.offset_right=-5
		marks.mouse_filter=Control.MOUSE_FILTER_IGNORE
		marks.alignment=BoxContainer.ALIGNMENT_END
		if festival:I.icon(marks,I.token(&"festival"),21).name="Festival"
		if birthday:I.icon(marks,I.token(&"cake"),21).name="Birthday"
		if data.today==day:
			var pin:=W.icon(I.token(&"bookmark"),16)
			pin.name="Today"
			button.add_child(pin)
			pin.position=Vector2(20,-5)
		view.buttons.append(button)
	margin.add_child(grid)
	var leaf:=I.surface(margin)
	leaf.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var reader:=W.scroll(leaf)
	reader.name="EventReading"
	reader.accessibility_name="Programação do dia"
	view.detail=W.vertical(reader,5)
	var legend:=W.horizontal(ui.header_actions,4)
	legend.size_flags_horizontal=Control.SIZE_SHRINK_END
	for item:Array in [[&"cake","Aniversário"],[&"festival","Festa"],[&"bookmark","Hoje"]]:
		I.icon(legend,I.token(item[0]),18)
		legend.add_child(W.label(item[1],12,A.INK))
	var today:=clampi(int(data.get("selected_day",0)) if int(data.get("selected_day",0))>0 else int(data.today),1,14)
	view.select_calendar_day(today)
	view._focus_after_layout(view.buttons[today-1])
	var tight:=W.horizontal(ui.header_actions,3)
	tight.name="TurnPages"
	tight.size_flags_horizontal=Control.SIZE_SHRINK_END
	for arrow:Array in [["‹","Estação anterior",-1],["›","Próxima estação",1]]:
		var button:=W.action(arrow[0],callbacks.season.bind(posmod(int(data.season)+int(arrow[2]),4)),Vector2(36,35))
		button.accessibility_name=arrow[1]
		button.tooltip_text=arrow[1]
		button.add_theme_font_size_override("font_size",22)
		tight.add_child(button)
	var fit:=_fit.bind(ui.panel,picture,legend,margin,grid,leaf)
	ui.panel.resized.connect(fit)
	fit.call()

static func _fit(panel:Control,picture:Control,legend:Control,margin:Control,grid:GridContainer,leaf:PanelContainer)->void:
	var brief:=panel.size.y<370
	var tiny:=panel.size.y<290
	var single:=panel.size.y<318
	legend.visible=panel.size.x>=575 and not single
	picture.get_parent().visible=not single
	panel.find_child("TurnPages",true,false).visible=single
	panel.find_child("PageTitle",true,false).text="Calendário · "+str(picture.find_child("Season",true,false).text) if single else "Calendário do vale"
	panel.find_child("PageFooter",true,false).visible=not tiny
	margin.add_theme_constant_override("separation",4 if brief else 7)
	picture.custom_minimum_size.y=31 if tiny else 36 if brief else 55
	leaf.add_theme_stylebox_override("panel",A.frame(&"paper",7 if brief else 12))
	for b:Button in grid.get_children():
		b.custom_minimum_size.y=30 if tiny else 36 if brief else 48
		b.add_theme_font_size_override("font_size",16 if panel.size.x<510 else 21)
		var count:=b.get_node("Marks").get_child_count()
		var sz:=15 if count==2 and panel.size.x<560 else 20 if brief else 26
		for mark:Control in b.get_node("Marks").get_children():mark.custom_minimum_size=Vector2.ONE*sz

static func pick(view:RefCounted,day:int)->void:
	if not is_instance_valid(view.detail):return
	view.selected=str(day)
	var detail:VBoxContainer=view.detail
	W.clear(detail)
	var reader:=detail.get_parent() as ScrollContainer
	reader.scroll_vertical=0
	for b:Button in view.buttons:b.set_pressed_no_signal(b.name=="CalendarDay_%d"%day)
	var data:Dictionary=view.snapshot
	var ui:CanvasLayer=view.host
	var caption:="DIA %d DE %s"%( [day,str(data.season_name).to_upper()] )
	if data.today==day:caption="HOJE · "+caption
	I.code(detail,caption,ui._story_font(12))
	var any:=false
	for festival:Dictionary in data.get("festivals",[]):
		if festival.day!=day:continue
		any=true
		var row:=W.horizontal(detail,7)
		I.icon(row,I.token(&"festival"),32).size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		var words:=W.vertical(row,1)
		I.title(words,festival.name,ui._story_font(20))
		I.code(words,"%s · %s"%[festival.location,festival.hours],ui._story_font(15),I.MOSS)
		I.body(words,"Programa · "+str(festival.activity),ui._story_font(14))
		if not festival.status.is_empty():I.code(words,festival.status,ui._story_font(14))
	for person:Dictionary in data.people:
		if person.day!=day:continue
		any=true
		var row:=W.horizontal(detail,7)
		var portrait:=Photo.bust(person.id)
		var size_:=33 if ui.panel.size.y<370 else 54
		var frames:Array[Dictionary]
		Photo.frame(row,person.id,portrait,frames,"BirthdayPortrait",size_).size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		var words:=W.vertical(row,1)
		I.title(words,"Aniversário de "+str(person.name),ui._story_font(18))
		if person.get("loved","")!="":I.body(words,"Um dos presentes favoritos · "+str(person.loved),ui._story_font(14),I.FADED)
		var id:String=person.id
		var action:=W.action("%s · %s"%[person.name,person.location],view.actions.person.bind(id),Vector2(0,31))
		action.tooltip_text="Abrir a página de "+str(person.name)
		action.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		action.accessibility_name=action.tooltip_text
		words.add_child(action)
		W.keep_focus_visible(reader,action)
	if not any:
		I.title(detail,"Um dia sem compromisso",ui._story_font(19))
		I.body(detail,"Um bom dia para visitar os amigos e cuidar da fazenda.",ui._story_font(15),I.FADED)
