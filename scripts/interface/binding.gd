extends RefCounted
## Builds the menu binding. Every page keeps its own content and callbacks.
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")
# Material, maker's mark, key cap. Specific page bodies may add their own emblem.
const SHELLS:={
	"book":[&"moss",&"crest",&"keyTeal"],
	"pause":[&"enamel",&"crest",&"keyTeal"],
	"inventory":[&"leather",&"bag",&"keyTeal"],
	"sale":[&"walnut",&"market",&"keyTeal"],
	"storage":[&"walnut",&"bag",&"keyTeal"],
	"reserve":[&"leather",&"mail",&"keyTeal"],
	"kitchen":[&"walnut",&"home",&"keyTeal"],
	"collection":[&"moss",&"logbook",&"keyTeal"],
	"market":[&"walnut",&"market",&"keyTeal"],
	"craft":[&"walnut",&"forge",&"keyTeal"],
	"house":[&"moss",&"home",&"keyWood"],
	"farm":[&"moss",&"seeds",&"keyWood"],
	"pet":[&"moss",&"pet",&"keyWood"],
	"bed":[&"cloth",&"home",&"keyTeal"],
	"journal":[&"leather",&"journal",&"keyTeal"],
	"letters":[&"cloth",&"mail",&"keyWood"],
	"people":[&"leather",&"people",&"keyTeal"],
	"calendar":[&"moss",&"calendar",&"keyWood"],
	"travel":[&"moss",&"walk",&"keyWood"],
	"well":[&"slate",&"lantern",&"keyTeal"],
	"cave":[&"slate",&"lantern",&"keyTeal"],
	"sanctuary":[&"moss",&"shrine",&"keyTeal"],
	"keepsake":[&"cloth",&"logbook",&"keyWood"],
	"atlas":[&"moss",&"compass",&"keyTeal"],
	"device":[&"enamel",&"computer",&"keyTeal"],
	"controls":[&"enamel",&"gamepad",&"keyTeal"],
	"settings":[&"enamel",&"radio",&"keyTeal"],
	"accessibility":[&"enamel",&"loupe",&"keyTeal"],
	"opening":[&"moss",&"key",&"keyWood"],
	"warning":[&"leather",&"bell",&"keyTeal"],
}
static func attach(ui:CanvasLayer,role:String)->void:
	var set_:Array=SHELLS.get(role,SHELLS.book)
	ui.panel.add_theme_stylebox_override("panel",A.frame(set_[0],0))
	ui.panel.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	ui.panel.theme=A.shell_theme(set_[2])
	ui.panel.set_meta("menu_role",role)
	ui.shade.modulate.a=0.53

static func mount(ui:CanvasLayer,title:String,sub:String,can_close:bool,role:String,compact:bool)->void:
	var picture:StringName=&""
	if role.begins_with("folio."):
		var key:=role.trim_prefix("folio.")
		var details:Array=preload("res://scripts/interface/folio.gd").EDITIONS.get(key,[key,&""])
		role=details[0]
		picture=details[1]
	attach(ui,role)
	var set_:Array=SHELLS.get(role,SHELLS.book)
	var base:=Control.new()
	base.name="Leaf"
	base.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.panel.add_child(base)
	var mat:=MarginContainer.new()
	mat.name="Mat"
	base.add_child(mat)
	mat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stack:=W.vertical(mat)
	stack.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var row:HBoxContainer
	if picture!=&"":
		# PanelContainer measures the column after wrapping, preserving
		# the full heading in narrow windows instead of hiding its last line.
		var wrapper:=PanelContainer.new()
		wrapper.clip_contents=true
		wrapper.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		stack.add_child(wrapper)
		var image:=Control.new()
		image.mouse_filter=Control.MOUSE_FILTER_IGNORE
		wrapper.add_child(image)
		const Prints=preload("res://scripts/interface/postcard.gd")
		Prints.mount(image,Prints.object(picture))
		var insets:=MarginContainer.new()
		wrapper.add_child(insets)
		insets.add_theme_constant_override("margin_left",9)
		insets.add_theme_constant_override("margin_right",6)
		row=W.horizontal(insets,10)
		row.custom_minimum_size.y=62
	else:row=W.horizontal(stack,10)
	row.name="PageHeading"
	var stamp:=W.icon(A.emblem(set_[1]),40)
	stamp.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	stamp.name="Emblem"
	row.add_child(stamp)
	stamp.visible=picture==&""
	ui.header_emblem=stamp
	var titles:=W.vertical(row,0)
	titles.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var first:=A.title(W.label(title,24,A.INK,true))
	first.name="PageTitle"
	titles.add_child(first)
	var small:=W.label(sub,14,A.MUTED,true)
	small.name="PageSubtitle"
	small.visible=not sub.is_empty()
	if picture!=&"":
		first.add_theme_constant_override("outline_size",3)
		stack.add_child(small)
		small.add_theme_color_override("font_color",A.INK)
	else:titles.add_child(small)
	ui.header_actions=W.horizontal(row,6)
	ui.header_actions.name="HeaderActions"
	ui.header_actions.size_flags_horizontal=Control.SIZE_SHRINK_END
	ui.header_actions.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	if can_close:row.add_child(closer(ui))
	var wire:=ColorRect.new()
	wire.color=Color(A.BRASS,0.4)
	wire.mouse_filter=Control.MOUSE_FILTER_IGNORE
	wire.custom_minimum_size.y=1
	stack.add_child(wire)
	ui.screen_content=W.vertical(stack)
	ui.screen_content.name="Contents"
	ui.screen_content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	ui.body=ui.screen_content
	ui.screen_footer=W.label(ui._footer_text(),12,A.MUTED)
	ui.screen_footer.name="PageFooter"
	ui.screen_footer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(ui.screen_footer)
	var layout:=_layout.bind(base,mat,compact,stack,first,small,row if picture!=&"" else null)
	base.resized.connect(layout)
	ui._layout_panel()
	layout.call()

static func closer(ui:CanvasLayer)->Button:
	var b:=W.action("×",ui.cancel_modal,Vector2(40,40))
	b.name="CloseScreen"
	b.accessibility_name="Voltar"
	b.tooltip_text="Voltar"
	b.add_theme_font_size_override("font_size",23)
	b.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	return b

static func _layout(base:Control,mat:MarginContainer,compact:bool,stack:VBoxContainer,first:Label,small:Label,picture:Control)->void:
	if picture:picture.custom_minimum_size.y=46 if base.size.y<345 else 62
	var narrow:=base.size.x<460 or base.size.y<388
	var h:=10 if narrow else (14 if compact else 18)
	var v:=10 if narrow else (12 if compact else 15)
	if mat.get_theme_constant("margin_left")==h and mat.get_theme_constant("margin_top")==v:return
	for side:String in ["left","right","top","bottom"]:
		mat.add_theme_constant_override("margin_"+side,h if side in ["left","right"] else v)
	stack.add_theme_constant_override("separation",4 if narrow else 7)
	first.add_theme_font_size_override("font_size",21 if narrow else 25)
	small.add_theme_font_size_override("font_size",13 if narrow else 14)
