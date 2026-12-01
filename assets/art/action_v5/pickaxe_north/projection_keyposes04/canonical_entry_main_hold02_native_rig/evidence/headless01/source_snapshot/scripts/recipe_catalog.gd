class_name RecipeCatalog
extends RefCounted
## A craft amount is a number of complete batches, not the number of outputs.
const RECIPES := {
	"stew":{"name":"Ensopado do vale","category":"cooking","ingredients":{"turnip":1,"herb":1},"output_item":"stew","output_amount":1,"xp_skill":"farming","xp":5},
	"gear":{"name":"Engrenagem antiga","category":"crafting","ingredients":{"iron":3,"wood":2},"output_item":"gear","output_amount":1,"xp_skill":"farming","xp":5},
	"seed":{"name":"Separar sementes de nabo","category":"seeds","ingredients":{"turnip":1},"output_item":"seed","output_amount":3,"xp_skill":"farming","xp":5},
	"carrot_soup":{"name":"Sopa de cenoura","category":"cooking","ingredients":{"carrot":1,"herb":1},"output_item":"carrot_soup","output_amount":1,"xp_skill":"farming","xp":5},
	"grilled_fish":{"name":"Peixe com milho","category":"cooking","ingredients":{"fish":1,"corn":1},"output_item":"grilled_fish","output_amount":1,"xp_skill":"farming","xp":5},
	"omelet":{"name":"Omelete de ervas","category":"cooking","ingredients":{"egg":1,"milk":1,"herb":1},"output_item":"omelet","output_amount":1,"xp_skill":"farming","xp":5}
}
const FOOD_STRENGTH := {"stew":50,"turnip":15,"fish":15,"herb":15,"egg":15,"milk":15,"carrot":15,"tomato":15,"corn":15,"pumpkin":15,"moonberry":15,"carrot_soup":35,"grilled_fish":60,"omelet":45}

static func ids() -> Array[String]:
	var result: Array[String]=[]
	for id: String in RECIPES: result.append(id)
	return result

static func definition(recipe_id: String) -> Dictionary:
	if not RECIPES.has(recipe_id): return {}
	var data: Dictionary=RECIPES[recipe_id].duplicate(true)
	data.id=recipe_id
	return data

static func food(item: String) -> Dictionary:
	if not FOOD_STRENGTH.has(item): return {}
	var strength: int=FOOD_STRENGTH[item]
	return {"health":strength,"energy":strength,"hunger":strength,"buff_seconds":180 if item=="stew" else 0}
