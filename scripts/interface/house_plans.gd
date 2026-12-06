extends RefCounted
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")
const Shelf:=preload("res://scripts/interface/recipe_shelf.gd")
const Recipes:=preload("res://scripts/recipe_catalog.gd")

static func show_book(ui:CanvasLayer,game,buttons:Dictionary)->void:
	var upgrades:int=game.house_level
	var room:=["Sala original","Sala ampliada","Sala e escritório"][clampi(upgrades,0,2)] as String
	ui.open_page("house","Planos para a casa","Reformas  ·  %d de 2   /   %s"%[upgrades,room],Callable(),Vector2(570,500))
	if upgrades<2:
		ui.add_text("Cada reforma acrescenta 15 de energia máxima. Confira seus materiais e o custo.",14)
		var costs:Dictionary={"coin":game.HOUSE_FEE}
		costs.merge(game.HOUSE_COST)
		var option:Button=ui.button("Reformar casa",buttons.rebuild,not game.can_upgrade_house())
		var next:="ampliar a sala" if upgrades==0 else "abrir o escritório"
		option.icon=A.emblem(&"home")
		Shelf.place(ui,option,"Reformar casa · "+next,costs,game)
	var sow:Button=ui.button("Separar sementes",buttons.divide,game.craftable_batches("seed")==0)
	sow.icon=ui.item_metadata("seed").get("icon")
	var def:=Recipes.definition("seed")
	Shelf.place(ui,sow,"Separar %d sementes"%def.output_amount,def.ingredients,game)
	var parent:BoxContainer=ui.body
	for row:Array in [
		[["Calendário dos cultivos",&"seeds","seeds"],["Organizar móveis",&"home","furnish"]],
		[["Salvar jornada",&"save","save"],["Voltar ao cômodo",&"door","done"]],
	]:
		var bar:=W.horizontal(parent,6)
		for item:Array in row:
			var callback:Callable=buttons[item[2]]
			if not callback.is_valid():continue
			var button:Button=ui.button(item[0],callback)
			button.reparent(bar,false)
			button.icon=A.emblem(item[1],true)
			button.add_theme_constant_override("icon_max_width",24)
			button.add_theme_font_size_override("font_size",15)
