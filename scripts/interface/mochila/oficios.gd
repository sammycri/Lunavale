extends RefCounted
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const UI:=preload("res://scripts/ui_components.gd")
const TIERS:=["Inicial","Cobre","Ferro","Lunar"]
const SKILLS:={"Combate":"combat","Cultivo":"farming","Mineração":"mining","Pesca":"fishing","Natureza":"nature","Plantio":"farming"}

static func equipment(parent:VBoxContainer,snapshot:Dictionary,large:bool)->Label:
	M.rule(parent)
	var title:=M.rendered_label(parent,"Equipamento",M.adjust_size(17,large),M.RUBRIC,true)
	title.name="EquipmentHeading"
	var held:=M.rendered_label(parent,"",M.adjust_size(13,large),M.TEAL)
	for entry:Dictionary in snapshot.get("equipment",[]):
		var row:=UI.horizontal(parent,7)
		var coat:Texture2D=entry.get("icon")
		if not coat:coat=M.insignia_oficio("protection",24)
		row.add_child(UI.icon(coat,24))
		var tags:=UI.vertical(row,1)
		var category:=M.rendered_label(tags,str(entry.name)+" · "+str(entry.value),M.adjust_size(14,large))
		var note:=str(entry.get("description",""))
		if not note.is_empty():
			if str(entry.name)=="Proteção":
				M.rendered_label(tags,note,M.adjust_size(12,large),M.SOFT)
			else:category.tooltip_text=note
	return held
