extends RefCounted
## Recipe, action and ingredients share one row on the bench.
## The external game model remains the source of all quantities and costs.
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")

static func place(ui:CanvasLayer,option:Button,verb:String,requirements:Dictionary,stock)->void:
	var shelf:=PanelContainer.new()
	ui.body.add_child(shelf)
	shelf.add_theme_stylebox_override("panel",A.frame(&"paper",7))
	var row:=W.horizontal(shelf,12)
	option.reparent(row,false)
	option.text=verb
	option.size_flags_stretch_ratio=0.85
	option.add_theme_font_size_override("font_size",15)
	option.add_theme_constant_override("icon_max_width",30)
	var totals:=W.vertical(row,1)
	totals.alignment=BoxContainer.ALIGNMENT_CENTER
	var summary:=PackedStringArray()
	for id:String in requirements:
		var need:int=requirements[id]
		var owns:int=stock.money if id=="coin" else stock.count(id)
		var title:String="Ouros" if id=="coin" else stock.item_name(id)
		var ink:=A.CHARCOAL if owns>=need else Color("812e21")
		var portion:=W.horizontal(totals,5)
		var icon:Texture2D=ui.item_metadata(id).get("icon")
		if id=="coin":icon=A.emblem(&"market",true)
		if icon:portion.add_child(W.icon(icon,19))
		var key:=W.label(title,13,A.CHARCOAL,true)
		portion.add_child(key)
		portion.add_child(A.emphasis(W.label("%d / %d"%[owns,need],14,ink)))
		summary.append("%s, %d de %d"%[title,owns,need])
	option.accessibility_description="Na mochila e na receita. "+" · ".join(summary)
	option.tooltip_text=option.accessibility_description
