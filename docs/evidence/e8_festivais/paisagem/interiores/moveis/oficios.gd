extends SceneTree
## Controlled camera studies of the published work poses in their actual rooms.
## The other route tests exercise daily arrivals; this isolates hand/object registration.
const Work := preload("res://scripts/e3_resident_work.gd")
const Shutdown:=preload("res://tests/scene_shutdown.gd")
const Chamber:=preload("res://scripts/aurora_blue_chamber.gd")
const Pilot:="res://docs/evidence/e8_festivais/paisagem/interiores/estudo.gd"
const SIZE:=Vector2i(208,138)
var scene:Node
var game:Node
var results:Dictionary
var frames:=0
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var errors:=PackedStringArray()
var group:=0
var index:=0
var gallery:Image
var report:Dictionary
var initial_states:Dictionary
func _initialize()->void:
	start.call_deferred()
func start()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or not output or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load(Pilot).new() if "--pilot" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://oficios"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.minutes=650
	game.pet=true
	game.clovis=true
	game.flags["boss8"]=true
	game.flags[Chamber.PHASE_FLAG]=Chamber.Phase.SENT
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	initial_states=scene.npc_states.duplicate(true)
	var sequence:=Work.STATIONS.duplicate(true)
	sequence.erase("iara_fishing")
	sequence["bento"]={"position":scene.forge_station,"key":"forge","area":"bento_workshop"}
	var ordered:=sequence.keys()
	ordered.sort()
	for id:String in ordered:await examine(id,sequence[id])
	if index>0:save_page()
	await specimens()
	var done:=await Shutdown.shutdown(self,scene)
	var file:=FileAccess.open(output.path_join("oficios.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"jobs":results,"gallery":report,"frames":frames,"errors":errors},"  "))
	file.close()
	print("Ofícios · ",results.size()," atividades · ",frames," imagens do jogo · ",errors.size()," problemas.")
	quit(0 if done.released and errors.is_empty() else 1)
func problem(message:String)->void:
	push_error(message)
	errors.append(message)
func visit(area:String)->void:
	scene.npc_states=initial_states.duplicate(true)
	scene.set_region(area,Vector2.ZERO,false)
	for tick in 2:scene._process(1./60.)
	scene.ui.hud.hide()
	for npc:String in scene.npc_states:
		if scene.npc_states[npc].area==area:scene.npc_states[npc].area=""
	scene.nearest.clear()
func snap(point:Vector2)->Image:
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	frames+=1
	var view:=root.get_texture().get_image()
	var middle:=Vector2i(scene.get_global_transform_with_canvas()*point)
	var area:=Rect2i(middle-SIZE/2,SIZE)
	area.position=area.position.clamp(Vector2i.ZERO,view.get_size()-SIZE)
	var crop:=view.get_region(area)
	crop.convert(Image.FORMAT_RGB8)
	return crop
func examine(id:String,station:Dictionary)->void:
	visit(station.area)
	var person:String=station.get("resident",id)
	var at:Vector2=station.position
	if not scene.npc_states.has(person):
		problem("Falta "+id)
		return
	var state:Dictionary=scene.npc_states[person]
	state.area=station.area
	state.pos=at
	state.routine_key=station.key
	state.moving=false
	if not scene.available_npcs().any(func(n:Dictionary)->bool:return n.id==person):problem("Morador ausente "+id)
	var bento:=id=="bento"
	if not bento and not id in scene.resident_work.clips:
		problem("Atividade sem arte "+id)
		return
	var poses:Array=scene.forge_frames if bento else scene.resident_work.clips[id].frames
	var images:Array[Image]
	var hashes:Dictionary
	var times:Array[float]
	var shots:=0
	var elapsed:=0.
	for frame in poses.size():
		var seconds:float=poses[frame].seconds
		times.append(seconds)
		if bento:
			scene.forge_frame=frame
		else:
			scene.resident_work._time[id]=elapsed
			scene.resident_work.update(seconds*.5,scene.npc_states,station.area,true,true,{})
			if scene.resident_work.pose(person).is_empty() or scene.resident_work.frames[id]!=frame:problem("Gesto ausente "+id)
		elapsed+=seconds
		var image:=await snap(at+Vector2(0,-43))
		images.append(image)
		hashes[hash(image.get_data())]=true
		image.save_png(output.path_join(id+"-%02d.png"%frame))
		shots+=1
	if hashes.size()<2:problem("Sem mudança visível "+id)
	results[id]={"person":person,"station":[at.x,at.y],"area":station.area,"poses":shots,"different":hashes.size(),"durations":times}
	if not index:
		group+=1
		gallery=Image.create_empty(SIZE.x*3,SIZE.y*6,false,Image.FORMAT_RGB8)
		report[group]=[]
	report[group].append(id)
	for i:int in 3:
		gallery.blit_rect(images[floori(shots*i/3.)],Rect2i(Vector2i.ZERO,SIZE),Vector2i(i*SIZE.x,index*SIZE.y))
	index+=1
	if index==6:save_page()
func save_page()->void:
	gallery.get_region(Rect2i(0,0,SIZE.x*3,SIZE.y*index)).save_png(output.path_join("gestos-%d.png"%group))
	index=0
func specimens()->void:
	visit("amelia_archive")
	var centers:=Vector2.ZERO
	for piece:Dictionary in scene.world.props:
		if piece.id=="field_exhibits":centers=piece.furniture.rect.get_center()
	if centers==Vector2.ZERO:
		problem("Acervo ausente")
		return
	var book:=Image.create_empty(SIZE.x*2,SIZE.y*4,false,Image.FORMAT_RGB8)
	var hashes:Dictionary
	for bits:int in 8:
		game.reward_receipts.clear()
		for bit:int in 3:
			if bits&(1<<bit):game.reward_receipts["archive-exhibit:"+["wings","waters","memory"][bit]]=true
		var image:=await snap(centers)
		hashes[hash(image.get_data())]=true
		book.blit_rect(image,Rect2i(Vector2i.ZERO,SIZE),Vector2i(SIZE.x*(bits%2),SIZE.y*(bits/2)))
	if hashes.size()!=8:problem("Há peças escondidas no acervo")
	book.save_png(output.path_join("vitrine.png"))
