extends Button
## One drawable control per position. State and art are set by the owning view.
## Focus, carried item, and an equipped tool have different shapes at 1×.
const M := preload("res://scripts/interface/mochila/materiais.gd")
const Style:=preload("res://scripts/interface/atelier.gd")
const TEXTURES:={"bag":"bolso","belt":"couro","box":"madeira","tray":"couro"}
var piece:Texture2D
var key_text:=""
var quantity:=0
var selected:=false
var carried:=false
var active:=false
var destination:=false
var position_name:=""
var vacant:=true
var face:Font
var large:=false
var kind:="bag"
var panel_skin:StyleBoxTexture
var missing_name:=""
var motion:Tween
var hover_item:Texture2D
var stamp:=0.0:
	set(v):
		stamp=v
		queue_redraw()

func prepare(material:String,slot_name:String,_key:= "",big:=false)->void:
	kind=material
	position_name=slot_name
	key_text=_key
	large=big
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter=Control.MOUSE_FILTER_PASS
	toggle_mode=true
	clip_contents=false
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for style in ["normal","hover","pressed","hover_pressed","focus","disabled"]:
		add_theme_stylebox_override(style,M.blank())
	panel_skin=M.lining(TEXTURES[kind],0)
	face=Style.body_font()
	for s in [focus_entered,focus_exited,mouse_entered,mouse_exited]:
		s.connect(queue_redraw)
	resized.connect(queue_redraw)

func display(item:Dictionary)->void:
	vacant=item.is_empty()
	quantity=int(item.get("quantity",0))
	piece=item.get("icon")
	var id:String=item.get("id","")
	var label:String=item.get("name","Posição vazia")
	missing_name=label.left(2) if not vacant and not piece else ""
	var accessible:=label
	if quantity>0:accessible+=" ×"+M.number(quantity)
	var guide:=" ("+key_text+")" if not key_text.is_empty() else ""
	accessibility_name=position_name+guide+" · "+accessible
	tooltip_text=accessible+guide if not vacant else ""
	set_meta("item_id",id)
	queue_redraw()

func update_flags(chosen:bool,held:bool,equipped:bool)->void:
	if selected==chosen and carried==held and active==equipped and button_pressed==held:return
	selected=chosen
	carried=held
	active=equipped
	set_pressed_no_signal(held)
	accessibility_description="Em mãos. Escolha onde guardar." if held else "Em uso." if equipped else ""
	queue_redraw()

func preview(icon_to_place:Texture2D,show_art:=true)->void:
	hover_item=icon_to_place if show_art else null
	destination=icon_to_place!=null
	queue_redraw()

func settle(quiet:bool)->void:
	if motion:motion.kill()
	if quiet:
		stamp=0.0
		return
	stamp=2.0
	motion=create_tween()
	motion.set_trans(Tween.TRANS_SINE)
	motion.tween_property(self,"stamp",0.0,0.12)

func _draw()->void:
	if not panel_skin:return
	var box:=Rect2(Vector2.ZERO,size.floor())
	draw_style_box(panel_skin,box)
	var focused:=has_focus()
	var hover:=is_hovered()
	if vacant:
		draw_rect(box.grow(-1),Color(0.06,0.08,0.09,0.18))
	if selected or hover:
		draw_rect(box.grow(-2),Color(1,0.85,0.5,0.07))
	var edge:=floorf(minf(size.x-10,size.y-9))
	var place:=Rect2(((size-Vector2.ONE*edge)/2).floor(),Vector2.ONE*edge)
	if size.x>=edge+15 and not key_text.is_empty():place.position.x+=2
	if piece:
		_draw_piece(piece,place,carried,0.32 if destination else 0.53 if carried else 1.0)
	elif not missing_name.is_empty():
		draw_string(face,Vector2(1,size.y*.64),missing_name,HORIZONTAL_ALIGNMENT_CENTER,int(size.x)-2,13,M.CREAM)
	if hover_item:
		_draw_piece(hover_item,place,true,0.9)
	if not key_text.is_empty():
		_key_tag()
	if quantity>0 and not destination:
		var string:=M.pocket_number(quantity)
		var px:=13 if large else 12
		var width=minf(size.x-5,ceilf(face.get_string_size(string,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)+6)
		var ticket:=Rect2(Vector2(size.x-width-3,size.y-px-5),Vector2(width,px+2))
		draw_rect(ticket,Color("1d292a"))
		draw_string(face,Vector2(ticket.position.x,ticket.end.y-3),string,HORIZONTAL_ALIGNMENT_CENTER,int(width),px,M.CREAM)
	if active:
		var point:=Vector2(box.end.x-8,7)
		draw_colored_polygon(PackedVector2Array([point+Vector2.UP*4,point+Vector2.RIGHT*4,point+Vector2.DOWN*4,point+Vector2.LEFT*4]),Color("252324"))
		draw_colored_polygon(PackedVector2Array([point+Vector2.UP*3,point+Vector2.RIGHT*3,point+Vector2.DOWN*3,point+Vector2.LEFT*3]),Color("89ebce"))
	if carried:
		draw_rect(box.grow(-1),Color("fff2b8"),false,2)
		var mid:=Vector2(floorf(size.x/2),4)
		draw_colored_polygon(PackedVector2Array([mid,mid+Vector2(-4,3),mid+Vector2(4,3)]),M.GOLD)
	if destination or selected or focused:
		var rim:Color=Color("fce2a4") if not destination else Color("abffe3")
		_corners(box,rim,focused or destination)

func _key_tag()->void:
	var string:String={"PageUp":"PgUp","PageDown":"PgDn","Page Up":"PgUp","Page Down":"PgDn","Space":"Esp.","Espaço":"Esp.","Control":"Ctrl","Escape":"Esc"}.get(key_text,key_text)
	var px:=12 if large else 11
	var width:=mini(floori(size.x-8),maxi(px,ceili(face.get_string_size(string,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)+4))
	if face.get_string_size(string,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width-1:
		string=string.left(1)+string.right(1)
	var tab:=Rect2(3,2,width,px+2)
	draw_rect(Rect2(tab.position+Vector2(1,1),tab.size),Color(0,0,0,0.4))
	draw_rect(tab,Color("dfbd81"))
	draw_string(face,Vector2(tab.position.x,tab.end.y-2),string,HORIZONTAL_ALIGNMENT_CENTER,width,px,Color("3a2a26"))

func _draw_piece(tex:Texture2D,target:Rect2,lift:bool,opacity:float)->void:
	var span:Vector2=tex.get_size()
	var scale:=minf(target.size.x/span.x,target.size.y/span.y)
	var dims:Vector2=(span*scale).round()
	var image_rect:=Rect2((target.get_center()-dims*.5).floor(),dims)
	draw_texture_rect(tex,Rect2(image_rect.position+Vector2(1,2),image_rect.size),false,Color(0.04,0.03,0.02,opacity*.48))
	image_rect.position.y-=2 if lift else roundi(stamp)
	draw_texture_rect(tex,image_rect,false,Color(1,1,1,opacity))

func _corners(rect:Rect2,color:Color,full:bool)->void:
	var length:=9 if full else 5
	for pos:Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
		var anchor:=rect.position+pos*(rect.size-Vector2(2,2))
		var start_x:=anchor-Vector2((length-2)*pos.x,0)
		var start_y:=anchor-Vector2(0,(length-2)*pos.y)
		draw_rect(Rect2(start_x,Vector2(length,2)),color)
		draw_rect(Rect2(start_y,Vector2(2,length)),color)
