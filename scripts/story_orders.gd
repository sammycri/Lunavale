extends RefCounted
## Read-only text of each resident's slip. The same rule determines the
## available action on the noticeboard, in the diary and at the hand-in.
const Content=preload("res://scripts/content.gd")
const Story=preload("res://scripts/vertical_slice_story.gd")
const DaviWorkshop=preload("res://scripts/e3_davi_workshop.gd")
const CommunityGarden=preload("res://scripts/e3_town_square.gd")
const RuiDepot=preload("res://scripts/e3_rui_depot.gd")
const School=preload("res://scripts/e3_community_school.gd")
const SolShelter=preload("res://scripts/e3_sol_shelter.gd")
const PostOffice=preload("res://scripts/e3_lunavale_post.gd")

const MARKS={"offered":"Disponível","accepted":"Em andamento","ready":"Pronto para entregar","completed":"Concluído"}

static func records(app:Node,game:Node,npc_id:String,offers:bool)->Array[Dictionary]:
	var entries:Array[Dictionary]
	for request:Dictionary in Content.SIDE_QUESTS:
		if not npc_id.is_empty() and request.npc!=npc_id:continue
		var status:=Story.request_status(game,request)
		if status=="offered" and not offers:continue
		var entry:=slip(request.id,request.title,request.npc,status)
		entries.append(entry)
		entry.request=request
		var who:Dictionary=app._person(request.npc)
		entry.details.append(["%s · %s"%[who.name,request.description],"ink"])
		var xp:="%d XP de %s"%[game.SIDE_REQUEST_XP,game.skill_name(str(request.xp_skill))]
		var receipt:="side:"+str(request.id)
		if status=="completed":
			if game.reward_receipts.has(receipt):
				entry.details.append(["%s · %s"%[Story.payment(game,receipt,request.reward),xp],"paid"])
			if app.expanded_exteriors and request.id==CommunityGarden.GARDEN_REQUEST:
				entry.details.append(["A horta foi reaberta a leste do poço, na praça de Lunavale.","ink"])
			continue
		entry.details.append(["%d/%d · %s · Recompensa de %d ouros e %s"%[
			mini(game.count(request.item),request.amount),request.amount,game.item_name(request.item),request.reward,xp],"faded"])
		if status=="offered":
			entry.verb="accept"
			entry.caption="Aceitar · "+str(request.title)
		elif status=="ready":
			if npc_id==request.npc:
				entry.verb="deliver"
				entry.caption="Entregar a "+str(who.name)
			else:
				entry.details.append(["Leve os materiais a "+str(who.name)+".","ink"])
		if app.expanded_exteriors and npc_id.is_empty() and status in ["accepted","ready"]:
			var location:Dictionary=app.npc_presence(who)
			entry.details.append(["%s · %s"%[location.location,location.activity],"ink"])
	if not app.expanded_exteriors or not npc_id.is_empty() or offers:return entries
	if game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT) or game.flag(RuiDepot.PICKED_UP):
		var done:bool=game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT)
		var freight:=slip("freight","Frete de Rui","rui","completed" if done else "accepted")
		if done:
			freight.details.append(["Caixa de sementes recebida na loja de Nilo em Lunavale.","ink"])
		else:
			freight.details.append(["Leve a caixa de Pedra Clara ao balcão de recebimento da loja de Nilo, na praça de Lunavale. Recompensa de %d ouros." % RuiDepot.FARE,"ink"])
		entries.append(freight)
	if game.flag(PostOffice.ACCEPTED):
		var post:=slip("envelope","Carta para Gaspar","baltazar","accepted")
		if game.flag(PostOffice.ACKNOWLEDGED):
			post.state="completed";post.mark=MARKS.completed
			post.details.append(["O livro do correio recebeu a confirmação do Lago Sereno.","ink"])
		elif game.flag(PostOffice.POSTED):
			post.state="ready";post.mark="Carimbo disponível"
			post.details.append(["Registre o carimbo no livro do correio em Lunavale.","ink"])
		else:
			post.mark="Em trânsito"
			post.details.append(["Leve o envelope de Gaspar à caixa postal ao sul da oficina de barcos e redes, no Lago Sereno.","ink"])
		entries.append(post)
	if game.flag(School.STARTED):
		var count:=School.recorded_count(game)
		var state:="completed" if game.flag(School.FINISHED) else "ready" if count==School.MARKS.size() else "accepted"
		var sheet:=slip("school","Observação da praça","teo",state)
		sheet.details.append(["Pedido de Téo · Escola Comunitária","ink"])
		match state:
			"completed":sheet.details.append(["O desenho corrigido ficou na parede da escola.","ink"])
			"ready":sheet.details.append(["Deixe as anotações no caderno de Téo, na Escola Comunitária.","ink"])
			_:sheet.details.append(["%d/%d marcas anotadas. Procure junto ao poço e à mesa comunitária."%[count,School.MARKS.size()],"ink"])
		entries.append(sheet)
	if game.flag(SolShelter.SURVEY_STARTED):
		var count:=SolShelter.recorded_count(game)
		var state:="completed" if game.flag(SolShelter.CHART_READY) else "ready" if count==SolShelter.SURVEY_MARKS.size() else "accepted"
		var sheet:=slip("chart","Carta do Bosque","sol",state)
		sheet.details.append(["Pedido de Sol · Abrigo cartográfico no Bosque dos Sussurros","ink"])
		match state:
			"completed":sheet.details.append(["A legenda revisada está em Mapa e caminhos.","ink"])
			"ready":sheet.details.append(["Volte à carta na mesa do abrigo de Sol para registrar as direções.","ink"])
			_:sheet.details.append(["%d/%d marcos conferidos. Procure junto à figueira e no ramal oeste."%[count,SolShelter.SURVEY_MARKS.size()],"ink"])
		entries.append(sheet)
	if game.flag(CommunityGarden.WELL_KIT_ACCEPTED):entries.append(_well(game))
	if game.flag(DaviWorkshop.SURVEY_ACCEPTED):entries.append(_davi(app,game))
	return entries

static func slip(id:String,title:String,owner:String,status:String)->Dictionary:
	return {"id":id,"title":title,"mark":MARKS[status],"owner":owner,"state":status,"details":[],
		"request":{},"verb":"","caption":""}

static func _well(game:Node)->Dictionary:
	var done:bool=game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT)
	var sheet:=slip("well",CommunityGarden.WELL_REPAIR_TITLE,"bento","completed" if done else "accepted")
	sheet.details.append(["Pedido de Bento · Poço da praça de Lunavale","ink"])
	if done:
		sheet.details.append(["A abraçadeira ficou na alça. O balde volta a servir.","ink"])
		var payment:=Story.payment(game, CommunityGarden.WELL_REPAIR_RECEIPT, CommunityGarden.WELL_REPAIR_FARE)
		sheet.details.append(["%s · %d XP de Mineração"%[payment,CommunityGarden.WELL_REPAIR_XP],"paid"])
	else:
		sheet.details.append(["Vá ao lado sul do poço e prenda a abraçadeira de Bento na alça do balde.","ink"])
		sheet.details.append(["Recompensa de %d ouros e %d XP de Mineração."%[CommunityGarden.WELL_REPAIR_FARE,CommunityGarden.WELL_REPAIR_XP],"faded"])
	return sheet

static func _davi(app:Node,game:Node)->Dictionary:
	var status:=DaviWorkshop.survey_status(game)
	var sheet:=slip("gauges",DaviWorkshop.SURVEY_TITLE,"davi",status)
	sheet.details.append(["Pedido de Davi · Brejo Manso","ink"])
	if status=="completed":
		sheet.details.append(["Relatório entregue a Davi. As réguas de cheia estão instaladas nos dois pontos.","ink"])
		var payment:=Story.payment(game,DaviWorkshop.SURVEY_RECEIPT,DaviWorkshop.SURVEY_FARE)
		sheet.details.append(["%s · %d XP de Natureza"%[payment,DaviWorkshop.SURVEY_XP],"paid"])
	elif status=="ready":
		var place:Dictionary=app.npc_presence(app._person(DaviWorkshop.OWNER))
		sheet.details.append(["Entregue o relatório a Davi. %s · %s."%[place.location,place.activity],"ink"])
	else:
		sheet.details.append(["%d/%d pontos anotados. Use as estacas com faixa azul."%[
			DaviWorkshop.surveyed_count(game),DaviWorkshop.SURVEY_POINTS.size()],"ink"])
		for id:String in DaviWorkshop.SURVEY_POINTS:
			if not game.flag(DaviWorkshop.survey_mark(id)):
				sheet.details.append([DaviWorkshop.SURVEY_POINTS[id].hint,"ink"])
	if status!="completed":
		sheet.details.append(["Recompensa de %d ouros e %d XP de Natureza."%[DaviWorkshop.SURVEY_FARE,DaviWorkshop.SURVEY_XP],"faded"])
	return sheet
