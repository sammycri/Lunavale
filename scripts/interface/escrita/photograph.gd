extends RefCounted
## A photograph in the book is a small view of a place the speaker belongs to.
## Never use a future story location to identify a speaker before a reveal.
const A=preload("res://scripts/interface/atelier.gd")
const Portrait=preload("res://scripts/dialogue_portrait.gd")
const FACES=preload("res://assets/art/interface/escrita/retratos.png")
const CROPS=preload("res://scripts/interface/escrita/faces.gd").REGIONS
static var _faces:Dictionary
const PLACES=preload("res://assets/art/interface/escrita/lugares.png")
const Markers=preload("res://scripts/content.gd")
const TILES=["farm","town","forest","lake","marsh","stone","grove","mine","desk"]
static var _portraits:Dictionary
static var _home:Dictionary

static func bust(id:String,fallback:Texture2D=null)->Texture2D:
	if not CROPS.has(id):return fallback
	if not _faces.has(id):
		var print_=AtlasTexture.new()
		print_.atlas=FACES
		print_.region=CROPS[id]
		print_.filter_clip=true
		_faces[id]=print_
	return _faces[id]

static func place_for(id:String)->String:
	if _home.is_empty():
		for npc:Dictionary in Markers.NPCS:
			_home[npc.id]=npc.region
		_home["baltazar"]="desk"
		_home["amelia"]="desk"
	return str(_home.get(id,"farm"))

static func place(id:String)->Texture2D:
	if not _portraits.has(id):
		var tile:=AtlasTexture.new()
		tile.atlas=PLACES
		var n:=maxi(0,TILES.find(id))
		tile.region=Rect2(128*(n%3),128*(n/3),128,128)
		tile.filter_clip=true
		_portraits[id]=tile
	return _portraits[id]

static func frame(parent:Control,id:String,source:Texture2D,frames:Array[Dictionary]=[],name_:String="Photo",side:=100)->PanelContainer:
	var rim:=PanelContainer.new()
	rim.name="Photograph"
	rim.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	rim.add_theme_stylebox_override("panel",A.frame(&"walnut",8))
	rim.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(rim)
	var negative:=TextureRect.new()
	negative.name="Background"
	negative.texture=place(place_for(id))
	negative.self_modulate=Color(0.61,0.60,0.63)
	negative.custom_minimum_size=Vector2.ONE*side
	negative.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	negative.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	negative.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	negative.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rim.add_child(negative)
	var picture:TextureRect
	if frames.is_empty():
		picture=TextureRect.new()
		picture.texture=bust(id,source)
	else:
		var gesture:=Portrait.new()
		picture=gesture
	picture.name=name_
	picture.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
	rim.add_child(picture)
	# Enter the tree before enabling the gesture. Godot enables _process on
	# first entry even if play() had disabled it for a single still frame.
	if picture is Portrait:(picture as Portrait).play(frames)
	return rim
