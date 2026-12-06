extends RefCounted
## Illustrated spreads and specimens. This library has no game state.
const PAINTINGS:="res://assets/art/interface/mochila/folios.png"
const HABITATS:="res://assets/art/interface/mochila/ambientes.png"
const SITES:=["lake","marsh","aurora_pool","meadow"]
const PROVISIONS:="res://assets/art/interface/mochila/itens.png"
const ITEMS:=["copper_fitting","apple_compote","wood_bench","woven_rug","copper_lamp","apple","compost","sprinkler_cross","sprinkler_ring","axe","woodland_seed","coin"]
const VIEWS:=["chest","journal","parcel"]
const SPECIMENS:=["bug_borboleta_manteiga","bug_borboleta_nabo","bug_borboleta_vitral","bug_borboleta_musgo","bug_borboleta_orvalho","bug_borboleta_quartzo","bug_vagalume_lago","bug_vagalume_azul"]
static var cache:Dictionary={}

static func get_art(id:String)->Texture2D:
	if cache.has(id):return cache[id]
	var idx:=VIEWS.find(id)
	var rect:Rect2
	var page:=PAINTINGS
	if idx>=0:rect=Rect2(0,idx*124,560,124)
	elif id in SITES:
		page=HABITATS
		rect=Rect2(0,80*SITES.find(id),480,80)
	else:
		idx=ITEMS.find(id)
		if idx>=0:
			page=PROVISIONS
			rect=Rect2((idx%4)*64,64*floori(idx/4.0),64,64)
		else:
			idx=SPECIMENS.find(id)
			if idx<0:return null
			rect=Rect2(64*idx,376,64,48)
	var tex:=AtlasTexture.new()
	tex.atlas=load(page)
	tex.region=rect
	tex.filter_clip=true
	cache[id]=tex
	return tex

static func photo(parent:Control,id:String,h:int,alt:String="")->TextureRect:
	var picture:=TextureRect.new()
	picture.name="Frontispiece"
	picture.accessibility_name=alt
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	picture.custom_minimum_size=Vector2(10,h)
	picture.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	picture.texture=get_art(id)
	parent.add_child(picture)
	return picture
