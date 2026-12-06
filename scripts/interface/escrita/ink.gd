extends RefCounted
## A sheet inside the binding. Use at the native size of the game's lettering.
const A = preload("res://scripts/interface/atelier.gd")
const W = preload("res://scripts/ui_components.gd")
const Press = preload("res://scripts/interface/postcard.gd")
const PRINT = preload("res://assets/art/interface/escrita/capitulos.png")
const STAMPS=preload("res://assets/art/interface/escrita/selos.png")
const IMPRESSIONS=[&"cake",&"festival",&"bookmark",&"letter",&"receipt",&"gift",&"heart",&"blossom",&"clock"]
static var _stamps:Dictionary
const PRINT_COUNT = 18
const INK = Color("362921")
const FADED = Color("5c4842")
const RED = Color("833b26")
const MOSS = Color("284944")
static var _plates:Array[AtlasTexture]

static func token(id:StringName)->Texture2D:
	if not _stamps.has(id):
		var index:=IMPRESSIONS.find(id)
		if index<0:return null
		var plate:=AtlasTexture.new()
		plate.atlas=STAMPS
		plate.region=Rect2(46*(index%3)+2,46*(index/3)+2,42,42)
		plate.filter_clip=true
		_stamps[id]=plate
	return _stamps[id]

static func chapter(index:int)->Texture2D:
	if _plates.is_empty():
		for i:int in PRINT_COUNT:
			var plate:=AtlasTexture.new()
			plate.atlas=PRINT
			plate.region=Rect2(100*(i%6)+2,100*(i/6)+2,96,96)
			plate.filter_clip=true
			_plates.append(plate)
	return _plates[clampi(index,0,PRINT_COUNT-1)]

static func notices(ui:CanvasLayer)->void:
	ui.screen_footer.set_meta("page_hint",ui._footer_text())
	ui.screen_footer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	ui._refresh_toast_visibility()

static func code(parent:Control,value:String,size_:int=12,tint:Color=RED)->Label:
	var line:=A.emphasis(W.label(value,size_,tint,true))
	parent.add_child(line)
	return line

static func title(parent:Control,value:String,size_:int=21)->Label:
	var line:=A.title(W.label(value,size_,INK,true))
	parent.add_child(line)
	return line

static func body(parent:Control,value:String,size_:int=15,tint:Color=INK)->Label:
	var line:=W.label(value,size_,tint,true)
	parent.add_child(line)
	return line

static func rule(parent:Control,tint:Color=Color(0.40,0.18,0.075,0.32))->void:
	var stripe:=ColorRect.new()
	stripe.mouse_filter=Control.MOUSE_FILTER_IGNORE
	stripe.custom_minimum_size.y=1
	stripe.color=tint
	parent.add_child(stripe)

## Build a long stack of illustrated sheets outside the active tree. Once
## complete, one mount inherits the theme and requests a single layout pass.
static func stack()->VBoxContainer:
	var list:=VBoxContainer.new()
	list.add_theme_constant_override("separation",7)
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	return list

static func surface(parent:Control,skin:StringName=&"paper",margin:=12)->PanelContainer:
	var leaf:=PanelContainer.new()
	leaf.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	leaf.add_theme_stylebox_override("panel",A.frame(skin,margin))
	parent.add_child(leaf)
	return leaf

static func icon(parent:Control,texture:Texture2D,side:int)->TextureRect:
	var image:=W.icon(texture,side)
	image.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	image.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	parent.add_child(image)
	return image

static func stamp(button:Button,icon_:StringName,size_:=26)->void:
	button.icon=A.emblem(icon_,size_<=26)
	button.add_theme_constant_override("icon_max_width",size_)
	button.add_theme_constant_override("h_separation",6)
	button.add_theme_font_size_override("font_size",15)
	button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button.alignment=HORIZONTAL_ALIGNMENT_LEFT
