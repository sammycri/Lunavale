extends HBoxContainer
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const UI:=preload("res://scripts/ui_components.gd")
const TINTS:=[Color("842e26"),Color("24605c"),Color("5f4b24")]
const HEADINGS:=["Vida","Energia","Saciedade"]
const VALUES:=["restore_amount","restore_energy","restore_hunger"]
var columns:Array[VBoxContainer]
var titles:Array[Label]
var amount:Array[Label]
var large:bool

func prepare(big:bool)->void:
	large=big
	name="ItemEffects"
	add_theme_constant_override("separation",4)
	for idx:int in HEADINGS.size():
		var col:=UI.vertical(self,0)
		columns.append(col)
		var rule:=ColorRect.new()
		rule.custom_minimum_size.y=2
		rule.color=Color(TINTS[idx],.62)
		rule.mouse_filter=Control.MOUSE_FILTER_IGNORE
		col.add_child(rule)
		var line:=M.rendered_label(col,HEADINGS[idx],M.adjust_size(12,big),TINTS[idx])
		titles.append(line)
		var count:=M.rendered_label(col,"",M.adjust_size(16,big),M.INK,true)
		amount.append(count)
	set_item({})

func set_item(item:Dictionary)->void:
	var seen:=false
	for idx:int in HEADINGS.size():
		var n:=int(item.get(VALUES[idx],0))
		amount[idx].text="+%d"%n
		columns[idx].visible=n>0
		seen=seen or n>0
	visible=seen
