extends SceneTree
## Real headings in the smallest safe rectangle and in the wide view.
const Content:=preload("res://scripts/content.gd")
const Pause:=preload("res://scripts/interface/pause.gd")
const UI="res://scripts/interface.gd"
const Postcard=preload("res://scripts/interface/postcard.gd")
const SHAPES=[
	[Vector2i(960,540),Vector4.ZERO],[Vector2i(800,450),Vector4.ZERO],
	[Vector2i(640,360),Vector4.ZERO],[Vector2i(640,360),Vector4(31,8,8,19)],
	[Vector2i(480,280),Vector4.ZERO],[Vector2i(480,360),Vector4.ZERO],
	[Vector2i(980,320),Vector4(21,0,23,15)],
]
var ui:CanvasLayer
var checks:=0
var cases:=0
var errors:Dictionary
var profiles:Array[Dictionary]
var sheets:=0
var current:Dictionary

func _initialize()->void:
	run.call_deferred()

func require(ok:bool,name_:String,context:String)->void:
	checks+=1
	if ok:return
	if not errors.has(name_):errors[name_]={"total":0,"examples":[]}
	errors[name_].total+=1
	if errors[name_].examples.size()<4:errors[name_].examples.append(context+" "+str(current.size_))

func run():
	if OS.get_environment("LUNAVALE_E8_PROFILE").is_empty():
		quit(2)
		return
	var world=load("res://scripts/world.gd")
	ui=load(UI).new()
	ui.slice_theme=true
	ui.crafted_ui=true
	root.add_child(ui)
	var actions:Dictionary={}
	for action in Pause.GUIDES:actions[action]=ui.close
	var names:Dictionary=world.NAMES.duplicate()
	names["aurora"]="Mina da Aurora · 12"
	names["abyss"]="Abismo das Memórias · 24"
	for configuration:Array in SHAPES:
		var shape:Vector2i=configuration[0]
		root.size=shape
		root.content_scale_size=shape
		await process_frame
		ui.set_safe_insets(configuration[1])
		for k in 4:
			var big:=k%2==1
			ui.touch_hints=k>=2
			ui.large_story_text=big
			current={"size_":str(shape),"safe":str(ui.root.size),"big":big,"touch":ui.touch_hints,"scroll":0,"shown":0,"cases":0,"objective_below":0}
			var index:=0
			for id:String in names:
				var quest:Dictionary=Content.QUESTS[index%Content.QUESTS.size()]
				var target:=Vector2(ui.root.size.x*(.2 if index%2 else .8),ui.root.size.y/2)
				ui._actor_on_screen=Rect2(target,Vector2.ONE)
				ui.show_pause_screen({"region":id,"season":index%4,"location":names[id],"day_label":"Primavera · dia 123 · 23:59","quest_title":quest.title,"quest_objective":quest.objective},actions)
				require(ui.modal,"overlay",id)
				await process_frame
				await process_frame
				var p:=ui.panel.get_node("Postcard") as Pause
				var close:=p.header.find_child("CloseScreen",true,false) as Control
				var boundary:Rect2=ui.panel.get_global_rect().grow(1)
				var top:=p.header.get_global_rect().grow(1)
				for label:Label in [p.place,p.date,p.print_name]:
					if label.visible:
						var size_:Vector2=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size"))
						var box=Rect2(label.global_position,size_)
						require(top.encloses(box),"headroom",id)
						require(not box.intersects(close.get_global_rect()),"title overlaps button",id)
				require(ui.root.get_global_rect().grow(1).encloses(boundary.grow(-1)),"safe frame",id)
				if shape.x>=640:require(not ui.panel.get_rect().has_point(target),"covers character",id)
				for b:Button in p.actions.values():
					require(boundary.encloses(b.get_global_rect()),"bound "+b.text,id)
					require(b.size.y>=(40 if ui.touch_hints else 30) and not b.disabled,"size "+b.text,id)
				require(p.actions.resume.has_focus(),"resume focus",id)
				if p.paper.visible:
					current.shown+=1
					if p.reader.get_v_scroll_bar().visible:current.scroll+=1
					var box:=p.reader.get_global_rect()
					var rect:=p.objective.get_global_rect()
					if rect.position.y+10>box.end.y:current.objective_below+=1
				current.cases+=1
				cases+=1
				index+=1
			profiles.append(current)
	for group in Postcard.PLACES:
		var texture:Texture2D=load(Postcard.source(group))
		require(texture.get_size()==Postcard.SIZE*Vector2(1,4),"sheet",group)
		sheets+=1
	for id in Postcard.DETAILS:
		var plate:=Postcard.object(id)
		require(plate!=null and plate.get_size()==Postcard.SIZE,"object",id)
	for season:int in 4:
		for id:String in ["town","grove","forest","farm","lake","marsh","stone"]:
			var edition:=Postcard.edition(id,"",season,1,false)
			require(edition.key==id and edition.face==season,"outdoor",id)
			require(Postcard.edition("interior",id,season,1,false)==edition,"parent",id)
	for depth:int in range(1,25):
		var edition:=Postcard.edition("mine","",0,depth,true)
		require(edition.key=="abyss" and edition.face==(depth-1)/6,"gallery",str(depth))
		if depth<13:
			edition=Postcard.edition("mine","",0,depth,false)
			require(edition.key=="aurora" and edition.face==(depth-1)/3,"gallery",str(depth))
	for id:String in Postcard.SHRINES:
		var edition:=Postcard.edition(id,"",2,1,false)
		require(edition.key=="sanctuaries" and edition.face==Postcard.SHRINES.find(id),"sanctuary",id)
	require(Postcard._recent.size()==Postcard.LIMIT and Postcard._prints.size()==Postcard.LIMIT,"bounded",str(Postcard._recent))
	Postcard.clear_prints()
	require(Postcard._recent.is_empty() and Postcard._prints.is_empty(),"released","prints")
	var result={"profiles":profiles,"failed":errors,"checks":checks,"cases":cases,"places":names.size(),"sheets":sheets,"objects":Postcard.DETAILS.size()}
	var file:=FileAccess.open(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("postais.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result))
	file.close()
	print(cases," cases ",checks," tests ",errors)
	ui.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
