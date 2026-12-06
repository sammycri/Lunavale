extends SceneTree
## Checks the item presentation contract against real sell/eat behavior and
## source alpha, rather than approving art because paths merely exist.
const Catalog := preload("res://scripts/item_catalog.gd")
const State := preload("res://scripts/game_state.gd")
const ContentData := preload("res://scripts/content.gd")
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)

func _run() -> void:
	var game=State.new()
	var ids: Array[String]=Catalog.ids()
	_check(ids.size()==ContentData.ITEMS.size(),"Catalog must contain exactly the actual inventory item set")
	for id: String in ContentData.ITEMS:
		var meta: Dictionary=Catalog.metadata(id)
		_check(ids.has(id) and not meta.is_empty(),"Missing inventory item: "+id)
		if meta.is_empty(): continue
		_check(meta.name==ContentData.ITEMS[id].name and meta.price==ContentData.ITEMS[id].price,"Catalog name or sell value drifted from gameplay: "+id)
		_check(Catalog.CATEGORY_NAMES.has(meta.category) and not str(meta.description).is_empty() and not str(meta.usage).is_empty(),"Item lacks meaningful details: "+id)
		_check(meta.icon is Texture2D and Catalog.texture(id)==meta.icon,"Item icon is missing or recreated on each read: "+id)
		game.inventory={id:1}
		game.hp=10.0
		game.energy=10.0
		game.hunger=10.0
		game.food_buff=0.0
		var consumed: bool=game.eat(id)
		_check(consumed==bool(meta.consumable),"Consumable badge disagrees with actual Game.eat: "+id)
		if consumed:
			_check(is_equal_approx(game.hp-10.0,float(meta.restore_amount)) and is_equal_approx(game.energy-10.0,float(meta.restore_energy)) and is_equal_approx(game.hunger-10.0,float(meta.restore_hunger)),"Restoration metadata disagrees with actual use: "+id)
			if not id.ends_with("_food"):
				_check(meta.restore_amount==meta.restore_energy and meta.restore_amount==meta.restore_hunger,"Changed the strength of an ordinary food: "+id)
		game.inventory={id:1}
		game.money=0
		var sold: bool=game.sell(id)
		_check(sold==bool(meta.sellable),"Sell action visibility disagrees with actual Game.sell: "+id)
		_check(game.money==(int(meta.price) if sold else 0),"Displayed unit value disagrees with sale: "+id)
		if bool(meta.protected): _check(game.count(id)==1,"Narrative item was consumed by the sale check: "+id)
	var expected_tools: Array[String]=["hoe","seed","watering","pickaxe","sword","rod","net"]
	_check(Catalog.tool_ids()==expected_tools,"Hotbar slot order drifted from the seven gameplay tools")
	for slot in range(expected_tools.size()):
		var id: String=expected_tools[slot]
		for tier in range(4):
			var meta: Dictionary=Catalog.metadata(id,tier)
			_check(meta.tool_slot==slot and meta.icon is Texture2D,"Missing hotbar icon or incorrect slot for %s tier %d" % [id,tier])
			_check(not str(meta.usage).is_empty(),"Tool must explain its actual use: "+id)
	_check(Catalog.metadata("unknown_item").is_empty() and Catalog.texture("unknown_item")==null,"Unknown IDs must not become fictional items or placeholder icons")
	_audit_atlas()
	game.free()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d item catalog checks; %d failures." % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _audit_atlas() -> void:
	var definition: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Catalog.ATLAS_DEFINITIONS))
	var source:=Image.new()
	source.load_png_from_buffer(FileAccess.get_file_as_bytes("res://assets/art/items_v4/items_atlas.png"))
	_check(not source.is_empty() and source.has_mipmaps()==false,"Icon source atlas must load at its original resolution")
	_check(source.get_format()==Image.FORMAT_RGBA8,"Generated icons need real alpha transparency")
	var regions: Array[Rect2i]=[]
	for id: String in definition.entries:
		var raw: Array=definition.entries[id].rect
		var region:=Rect2i(raw[0],raw[1],raw[2],raw[3])
		_check(Rect2i(Vector2i.ZERO,source.get_size()).encloses(region),"Icon crop extends outside source: "+id)
		for other: Rect2i in regions: _check(not region.intersects(other),"Icon crops overlap and can leak neighboring objects: "+id)
		regions.append(region)
		var visible:=0
		var transparent:=0
		var border_peak:=0.0
		for y in range(region.position.y,region.end.y):
			for x in range(region.position.x,region.end.x):
				var alpha: float=source.get_pixel(x,y).a
				if alpha>0.5: visible+=1
				if alpha<0.01: transparent+=1
				if x==region.position.x or x==region.end.x-1 or y==region.position.y or y==region.end.y-1: border_peak=maxf(border_peak,alpha)
		_check(visible>100 and transparent>100,"Icon crop is empty or lost its transparent silhouette: "+id)
		_check(border_peak<0.08,"Opaque content touches a crop boundary: "+id)
		var icon: AtlasTexture=Catalog.texture(id)
		_check(icon.filter_clip and icon.region==Rect2(region),"Runtime icon must use the measured isolated source region: "+id)
