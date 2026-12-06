extends RefCounted
## A printed panorama from this region, or its interior's parent region.
## Up to four recently consulted sheets, bounded to 2.01 MiB of RGBA pixels.
const PLACES:=["farm","town","lake","forest","grove","marsh","stone","aurora","abyss","sanctuaries"]
const DETAILS={
	&"leaf":["sanctuaries",0],&"water":["sanctuaries",1],&"echo":["sanctuaries",2],
	&"living":["shelter",0],&"garden":["shelter",1],&"companion":["shelter",2],&"meal":["shelter",3],
	&"log":["finds",0],&"lift":["finds",1],&"crystal":["finds",2],&"survey":["finds",3],
	&"school":["notes",0],&"herbarium":["notes",1],&"freight":["notes",2],&"stars":["notes",3],
	&"sound":["dials",0],&"display":["dials",1],&"inputs":["dials",2],&"reader":["dials",3],
	&"bed":["hearth",0],&"home":["hearth",1],&"mail":["hearth",2],&"computer":["hearth",3],
	&"market":["workshop",0],&"forge":["workshop",1],&"bench":["workshop",2],&"kitchen":["workshop",3],
	&"stairs":["valley",0],&"coop":["valley",1],&"seeds":["valley",2],&"album":["valley",3],
}
const SHRINES:=["leaves_shrine","water_shrine","echo_shrine"]
const SIZE:=Vector2(410,80)
const FILE:="res://assets/art/interface/atelier/vistas/%s.png"
const LIMIT=4
static var _prints:Dictionary
static var _recent:Array[String]=[]
static var _shade:GradientTexture2D

static func source(key:String)->String:
	if key not in PLACES:return ""
	return FILE%key

static func edition(region:String,exterior:String,season:int,depth:int,abyss:bool)->Dictionary:
	if SHRINES.has(region):
		return {"key":"sanctuaries","face":SHRINES.find(region)}
	if region=="mine":
		var stage:=clampi((depth-1)/6,0,3) if abyss else clampi((depth-1)/3,0,3)
		return {"key":"abyss" if abyss else "aurora","face":stage}
	var plate:=region if region in PLACES else exterior if exterior in PLACES else "town"
	return {"key":plate,"face":clampi(season,0,3)}

static func choose(data:Dictionary)->Texture2D:
	var plate:=edition(data.get("region","farm"),data.get("exterior",""),int(data.get("season",0)),int(data.get("depth",1)),data.get("endless",false))
	return _use(plate.key,plate.face)

static func object(id:StringName)->Texture2D:
	if not DETAILS.has(id):return null
	var entry:Array=DETAILS[id]
	return _use(entry[0],entry[1])

static func _use(key:String,index:int)->Texture2D:
	if _prints.has(key):_recent.erase(key)
	else:
		if _recent.size()>=LIMIT:_prints.erase(_recent.pop_front())
		var sheet:=load(FILE%key) as Texture2D
		_prints[key]=[]
		for face:int in 4:
			var strip:=AtlasTexture.new()
			strip.atlas=sheet
			strip.region=Rect2(Vector2(0,face*SIZE.y),SIZE)
			strip.filter_clip=true
			_prints[key].append(strip)
	_recent.push_back(key)
	return _prints[key][index]

static func clear_prints()->void:
	_prints.clear()
	_recent.clear()

static func sheets()->PackedStringArray:
	var paths:=PackedStringArray()
	for key:String in PLACES:paths.append(FILE%key)
	for key:StringName in DETAILS:
		var path:=FILE%DETAILS[key][0]
		if not paths.has(path):paths.append(path)
	return paths

static func banner(parent:Control,id:StringName,text:String,height:=55)->Control:
	var frame:=Control.new()
	frame.custom_minimum_size.y=height
	frame.clip_contents=true
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(frame)
	mount(frame,object(id))
	var label:=Label.new()
	frame.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_left=12
	label.text=text
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",preload("res://scripts/interface/atelier.gd").heading_font())
	label.add_theme_font_size_override("font_size",20)
	label.add_theme_constant_override("outline_size",3)
	label.add_theme_color_override("font_outline_color",Color("171b22ae"))
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	return frame

static func shade()->GradientTexture2D:
	if not _shade:
		var dusk:=Gradient.new()
		dusk.offsets=PackedFloat32Array([0.0,0.25,0.46,0.78,1.0])
		dusk.colors=PackedColorArray([Color(0.047,0.11,0.13,0.96),Color(0.059,0.11,0.13,0.84),Color(0.052,0.09,0.12,0.53),Color(0.07,0.12,0.14,0.08),Color(0,0,0,0)])
		_shade=GradientTexture2D.new()
		_shade.gradient=dusk
		_shade.width=192
		_shade.height=2
		_shade.fill_from=Vector2.ZERO
		_shade.fill_to=Vector2.RIGHT
	return _shade

static func mount(parent:Control,texture:Texture2D,obscure:=true)->TextureRect:
	var illustration:=TextureRect.new()
	illustration.name="Illustration"
	illustration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	illustration.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	illustration.mouse_filter=Control.MOUSE_FILTER_IGNORE
	illustration.texture=texture
	parent.add_child(illustration)
	illustration.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if obscure:
		var tint:=TextureRect.new()
		tint.name="Tint"
		tint.texture=shade()
		tint.mouse_filter=Control.MOUSE_FILTER_IGNORE
		tint.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		illustration.add_child(tint)
		tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return illustration
