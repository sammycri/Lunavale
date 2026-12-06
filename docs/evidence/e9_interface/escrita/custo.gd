extends SceneTree
## Compare presentation paths after the application resources are loaded.
## Each pass reads the same story snapshot. Closure and frames are measured
## separately from CPU construction; use the distribution scene as the host.
const Session=preload("res://docs/evidence/e9_interface/escrita/sessao.gd")
const Content=preload("res://scripts/content.gd")
const Legacy=preload("res://scripts/dialogue_portrait.gd")
const Photo=preload("res://scripts/interface/escrita/photograph.gd")
const NAMES=["diario","memorias","mural","moradores","calendario","presente","conversa","correio"]
const ROUNDS=60
var app:Node
var game:Node
var ui:CanvasLayer
var series:Dictionary
var portraits:Array[Dictionary]
var memory:Array[Dictionary]
var bad:=false
func _initialize()->void:
	profile.call_deferred()

func snapshot(round_:int)->void:
	memory.append({"after":round_,"nodes":get_node_count(),"orphan":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"textures":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"static":OS.get_static_memory_usage(),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))})

func profile()->void:
	app=Session.attach(self)
	if not app:return
	game=root.get_node("Game")
	ui=app.ui
	game.new_game()
	app.set_up_new_progress()
	game.world_seed=29109
	game.day=3
	for index:int in Content.QUESTS.size():game.reward_receipts["quest:%d"%index]=true
	for id:String in ["turnip","flower","wood","fish","egg"]:game.inventory[id]=6
	game.clovis=true
	app.started=true
	app.set_region("town",Vector2(815,606),false)
	ui.close()
	ui.hud.show()
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	app._process(0.01)
	app.queue_redraw()
	await linger(8)
	snapshot(-1)
	var cursor:=0
	for npc:Dictionary in Content.NPCS:
		for j:int in 2:
			var mode:=bool((cursor+j)%2)
			var start:=Time.get_ticks_usec()
			var photo:=Photo.bust(npc.id) if mode else Legacy.resident_bust(npc.id,null)
			var cpu:=Time.get_ticks_usec()-start
			bad=bad or not photo
			portraits.append({"resident":npc.id,"crafted":mode,"cpu":cpu,"size":str(photo.get_size()) if photo else "null"})
		cursor+=1
	for i:int in ROUNDS+1:
		for name_:String in NAMES:
			if not series.has(name_):series[name_]=[]
			for j:int in 2:
				var mode:=bool((i+j)%2)
				ui.crafted_ui=mode
				var start:=Time.get_ticks_usec()
				build(name_)
				var cpu:=Time.get_ticks_usec()-start
				await linger(4)
				var span:=Time.get_ticks_usec()-start
				bad=bad or not ui.modal or not root.gui_get_focus_owner()
				var drawn:=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				var tick:=Time.get_ticks_usec()
				ui.close()
				app.social_view=null
				var closed:=Time.get_ticks_usec()-tick
				series[name_].append({"pass":i,"crafted":mode,"open":cpu,"to_4_frames":span,"draw_calls":drawn,"close":closed})
				await linger(3)
		if i%10==0:
			snapshot(i)
			print(i)
	var data:={"memory":memory,"views":series,"first_bust":portraits,"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"ok":not bad}
	var f:=FileAccess.open(OS.get_environment(Session.OUTPUT).path_join("custo.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(data));f.close()
	var shutdown:=await Session.Shutdown.shutdown(self,app)
	print("PASS" if not bad else "FAIL")
	quit(0 if not bad and shutdown.released else 1)

func build(name_:String)->void:
	var celia:Dictionary=app._person("celia")
	match name_:
		"diario":
			game.quest_index=4
			app.show_journal()
		"memorias":
			game.quest_index=18
			app._show_story_history(app.show_journal)
		"mural":app._show_requests("",app.show_journal,true)
		"moradores":app.show_people("celia")
		"calendario":app.show_social_calendar(0)
		"presente":app.show_gifts(celia)
		"conversa":app._show_baltazar_mail(app._person("baltazar"))
		"correio":app._show_post_ledger()

func linger(n:int)->void:
	for i:int in n:await process_frame
