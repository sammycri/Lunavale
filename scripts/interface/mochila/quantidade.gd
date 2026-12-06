extends HBoxContainer
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")
const Style:=preload("res://scripts/interface/atelier.gd")
var value:SpinBox
var edit:LineEdit
var lower:Button
var higher:Button
var can_press:=true
signal changed(amount:int)
static var _pixel:ImageTexture

func prepare(label:String,alias:String,compact:bool,large:bool,touch:bool)->void:
	add_theme_constant_override("separation",3)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var h:=38 if touch else 30 if compact else 34
	var px:=M.adjust_size(14,large)
	lower=M.action("−",change.bind(-1),h)
	higher=M.action("+",change.bind(1),h)
	lower.accessibility_name="Diminuir "+label
	higher.accessibility_name="Aumentar "+label
	lower.tooltip_text="Diminuir"
	higher.tooltip_text="Aumentar"
	lower.name=alias+"Less"
	higher.name=alias+"More"
	lower.custom_minimum_size.x=h
	higher.custom_minimum_size.x=h
	lower.add_theme_font_size_override("font_size",px+2)
	higher.add_theme_font_size_override("font_size",px+2)
	add_child(lower)
	value=SpinBox.new()
	value.name=alias
	value.min_value=1
	value.step=1
	value.max_value=1
	value.accessibility_name=label
	value.alignment=HORIZONTAL_ALIGNMENT_CENTER
	value.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	add_child(value)
	if not _pixel:_pixel=ImageTexture.create_from_image(Image.create_empty(1,1,false,Image.FORMAT_RGBA8))
	for slot in ["updown","up","up_hover","up_pressed","up_disabled","down","down_hover","down_pressed","down_disabled"]:
		value.add_theme_icon_override(slot,_pixel)
	value.add_theme_constant_override("buttons_width",1)
	value.add_theme_constant_override("field_and_buttons_separation",0)
	edit=value.get_line_edit()
	edit.accessibility_name=label
	edit.add_theme_constant_override("minimum_character_width",2)
	edit.add_theme_font_override("font",Style.body_font())
	edit.add_theme_font_size_override("font_size",px)
	edit.add_theme_color_override("font_color",M.INK)
	edit.add_theme_color_override("font_uneditable_color",M.SOFT)
	edit.add_theme_color_override("caret_color",M.INK)
	for key in ["normal","read_only"]:
		edit.add_theme_stylebox_override(key,W.box(Color("fff2d5"),Color("a1825e"),2))
	add_child(higher)
	value.value_changed.connect(_value_changed)

func set_available(available:int,start:=1)->void:
	can_press=available>0
	value.max_value=maxi(1,available)
	value.value=clampi(start,1,int(value.max_value))
	value.editable=available>1
	_value_changed(value.value)

func change(diff:int)->void:
	if not can_press:return
	value.apply()
	value.value=clampi(int(value.value)+diff,1,int(value.max_value))

func read()->int:
	value.apply()
	return int(value.value)

func _value_changed(n:float)->void:
	if not is_instance_valid(higher):return
	# Leave focus on the step control at the limits; a disabled focused control
	# would strand a controller after choosing the last portion.
	lower.disabled=not can_press
	higher.disabled=not can_press
	lower.modulate=Color(0.85,0.82,0.80) if n<=1 else Color.WHITE
	higher.modulate=Color(0.85,0.82,0.80) if n>=value.max_value else Color.WHITE
	changed.emit(int(n))

func connect_neighbors(before:Control,after:Control,back:Control=null)->void:
	var cells:Array[Control]=[lower,edit,higher]
	for index:int in cells.size():
		var node:Control=cells[index]
		if not node.is_inside_tree():return
		node.focus_neighbor_left=node.get_path_to(cells[index-1]) if index>0 else node.get_path_to(back) if back else node.get_path_to(node)
		node.focus_neighbor_right=node.get_path_to(cells[index+1]) if index<2 else node.get_path_to(node)
		node.focus_neighbor_top=node.get_path_to(before)
		node.focus_neighbor_bottom=node.get_path_to(after)
