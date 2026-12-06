extends VBoxContainer
## Reusable field slip, updated without rebuilding its control tree.
const UI:=preload("res://scripts/ui_components.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const Work:=preload("res://scripts/interface/mochila/oficios.gd")
const Effects:=preload("res://scripts/interface/mochila/efeitos.gd")
var growth:ProgressBar
var effects:Effects
var illustration:TextureRect
var category:Label
var title:Label
var stock:Label
var lore:Label
var use:Label
var restriction:Label
var medallion:PanelContainer
var heading:HBoxContainer
var blank:bool
var selling:bool
var large:bool
var compact:bool
var key:Dictionary

func prepare(merchandise:bool,is_blank:bool,enlarged:bool,smaller:bool)->void:
	selling=merchandise
	blank=is_blank
	large=enlarged
	compact=smaller
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",4)
	heading=UI.horizontal(self,8)
	medallion=PanelContainer.new()
	medallion.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	medallion.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	medallion.add_theme_stylebox_override("panel",M.lining("esmalte",4))
	heading.add_child(medallion)
	illustration=UI.icon(null,38)
	medallion.add_child(illustration)
	var label:=UI.vertical(heading,0)
	label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	category=M.rendered_label(label,"",M.adjust_size(13,large),M.TEAL)
	category.name="ItemKind"
	title=M.rendered_label(label,"",M.adjust_size(20,large),M.INK,true)
	title.name="ItemTitle"
	stock=M.rendered_label(label,"",M.adjust_size(13,large),M.RUBRIC)
	stock.name="ItemStock"
	title.mouse_filter=Control.MOUSE_FILTER_IGNORE
	effects=Effects.new()
	add_child(effects)
	effects.prepare(large)
	growth=ProgressBar.new()
	growth.name="SkillExperience"
	growth.custom_minimum_size.y=7
	growth.show_percentage=false
	growth.add_theme_stylebox_override("background",UI.box(Color("cfb58b"),Color("ba9c6b"),0))
	growth.add_theme_stylebox_override("fill",UI.box(Color("377671"),Color("2a5552"),0))
	growth.hide()
	add_child(growth)
	lore=M.rendered_label(self,"",M.adjust_size(14,large),M.INK)
	lore.name="ItemLore"
	use=M.rendered_label(self,"",M.adjust_size(14,large),M.SOFT)
	use.name="ItemUse"
	restriction=M.rendered_label(self,"",M.adjust_size(14,large),M.RUBRIC)
	restriction.name="ItemRestriction"
	set_layout(compact)
	key={"empty":false}

func set_layout(smaller:bool)->void:
	compact=smaller
	illustration.custom_minimum_size=Vector2.ONE*(34 if smaller else 48)
	heading.add_theme_constant_override("separation",5 if smaller else 9)
	title.add_theme_font_size_override("font_size",M.adjust_size(17 if smaller else 19,large))

func show_item(item:Dictionary)->void:
	if key==item:return
	key=item
	medallion.visible=true
	effects.set_item(item)
	growth.hide()
	if item.has("skill"):
		show_skill(item.skill)
		return
	if item.is_empty():
		illustration.texture=M.insignia("venda" if selling else "mochila",40)
		category.text="Caixa de venda" if selling else "Na viagem"
		if selling:title.text="Sem mercadoria"
		else:title.text="Bolsos vazios" if blank else "Bolso livre"
		_text(stock,"")
		var message:="Traga o que deseja vender." if selling else "Há espaço para o que você encontrar pelo vale." if blank else "Escolha um item para conferir seus usos."
		_text(lore,message)
		_text(use,"")
		_text(restriction,"")
		return
	var name_of:=str(item.get("name","Item"))
	illustration.texture=item.get("icon")
	medallion.visible=illustration.texture!=null
	category.text=str(item.get("category_name","Item"))
	title.text=name_of
	var value:=int(item.get("quantity",0))
	var info:=M.number(value)+" na mochila" if value>0 else ""
	if selling and value>0 and item.get("sellable",false):
		info="%s un. · %s cada"%[M.number(value),M.coins(int(item.price))]
	elif item.get("upgradable",false):
		info=Work.TIERS[clampi(int(item.get("tier",0)),0,3)]
	_text(stock,info)
	_text(lore,str(item.get("description","")))
	var context:=str(item.get("context",item.get("usage","")))
	var duration:=int((item.get("food",{}) as Dictionary).get("buff_seconds",0))
	if duration>0:context="Vigor por %d min. %s"%[duration/60,context]
	_text(use,context)
	var limit:=""
	if selling:
		if not item.get("sellable",false):limit="Este item fica com você."
		elif int(item.get("max_sale",0))==0:limit="Esta venda ultrapassaria o limite do saldo."
		elif int(item.get("max_sale",0))<value:limit="Seu saldo comporta uma venda de até %s."%M.number(item.max_sale)
	_text(restriction,limit)

func show_skill(skill:Dictionary)->void:
	var label:=str(skill.name)
	illustration.texture=M.insignia_oficio(str(skill.id))
	category.text="Habilidade"
	title.text=label
	_text(stock,"Nível %d"%int(skill.level))
	var threshold:=int(skill.next_xp)
	var xp:=int(skill.xp)
	growth.show()
	growth.accessibility_name=label+" · experiência"
	growth.max_value=threshold if threshold>0 else 100
	growth.value=xp if threshold>0 else 100
	_text(lore,"%d de %d de experiência"%[xp,threshold] if threshold>0 else "Nível máximo alcançado")
	_text(use,str(skill.get("description","")))
	_text(restriction,"")

func _text(label:Label,line:String)->void:
	label.text=line
	label.visible=not line.is_empty()
