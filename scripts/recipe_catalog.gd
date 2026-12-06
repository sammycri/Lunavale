class_name RecipeCatalog
extends RefCounted
## A craft amount is a number of complete batches, not the number of outputs.
const RECIPES := {
	"copper_fitting":{"name":"Chapa de cobre", "category":"crafting", "ingredients":{"copper":2,"wood":1}, "output_item":"copper_fitting","output_amount":1,"xp_skill":"mining","xp":5},
	"wood_bench":{"name":"Banco de carvalho", "category":"crafting", "ingredients":{"wood":4,"fiber":2}, "output_item":"wood_bench","output_amount":1,"xp_skill":"nature","xp":5},
	"woven_rug":{"name":"Tapete trançado", "category":"crafting", "ingredients":{"fiber":5,"herb":1}, "output_item":"woven_rug","output_amount":1,"xp_skill":"nature","xp":5},
	"copper_lamp":{"name":"Luminária de cobre", "category":"crafting", "ingredients":{"copper_fitting":1,"wood":2,"crystal":1}, "output_item":"copper_lamp","output_amount":1,"xp_skill":"mining","xp":5},
	"apple_compote":{"name":"Compota de maçã", "category":"cooking", "ingredients":{"apple":2,"herb":1}, "output_item":"apple_compote","output_amount":1,"xp_skill":"farming","xp":5},
	"compost":{"name":"Composto", "category":"crafting", "ingredients":{"fiber":3,"herb":1}, "output_item":"compost","output_amount":2,"xp_skill":"farming","xp":5},
	"sprinkler_cross":{"name":"Aspersor de cruz", "category":"crafting", "ingredients":{"copper":2,"stone":2}, "output_item":"sprinkler_cross","output_amount":1,"xp_skill":"farming","xp":5},
	"sprinkler_ring":{"name":"Aspersor de anel", "category":"crafting", "ingredients":{"iron":2,"copper":1,"stone":2}, "output_item":"sprinkler_ring","output_amount":1,"xp_skill":"farming","xp":5},
	"stew":{"name":"Ensopado do vale","category":"cooking","ingredients":{"turnip":1,"herb":1},"output_item":"stew","output_amount":1,"xp_skill":"farming","xp":5},
	"gear":{"name":"Engrenagem antiga","category":"crafting","ingredients":{"iron":3,"wood":2},"output_item":"gear","output_amount":1,"xp_skill":"farming","xp":5},
	"seed":{"name":"Separar sementes de nabo","category":"seeds","ingredients":{"turnip":1},"output_item":"seed","output_amount":3,"xp_skill":"farming","xp":5},
	"carrot_soup":{"name":"Sopa de cenoura","category":"cooking","ingredients":{"carrot":1,"herb":1},"output_item":"carrot_soup","output_amount":1,"xp_skill":"farming","xp":5},
	"grilled_fish":{"name":"Peixe com milho","category":"cooking","ingredients":{"fish":1,"corn":1},"output_item":"grilled_fish","output_amount":1,"xp_skill":"farming","xp":5},
	"omelet":{"name":"Omelete de ervas","category":"cooking","ingredients":{"egg":1,"milk":1,"herb":1},"output_item":"omelet","output_amount":1,"xp_skill":"farming","xp":5}
}
const FOOD_STRENGTH := {"post_food":18,"stew":50,"turnip":15,"fish":15,"herb":15,"egg":15,"milk":15,"carrot":15,"tomato":15,"corn":15,"pumpkin":15,"moonberry":15,"apple":20,"apple_compote":40,"carrot_soup":35,"grilled_fish":60,"omelet":45}

static func ids() -> Array[String]:
	var result: Array[String]=[]
	for id: String in RECIPES: result.append(id)
	return result

static func definition(recipe_id: String) -> Dictionary:
	if not RECIPES.has(recipe_id): return {}
	var data: Dictionary=RECIPES[recipe_id].duplicate(true)
	data.id=recipe_id
	return data

## Seasonal snacks restore the same total at the same price. The split is
## deliberately distinct. Players can see all three values before they buy.
const SEASONAL_FOOD: Dictionary = {
	"linen_food":{"health":12,"energy":24,"hunger":18,"buff_seconds":0},
	"boats_food":{"health":20,"energy":16,"hunger":18,"buff_seconds":0},
	"stones_food":{"health":8,"energy":20,"hunger":26,"buff_seconds":0},
	"broth_food":{"health":26,"energy":8,"hunger":20,"buff_seconds":0},
}

static func food(item: String) -> Dictionary:
	if SEASONAL_FOOD.has(item):
		return SEASONAL_FOOD[item]
	if not FOOD_STRENGTH.has(item): return {}
	var strength: int=FOOD_STRENGTH[item]
	return {"health":strength,"energy":strength,"hunger":strength,"buff_seconds":180 if item=="stew" else 0}
