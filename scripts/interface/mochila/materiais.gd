extends RefCounted
## Shared small leather goods produced for the campaign inventory and its annexes.
## Original artwork is packed once at native sizes, with no runtime extraction.
const Reader:=preload("res://scripts/interface/mochila/leitura.gd")
const Style := preload("res://scripts/interface/atelier.gd")
const UI := preload("res://scripts/ui_components.gd")
const SHEET := preload("res://assets/art/interface/mochila/estojo.png")
const CRAFTS:=["combat","farming","mining","fishing","nature","protection"]
const CASES := ["mochila","bau","cozinha","campo","reserva","venda"]
const TEXTILES := ["forro","couro","bolso","ficha","esmalte","madeira"]
const INK:=Style.CHARCOAL
const SOFT:=Color("594534")
const RUBRIC:=Color("7d3e24")
const TEAL:=Color("19474a")
const CREAM:=Style.INK
const GOLD:=Color("f9d799")
const SEAM:=Color("ac8351")
const SLOT_NUMBER:=Color("ffdfa2")
static var _images:Dictionary={}
static var _boxes:Dictionary={}
static var _empty:StyleBoxEmpty

static func blank()->StyleBoxEmpty:
	if not _empty:_empty=StyleBoxEmpty.new()
	return _empty

static func insignia(kind:String,size:int=40)->Texture2D:
	var idx:=CASES.find(kind)
	if idx<0:return null
	var rect:Rect2
	match size:
		24:rect=Rect2(idx*24,168,24,24)
		64:rect=Rect2(idx*64,64,64,64)
		96:rect=Rect2((idx%4)*96,192+96*floori(idx/4.0),96,96)
		_:rect=Rect2(idx*40,128,40,40)
	return region(rect)

static func insignia_oficio(id:String,size:int=32)->Texture2D:
	var idx:=CRAFTS.find(id)
	if idx<0:return null
	var rect:=Rect2(192+idx*32,288,32,32) if size==32 else Rect2(192+idx*24,320,24,24)
	return region(rect)

static func region(rect:Rect2)->Texture2D:
	if not _images.has(rect):
		var texture:=AtlasTexture.new()
		texture.atlas=SHEET
		texture.region=rect
		texture.filter_clip=true
		_images[rect]=texture
	return _images[rect]

static func lining(kind:String,pad:int,tint:Color=Color.WHITE)->StyleBoxTexture:
	var idx:=TEXTILES.find(kind)
	assert(idx>=0)
	var key:=Vector3i(idx,pad,hash(tint))
	if not _boxes.has(key):
		var tex:=StyleBoxTexture.new()
		tex.texture=SHEET
		tex.region_rect=Rect2(64*idx,0,64,64)
		tex.modulate_color=tint
		for side:Side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
			tex.set_texture_margin(side,8)
			tex.set_content_margin(side,pad)
		tex.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		tex.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		_boxes[key]=tex
	return _boxes[key]

static func panel(parent:Control,kind:String,pad:int,stretch:=1.0)->VBoxContainer:
	var outer:=PanelContainer.new()
	outer.add_theme_stylebox_override("panel",lining(kind,pad))
	outer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	outer.size_flags_vertical=Control.SIZE_EXPAND_FILL
	outer.size_flags_stretch_ratio=stretch
	outer.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(outer)
	var box:=UI.vertical(outer,5)
	box.size_flags_vertical=Control.SIZE_EXPAND_FILL
	return box

static func text(title:String,size:int,color:=INK,heading:=false,wrap:=true)->Label:
	var node:=UI.label(title,size,color,wrap)
	node.add_theme_font_override("font",Style.heading_font() if heading else Style.body_font())
	node.add_theme_constant_override("line_spacing",0)
	return node

static func action(title:String,callback:Callable,height:int=36,emblem:Texture2D=null)->Button:
	var button:=UI.action(title,callback,Vector2(0,height))
	button.add_theme_font_override("font",Style.body_font())
	button.add_theme_color_override("font_color",CREAM)
	button.add_theme_color_override("font_hover_color",Color.WHITE)
	button.add_theme_color_override("font_focus_color",Color.WHITE)
	button.add_theme_color_override("font_pressed_color",GOLD)
	button.add_theme_color_override("font_disabled_color",Color("d1c8b9"))
	for key in ["normal","hover","pressed","hover_pressed","disabled"]:
		var tint:Color=Color(1.15,1.19,1.12) if key=="hover" else Color(0.72,0.73,0.74) if key=="pressed" else Color(0.72,0.69,0.67) if key=="disabled" else Color.WHITE
		button.add_theme_stylebox_override(key,lining("esmalte",5,tint))
	button.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if emblem:
		button.icon=emblem
		button.add_theme_constant_override("icon_max_width",24)
	return button

static func reading(parent:Node,paper:=true)->ScrollContainer:
	var scroll:=Reader.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	scroll.accessibility_name="Ler a ficha" if paper else "Ver mais posições"
	scroll.scroll_deadzone=11
	var bar:=scroll.get_v_scroll_bar()
	var channel:=UI.box(Color(0,0,0,0.08) if paper else Color(0,0,0,0.17),Color.TRANSPARENT,2)
	var bead:=UI.box(SEAM if paper else Style.BRASS,Color("81604c") if paper else Color("a7804b"),3)
	bar.add_theme_stylebox_override("scroll",channel)
	bar.add_theme_stylebox_override("scroll_focus",channel)
	bar.add_theme_stylebox_override("grabber",bead)
	bar.add_theme_stylebox_override("grabber_highlight",bead)
	bar.add_theme_stylebox_override("grabber_pressed",bead)
	return scroll

static func rule(parent:Node)->void:
	var line:=ColorRect.new()
	line.color=Color(0.38,0.24,0.15,0.34)
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.custom_minimum_size.y=1
	parent.add_child(line)

static func number(n:int)->String:
	var s:=str(n)
	var k:=s.length()-3
	while k>0:
		s=s.insert(k,".")
		k-=3
	return s

static func pocket_number(n:int)->String:
	if n<1000:return str(n)
	if n<1000000:return "%dk"%floori(n/1000.0)
	if n<1000000000:return "%dM"%floori(n/1000000.0)
	return "%dB"%floori(n/1000000000.0)

static func adjust_size(base:int,large:bool)->int:
	return roundi(base*1.2) if large else base

static func head(ui:CanvasLayer,emblem:String)->void:
	if ui.has_method("set_header_emblem"):ui.set_header_emblem(insignia(emblem,40))

static func width(ui:CanvasLayer)->float:
	return ui.safe_ui_rect().size.x

static func compact(ui:CanvasLayer)->bool:
	var rect:Rect2=ui.safe_ui_rect()
	return rect.size.y<446 or rect.size.x<800

static func use_large(ui:CanvasLayer)->bool:
	return ui.large_story_text

static func rendered_label(parent:Node,title:String,size:int,color:=INK,heading:=false)->Label:
	var label:=text(title,size,color,heading)
	parent.add_child(label)
	return label

static func coins(n:int)->String:
	return "1 ouro" if n==1 else number(n)+" ouros"
