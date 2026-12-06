extends RefCounted
## Materials common to the valley's field equipment, printed pages and signage.
const INK := Color("f8edd1")
const PAPER := Color("f3dfb7")
const CHARCOAL := Color("362b29")
const BRASS := Color("ebbc71")
const TEAL := Color("21434a")
const MUTED := Color("cccfbe")
const OXIDE := Color("974830")
const WALNUT := Color("593e32")

const TITLE_FACE := preload("res://assets/fonts/atelier/Fraunces.ttf")
const READING_FACE := preload("res://assets/fonts/atelier/AtkinsonNext.ttf")
const SIGNS := preload("res://assets/fonts/lunavale_symbols.ttf")
static var _title_font:FontVariation
static var _text_font:FontVariation
static var _medium_font:FontVariation

static func heading_font() -> Font:
	if not _title_font:
		_title_font=FontVariation.new()
		_title_font.base_font=TITLE_FACE
		_title_font.variation_opentype={"weight":570.0,0x6f70737a:26.0,0x534f4654:40.0,0x574f4e4b:0.0} # opsz, SOFT, WONK
		_title_font.fallbacks=[SIGNS]
	return _title_font

static func body_font() -> Font:
	if not _text_font:
		_text_font=_weight(455)
	return _text_font

static func button_font() -> Font:
	if not _medium_font:
		_medium_font=_weight(575)
	return _medium_font

static func _weight(weight:int)->FontVariation:
	var font:=FontVariation.new()
	font.base_font=READING_FACE
	font.variation_opentype={"weight":weight}
	font.fallbacks=[SIGNS]
	return font

const Atlas:=preload("res://assets/art/interface/atelier/materiais.png")
const Cells:=preload("res://scripts/interface/regions.gd").CELLS
const EDGES:={&"enamel":15, &"paper":10, &"cloth":21, &"canvas":12, &"walnut":14,
	&"moss":24, &"slate":17, &"leather":17, &"keyTeal":6, &"keyAmber":6, &"keyPaper":6, &"keyWood":6}
const SIDES:=[SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM,SIDE_LEFT]
const LABEL_LIGHT:=Color("fff3d6")
const LABEL_DARK:=Color("38231d")
const LABEL_QUIET:=Color("d4d1c1")
const BRIGHT:=Color("fff6c6")
const FACE_DARK:=Color("142c33")
const STEEL:=Color("6a8990")
const METAL:=Color("c9985f")
static var _emblems:Dictionary
static var _frames:Dictionary
static var _themes:Dictionary
static var _focus:StyleBoxFlat
static var _disabled:StyleBoxTexture

## Shared immutable boxes. Duplicate before overriding their color or padding.
static func frame(kind:StringName, pad:int=0)->StyleBox:
	assert(EDGES.has(kind))
	var id:=StringName("%s.%d"%[kind,pad])
	if not _frames.has(id):
		var box:=StyleBoxTexture.new()
		box.texture=Atlas
		box.region_rect=Cells[kind]
		for side:Side in SIDES:
			box.set_texture_margin(side,EDGES[kind])
			box.set_content_margin(side,pad)
		box.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		box.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		_frames[id]=box
	return _frames[id]

static func emblem(kind:StringName,small:=false)->Texture2D:
	if small:kind=StringName(str(kind)+"Small")
	if not Cells.has(kind):return null
	if not _emblems.has(kind):
		var stamp:=AtlasTexture.new()
		stamp.atlas=Atlas
		stamp.region=Cells[kind]
		stamp.filter_clip=true
		_emblems[kind]=stamp
	return _emblems[kind]

static func flat(fill:Color,edge:Color=Color.TRANSPARENT,pad:=0,thickness:=1,radius:=2)->StyleBoxFlat:
	var box:=StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=edge
	box.set_border_width_all(thickness)
	box.set_corner_radius_all(radius)
	box.corner_detail=1
	box.anti_aliasing=false
	for side:Side in SIDES:box.set_content_margin(side,pad)
	return box

static func focus_box()->StyleBoxFlat:
	if not _focus:
		_focus=flat(Color.TRANSPARENT,BRIGHT,0,2,3)
		_focus.draw_center=false
		_focus.shadow_color=Color("432a1ad9")
		_focus.shadow_size=1
	return _focus

static func disabled_box()->StyleBoxTexture:
	if not _disabled:
		_disabled=frame(&"keyTeal",4).duplicate() as StyleBoxTexture
		_disabled.modulate_color=Color("979fa0")
	return _disabled

static func text_on(key:StringName)->Color:
	return LABEL_DARK if key in [&"keyAmber",&"keyPaper"] else LABEL_LIGHT

static func shell_theme(tone:StringName=&"keyTeal")->Theme:
	if _themes.has(tone):return _themes[tone]
	var t:=Theme.new()
	t.default_font=body_font()
	t.default_font_size=16
	for kind:StringName in [&"Label",&"LineEdit",&"TooltipLabel",&"PopupMenu",&"TabBar",&"ItemList",&"TextEdit"]:
		t.set_font(&"font",kind,body_font())
		t.set_color(&"font_color",kind,INK)
	t.set_font(&"normal_font",&"RichTextLabel",body_font())
	for kind:StringName in [&"Button",&"OptionButton",&"MenuButton",&"CheckButton",&"CheckBox"]:
		t.set_font(&"font",kind,button_font())
		var base:=tone
		if kind==&"CheckButton" or kind==&"CheckBox":base=&"keyTeal"
		t.set_stylebox(&"normal",kind,frame(base,4))
		t.set_stylebox(&"hover",kind,frame(&"keyPaper",4))
		t.set_stylebox(&"pressed",kind,frame(&"keyAmber",4))
		t.set_stylebox(&"hover_pressed",kind,frame(&"keyAmber",4))
		t.set_stylebox(&"disabled",kind,disabled_box())
		t.set_stylebox(&"focus",kind,focus_box())
		t.set_color(&"font_color",kind,text_on(base))
		t.set_color(&"font_focus_color",kind,text_on(base))
		t.set_color(&"font_disabled_color",kind,LABEL_QUIET)
		for state:StringName in [&"font_hover_color",&"font_pressed_color",&"font_hover_pressed_color"]:
			t.set_color(state,kind,LABEL_DARK)
	t.set_stylebox(&"panel",&"PopupMenu",frame(&"enamel",8))
	t.set_stylebox(&"hover",&"PopupMenu",frame(&"keyPaper",4))
	t.set_color(&"font_hover_color",&"PopupMenu",LABEL_DARK)
	t.set_stylebox(&"normal",&"LineEdit",flat(FACE_DARK,STEEL,6))
	t.set_stylebox(&"focus",&"LineEdit",focus_box())
	t.set_color(&"caret_color",&"LineEdit",BRASS)
	for scroller:StringName in [&"VScrollBar",&"HScrollBar"]:
		t.set_stylebox(&"scroll",scroller,flat(Color("322f31"),Color("836f58"),3))
		t.set_stylebox(&"scroll_focus",scroller,focus_box())
		t.set_stylebox(&"grabber",scroller,flat(METAL,Color("f3c98c"),4))
		t.set_stylebox(&"grabber_highlight",scroller,flat(BRASS,INK,4))
		t.set_stylebox(&"grabber_pressed",scroller,flat(INK,BRASS,4))
	for slider:StringName in [&"HSlider",&"VSlider"]:
		t.set_icon(&"grabber",slider,emblem(&"knob",true))
		t.set_icon(&"grabber_highlight",slider,emblem(&"activeKnob",true))
		t.set_icon(&"grabber_disabled",slider,emblem(&"coldKnob",true))
		t.set_stylebox(&"slider",slider,flat(FACE_DARK,METAL,3))
		t.set_stylebox(&"grabber_area",slider,flat(BRASS,Color("fdedbe"),3))
		t.set_stylebox(&"grabber_area_highlight",slider,flat(BRASS,INK,3))
	for state:String in ["checked","unchecked"]:
		var cap:=emblem(&"on" if state=="checked" else &"off") as AtlasTexture
		var crop:=cap.duplicate() as AtlasTexture
		crop.region=Rect2(cap.region.position+Vector2(0,9),Vector2(42,24))
		t.set_icon(state,&"CheckButton",crop)
		t.set_icon(state+"_disabled",&"CheckButton",crop)
	_themes[tone]=t
	return t

static func action_key(button:Button,tone:StringName,pad:=4)->void:
	button.add_theme_stylebox_override("normal",frame(tone,pad))
	button.add_theme_color_override("font_color",text_on(tone))
	button.add_theme_color_override("font_focus_color",text_on(tone))

static func title(label:Label)->Label:
	label.add_theme_font_override("font",heading_font())
	return label

static func emphasis(label:Label)->Label:
	label.add_theme_font_override("font",button_font())
	return label
