extends SceneTree
## Reachability in the distribution asset graph, without making a package.
const FestivalScore := preload("res://scripts/festivals/sound.gd")
const Inventory := preload("res://addons/lunavale_export/release_inventory.gd")
const Atlas := preload("res://scripts/festivals/atlas.gd")
const Art := preload("res://scripts/festivals/illustrations.gd")
const Catalog := preload("res://scripts/festivals/catalog.gd")
const Content := preload("res://scripts/content.gd")
const Recipes := preload("res://scripts/recipe_catalog.gd")
var checks:=0
var failures:=0


func expect(ok: bool, msg: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)


func _initialize() -> void:
	var manifest:=Inventory.collect()
	expect(manifest.has(FestivalScore.BANK),"Missing valley sound bank")
	for path: String in FestivalScore.SCORES.values():
		expect(manifest.has(path),"Missing festival music "+path)
	for path: String in FestivalScore.PLACES.values():
		expect(manifest.has(path),"Missing festival environment "+path)
	for group: Array in FestivalScore.Materials.TAKES.values():
		for path: String in group:
			expect(manifest.has(path),"Missing festival effect "+path)
	var vram:=0
	for sheet_id: String in Atlas.SHEETS:
		var sheet: String=Atlas.SHEETS[sheet_id]
		expect(manifest.has(sheet),"Release inventory missing "+sheet)
		var tex:Texture2D=load(sheet)
		expect(tex!=null,"Missing texture "+sheet)
		if tex: vram+=tex.get_width()*tex.get_height()*4
	for id: String in Atlas.SPRITES:
		var part:=Art.texture(id) as AtlasTexture
		expect(part!=null,"Missing sprite "+id)
		if part:
			expect(part.region.has_area() and Rect2(Vector2.ZERO,part.atlas.get_size()).encloses(part.region),"Invalid crop "+id)
			expect(Art.texture(id)==part,"Resource decoded twice "+id)
	for id: String in Catalog.ids():
		for what: String in ["piece","food","keepsake","open","sleep","market","market_sleep","desk"]:
			expect(Art.has(id+"_"+what),"Missing festival art "+id+"_"+what)
		var food: String=Catalog.get_event(id).market.food
		expect(Content.ITEMS.has(food) and Recipes.food(food).size()>0,"Invalid seasonal food "+food)
		expect(Content.ITEMS[food].price<Catalog.FOOD_PRICE,"No profit from reselling snacks "+food)
	print("Festival inventory · %d sheets · %d sprites · %d bytes RGBA8 · %d checks · %d failures" % [Atlas.SHEETS.size(),Atlas.SPRITES.size(),vram,checks,failures])
	quit(0 if failures==0 else 1)
