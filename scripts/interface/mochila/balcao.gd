extends HBoxContainer
## Stall and sales slip. The counter explains prices and unavailability;
## the resident and game simulation keep authority over every transaction.
const P:=preload("res://scripts/interface/mochila/apoio.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")
const Sheet:=preload("res://scripts/interface/mochila/ficha.gd")
const Bust:=preload("res://scripts/dialogue_portrait.gd")
const Postcard:=preload("res://scripts/interface/postcard.gd")
const Ticket:=preload("res://scripts/interface/mochila/oferta.gd")
const Art:=preload("res://scripts/interface/mochila/pranchas.gd")
const BANNERS:={"bento":[&"forge","Da ferraria"],"mara":[&"forge","Pedra e metal"],
	"nilo":[&"market","Da prateleira"],"flora":[&"seeds","Sementes e mudas"],"iara":[&"market","Da margem"]}
var small:bool
var large:bool
var ui:CanvasLayer
var estimate:int
var index:VBoxContainer
var go_sell:Button
var card:Sheet
var reading:ScrollContainer
var panel_scroll:ScrollContainer
var services:VBoxContainer
var previous:Callable
var cost:Label
var remaining:Label
var warning:Label
var issued:Dictionary
var vignette:Control
var narrow:=false
var current_id:=""
var initial:Button
var catalog_only:=false
var resident:String

func prepare(host:CanvasLayer,npc:Dictionary,portrait:Texture2D,balance:int,service_note:String,receipt:String,on_back:Callable,on_sell:Callable)->void:
	ui=host
	large=M.use_large(ui)
	small=M.compact(ui)
	catalog_only=not service_note.is_empty()
	estimate=balance
	resident=npc.id
	var title:=("Catálogo · " if catalog_only else "Comércio · ")+str(npc.name)
	var tagline:=service_note if catalog_only else receipt
	var money:="Saldo: %s ouros"%M.number(balance)
	var region:="craft" if resident=="bento" else "market"
	var old:=""
	if ui.screen_id=="shop" and tagline=="" and ui.toast_timer>0:
		old=ui.toast_label.text
	ui._clear_trade_toast()
	var strip:=P.open(ui,region,"shop",title,money,"venda",on_back if on_back.is_valid() else ui.close,tagline if old=="" else old)
	ui.screen_footer.visible=not tagline.is_empty() or not old.is_empty()
	if portrait:ui.set_header_emblem(Bust.resident_bust(npc.id,portrait))
	if not catalog_only:
		go_sell=P.button(ui.header_actions,"Vender produtos",on_sell,large,M.insignia("venda",24))
		go_sell.name="SellAtCounter"
		go_sell.accessibility_name="Vender produtos"
	previous=on_back
	strip.add_child(self)
	name="Counter"
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",8)
	var left:=M.panel(self,"madeira",8,1.16)
	panel_scroll=M.reading(left,false)
	panel_scroll.name="StockScroll"
	index=W.vertical(panel_scroll,4)
	ui.body=index
	var right:=M.panel(self,"ficha",9)
	reading=M.reading(right)
	var note:=W.vertical(reading,6)
	var banner:Array=BANNERS.get(npc.id,[&"market","Da prateleira"])
	vignette=Postcard.banner(note,banner[0],banner[1],38 if small else 66)
	resized.connect(fit)
	fit.call_deferred()
	card=Sheet.new()
	note.add_child(card)
	card.prepare(false,false,large,small)
	card.stock.name="SellerStock"
	warning=M.rendered_label(note,"",M.adjust_size(14,large),M.RUBRIC)
	warning.hide()
	var due:=W.vertical(right,2)
	M.rule(due)
	var amount:=W.horizontal(due,6)
	amount.add_child(W.icon(Art.get_art("coin"),22))
	cost=M.rendered_label(amount,"",M.adjust_size(15,large),M.INK,true)
	cost.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	remaining=M.rendered_label(due,"",M.adjust_size(13,large),M.TEAL)

func add_offer(id:String,count:int,price:int,owned:int,caption:String,reason:String,choose:Callable)->Button:
	var meta:Dictionary=ui.item_metadata(id)
	meta.quantity=owned
	var label:=Ticket.new()
	index.add_child(label)
	label.prepare(caption,meta,count,price,reason,large,catalog_only)
	if not catalog_only:label.pressed.connect(choose)
	as_service(label,id,meta,price,reason if not catalog_only else "",count)
	return label

func begin_services()->void:
	services=W.vertical(index,5)
	P.tag(services,"Serviços",large,true)
	ui.body=services

func as_service(b:Button,key:String,meta:Dictionary,charge:int,reason:="",count:=-1)->void:
	if not b:return
	if not initial and not b.disabled:initial=b
	issued[key]={"details":meta,"charge":charge,"quantity":count,"button":b,"reason":reason}
	b.focus_entered.connect(show_price.bind(key))
	b.gui_input.connect(point.bind(key))
	if count<0:
		b.name="Service_"+key
		b.add_theme_font_size_override("font_size",M.adjust_size(14,large))
		b.custom_minimum_size.y=42
		b.icon=meta.get("icon")
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",32)

func point(event:InputEvent,key:String)->void:
	if event is InputEventMouseMotion and event.relative!=Vector2.ZERO:show_price(key)

func fit()->void:
	if not is_inside_tree():return
	vignette.visible=size.y>=174
	var width_is_small:=size.x<475
	if narrow!=width_is_small:
		narrow=width_is_small
		show_price(current_id,true)

func show_price(key:String,resize:=false)->void:
	if not issued.has(key) or (key==current_id and not resize):return
	# A stationary pointer must not overwrite the keyboard's newly
	# selected row when the list scrolls beneath it.
	var offer:Dictionary=issued[key]
	current_id=key
	var info:Dictionary=offer.details
	card.show_item(info)
	var price:=int(offer.charge)
	var units:=int(offer.quantity)
	if narrow and price>0:cost.text="%s ouros"%M.number(price)
	elif units>=0:
		cost.text="Lote de %d · %s ouros"%[units,M.number(price)]
	elif price>0:
		cost.text="Serviço · %s ouros"%M.number(price)
	else:
		cost.text="Serviço do balcão"
	if units>0:
		card.stock.text="Na mochila · %s"%M.number(int(info.quantity))
		card.stock.show()
	if catalog_only:
		remaining.text="Apenas para consulta"
	elif estimate<price:
		remaining.text="Faltam %s ouros."%M.number(price-estimate)
	elif units>0:
		remaining.text=("Saldo final · %s" if narrow else "Após comprar · %s ouros")%M.number(estimate-price)
	else:
		remaining.text=""
	remaining.visible=not remaining.text.is_empty()
	warning.visible=offer.reason!="" and offer.reason!=remaining.text
	warning.text=offer.reason
	if not resize:reading.scroll_vertical=0
	P.neighbors(reading,{SIDE_LEFT:offer.button})
	P.neighbors(offer.button,{SIDE_RIGHT:reading})

func ready_to_trade(focus_key:String)->void:
	ui.body=index
	if previous.is_valid():P.button(index,"Voltar à conversa",previous,large).name="BackToConversation"
	var leave:=P.button(index,"Até logo",ui.close,large)
	leave.name="EndTrade"
	var key:=focus_key if issued.has(focus_key) else str(issued.keys()[0]) if not issued.is_empty() else ""
	var first:Button=issued[key].button if issued.has(key) else initial
	P.attach(ui,get_parent())
	show_price(key)
	if (first==null or first.disabled or focus_key=="sell") and go_sell:first=go_sell
	if not first:first=leave
	P.focus.call_deferred(first)

static func confirm(host:CanvasLayer,selling:bool,name_:String,item:String,count:int,inventory:int,price:int,balance:int,back:Callable,done:Callable)->void:
	var compact:=M.compact(host)
	var big:=M.use_large(host)
	var label:="Vender para " if selling else "Comprar com "
	var title:=label+name_
	var sub:="Saldo: %s ouros"%M.number(balance)
	host._clear_trade_toast()
	var strip:=P.open(host,"market","counter_review",title,sub,"venda",back,"",Vector2(513,312 if big or not compact else 278))
	host.screen_footer.hide()
	var content:=M.panel(strip,"ficha",10)
	var details:=W.vertical(M.reading(content),4)
	Postcard.banner(details,&"market","Conferir venda" if selling else "Conferir compra",34 if compact else 49)
	var meta:Dictionary=host.item_metadata(item)
	var row:=W.horizontal(details,9)
	row.add_child(W.icon(meta.icon,38 if compact else 48))
	var title_:=W.vertical(row,1)
	M.rendered_label(title_,M.number(count)+" × "+str(meta.name),M.adjust_size(17,big),M.INK,true)
	var delta:=-count if selling else count
	M.rendered_label(title_,"Na mochila · %s → %s"%[M.number(inventory),M.number(inventory+delta)],M.adjust_size(13,big),M.TEAL)
	M.rule(details)
	M.rendered_label(details,"Total: %s ouros"%M.number(price),M.adjust_size(17,big),M.RUBRIC,true)
	var update:=balance+price if selling else balance-price
	M.rendered_label(details,"Saldo após %s · %s ouros"%["vender" if selling else "comprar",M.number(update)],M.adjust_size(14,big))
	var line:=W.horizontal(content,5)
	var cancel:=P.button(line,"Cancelar",back,big)
	cancel.name="CancelTrade"
	cancel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var accept:=P.button(line,"Confirmar venda" if selling else "Confirmar compra",done,big)
	accept.name="AcceptTrade"
	accept.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	P.attach(host,strip)
	P.focus.call_deferred(cancel)
