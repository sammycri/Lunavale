extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const Candidate := "res://docs/evidence/e8_festivais/paisagem/casario/soleiras/prova.gd"
const DoorAtlas:=preload("res://scripts/landscape/settlement/threshold/library.gd")
var cases:Array[Dictionary]
var checked:=0
var frames:=0
var crossed:=0
var seen:Dictionary
var video:FileAccess
var movies:=false
var view:=""
var current:=""
var focused:=false
var windowed:=false
var short_case:=false
var minute:=660

func check(condition:bool, label:String)->void:
	checked+=1
	if not condition:errors.append(current+" "+label)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2);return
	var flags:=OS.get_cmdline_user_args()
	short_case="--short" in flags
	movies="--film" in flags
	windowed=DisplayServer.get_name()!="headless"
	if "--night" in flags:minute=1198
	scene=load(Candidate).new() if "--study" in flags else load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://soleiras"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	game.clovis=true
	unlock_workshop()
	scene.started=true
	scene.ui.close()
	if scene.get("doors")==null:
		push_error("Cena sem portas animadas.")
		quit(2);return
	if windowed:resize_to(PLAYER_VIEW)
	var art:=load(DoorAtlas.PATH) as Texture2D
	check(art!=null and art.get_width()*art.get_height()*4<=3*1024*1024,"prancha")
	for area:String in SITES:
		scene.set_region(area,SITES[area],false)
		discover(area,0)
	for level:int in [1,2]:
		game.house_level=level
		scene.set_region("farm",SITES.farm,false)
		discover("farm",level)
	check(cases.size()==31,"quantidade de passagens "+str(cases.size()))
	for c:Dictionary in cases:
		if short_case and c.art not in ["house","celia","depot","forge","repair","tides"]:continue
		current=c.art
		for mode in ["caminhada","corrida"]:
			await journey(c,mode)
		if c.art=="house":
			await side_case(c)
			await reduced_case(c)
			await citizen_case(c)
		if c.art in ["repair","tides"]:await lock_case(c)
	var log:=FileAccess.open(output.path_join("portas.json"),FileAccess.WRITE)
	log.store_string(JSON.stringify({"runs":measurements,"doors":cases,"crossings":crossed,"frames":frames,"checks":checked,
		"graphics":windowed,"minutes":minute,"errors":errors},"  "))
	var freed:=await Shutdown.shutdown(self,scene)
	for err in errors:push_error(err)
	print(checked," verificações, ",crossed," travessias, ",frames," quadros, ",errors.size()," falhas")
	quit(0 if errors.is_empty() and freed.released else 1)

func discover(area:String,level:int)->void:
	for prop:Dictionary in scene.world.props:
		if not prop.has("door_sill") or not prop.has("settlement"):continue
		var art:String=prop.settlement.art
		if seen.has(art):continue
		check(DoorAtlas.VIEWS.has(art),"modelo "+art)
		var at:Vector2=prop.door_sill
		var portal:Dictionary=scene.world.boundary_transition(at)
		check(not portal.is_empty(),"destino de "+art)
		if portal.is_empty():continue
		seen[art]=true
		cases.append({"area":area,"target":portal.target,"at":at,"art":art,"level":level})

func setup(c:Dictionary)->void:
	game.house_level=c.level
	game.minutes=minute
	scene.set_region(c.area,c.at+Vector2.DOWN*32,false)
	scene.ui.close()
	scene.transition_cooldown=0.
	scene.doors.zone=""
	scene.doors.generation=-1
	scene.doors.tick(scene,0,false)
	var foot:Vector2=c.at+Vector2.DOWN*32
	for n in 51:
		var next:Vector2=scene.world.move_actor(foot,Vector2.DOWN)
		if next==foot:break
		foot=next
	scene.hero=foot
	scene.update_camera(0.,true)

func journey(c:Dictionary,mode:String)->void:
	setup(c)
	focused=windowed and mode=="caminhada" and c.art in ["house","forge","depot","celia","glass","repair","tavern","study"]
	if focused and movies:video=FileAccess.open(output.path_join(c.art+".rgb"),FileAccess.WRITE)
	var running:=mode=="corrida"
	if running:Input.action_press("run")
	for i in 12:await frame()
	if focused:save_picture(c.art+"-fechada")
	Input.action_press("move_up")
	var aperture:=PackedFloat32Array()
	var position:=PackedFloat32Array()
	var widest:=0.
	var caught:=false
	var mid:=false
	for loop in 85:
		await frame()
		if scene.world.region!=c.area:break
		var f:=angle(c)
		position.append(scene.hero.y-c.at.y)
		aperture.append(f)
		widest=maxf(f,widest)
		if focused and f>=.53 and not mid:
			save_picture(c.art+"-abrindo")
			mid=true
		if focused and f>=.99 and not caught:
			save_picture(c.art+"-aberta")
			caught=true
	Input.action_release("move_up")
	if running:Input.action_release("run")
	check(widest>.70,"abertura "+mode+" "+str(widest))
	check(scene.world.region==c.target,"entrada "+mode)
	if scene.world.region!=c.target:
		video=null
		return
	crossed+=1
	if focused:save_picture(c.art+"-dentro")
	for i in 31:await frame()
	Input.action_press("move_down")
	for tick in 135:
		await frame()
		if scene.world.region!=c.target:break
	check(scene.world.region==c.area,"saída "+mode)
	check(game.save_game(),"salvar após retorno "+mode)
	var returned:=angle(c)
	check(returned>.70,"abertura de volta "+str(returned))
	if scene.world.region==c.area:crossed+=1
	for tick in 22:await frame()
	Input.action_release("move_down")
	for tick in 16:await frame()
	var closed:=angle(c)
	check(closed<.01,"continua aberta "+mode)
	if video:video.close()
	video=null
	measurements.append({"name":c.art,"mode":mode,"amount":Array(aperture),"feet":Array(position),"return":returned,"close":closed})
	focused=false

func angle(c:Dictionary)->float:
	if not scene.doors.slots.has(c.art):return 0.
	return scene.doors.slots[c.art].angle

func frame()->void:
	frames+=1
	game.minutes=minute
	scene._process(1.0/60)
	scene.ui.hud.hide()
	if windowed and focused:
		await process_frame
		await RenderingServer.frame_post_draw
		if video and frames%2==0:
			var image:=root.get_texture().get_image()
			image.convert(Image.FORMAT_RGB8)
			video.store_buffer(image.get_data())
	elif frames%45==0:await process_frame

func unlock_workshop()->void:
	var chamber=load("res://scripts/aurora_blue_chamber.gd")
	game.flags["boss8"]=true
	game.flags[chamber.PHASE_FLAG]=chamber.Phase.SENT

func lock_case(c:Dictionary)->void:
	if c.art=="repair":
		game.clovis=false
		var chamber=load("res://scripts/aurora_blue_chamber.gd")
		game.flags.erase(chamber.PHASE_FLAG)
		game.flags.erase("boss8")
	if c.art=="tides":game.pet=false
	setup(c)
	Input.action_press("move_up")
	var widest:=0.
	for tick in 60:
		await frame()
		widest=maxf(widest,angle(c))
	Input.action_release("move_up")
	check(widest==0 and scene.world.region==c.area,"entrada fechada por história")
	game.clovis=true
	unlock_workshop()
	game.pet=true

func side_case(c:Dictionary)->void:
	setup(c)
	scene.hero=c.at+Vector2(-42,30)
	scene.doors.tick(scene,0,false)
	Input.action_press("move_right")
	var peak:=0.
	for tick in 48:
		await frame()
		peak=maxf(peak,angle(c))
	Input.action_release("move_right")
	check(peak==0 and scene.world.region==c.area,"passagem lateral abre a porta")

func reduced_case(c:Dictionary)->void:
	setup(c)
	scene.hero=c.at+Vector2.DOWN*50
	scene.doors.tick(scene,0,true)
	scene.hero-=Vector2.DOWN
	scene.doors.tick(scene,1./60,true)
	check(angle(c)==1.,"movimento reduzido")

func citizen_case(c:Dictionary)->void:
	setup(c)
	scene.doors.tick(scene,0,false)
	var portal:Dictionary=scene.doors.slots[c.art].portal
	var p:Vector2=portal.trigger.get_center()
	var actor:={"area":c.area,"moving":true,"pos":p+Vector2.DOWN*24,"route":PackedVector2Array([p]),"crossing":portal}
	scene.doors._citizens({"guest":actor})
	check(scene.doors.requested.has(c.art),"morador entrando")
	actor.route=PackedVector2Array([p+Vector2.LEFT*60])
	scene.doors._citizens({"guest":actor})
	check(not scene.doors.requested.has(c.art),"rota antiga")
