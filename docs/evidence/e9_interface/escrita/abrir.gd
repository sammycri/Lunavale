extends SceneTree
## Inspect every revealed chapter, resident, standard request and date in
## the release scene. Fixed states here complement the real input journeys.
const Content=preload("res://scripts/content.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Notes=preload("res://scripts/story_margins.gd")
const I=preload("res://scripts/interface/escrita/ink.gd")
const Record=preload("res://scripts/story_orders.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const POST=preload("res://scripts/e3_lunavale_post.gd")
const FLAGS=[POST.ACCEPTED,POST.POSTED,POST.ACKNOWLEDGED]
const PRESETS=[
	["normal",Vector2i(960,540),Vector4.ZERO,false],
	["compacta",Vector2i(640,360),Vector4.ZERO,false],
	["segura",Vector2i(640,360),Vector4(36,16,31,14),true],
	["estreita",Vector2i(480,280),Vector4.ZERO,true],
	["recorte",Vector2i(480,280),Vector4(14,8,15,8),false],
	["ampliada",Vector2i(1280,720),Vector4(24,11,27,12),true],
	["panorama",Vector2i(1376,412),Vector4(30,8,26,9),false],
]
var trial:bool="--study" in OS.get_cmdline_user_args()
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var tag:=""
var screenshot:=false
var context:=""
var app:Node
var game:Node
var ui:CanvasLayer
var issues:PackedStringArray
var records:Dictionary
var checks:=0
var snapshots:=0
var frames:=0
var route:String
var defects:Dictionary
var modal_usec:Dictionary
var began:=0

func _initialize()->void:
	check_all.call_deferred()

func check_all()->void:
	var path:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if path.is_empty() or output.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(path+"/"):
		push_error("O ensaio requer progresso separado.")
		quit(2)
		return
	app=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new() if trial else load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://pagina"
	root.add_child(app)
	app.set_process(false)
	game=root.get_node("Game")
	ui=app.ui
	if not ui.crafted_ui:
		push_error("A versão selecionada não usa a interface em revisão.")
		quit(2);return
	for preset:Array in PRESETS:
		tag=preset[0]
		if "--pilot" in OS.get_cmdline_user_args() and tag not in ["normal","segura","estreita"]:continue
		screenshot=tag in ["normal","compacta","segura","estreita","ampliada"] and DisplayServer.get_name()!="headless"
		await setup(preset)
		if "--letters" in OS.get_cmdline_user_args():
			await private_mail()
			continue
		var start:=Time.get_ticks_msec()
		await book()
		await archival()
		await letters()
		await notices()
		await people()
		await calendar()
		await gifts()
		await private_mail()
		records[tag]={"panel_total":snapshots,"checks_total":checks,"elapsed_ms":Time.get_ticks_msec()-start,"bounds":str(ui.safe_ui_rect()),"text_scale":preset[3]}
		print(tag, " · ", checks, " exames · ", issues.size()," problemas")
	var released:=await Shutdown.shutdown(self,app)
	confirm(released.released,"Recursos liberados")
	var data:={"issues":issues,"counts":defects,"checks":checks,"pages":snapshots,"frames":frames,"presets":records,"open_usec":modal_usec}
	var file:=FileAccess.open(output.path_join("leitura.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	for issue:String in issues:printerr(issue)
	print("PASS " if issues.is_empty() else "FAIL ",checks," exames; ",snapshots," páginas; ",issues.size()," problemas")
	quit(0 if not issues else 1)

func setup(preset:Array)->void:
	game.new_game()
	app.set_up_new_progress()
	game.world_seed=209090
	game.day=1
	game.minutes=610
	app.started=true
	ui.close()
	ui.toast_timer=0.0
	ui.hud.show()
	app.set_region("town",Vector2(820,615),false)
	root.content_scale_size=preset[1]
	root.size=preset[1]
	ui.large_story_text=preset[3]
	await wait(4)
	app._process(0.01)
	app.update_camera(0.0,true)
	app.queue_redraw()
	ui.set_safe_insets(preset[2])
	confirm(Notes.LINES.size()==Content.QUESTS.size(),"Notas para todos os capítulos")
	confirm(I.PRINT_COUNT==Content.QUESTS.size(),"Gravuras para todos os capítulos")
	confirm(Photo.CROPS.size()==Content.NPCS.size()+1,"Retratos dos moradores e do protagonista")

func wait(n:=5)->void:
	for f:int in n:
		await process_frame
		frames+=1

func start(name_:String)->void:
	route=name_
	began=Time.get_ticks_usec()

func inspect(key:String,photo:=false)->void:
	if not modal_usec.has(route):modal_usec[route]=[]
	modal_usec[route].append(Time.get_ticks_usec()-began)
	context=key
	snapshots+=1
	await wait()
	var panel:Control=ui.panel
	var rect:=panel.get_global_rect()
	confirm(ui.safe_ui_rect().grow(1).encloses(rect),"A janela cabe na área segura")
	var focus:=root.gui_get_focus_owner()
	confirm(focus!=null,"Há foco ao abrir")
	if focus:
		var clipped:=focus.get_global_rect()
		var node:=focus.get_parent() as Control
		while node!=null and node!=panel:
			if node.clip_contents:clipped=clipped.intersection(node.get_global_rect())
			node=node.get_parent() as Control
		confirm(clipped.has_area() and rect.intersects(clipped),"Foco visível")
	for item:Control in panel.find_children("*","Control",true,false):
		if not item.is_visible_in_tree() or item is ScrollBar:continue
		if item is ScrollContainer:
			var reader:=item as ScrollContainer
			confirm(not reader.get_h_scroll_bar().is_visible_in_tree(),"Leitura vertical")
			confirm(reader.size.y>=21,"Área de leitura com uma linha")
			for child:Control in reader.get_children():
				if child is ScrollBar:continue
				confirm(child.size.x<=reader.size.x+1,"O texto cabe na largura do caderno")
		if not (item is Button or item is Label):continue
		var bounds:=item.get_global_rect()
		var inside:=false
		var up:=item.get_parent() as Control
		while up!=null and up!=panel:
			if up is ScrollContainer:inside=true;break
			up=up.get_parent() as Control
		if not inside:confirm(rect.grow(1).encloses(bounds),"Ação ou título fora da janela")
	if screenshot and photo:
		var image:=root.get_texture().get_image()
		confirm(image.save_png(output.path_join(tag+"-"+key+".png"))==OK,"Imagem guardada")

func confirm(value:bool,reason:String)->void:
	checks+=1
	if value:return
	var marker:="%s_%s_%s"%[tag,route,reason]
	defects[marker]=int(defects.get(marker,0))+1
	if defects[marker]>2:return
	issues.append("%s · %s · %s"%[tag,context,reason])

func body()->String:
	var text:=PackedStringArray()
	for t:Label in ui.panel.find_children("*","Label",true,false):text.append(t.text)
	for b:Button in ui.panel.find_children("*","Button",true,false):text.append(b.text)
	return " ".join(text)

func book()->void:
	for number:int in range(Content.QUESTS.size()+1):
		game.quest_index=number
		start("diary")
		app.show_journal()
		await inspect("capitulo-%02d"%(number+1),number in [0,1,8,17,18])
		var drawing:=ui.panel.find_child("ChapterPrint",true,false) as TextureRect
		confirm(drawing and drawing.texture==I.chapter(number),"A gravura pertence ao capítulo")
		var text:=body()
		confirm(text.contains(game.current_quest().title),"Título do capítulo")
		for next:int in range(number+1,Content.QUESTS.size()):
			confirm(not text.contains(Notes.note(next)),"Memória ainda por escrever")
		var reader:=ui.panel.find_child("CurrentPage",true,false) as Control
		var goal:=ui.panel.find_child("ChapterObjective",true,false) as Label
		var visible:=reader.get_global_rect().intersection(goal.get_global_rect())
		confirm(visible.size.y>=min(15.0,goal.size.y),"Primeira linha do objetivo na abertura")
	game.quest_index=0

func archival()->void:
	for count_:int in [0,2,18]:
		game.quest_index=count_
		if count_==18:game.set_flag("home")
		game.reward_receipts.clear()
		for number:int in count_:game.reward_receipts["quest:%d"%number]=true
		start("history")
		app._show_story_history(app.show_journal)
		await inspect("historico-%d"%count_,true)
		var text:=body()
		var limit:=ceili(float(count_)/3)
		for turn:int in range(1,limit):
			var older:=ui.panel.find_child("HistoryOlder",true,false) as Button
			confirm(older and not older.disabled,"Folha seguinte")
			if not older:break
			start("history_more")
			older.pressed.emit()
			await inspect("folha-%d"%turn,turn==1)
			text+=body()
		for turn:int in range(1,limit):
			var newer:=ui.panel.find_child("HistoryNewer",true,false) as Button
			confirm(newer and not newer.disabled,"Folha anterior")
			if not newer:break
			start("history_less")
			newer.pressed.emit()
			await inspect("volta-%d"%turn)
		for n:int in Notes.LINES.size():confirm(text.contains(Notes.note(n))==(n<count_),"Só capítulos concluídos entram no arquivo")
		confirm(text.count("+40 ouros")==count_,"Recibos conferem")
	game.quest_index=6
	game.pending_rewards["quest:5"]={"money":40}
	start("receipt")
	app.show_milestone(Content.QUESTS[5].title,Content.QUESTS[5].dialogue)
	await inspect("reserva",true)
	confirm(body().contains("40 ouros guardados para resgate"),"Recibo não promete moedas reservadas na bolsa")
	game.quest_index=0
	game.flags.erase("home")
	game.reward_receipts.clear()
	game.pending_rewards.clear()

func letters()->void:
	for i:int in 4:
		if i>0:game.set_flag(FLAGS[i-1])
		start("post")
		app._show_post_ledger()
		await inspect("livro-%d"%i,i in [0,3])
		start("post")
		app._show_lake_postbox()
		await inspect("caixa-%d"%i,i==1)
		if i==0:confirm(not body().contains("Gaspar"),"A caixa desconhecida não revela a encomenda")
	for k:String in FLAGS:game.flags.erase(k)

func private_mail()->void:
	for intent:String in ["coffee","kept"]:
		game.new_game()
		game.save_override="user://letter-%s-%s.json"%[tag,intent]
		for i:int in 3:game.sleep_day()
		game.region="town"
		game.minutes=720
		app.show_journal()
		confirm(not ui.panel.find_child("Action_mail",true,false),"Sem página pessoal antes de escrever a carta")
		var entry:Dictionary=game.festival_write_letter(4,intent)
		confirm(entry.success,"Carta escrita na edição · %s"%entry.message)
		start("post_personal_tab")
		app.show_journal()
		await inspect("marca-"+intent,intent=="kept")
		var send:=ui.panel.find_child("Action_mail",true,false) as Button
		confirm(send and send.accessibility_name=="Meu correio","Marca pessoal após escrever")
		if not send:continue
		start("post_personal")
		send.pressed.emit()
		await inspect("pessoal-"+intent,true)
		confirm(ui.screen_id=="festival_mail_diary","Abre a carta pessoal")
		confirm(game.festival_letter(4,"celia").is_empty()==(intent=="kept"),"Carta guardada continua particular")
		confirm(game.festival_letters().size()==1,"Sem duplicar cartas durante a leitura")
		start("return_personal")
		ui.cancel_modal()
		await inspect("regresso-"+intent)
		var current:=root.gui_get_focus_owner()
		confirm(current and current.name=="Action_mail","Volta ao marcador pessoal")

func notices()->void:
	start("slips")
	app._show_requests("",app.show_journal,false)
	await inspect("pedidos-vazios",true)
	confirm(not body().contains(Content.SIDE_QUESTS[0].title),"Diário vazio não anuncia pedido não aceito")
	start("slips")
	app._show_requests("",app.show_journal,true)
	await inspect("mural",true)
	for req:Dictionary in Content.SIDE_QUESTS:
		confirm(body().contains("Aceitar · "+str(req.title)),"Cada bilhete disponível requer aceite")
		game.set_flag(Record.Story.request_flag(req.id))
		game.inventory[req.item]=req.amount
	for req:Dictionary in Content.SIDE_QUESTS:
		game.inventory[req.item]=req.amount
		start("return")
		app._show_requests(req.npc,app.show_journal,true,req.id)
		await inspect("pronto-"+str(req.id),req.id=="s01")
		confirm(body().contains("Entregar a "+str(app._person(req.npc).name)),"Nome de quem recebe")
		game.completed_sides[req.id]=true
		game.reward_receipts["side:"+str(req.id)]=true
		start("receipt")
		app._show_requests(req.npc,app.show_journal,true,req.id)
		await inspect("entregue-"+str(req.id),req.id=="s01")
		confirm(body().contains("+%d ouros"%req.reward),"Pagamento do pedido")
	for k:String in [Record.RuiDepot.PICKED_UP,POST.ACCEPTED,Record.School.STARTED,Record.SolShelter.SURVEY_STARTED,Record.CommunityGarden.WELL_KIT_ACCEPTED,Record.DaviWorkshop.SURVEY_ACCEPTED]:game.set_flag(k)
	start("slips")
	app._show_requests("",app.show_journal,false)
	await inspect("especiais",true)
	for id:String in ["school","chart","well","gauges","freight","envelope"]:
		confirm(ui.panel.find_child("Slip_"+id,true,false)!=null,"Bilhetes regionais")

func people()->void:
	game.clovis=false
	start("person")
	app.show_people("celia")
	await inspect("vizinhos",true)
	confirm(ui.panel.find_child("Person_clovis",true,false)==null,"Clóvis só entra depois de despertar")
	game.clovis=true
	start("person")
	app.show_people("celia")
	await inspect("pessoas")
	for who:Dictionary in Content.NPCS:
		start("profile")
		app.social_view.select_person(who.id)
		await inspect("perfil-"+str(who.id),who.id in ["rony","sora"])
		var photo:=ui.panel.find_child("ResidentPortrait",true,false) as TextureRect
		confirm(photo and photo.texture==Photo.bust(who.id),"Perfil mostra o morador certo")
		confirm(app.social_view.selected==who.id,"Entrada selecionada")
		confirm(body().contains(who.role),"Ocupação presente")
	game.clovis=false

func calendar()->void:
	for season:int in 4:
		start("calendar")
		app.show_social_calendar(season)
		await inspect("agenda-%d"%season,season==0)
		for day:int in range(1,15):
			start("day")
			app.social_view.select_calendar_day(day)
			await inspect("data-%d-%02d"%[season,day],(season==0 and day in [1,4]) or day==7+2*season)
			var cell:=ui.panel.find_child("CalendarDay_%d"%day,true,false) as Button
			confirm(cell and cell.button_pressed,"Data indicada")
			var text:=body()
			for e:Dictionary in app.social_view.snapshot.festivals:
				if e.day==day:
					confirm(text.contains(e.name) and text.contains(e.location) and text.contains(e.hours),"Nome, local e horário da festa")
					confirm(cell.find_child("Festival",true,false)!=null,"Festa marcada")
			for p:Dictionary in app.social_view.snapshot.people:
				if p.day==day:
					confirm(text.contains("Aniversário de "+str(p.name)),"Aniversário indicado")
					confirm(cell.find_child("Birthday",true,false)!=null,"Aniversário marcado")

func gifts()->void:
	var celia:Dictionary=app._person("celia")
	var old:Dictionary=game.inventory.duplicate(true)
	start("gift")
	app.show_gifts(celia)
	await inspect("presente",true)
	for p:Dictionary in app.social_view.snapshot.items:
		start("gift_select")
		app.social_view.select_gift(p.id)
		await inspect("presente-"+str(p.id))
		confirm(ui.panel.find_child("ConfirmGift",true,false)!=null,"Entrega explícita")
	confirm(game.inventory==old,"Consultar presentes não consome")
	var event:Dictionary=app.Social.events("celia")[0]
	game.social_events[event.id]=1
	start("memory")
	app.show_social_scene(celia,event,true,event.lines.size())
	await inspect("lembranca",true)
	confirm(body().contains(event.choices[1].response),"Só a escolha gravada reaparece")
