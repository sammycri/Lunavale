extends HBoxContainer
## A catalogue of sightings, with no name, portrait or habitat of unknown
## species. A single page is repainted when the selection changes.
const Fish:=preload("res://scripts/fish_illustrations.gd")
const Specimen:=preload("res://scripts/interface/mochila/especime.gd")
const Art:=preload("res://scripts/interface/mochila/pranchas.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const P:=preload("res://scripts/interface/mochila/apoio.gd")
const W:=preload("res://scripts/ui_components.gd")
const TIMES:={"day":"Das 6h às 18h","night":"Das 18h às 6h","any":"Qualquer horário"}
const GROUPS:={"fish":"Peixes","butterfly":"Borboletas","firefly":"Vaga-lumes"}
const HINT_TITLE:="Pistas para o próximo passeio"
var large:=false
var small:=false
var still:=true
var data:Dictionary
var picture:Specimen
var selected:Dictionary
var options:Array[Button]
var current:=-1
var view:CanvasLayer
var index_scroll:ScrollContainer
var detail_scroll:ScrollContainer
var details:VBoxContainer
var hints:VBoxContainer
var blank_note:Label
var name_text:Label
var sub:Label
var place:Label
var time:Label
var notes:Label
var return_button:Button

func show_book(ui:CanvasLayer,info:Dictionary,on_back:Callable)->void:
	data=info
	view=ui
	large=M.use_large(ui)
	small=M.compact(ui)
	still=data.get("still",true)
	var seen:Array[Dictionary]=[]
	for item:Dictionary in data.species:
		if data.found.get(item.id,0)>0:seen.append(item)
	var progress:=str(seen.size())+" / %d espécies"%data.species.size()
	var strip:=P.open(ui,"collection","field_notes","Caderno de campo",progress,"campo",on_back,"",Vector2(876,470))
	return_button=P.back_button(ui)
	ui.screen_footer.hide()
	strip.add_child(self)
	name="FieldBook"
	add_theme_constant_override("separation",7)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	if not seen.is_empty():
		var left:=M.panel(self,"forro",8,0.88)
		index_scroll=M.reading(left,false)
		index_scroll.accessibility_name="Índice do caderno"
		var index:=W.vertical(index_scroll,3)
		ui.body=index
		var b:=P.list_button(index,"Pistas de campo",M.insignia("campo",24),large,"FieldHints")
		link(b,{})
		var last:=""
		for species:Dictionary in seen:
			if last!=species.category:
				P.tag(index,GROUPS[species.category],large,true)
				last=species.category
			entry(index,species)
	var page:=M.panel(self,"ficha",9,1.29)
	detail_scroll=M.reading(page)
	detail_scroll.name="FieldReading"
	detail_scroll.accessibility_name="Notas da espécie"
	detail_scroll.focus_mode=Control.FOCUS_ALL
	var notes_column:=W.vertical(detail_scroll,4)
	if seen.is_empty():ui.body=notes_column
	hints=W.vertical(notes_column,6)
	Art.photo(hints,"journal",70 if small else 101,"Caderno aberto na margem, com uma samambaia prensada.")
	var n:=int(data.found.get("relic",0))
	if seen.is_empty():
		blank_note=M.rendered_label(hints,"Sua primeira descoberta ganha uma página aqui.",px(14),M.TEAL)
	hints_content()
	M.rule(hints)
	M.rendered_label(hints,"Relíquias encontradas · %s"%M.number(n),px(14),M.TEAL)
	if not seen.is_empty():
		details=W.vertical(notes_column,3 if small else 7)
		details.hide()
		prep()
	P.attach(ui,strip)
	if not seen.is_empty():
		select(1)
		P.focus.call_deferred(options[1])
	else:P.focus.call_deferred(return_button)

func link(b:Button,what:Dictionary)->void:
	b.set_meta("record",what)
	var idx:=options.size()
	b.focus_entered.connect(select.bind(idx))
	b.pressed.connect(select.bind(idx))
	options.append(b)

func px(size_:int)->int:
	return M.adjust_size(size_,large)

static func art_of(species:Dictionary)->Texture2D:
	return Fish.portrait(species.id) if species.category=="fish" else Art.get_art(species.id)

func area(species:Dictionary)->String:
	if species.region=="aurora_pool":return "Poço da Aurora · piso 3"
	return data.names.get(species.region,"Todo o vale")

func season(species:Dictionary)->String:
	return data.seasons[int(species.season)] if species.has("season") else ""

func when(species:Dictionary)->String:
	var schedule:PackedStringArray=[TIMES.get(species.time,TIMES.any)]
	if species.has("season"):schedule.push_back(season(species))
	if species.weather=="rain":schedule.push_back("Chuva")
	return " · ".join(schedule)

func entry(index:VBoxContainer,species:Dictionary)->void:
	var label:=str(species.name)
	var local:=area(species)
	if species.has("season"):local+=" · "+season(species)
	var b:=P.list_button(index,"",null,large,"Observe_"+species.id)
	b.accessibility_name=label
	b.accessibility_description=local
	b.tooltip_text=label+" · "+local
	var h:=52 if large else 46
	b.custom_minimum_size.y=h
	link(b,species)
	var line:=W.horizontal(b,4)
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line.offset_left=6
	line.offset_right=-6
	var icon:=W.icon(art_of(species),36 if small else 42)
	icon.name=species.id
	line.add_child(icon)
	var legend:=W.vertical(line,0)
	legend.mouse_filter=Control.MOUSE_FILTER_IGNORE
	legend.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var first:=M.text(label,px(14),M.CREAM,false,false)
	var under:=M.text(local,px(12),M.GOLD,false,false)
	for node:Label in [first,under]:
		node.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		legend.add_child(node)

func prep()->void:
	picture=Specimen.new()
	picture.name="SpecimenPortrait"
	picture.custom_minimum_size.y=68 if small else 104
	details.add_child(picture)
	name_text=M.rendered_label(details,"",px(18 if small else 22),M.INK,true)
	sub=M.rendered_label(details,"",px(13),M.RUBRIC)
	M.rule(details)
	place=M.rendered_label(details,"",px(16),M.TEAL,true)
	time=M.rendered_label(details,"",px(13),M.TEAL)
	notes=M.rendered_label(details,"",px(15),M.INK)

func select(idx:int)->void:
	options[idx].set_pressed_no_signal(true)
	if current==idx:return
	if current>=0:options[current].set_pressed_no_signal(false)
	current=idx
	selected=options[current].get_meta("record")
	hints.visible=selected.is_empty()
	details.visible=not hints.visible
	detail_scroll.scroll_vertical=0
	P.neighbors(detail_scroll,{SIDE_LEFT:options[idx]})
	P.neighbors(options[idx],{SIDE_RIGHT:detail_scroll})
	if hints.visible:return
	var species:Dictionary=selected
	picture.display(species.region,art_of(species),species.time=="night",still)
	picture.accessibility_name=str(species.name)
	name_text.text=str(species.name)
	var n:=int(data.found[species.id])
	sub.text="1 encontro" if n==1 else "%s encontros"%M.number(n)
	place.text=area(species)
	time.text=when(species)
	notes.text=species.note

func hints_content()->void:
	P.tag(hints,HINT_TITLE,large)
	M.rendered_label(hints,"Compare as margens do Lago e do Brejo em horários diferentes. À noite, procure lampejos sobre a trilha.",px(15))
	if data.has_rod:
		M.rendered_label(hints,"Iara acompanha os cardumes de cada estação. Pergunte a ela o que anda mordendo a isca.",px(15))
		if data.knows_pool:
			M.rendered_label(hints,"Na Mina da Aurora, procure a margem do poço no terceiro piso.",px(15))
	M.rendered_label(hints,"Leve registros e relíquias à vitrine do Arquivo de Amélia, na praça.",px(15))
