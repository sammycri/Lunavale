extends "res://docs/evidence/e9_interface/mochila/registrar.gd"
## Geometry in the actual campaign. Content scrolled vertically is permitted;
## the selected control, actionable area and horizontal extents must still fit.
const SIZES:=[
	["normal",Vector2i(960,540),Vector4.ZERO,false],
	["ampla",Vector2i(1036,450),Vector4(24,8,26,6),true],
	["tablet",Vector2i(816,612),Vector4(12,18,12,8),true],
	["compacta",Vector2i(640,360),Vector4.ZERO,false],
	["recorte",Vector2i(640,360),Vector4(26,6,26,10),true],
	["estreita",Vector2i(568,320),Vector4(11,6,12,8),true],
	["mínima",Vector2i(480,270),Vector4.ZERO,true],
]
const MORE:=["cheia","venda-limite","venda-vazia","baú-cheio","baú-vazio","sem-comida"]
var tests:Array[Dictionary]=[]
var bounds:Rect2
var failures:PackedStringArray
var issue_codes:Dictionary
var quality:=0
var skip_images:=false
var drawings:=0
var insets:Vector4
var view_:String

func wait_frames(count:=4)->void:
	if skip_images:
		for n:int in count:await process_frame
	else:await super(count)

func max_stock()->void:
	game.flags["e2_tool_mask"]=127
	game.money=game.MAX_COUNT
	game.inventory.clear()
	game.inventory_order=[]
	for id:String in CONTENT.ITEMS:
		game.inventory[id]=game.MAX_COUNT
	game.pending_rewards={"reward":{"items":{"wood":137},"money":87,"source":"story"}}

func surface(mode:String)->void:
	if mode not in MORE:
		await open(mode)
		return
	ui.close()
	app.set_region("farm_house",Vector2.ZERO,false)
	max_stock()
	match mode:
		"cheia":
			var last:String=""
			for k:String in game.inventory_positions():
				if k:last=k
			app.show_inventory(false,last)
		"venda-limite":
			game.money=0
			app.show_inventory(true,"wood")
			await wait_frames()
			ui.inventory_view.amount.value=game.MAX_COUNT
		"venda-vazia":
			game.inventory.clear()
			app.show_inventory(true)
		"baú-cheio":
			game.storage.farm_house=game.inventory.duplicate()
			app.show_storage("relic")
		"baú-vazio":
			game.inventory.clear()
			game.storage.farm_house={}
			app.show_storage()
		"sem-comida":
			game.inventory.clear()
			app.show_kitchen("grilled_fish")
	await wait_frames()

func check(ok:bool,problem:String,control:Control=null)->void:
	quality+=1
	if ok:return
	var key:=problem
	if control:key+=" "+str(control.name)
	if key not in failures:failures.append(key)
	issue_codes[problem]=int(issue_codes.get(problem,0))+1

func scroll_of(c:Control)->ScrollContainer:
	var parent:=c.get_parent()
	while parent and parent!=ui.panel:
		if parent is ScrollContainer:return parent as ScrollContainer
		parent=parent.get_parent()
	return null

func check_layout(tag:String,mode:String,size_:Vector2i)->void:
	var panel:Control=ui.panel
	var target:=root.gui_get_focus_owner()
	var footer:Control=ui.screen_footer
	var unslid:=0
	var controls:=0
	var smallest:=Vector2(999,999)
	var h_:=999.0
	failures=[]
	var safe:Rect2=ui.safe_ui_rect()
	var outside:=Rect2(Vector2(insets.x,insets.y),Vector2(size_)-Vector2(insets.x+insets.z,insets.y+insets.w)).grow(1)
	bounds=panel.get_global_rect().grow(1)
	check(ui.modal,"Janela aberta")
	check(outside.encloses(panel.get_global_rect()),"Janela fora da área segura")
	check(footer==null or not footer.is_visible_in_tree() or bounds.encloses(footer.get_global_rect()),"Rodapé fora")
	check(target!=null and panel.is_ancestor_of(target),"Janela sem foco")
	if target:
		var parent:=scroll_of(target)
		var rect:=target.get_global_rect()
		check((parent.get_global_rect().grow(1) if parent else bounds).encloses(rect),"Foco recortado",target)
	for b:Control in panel.find_children("*","BaseButton",true,false):
		if not b.is_visible_in_tree():continue
		controls+=1
		var area:=b.get_global_rect()
		var p:=scroll_of(b)
		var expected:=p.get_global_rect().grow(1) if p else bounds
		smallest.x=minf(smallest.x,area.size.x)
		smallest.y=minf(smallest.y,area.size.y)
		check(area.position.x>=expected.position.x and area.end.x<=expected.end.x,"Botão cortado na horizontal",b)
		if not p:
			unslid+=1
			check(bounds.encloses(area),"Ação fora da moldura",b)
		else:check(area.size.y<=expected.size.y,"Botão maior que a janela de rolagem",b)
		check(area.size.x>=29 and area.size.y>=29,"Alvo pequeno",b)
		if b is Button and b.clip_text and b.name==&"CookSelected":
			var width:float=b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,b.get_theme_font_size("font_size")).x
			check(width<area.size.x-7,"Texto da receita cortado",b)
	for c:ScrollContainer in panel.find_children("*","ScrollContainer",true,false):
		if not c.is_visible_in_tree():continue
		h_=minf(h_,c.size.y)
		check(c.size.y>=31,"Leitura comprimida",c)
		check(bounds.encloses(c.get_global_rect()),"Rolagem fora da moldura",c)
	for label:Label in panel.find_children("*","Label",true,false):
		if not label.is_visible_in_tree() or label.text.is_empty():continue
		var rect:=label.get_global_rect()
		var p:=scroll_of(label)
		var allowed:=p.get_global_rect().grow(1) if p else bounds
		check(rect.position.x>=allowed.position.x and rect.end.x<=allowed.end.x,"Texto fora da largura",label)
		if not p:check(bounds.encloses(rect),"Texto fora da moldura",label)
	if not failures.is_empty() and not skip_images and drawings<60:
		var image:=root.get_texture().get_image()
		image.save_png(output.path_join(tag+"-"+mode+".png"))
		drawings+=1
	tests.append({"profile":tag,"viewport":size_,"safe":safe,"mode":mode,"id":ui.screen_id,
		"rect":panel.get_global_rect(),"buttons":controls,"pinned":unslid,"min_height":h_,
		"min_target":smallest,"focus":target.name if target else "","issues":Array(failures)})

func change(size_:Vector2i,edge:Vector4,large:bool,initial:=false)->void:
	if initial:ui.close()
	insets=edge
	root.size=size_
	root.content_scale_size=size_
	await wait_frames()
	ui.large_story_text=large
	ui.set_touch_hints(large)
	ui.set_safe_insets(edge)
	app.update_camera(0,true)
	await wait_frames()

func run()->void:
	skip_images=DisplayServer.get_name()=="headless"
	if not begin():return
	var list:=MODES+MORE
	for spec:Array in SIZES:
		print(spec[0])
		await change(spec[1],spec[2],spec[3],true)
		for mode:String in list:
			await surface(mode)
			await wait_frames()
			check_layout(spec[0],mode,spec[1])
	print("redimensionar")
	for mode:String in list:
		await change(SIZES[0][1],SIZES[0][2],true,true)
		await surface(mode)
		await change(SIZES[5][1],SIZES[5][2],true)
		check_layout("reduzir",mode,SIZES[5][1])
		await change(SIZES[0][1],SIZES[0][2],true)
		check_layout("ampliar",mode,SIZES[0][1])
	var f:=FileAccess.open(output.path_join("tamanhos.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"quality":quality,"issues":issue_codes,"state":tests},"\t"))
	f.close()
	print("Janelas · ",tests.size()," estados · ",quality," limites · ",issue_codes)
	if not issue_codes.is_empty():errors=["Limites de janela não atendidos"]
	await finish()
