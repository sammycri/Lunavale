extends "res://docs/evidence/e9_interface/mochila/registrar.gd"
## Functional exercise through input events in a disposable campaign.
## Region and initial stocks are fixtures. Actions after opening each
## surface are driven by keyboard, controller, touch and mouse events.
const Driver:=preload("res://tests/real_input_driver.gd")
const Blue:=preload("res://scripts/aurora_blue_chamber.gd")
const Catalog:=preload("res://scripts/item_catalog.gd")
const Plates:=preload("res://scripts/fish_illustrations.gd")
var driver:Driver
var checks:Array[Dictionary]
var phase:=""
var observations:=0
var gestures:=0
var is_compact:=false

func verify(condition:bool,why:String)->bool:
	observations+=1
	checks.push_back({"phase":phase,"ok":condition,"detail":why})
	if not condition:
		errors.push_back(phase+" · "+why)
		printerr(phase," · ",why)
	return condition

func heading(page:String)->void:
	phase=("ampliada-" if is_compact else "padrão-")+page
	print(phase)

func wait_frames(count:=4)->void:
	for i:int in count:await process_frame

func key(code:Key)->void:
	gestures+=1
	await driver.tap_key(code)

func send(event:InputEvent)->void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_frames(2)

func joypad(what:JoyButton)->void:
	gestures+=1
	for down:bool in [true,false]:
		var e:=InputEventJoypadButton.new()
		e.button_index=what
		e.pressed=down
		await send(e)

func center(c:Control)->Vector2:
	return root.get_final_transform()*(c.get_global_transform_with_canvas()*(c.size*.5))

func tap(c:Control)->void:
	gestures+=1
	if not c or not c.is_visible_in_tree():
		verify(false,"Controle de toque inexistente")
		return
	var pt:=center(c)
	for down:bool in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=pt
		e.pressed=down
		await send(e)

func motion(point:Vector2,diff:Vector2,held:bool)->void:
	var e:=InputEventMouseMotion.new()
	e.position=point
	e.global_position=point
	e.relative=diff
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if held else 0
	await send(e)

func drag(from:Control,to:Control)->void:
	gestures+=1
	var a:=center(from)
	var b:=center(to)
	await motion(a,Vector2.ZERO,false)
	for down:bool in [true,false]:
		if not down:
			for i:int in range(1,5):
				await motion(a.lerp(b,i*.25),(b-a)*.25,true)
		var e:=InputEventMouseButton.new()
		e.position=a if down else b
		e.global_position=e.position
		e.button_index=MOUSE_BUTTON_LEFT
		e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
		e.pressed=down
		await send(e)

func node(id:String)->Control:
	return ui.panel.find_child(id,true,false) if ui.modal else null

func spot(k:int)->Control:
	return node("Position_%d"%k)

func focus()->Control:
	return root.gui_get_focus_owner()

func go(id:String)->bool:
	var target:=node(id)
	if not target:return verify(false,"Falta o controle "+id)
	for n:int in 90:
		if focus()==target:return true
		await key(KEY_TAB)
	return verify(false,"O ciclo de Tab não alcança "+id)

func clean()->void:
	ui.close()
	game.new_game()
	game.flags["e2_tool_progression"]=true
	game.flags["e2_tool_mask"]=127
	game.inventory={"wood":12,"old_chip":1,"stew":2,"iron":3,"seed":5}
	game.inventory_order=[]
	game.money=120
	game.energy=30
	game.hp=24
	game.hunger=90
	game.storage["farm_house"]={}
	app.set_region("farm_house",Vector2.ZERO,false)
	ui.inventory_state.clear()
	app.select_hotbar_position(3)
	ui.toast_timer=0

func family()->void:
	heading("família")
	clean()
	game.flags.e2_tool_mask=0
	app.show_storage()
	await wait_frames()
	verify(ui.screen_id=="starter_chest" and node("Frontispiece")!=null,"Baú da família apresenta a ferramenta embrulhada")
	await key(KEY_ESCAPE)
	verify(not app.has_tool_slot(0) and not ui.modal,"Voltar conserva a enxada no baú")
	app.show_storage()
	await wait_frames()
	await tap(node("TakeFamilyHoe"))
	verify(app.has_tool_slot(0) and not ui.modal,"Retirar libera a enxada e fecha o baú")
	verify(game.load_game() and app.has_tool_slot(0),"Aquisição permanece depois de reabrir o progresso")
	app.show_storage()
	await wait_frames()
	verify(ui.screen_id=="storage","Depois do achado, o baú funciona como depósito")

func third_pocket()->void:
	heading("primeira organização")
	clean()
	game.inventory_order.clear()
	game.inventory={"wood":1}
	await key(KEY_I)
	await wait_frames()
	var positions:Array=game.inventory_positions()
	if not verify(positions.size()>=28 and spot(27)!=null,"As três fileiras de bolsos já existem com poucos itens"):return
	if not await go("Position_%d"%positions.find("wood")):return
	await joypad(JOY_BUTTON_A)
	if not await go("Position_27"):return
	await joypad(JOY_BUTTON_A)
	verify(game.inventory_positions()[27]=="wood","Alcance do último bolso com o controle")
	verify(game.load_game() and game.inventory_positions()[27]=="wood" and game.count("wood")==1,"A ordem persiste sem alterar o estoque")
	ui.close()

func organize()->void:
	heading("organização")
	clean()
	await key(KEY_I)
	await wait_frames()
	var source:int=game.inventory_positions().find("wood")
	if not verify(ui.screen_id=="inventory" and source>=7,"Mochila aberta pelo atalho, madeira nos bolsos"):return
	var slots:Node=ui.inventory_view
	var first:=spot(0)
	var n:=slots.find_children("*","Control",true,false).size()
	var heading_:Control=node("OrganizeHeading")
	verify(heading_!=null,"Organizar e equipamento compartilham uma página")
	if not await go("Position_%d"%source):return
	await joypad(JOY_BUTTON_A)
	await joypad(JOY_BUTTON_B)
	verify(ui.modal and slots.move_origin<0 and game.inventory_positions().find("wood")==source,"Voltar cancela o movimento sem fechar a mochila")
	await joypad(JOY_BUTTON_A)
	for i:int in posmod(source,7):await joypad(JOY_BUTTON_DPAD_LEFT)
	for i:int in floori(source/7.0):await joypad(JOY_BUTTON_DPAD_UP)
	verify(focus()==first,"Direcional atravessa os bolsos e a tira de atalhos")
	await joypad(JOY_BUTTON_A)
	verify(game.shortcut_ids()[0]=="wood" and focus()==first,"Controle move a pilha para o primeiro atalho e mantém o foco")
	await tap(first)
	await tap(spot(1))
	verify(game.shortcut_ids()[1]=="wood" and focus()==spot(1),"Dois toques movem a mesma pilha entre atalhos")
	await drag(spot(1),first)
	verify(game.shortcut_ids()[0]=="wood" and game.count("wood")==12,"Arrasto devolve a pilha inteira sem duplicar")
	verify(n==slots.find_children("*","Control",true,false).size() and first==spot(0),"Células continuam as mesmas depois do arrasto")
	verify(game.load_game() and game.shortcut_ids()[0]=="wood","A ordem é restaurada ao carregar")
	verify(slots.move_origin<0 and slots.drag_source<0,"Origem de movimento limpa após soltar")
	if await go("Skill_mining"):
		verify(node("Skill_mining").has_focus() and slots.sheet.title.text=="Mineração","Ofício apresenta o nível e vantagem no mesmo painel")
		await joypad(JOY_BUTTON_RIGHT_SHOULDER)
		verify(focus()==slots.description,"Botão de ombro leva da habilidade para a leitura")
	ui.toast("Pilha guardada.")
	verify(not ui.toast_label.visible and node("InventoryNotice").text=="Pilha guardada.","Aviso aparece dentro da mochila e fora das células")
	await joypad(JOY_BUTTON_B)
	verify(not ui.modal,"Voltar fecha a mochila sem item em mãos")

func primary_action()->void:
	heading("usar")
	clean()
	app.show_inventory(false,"stew")
	await wait_frames()
	await key(KEY_E)
	verify(focus()==node("UseSelected"),"Atalho de interação chega ao consumo mantendo o item escolhido")
	await key(KEY_ENTER)
	verify(game.hp>24 and game.count("stew")==1,"Consumir repõe vida e retira uma unidade")
	verify(game.load_game() and game.count("stew")==1,"Consumo gravado no progresso")
	app.show_inventory(false,"seed")
	await wait_frames()
	await tap(node("UseSelected"))
	verify(not ui.modal and app.tool==1 and game.selected_seed=="seed","Semente usada pela ficha fica disponível para plantar")
	app.show_inventory(false,"watering")
	await wait_frames()
	await joypad(JOY_BUTTON_RIGHT_SHOULDER)
	await joypad(JOY_BUTTON_A)
	verify(not ui.modal and app.tool==2,"Regador equipado pelo controle")

func sale()->void:
	heading("venda")
	clean()
	app.show_inventory(true,"iron")
	await wait_frames()
	var view_:Node=ui.inventory_view
	verify(view_.selected_id=="iron" and node("Item_iron")!=null,"Venda inicia na mercadoria solicitada")
	var expected:int=int(CONTENT.ITEMS.iron.price)*2
	await tap(node("SellAmountMore"))
	verify(node("SellSelected").text.contains(str(expected)),"Preço de duas unidades calculado antes da venda")
	await tap(node("SellSelected"))
	verify(game.count("iron")==1 and game.money==120+expected,"Venda desconta exatamente duas unidades e credita o saldo")
	verify(game.load_game() and game.count("iron")==1 and game.money==120+expected,"Venda confirmada gravada")
	if await go("Item_old_chip"):
		verify(not node("SellSelected").is_visible_in_tree(),"Peça de história protegida da venda")
		await key(KEY_ENTER)
		verify(game.count("old_chip")==1,"Selecionar peça protegida conserva o item")
	# The filter and order are independently retained when opening Field Notes.
	view_=ui.inventory_view
	var category:OptionButton=view_.category_picker
	var j:=0
	for i:int in category.item_count:
		if str(category.get_item_metadata(i))=="material":j=i
	category.select(j)
	category.item_selected.emit(j)
	var order:OptionButton=category.get_parent().get_child(1)
	order.select(2)
	order.item_selected.emit(2)
	await wait_frames()
	var key_:=str(view_.selected_id)
	await tap(node("FieldBook"))
	await key(KEY_ESCAPE)
	verify(ui.screen_id=="inventory" and ui.inventory_view.selected_id==key_ and ui.inventory_view.sort_order==2,"Voltar do caderno restaura a seleção e a ordem da venda")

func store()->void:
	heading("depósito")
	clean()
	app.show_storage("wood")
	await wait_frames()
	await tap(node("StorageAmountMore"))
	await tap(node("TransferSelected"))
	verify(game.count("wood")==10 and game.storage.farm_house.get("wood",0)==2,"Guardar transfere as duas unidades solicitadas")
	verify(focus()==node("Deposit_wood"),"Baú mantém o foco no item após um depósito parcial")
	await drag(node("Withdraw_wood"),node("Deposit_wood"))
	verify(game.count("wood")==11 and game.storage.farm_house.get("wood",0)==1,"Arrastar da madeira do baú à mochila retira uma unidade")
	await key(KEY_E)
	await key(KEY_ENTER)
	verify(game.count("wood")==12 and int(game.storage.farm_house.get("wood",0))==0,"Retirar o restante esvazia a pilha")
	verify(focus()==node("Deposit_wood"),"Pilha esvaziada troca o foco para o destino")
	verify(game.load_game() and game.count("wood")==12,"Movimento entre mochila e baú persiste ao carregar")
	app.show_storage("old_chip")
	await wait_frames()
	verify(node("TransferSelected").disabled,"Baú bloqueia item protegido")
	game.storage.farm_house.wood=game.MAX_COUNT-1
	app.show_storage("wood")
	await wait_frames()
	verify(node("StorageAmount").max_value==1,"Quantidade limitada ao espaço real no destino")
	await tap(node("TransferSelected"))
	verify(game.storage.farm_house.wood==game.MAX_COUNT and node("TransferSelected").disabled,"Destino cheio impede novo depósito")
	game.pet=true
	app.set_region("marsh_house",Vector2.ZERO,false)
	app.show_storage("wood")
	await wait_frames()
	await tap(node("TransferSelected"))
	verify(game.storage.marsh_house.wood==1 and game.storage.farm_house.wood==game.MAX_COUNT,"Baús de casas diferentes conservam estoques independentes")

func kitchen()->void:
	heading("cozinha")
	clean()
	game.inventory.apple=5
	game.inventory.herb=2
	app.show_kitchen("apple_compote")
	await wait_frames()
	verify(focus()==node("Recipe_apple_compote"),"Cozinha abre na receita solicitada")
	await tap(node("RecipeAmountMore"))
	verify(node("RecipeAmount").value==2,"Quantidade incrementada na cozinha")
	await tap(node("CookSelected"))
	verify(game.count("apple_compote")==2 and game.count("apple")==1 and game.count("herb")==0,"Duas compotas usam exatamente quatro maçãs e duas ervas")
	verify(game.load_game() and game.count("apple_compote")==2,"Receita e ingredientes gravados no progresso")
	verify(node("CookSelected").disabled,"Ação bloqueada quando os ingredientes acabam")
	await joypad(JOY_BUTTON_DPAD_DOWN)
	verify(app.household_view.selected=="stew","Direcional troca de receita e atualiza a ficha")
	game.inventory.turnip=1
	game.inventory.herb=1
	game.inventory.stew=game.MAX_COUNT
	ui.toast_timer=0
	app.show_kitchen("stew")
	await wait_frames()
	verify(node("CookSelected").disabled and "espaço" in ui.screen_footer.text,"Receita explica a falta de espaço quando os ingredientes estão presentes")

func field()->void:
	heading("caderno")
	clean()
	app.show_inventory(false,"wood")
	await wait_frames()
	if not await driver.activate_button("Coleções"):return verify_failed()
	await wait_frames()
	verify(ui.screen_id=="field_notes" and node("fish_lambari_cobre")==null,"Caderno vazio não revela a espécie desconhecida")
	if not await driver.activate_button("Voltar à mochila"):return verify_failed()
	verify(ui.inventory_view.selected_id=="wood","Voltar conserva o item que abriu o caderno")
	var found:Dictionary={}
	for s:Dictionary in CONTENT.SPECIES:found[s.id]=2
	game.collection=found
	await tap(node("FieldBook"))
	var arts:Dictionary={}
	for s:Dictionary in CONTENT.SPECIES:
		var plate:=node(s.id) as TextureRect
		if not plate:continue
		if s.category=="fish" and plate.texture!=Plates.portrait(s.id):continue
		arts[plate.texture]=true
	verify(arts.size()==24,"Caderno tem 24 ilustrações distintas e mantém os 16 peixes de jogo")
	if await go("Observe_bug_vagalume_azul"):
		var book:=node("FieldBook")
		verify(book.selected.id=="bug_vagalume_azul" and book.picture.night and book.picture.habitat=="marsh","Vaga-lume azul tem placa noturna do Brejo")
		await joypad(JOY_BUTTON_DPAD_RIGHT)
		verify(focus()==node("FieldReading"),"Direcional passa do índice para a leitura")
		await joypad(JOY_BUTTON_DPAD_LEFT)
		verify(focus()==node("Observe_bug_vagalume_azul"),"Leitura devolve foco ao índice")
	await key(KEY_ESCAPE)
	verify(ui.screen_id=="inventory","Voltar do caderno pelo teclado reabre mochila")

func verify_failed()->void:
	verify(false,"Percurso de teclado interrompido")

func parcels()->void:
	heading("reserva")
	clean()
	game.inventory.wood=game.MAX_COUNT
	var award:={"source":"story","items":{"wood":1},"money":6}
	var first:Dictionary=game.grant_reward("e9:parcel",award,true)
	if not verify(first.success and first.pending,"Entrega excedente fica reservada"):return
	app.show_inventory(false,"wood")
	await wait_frames()
	await tap(node("PendingRewards"))
	await tap(node("ClaimReserved"))
	verify(game.reserved_rewards().size()==1 and game.money==120,"Lote cheio permanece em reserva integral")
	game.inventory.wood-=1
	await tap(node("ClaimReserved"))
	verify(game.reserved_rewards().is_empty() and game.count("wood")==game.MAX_COUNT and game.money==126,"Lote recolhido com saldo e quantidades exatos")
	verify(game.load_game() and game.reserved_rewards().is_empty() and game.money==126,"Recibo persiste sem duplicação")
	await tap(node("ReturnToBag"))
	verify(ui.screen_id=="inventory" and node("PendingRewards")==null,"Atalho some quando a reserva está vazia")

func run()->void:
	if not begin():return
	if not verify(ui.crafted_ui,"Interface E9 ativa"):
		await finish()
		return
	driver=Driver.new(app)
	for k:int in 2:
		is_compact=k>0
		await viewport(Vector2i(640,360) if is_compact else Vector2i(960,540),is_compact,is_compact)
		await family()
		await organize()
		await third_pocket()
		await primary_action()
		inscriptions()
		await supplies()
		await sale()
		await limits()
		await store()
		await kitchen()
		await field()
		await parcels()
	driver.release_all()
	var f:=FileAccess.open(output.path_join("acoes.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"checks":checks,"assertions":observations,"gestures":gestures,"events":driver.event_count,"failures":errors}, "\t"))
	f.close()
	print(observations," verificações · ",gestures," gestos · ",driver.event_count," eventos do teclado")
	driver=null
	await finish()

func supplies()->void:
	heading("insumos")
	for id:String in ["axe","woodland_seed","compost","sprinkler_cross","sprinkler_ring"]:
		clean()
		game.add(id,1)
		app.show_inventory(false,id)
		await wait_frames()
		var c:=node("UseSelected") as Button
		if not verify(c and c.text=="Escolher atalho","Pode selecionar atalho para "+id):continue
		await tap(c)
		verify(ui.inventory_view.move_origin>=7 and focus()==spot(0),"Seleção sugere a tira sem mover o item até confirmar")
		await tap(spot(3))
		verify(game.shortcut_ids()[3]==id and c.text=="Pôr em uso","Troca confirmada coloca "+id+" no lugar escolhido")
		await tap(c)
		verify(not ui.modal and app._active_pocket_item()==id,"Insumo ativo ao voltar ao mundo")
		app.show_inventory(false,id)
		await wait_frames()
		verify(ui.inventory_view.active==3 and spot(3).active,"Insígnia da mochila reflete o objeto em uso")

func limits()->void:
	heading("venda-limite")
	clean()
	var value:=int(CONTENT.ITEMS.wood.price)
	game.money=game.MAX_COUNT-value*2
	app.show_inventory(true,"wood")
	await wait_frames()
	verify(node("SellAmount").max_value==2 and game.sellable_units("wood")==2,"Valor máximo de venda é compatível com o saldo")
	verify(not game.sell("wood",3) and game.count("wood")==12,"Domínio rejeita lote acima do limite sem mutação")
	await tap(node("SellAmountMore"))
	await tap(node("SellSelected"))
	verify(game.money==game.MAX_COUNT and game.count("wood")==10,"Venda máxima credita o saldo inteiro")
	verify(game.sellable_units("wood")==0 and not node("SellSelected").is_visible_in_tree(),"Ação não oferecida para uma venda impossível")
	verify(node("ItemRestriction").text.contains("limite"),"Ficha explica o limite do saldo")

func inscriptions()->void:
	heading("inscrições")
	clean()
	for key:String in game.CLOVIS_REPAIR_COST:
		var item:Dictionary=ui.item_metadata(key)
		verify(("Clóvis" not in (str(item.context)+str(item.description))),key+" sem nome de Clóvis antes da história")
	game.flags["boss8"]=true
	game.flags[Blue.PHASE_FLAG]=Blue.Phase.SENT
	for key:String in game.CLOVIS_REPAIR_COST:
		var item:Dictionary=ui.item_metadata(key)
		verify("Clóvis" in item.context and str(game.CLOVIS_REPAIR_COST[key]) in item.context,key+" informa a quantidade do conserto no momento certo")
	game.clovis=true
	verify("Separe" not in ui.item_metadata("old_chip").context,"Conserto entregue deixa de ser solicitado")
	var changed:=0
	var available:=0
	for key:String in CONTENT.ITEMS:
		var old_icon:=Catalog.texture(key)
		var new_icon:=Catalog.texture(key,0,true)
		if new_icon:available+=1
		if old_icon!=new_icon:changed+=1
	verify(CONTENT.ITEMS.size()==available,"Todos os itens da campanha têm ícone")
	verify(changed>=11,"Pictogramas de oficina, cozinha, pomar e bosque substituídos")
	var data:Dictionary=ui.item_metadata("stew")
	data.food.health=-333
	verify(ui.item_metadata("stew").food.health!= -333,"Uma ficha não altera a descrição compartilhada da receita")
