extends "vistas.gd"
## Exhaustive live geometry checks. The labels, safe area and hit targets
## are those of the campaign. Inputs here are fixtures, not player saves.
const Content=preload("res://scripts/content.gd")
const SIZES=[
	[480,280,Vector4.ZERO], [540,320,Vector4(25,8,14,21)],
	[640,360,Vector4.ZERO], [640,360,Vector4(42,4,12,19)],
	[800,450,Vector4.ZERO], [960,540,Vector4.ZERO],
	[1024,320,Vector4(43,0,43,22)], [1280,720,Vector4.ZERO],
	[680,470,Vector4(8,7,8,0)], [960,720,Vector4.ZERO],
	[480,360,Vector4.ZERO],
]
const HINTS=["Abrir a porta da ferraria · E", "E · Conversar com Clóvis", "E · Baú de ferramentas", "", "E · Ir para Pedra Clara", "E · Examinar o altar"]
var fid: String
var failed={}
var counts={}
var n:=0
var labels:=0
var rects:=0
var details:Dictionary
var capture_pair:=false
var case_names:Dictionary
var scene:Node
var _board
var quick:Array
var map_count:=0
var goal_count:=0
var fold:=0
var min_hit:=999.0
var tall:=0.0
var shortest:=Vector2(999,999)

func run()->void:
	if not await initialize():quit(2);return
	if not ui.field_instruments:
		push_error("Ative a candidata para a oficina.")
		quit(1)
		return
	_board=ui.field_instruments
	var names:Array=app.world.NAMES.keys()+["mine"]
	map_count=names.size()
	goal_count=Content.QUESTS.size()+1
	scene=load("res://scripts/world.gd").new()
	game.set_flag("e2_tool_mask",127)
	game.add("seed",42)
	game.money=19155123
	quick=app.hotbar_snapshot()
	var cases:Array=[]
	for i in names.size():
		cases.append([names[i],i%goal_count])
	for i in goal_count:
		cases.append(["lake_boat_workshop",i])
	for format:Array in SIZES:
		for touch:bool in [false,true]:
			var dims:=Vector2i(format[0],format[1])
			await arrange(dims,touch)
			app.touch_controls.configure({"safe_insets":format[2]})
			app._refresh_touch_layout()
			for large:bool in [false,true]:
				ui.large_story_text=large
				fid="%dx%d-%s-%s-%d"%[dims.x,dims.y,"toque" if touch else "mesa","maior" if large else "normal",format[2].x]
				for record_spec:Array in cases:
					scene.region=record_spec[0]
					scene.floor_index=24
					game.quest_index=record_spec[1]
					case_names["%s-%d"%[scene.region,record_spec[1]]]=true
					game.day=289+n%113
					game.minutes=1245+n
					var quest:Dictionary=game.current_quest()
					ui.update_hud(scene,n%7,HINTS[n%HINTS.size()],quest.objective,127,quick,n%7)
					details={"formato":fid,"lugar":scene.region,"objetivo":quest.objective,"titulo":quest.title}
					validate(touch)
					if n%29==1:await process_frame
					n+=1
	scene.free()
	var report={"casos":n,"formatos":SIZES.size(),"mapas":map_count,"objetivos":goal_count,
		"itens_avaliados":rects,"legendas_avaliadas":labels,"avisos":failed,
		"total_falhas":counts,"maior_altura_papel":tall,"menor_atalho":min_hit,
		"gpu":RenderingServer.get_video_adapter_name(),"engine":Engine.get_version_info().string}
	var file:=FileAccess.open(output.path_join("medidas.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	file.close()
	for issue in failed:issues.append(issue+" × "+str(counts[issue]))
	print(n," vistas exercitadas")
	await finish()

func warn(id:String,detail:String)->void:
	if not id in failed:
		failed[id]=[]
		counts[id]=0
	counts[id]+=1
	if failed[id].size()>4:return
	var d:=details.duplicate()
	d.motivo=detail
	failed[id].append(d)

func validate(touch:bool)->void:
	var active:Dictionary={}
	var safe:Rect2=ui.safe_ui_rect()
	for node:Control in [ui._location_panel,ui._stats_panel,ui.pause_button,ui.quest_label,ui.hint_label,ui.tool_caption,ui.tools_row]:
		if not node.visible:continue
		var r:=node.get_global_rect()
		rects+=1
		if not safe.encloses(r):warn("fora "+str(node.name),str(r))
		for thing:String in active:
			var other:Rect2=active[thing]
			if r.intersects(other):warn(str(node.name)+" + "+thing,str(r)+" / "+str(other))
		active[str(node.name)]=r
		if touch:
			for key:String in ui._touch_rects:
				if r.intersects(ui._touch_rects[key]):warn(str(node.name)+" + "+key,str(r)+" / "+str(ui._touch_rects[key]))
	var measure:Array=[ui.quest_label,_board._note._heading,ui.location_label,ui.time_label,ui.hint_label,ui.status_label]
	for child:Label in _board._vitals._numbers:measure.append(child)
	for label:Label in measure:
		if not label.is_visible_in_tree():continue
		labels+=1
		var nlines:=label.get_line_count()
		var shown:=label.get_visible_line_count()
		if shown<nlines:
			warn("linhas "+str(label.name),str(label.size)+" mostra %d/%d linhas de "%[shown,nlines]+label.text)
		if label.autowrap_mode==TextServer.AUTOWRAP_OFF:
			var font:=label.get_theme_font("font")
			var pt:=label.get_theme_font_size("font_size")
			for line in label.text.split("\n"):
				if font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>label.size.x:
					warn("largura "+str(label.name),line+" / "+str(label.size))
	tall=maxf(tall,ui.quest_label.size.y)
	min_hit=minf(min_hit,ui.tools_row.size.x/7.0)
