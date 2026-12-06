extends Button
## A small working badge on the satchel's enamel strip.
const M:=preload("res://scripts/interface/mochila/materiais.gd")
var symbol:Texture2D
var label:=""
var rank:=""
var short_rank:=""
var selected:=false
var large:=false

func prepare(skill:Dictionary,big:bool)->void:
	label=str(skill.name)
	rank="Nível %d"%int(skill.level)
	short_rank=str(int(skill.level))
	symbol=M.insignia_oficio(str(skill.id))
	name="Skill_"+str(skill.id)
	large=big
	for key in ["normal","hover","pressed","hover_pressed","focus"]:
		add_theme_stylebox_override(key,M.blank())
	tooltip_text=label+" · "+rank
	accessibility_name=tooltip_text
	accessibility_description=str(skill.get("description",""))
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mouse_filter=Control.MOUSE_FILTER_PASS
	for source in [focus_entered,focus_exited,mouse_entered,mouse_exited]:
		source.connect(queue_redraw)
	resized.connect(queue_redraw)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func select(value:bool)->void:
	if selected==value:return
	selected=value
	queue_redraw()

func _draw()->void:
	var face:=M.Style.body_font()
	var px:=M.adjust_size(13,large)
	var full:bool=size.x>=80 and face.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=size.x-34
	var icon_size:=mini(32 if full else 24,int(size.y)-4)
	var x:=2 if full else maxi(2,floori((size.x-icon_size-16)*.5))
	if selected or is_hovered():draw_rect(Rect2(Vector2.ZERO,size),Color(1,0.88,0.58,0.12))
	if symbol:
		var icon:=Rect2(x,floorf((size.y-icon_size)*.5),icon_size,icon_size)
		draw_texture_rect(symbol,icon,false)
	if full:
		draw_string(face,Vector2(x+icon_size+1,floorf(size.y*.5)-1),label,HORIZONTAL_ALIGNMENT_LEFT,-1,px,M.CREAM)
		draw_string(face,Vector2(x+icon_size+1,floorf(size.y*.5)+px),rank,HORIZONTAL_ALIGNMENT_LEFT,-1,px-1,M.GOLD)
	else:
		draw_string(face,Vector2(x+icon_size+3,floorf(size.y*.5)+5),short_rank,HORIZONTAL_ALIGNMENT_LEFT,-1,px,M.GOLD)
	if get_index():
		draw_line(Vector2(.5,5),Vector2(.5,size.y-5),Color(1,.92,.67,.19))
	if selected or has_focus():
		draw_rect(Rect2(1,1,size.x-2,size.y-2),M.GOLD,false,1.0)
