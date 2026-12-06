extends "res://tests/test_e7_nilo_trade.gd"
## Replays the entire E7 Nilo journey in the new interface and exercises
## the stand-alone catalog, forge and angler services on the same profile.
const CANDIDATE:="res://docs/evidence/e9_interface/levantamento/candidata.gd"
const Recipes:=preload("res://scripts/recipe_catalog.gd")
var marks:Array[Dictionary]
var event_count:=0

func _check(condition:bool,explanation:String)->void:
	super(condition,explanation)
	marks.append({"success":condition,"detail":explanation})
	if not condition:printerr(explanation)

func find(id:String)->Control:
	return scene.ui.panel.find_child(id,true,false)

func more()->bool:
	var ui:CanvasLayer=scene.ui
	var nilo:={"name":"Nilo","id":"nilo"}
	var bento:={"name":"Bento","id":"bento"}
	var iara:={"name":"Iara","id":"iara"}
	var old:int=game.money
	scene.show_shop(nilo)
	await driver.settle()
	_check(_has_text("Catálogo · Nilo") and not find("SellAtCounter"),"Vendedor fora do balcão permite apenas consulta")
	if not await driver.activate_button(OFFER):return false
	_check(game.money==old and not find("AcceptTrade"),"Consultar uma oferta fora da loja não permite compra")
	ui.close()
	game.flags["e2_tool_mask"]=127
	game.flags["e2_tool_progression"]=true
	game.money=0
	game.inventory.clear()
	scene.show_shop(bento)
	await driver.settle()
	var gear:=find("Service_gear") as Button
	if not gear:return driver.fail("Serviço de engrenagem ausente")
	_check(gear.disabled,"Oficina bloqueia engrenagem sem ingredientes")
	gear.grab_focus()
	_check(_has_text("Falta reunir"),"Oficina informa as quantidades que ainda faltam")
	game.money=999
	for id:String in ["wood","copper","iron","stone","herb"]:
		game.add(id,30)
	scene.show_shop(bento)
	await driver.settle()
	if not await driver.activate_button("Criar engrenagem"):return false
	_check(game.count("gear")==1 and game.count("wood")==28 and game.count("iron")==27,"Engrenagem consome ferro e madeira exatos")
	_check(_has_text("Engrenagem pronta.") and not ui.toast_label.visible,"Recibo da engrenagem permanece no balcão")
	if not await driver.activate_button("Fundir"):return false
	_check(game.count("copper_fitting")==1,"Fundição entrega chapa de cobre")
	var purchase:Dictionary=game.gear_offer("pickaxe")
	var cost:int=purchase.money
	var count:=game.count("copper") as int
	old=game.money
	if not await driver.activate_button("Picareta →"):return false
	_check(game.gear_tier("pickaxe")==purchase.tier and game.money==old-cost and game.count("copper")==count-int(purchase.items.copper),"Melhoria desconta os custos apresentados")
	_check(_has_text("Picareta aprimorada.") and not ui.toast_label.visible,"Recibo da melhoria permanece no balcão")
	_check(game.load_game() and game.gear_tier("pickaxe")==purchase.tier,"Melhoria persiste depois de carregar")
	old=game.money
	if not await driver.activate_button("1 × Machado"):return false
	_check(game.money==old and game.count("axe")==0 and find("AcceptTrade"),"Revisão de compra no balcão da ferraria")
	if not await driver.activate_button("Cancelar"):return false
	_check(game.money==old and game.count("axe")==0 and find("Offer_axe"),"Cancelar conserva o saldo e a oferta")
	if not await driver.activate_button("1 × Machado"):return false
	if not await driver.activate_button("Confirmar compra"):return false
	_check(game.money==old-48,"A cobrança ocorre só na confirmação")
	_check(not find("Offer_axe") and game.count("axe")==1,"Bento retira o machado da oferta após a compra")
	scene.show_shop(iara)
	await driver.settle()
	if not await driver.activate_button("Usar ervas como isca"):return false
	_check(_has_text("Isca de ervas ativada.") and game.flag(scene.HERBAL_BAIT_FLAG),"Iara ativa a isca e informa a mudança")
	if not await driver.activate_button("Pescar sem isca"):return false
	_check(not game.flag(scene.HERBAL_BAIT_FLAG) and _has_text("Isca de ervas desativada."),"Desativar isca reverte a escolha")
	var counter:=find("Counter")
	_check(counter.current_id=="bait","Foco permanece no serviço escolhido")
	return true

func _run()->void:
	var base:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var actual:=OS.get_user_data_dir().replace("\\","/").simplify_path()
	if base.is_empty() or not actual.begins_with(base+"/"):
		push_error("Este percurso exige progresso descartável.")
		quit(2)
		return
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	captures=output if DisplayServer.get_name()!="headless" else ""
	var input:=Input.emulate_mouse_from_touch
	Input.emulate_mouse_from_touch=false
	game=root.get_node("Game")
	if "--candidate" in OS.get_cmdline_user_args():scene=load(CANDIDATE).new()
	else:scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://e9_market_%d"%OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	driver=Driver.new(scene)
	_check(scene.ui.crafted_ui,"Ateliê ativo")
	if not await _flow():failures.append("Percurso de Nilo interrompido")
	if not await more():failures.append("Percurso dos serviços interrompido")
	failures.append_array(driver.failures)
	event_count=driver.event_count
	driver.release_all()
	Input.emulate_mouse_from_touch=input
	var result:=await Shutdown.shutdown(self,scene)
	_check(result.released,"A cena fecha depois das compras")
	var f:=FileAccess.open(output.path_join("balcao.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"records":marks,"assertions":checks,"failures":failures,"events":event_count},"\t"))
	f.close()
	for item:String in failures:printerr(item)
	print("Balcão · ",checks," verificações · ",failures.size()," falhas")
	quit(0 if failures.is_empty() else 1)
