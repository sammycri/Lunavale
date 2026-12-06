extends Button
## Offer as a two-line shelf ticket. Its semantic text describes the entire
## lot for assistive clients. The card presents those fields in independent
## columns so that wrapping cannot separate a price from its unit.
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")
const Art:=preload("res://scripts/interface/mochila/pranchas.gd")

func prepare(caption:String,meta:Dictionary,count:int,price:int,reason:String,large:bool,read_only:bool)->void:
	name="Offer_"+str(meta.id)
	accessibility_name=caption
	accessibility_description="Apenas consulta" if read_only else reason
	text=caption
	tooltip_text=caption+(" · "+reason if reason and not read_only else "")
	clip_text=true
	mouse_filter=Control.MOUSE_FILTER_PASS
	disabled=not read_only and not reason.is_empty()
	custom_minimum_size.y=54 if large else 47
	for state:String in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_disabled_color","font_focus_color","font_outline_color"]:
		add_theme_color_override(state,Color.TRANSPARENT)
	for key:String in ["normal","hover","pressed","hover_pressed","disabled"]:
		add_theme_stylebox_override(key,M.lining("bolso",4) if key in ["normal","disabled"] else M.lining("esmalte",4))
	var face:=W.horizontal(self,5)
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_left=7
	face.offset_right=-8
	face.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var item:=W.icon(meta.get("icon"),32)
	if disabled:item.modulate=Color(0.87,0.84,0.78)
	face.add_child(item)
	var id:=W.vertical(face,0)
	id.mouse_filter=Control.MOUSE_FILTER_IGNORE
	id.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var headline:=M.text(str(meta.name),M.adjust_size(15,large),M.CREAM,false,false)
	headline.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	id.add_child(headline)
	var condition:=reason if disabled else "Lote de %d"%count if count>1 else "Unidade"
	var line:=M.text(condition,M.adjust_size(12,large),M.GOLD,false,false)
	line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	id.add_child(line)
	face.add_child(W.icon(Art.get_art("coin"),17))
	var marker:=M.text(M.number(price),M.adjust_size(15,large),M.GOLD,true,false)
	marker.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	marker.custom_minimum_size.x=23
	face.add_child(marker)
