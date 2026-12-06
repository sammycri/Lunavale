class_name ItemCatalog
extends RefCounted
## Presentation metadata for real inventory items and the seven existing tools.
## Content owns item names/prices; Game owns every action and transaction.
const CONTENT := preload("res://scripts/content.gd")
const EQUIPMENT := preload("res://scripts/equipment_visuals.gd")
const CROPS := preload("res://scripts/crop_catalog.gd")
const RECIPES := preload("res://scripts/recipe_catalog.gd")
const FestivalArt := preload("res://scripts/festivals/illustrations.gd")
const FARM_SUPPLIES := preload("res://scripts/farm_supplies.gd")
const Inscription:=preload("res://scripts/interface/mochila/inscricoes.gd")
const CampaignArt:=preload("res://scripts/interface/mochila/pranchas.gd")
const Woodland := preload("res://scripts/woodland.gd")
const ATLAS_DEFINITIONS := "res://assets/art/items_v4/atlas.json"
const FARM_ATLAS_DEFINITIONS := "res://assets/art/farm_v5/items_atlas.json"
const TOOL_IDS: Array[String] = ["hoe","seed","watering","pickaxe","sword","rod","net"]
const EQUIPMENT_IDS: Array[String] = ["hoe","watering","pickaxe","sword"]
const CATEGORY_NAMES := {"seed":"Sementes","crop":"Colheitas","material":"Materiais","food":"Alimentos","fish":"Peixes","insect":"Insetos","forage":"Coleta","quest":"História","relic":"Relíquias","tool":"Ferramentas"}
const ITEM_DETAILS := {
	"axe":{"category":"tool","short_name":"Machado","usage":"Arraste para a barra de atalhos. Use mirando o pé de uma árvore silvestre adulta."},
	"woodland_seed":{"category":"forage","short_name":"Bolota","usage":"Arraste para a barra e plante em solo livre da fazenda, sem arar. A árvore amadurece em 9 dias."},
	"wood_bench":{"usage":"Posicione em um encaixe livre na sua casa."},
	"woven_rug":{"usage":"Posicione em um encaixe livre na sua casa. Você pode passar por cima."},
	"copper_lamp":{"usage":"Posicione em um encaixe livre para iluminar o piso próximo."},
	"apple":{"category":"crop","short_name":"Maçã","usage":"Recolha no pomar em dias quentes ou venda na caixa de vendas."},
	"compost":{"short_name":"Composto","usage":"Equipe na barra e aplique numa célula de terra preparada. Soma 10 pontos percentuais à chance de uma unidade extra na próxima colheita."},
	"sprinkler_cross":{"short_name":"Aspersor cruz","usage":"Equipe na barra e coloque numa célula livre da fazenda. Interaja junto ao aspersor para recolhê-lo."},
	"sprinkler_ring":{"short_name":"Aspersor anel","usage":"Equipe na barra e coloque numa célula livre da fazenda. Interaja junto ao aspersor para recolhê-lo."},
	"seed":{"category":"seed","short_name":"Sementes","usage":"Plante em terra preparada e regue. Também alimenta a galinha."},
	"turnip":{"category":"crop","short_name":"Nabo","usage":"Cozinhe com uma erva ou separe em 3 sementes."},
	"wood":{"category":"material","short_name":"Madeira","usage":"Usada nas melhorias de equipamento e da casa, engrenagens e reparo do abrigo de Lume."},
	"stone":{"category":"material","short_name":"Pedra","usage":"Junte 6 pedras e 10 madeiras para melhorar a casa, pagando 150 ouros."},
	"copper":{"category":"material","short_name":"Cobre","usage":"Material da primeira melhoria de equipamento e de encomendas de Bento."},
	"iron":{"category":"material","short_name":"Ferro","usage":"Usado para melhorar equipamentos, fabricar engrenagens e reparar Clóvis."},
	"crystal":{"category":"material","short_name":"Cristal","usage":"Usado na melhoria final de equipamento, em Clóvis e no Santuário dos Ecos."},
	"fiber":{"category":"material","short_name":"Fibra","usage":"Usada no reparo de Clóvis e na encomenda de amarras de Nara."},
	"herb":{"category":"forage","short_name":"Erva","usage":"Ingrediente de ensopado, sopa de cenoura e omelete."},
	"fish":{"category":"fish","short_name":"Peixe","usage":"Usado na cozinha, no abrigo de Lume e no santuário."},
	"butterfly":{"category":"insect","short_name":"Borboleta","usage":"Capture com a rede para registrar espécies. Lia estuda borboletas em sua encomenda."},
	"firefly":{"category":"insect","short_name":"Vaga-lume","usage":"Capture com a rede para registrar espécies e atender à encomenda de Caio."},
	"stew":{"category":"food","short_name":"Ensopado","usage":"Uma refeição para preparar a próxima exploração."},
	"post_food":{"category":"food","short_name":"Biscoito","usage":"Lanche da banca de Amélia no Correio de Volta, na praça. Coma pela mochila ou por um atalho."},
	"linen_food":{"category":"food","short_name":"Broinha","usage":"Lanche de Inês no Varal das Estampas de Verdelume. Coma pela mochila ou por um atalho para recuperar energia."},
	"boats_food":{"category":"food","short_name":"Bolinho","usage":"Lanche de Iara nos Barquinhos do Remanso, em Lago Sereno. Coma pela mochila ou por um atalho."},
	"stones_food":{"category":"food","short_name":"Pão da laje","usage":"Pão de Rui na Cantoria da Pedreira, em Pedra Clara. Coma pela mochila ou por um atalho."},
	"broth_food":{"category":"food","short_name":"Caldo","usage":"Pote de Ema na Noite dos Caldos, no Brejo Manso. Tome pela mochila ou por um atalho."},
	"copper_fitting":{"category":"material","short_name":"Chapa","usage":"Faça com dois cobres e uma madeira. A chapa forma a base da luminária de cobre."},
	"gear":{"category":"material","short_name":"Engrenagem","usage":"Fabricada com 3 ferros e 2 madeiras. Serve para Clóvis, equipamento e Santuário dos Ecos."},
	"pet_token":{"category":"quest","short_name":"Selo do brejo","usage":"Lume encontra este selo após o reparo do abrigo. Guarde-o para despertar Clóvis; não pode ser vendido."},
	"old_chip":{"category":"quest","short_name":"Circuito antigo","usage":"Retirado do computador da infância, participa do reparo de Clóvis. Não pode ser vendido."},
	"flower":{"category":"forage","short_name":"Flor","usage":"Presenteie um morador para ganhar 12 de amizade. Também atende Flora e o Santuário das Folhas."},
	"milk":{"category":"food","short_name":"Leite","usage":"Use em omelete ou venda na caixa de vendas."},
	"egg":{"category":"food","short_name":"Ovo","usage":"Use em omelete ou venda na caixa de vendas."},
	"relic":{"category":"relic","short_name":"Relíquia","usage":"Fica registrada na coleção ao ser encontrada. Pode ser vendida por 90 ouros."}
}
const TOOL_DETAILS := {
	"hoe":{"name":"Enxada","description":"Prepara a terra dos canteiros da fazenda para receber sementes.","usage":"Aponte para um canteiro e use a ferramenta."},
	"watering":{"name":"Regador","description":"Leva água aos canteiros preparados. As plantas crescem após dias regados.","usage":"Regue o canteiro antes de descansar."},
	"pickaxe":{"name":"Picareta","description":"Quebra pedra e extrai minérios. Melhorias aumentam a força de mineração.","usage":"Aproxime-se de uma rocha ou veio e use a ferramenta."},
	"sword":{"name":"Espada","description":"Atinge monstros em combate direto. Equipamento e Combate aumentam seu dano.","usage":"Aponte para o inimigo e ataque. Use o dash para se esquivar."},
	"rod":{"name":"Vara de pesca","short_name":"Vara","description":"Lança uma boia em um ponto de água alcançável, a partir da margem ou do píer.","usage":"Lance e solte o comando. Aperte novamente assim que a boia afundar."},
	"net":{"name":"Rede de insetos","short_name":"Rede","description":"Captura diretamente insetos próximos à frente do personagem.","usage":"Aproxime-se, aponte para o inseto e use a rede."}
}
static var _atlas_entries: Dictionary = {}
static var _atlas_loaded := false
static var _textures: Dictionary = {}
static var _equipment

static func ids() -> Array[String]:
	var result: Array[String]=[]
	for id: String in CONTENT.ITEMS: result.append(id)
	return result

static func tool_ids() -> Array[String]:
	return TOOL_IDS.duplicate()

static var _inscriptions:Dictionary={}

static func metadata(id: String, tier: int=0, crafted:bool=false) -> Dictionary:
	if not crafted:return _describe(id,tier,false)
	if not CONTENT.ITEMS.has(id) and not TOOL_DETAILS.has(id):return {}
	var rank:=clampi(tier,0,3)
	var index:=id+str(rank)
	if not _inscriptions.has(index):_inscriptions[index]=_describe(id,rank,true)
	# Stocks, ownership and selection are added by the caller. Never let
	# one page change another page's shared catalogue entry or its food.
	return _inscriptions[index].duplicate(true)

static func _describe(id:String,tier:int,crafted:bool)->Dictionary:
	var result: Dictionary
	if CONTENT.ITEMS.has(id):
		result=CONTENT.ITEMS[id].duplicate(true)
		result.merge(ITEM_DETAILS.get(id,{}),true)
	elif TOOL_DETAILS.has(id):
		result=TOOL_DETAILS[id].duplicate(true)
		result.category="tool"
		result.price=0
	else:
		return {}
	var seed: Dictionary = CROPS.from_seed(id)
	var crop: Dictionary = CROPS.definition(id)
	var recipe: Dictionary = RECIPES.definition(id)
	if not seed.is_empty():
		result.category="seed"
		result.crop_id=seed.id
		result.short_name="Sementes" if id=="seed" else "Sem. "+str(seed.name).to_lower()
		result.usage="Plante em terra preparada e regue por %d dias. %s." % [int(seed.growth_days),CROPS.season_text(str(seed.id))]
		if int(seed.regrow_days)>0: result.usage+=" Após a colheita, rebrota em %d dias regados."%int(seed.regrow_days)
		if id=="seed": result.usage+=" Também alimenta a galinha."
	elif not crop.is_empty():
		result.category="crop"
		result.short_name=crop.name
		result.usage=result.get("usage","Pode ser consumido ou vendido.")
	elif not recipe.is_empty() and recipe.category=="cooking":
		result.category="food"
		var ingredients: PackedStringArray=[]
		for ingredient: String in recipe.ingredients:
			ingredients.append("%d × %s"%[int(recipe.ingredients[ingredient]),str(CONTENT.ITEMS[ingredient].name)])
		result.usage="Cozinhe com "+" + ".join(ingredients)+"."
	result.id=id
	result.short_name=result.get("short_name",result.name)
	result.category=result.get("category","material")
	result.category_name=CATEGORY_NAMES.get(result.category,"Materiais")
	var food: Dictionary=RECIPES.food(id)
	result.consumable=not food.is_empty()
	result.food=food
	result.restore_amount=int(food.get("health",0))
	result.restore_energy=int(food.get("energy",0))
	result.restore_hunger=int(food.get("hunger",0))
	if crafted:Inscription.apply(id,result,seed,recipe,CONTENT.ITEMS,"" if seed.is_empty() else CROPS.season_text(str(seed.id)))
	result.context=result.get("usage", "")
	if result.consumable:
		var effects := "Recupera %d de vida, %d de energia e %d de saciedade."%[int(food.health),int(food.energy),int(food.hunger)]
		if int(food.buff_seconds)>0: effects+=" Concede vigor por %d minutos."%int(food.buff_seconds/60)
		result.usage=effects+" "+str(result.get("usage",""))
	result.sellable=CONTENT.ITEMS.has(id) and int(result.price)>0 and id not in ["pet_token","old_chip"]
	result.protected=id in ["pet_token","old_chip"]
	result.shortcut_use=id in FARM_SUPPLIES.ITEMS or id in [Woodland.Axe,Woodland.Seed]
	result.tool_slot=1 if result.category=="seed" else TOOL_IDS.find(id)
	result.upgradable=id in EQUIPMENT_IDS
	result.tier=clampi(tier,0,3) if result.upgradable else 0
	result.icon=texture(id,tier,crafted)
	return result

static func texture(id: String, tier: int=0, crafted:bool=false) -> Texture2D:
	if crafted and id in CampaignArt.ITEMS:
		return CampaignArt.get_art(id)
	if id in ["post_food","linen_food","boats_food","stones_food","broth_food"]:
		return FestivalArt.texture(id)
	if id == Woodland.Axe:
		return Woodland.AXE_ICON
	if id == Woodland.Seed:
		return Woodland.SEED_ICON
	var farm_icon := FARM_SUPPLIES.texture(id)
	if farm_icon != null:
		return farm_icon
	if id in EQUIPMENT_IDS:
		if _equipment==null: _equipment=EQUIPMENT.new()
		return _equipment.texture(id,clampi(tier,0,3))
	_ensure_atlas()
	if not _atlas_entries.has(id): return null
	if _textures.has(id): return _textures[id]
	var entry: Dictionary=_atlas_entries[id]
	var path: String=entry.path
	if not _textures.has(path): _textures[path]=load(path)
	var frame:=AtlasTexture.new()
	frame.atlas=_textures[path]
	var region: Array=entry.rect
	frame.region=Rect2(region[0],region[1],region[2],region[3])
	frame.filter_clip=true
	_textures[id]=frame
	return frame

static func _ensure_atlas() -> void:
	if _atlas_loaded: return
	_atlas_loaded=true
	for definitions: String in [ATLAS_DEFINITIONS,FARM_ATLAS_DEFINITIONS]:
		if not FileAccess.file_exists(definitions): continue
		var data=JSON.parse_string(FileAccess.get_file_as_string(definitions))
		if data is Dictionary: _atlas_entries.merge(data.get("entries",{}),true)
