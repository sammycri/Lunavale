extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Walk in the retail scene. Compare two exposures of each frame by hiding
## only the trail layer, then expose the same pixels with the trail visible.
const Frame:=preload("res://scripts/landscape/terrain/steps/paint.gd")
const STUDY:="res://docs/evidence/e8_festivais/paisagem/terreno/passadas/candidata.gd"
var name_:=""
var pond:=Vector2.ZERO
var total:=0
var changed_px:=0
var raw:FileAccess
var movie:=false
var footprint_count:=0
var inspected:Array[Dictionary]
var attempts:=PackedInt32Array()
var marked:=Vector2.ZERO
var rect:=Rect2i(0,0,960,540)
var state:Dictionary={}

func check(found:bool,label:String)->void:
	total+=1
	if not found:errors.append(name_+" "+label)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var pilot:="--study" in OS.get_cmdline_user_args()
	movie="--film" in OS.get_cmdline_user_args()
	scene=load(STUDY).new() if pilot else load("res://scenes/release.tscn").instantiate()
	root.add_child(scene)
	scene.save_directory="user://passadas"
	scene.set_process(false)
	scene.started=true
	scene.ui.close()
	scene.ui.hide()
	game=root.get_node("Game")
	game.new_game()
	resize_to(PLAYER_VIEW)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if not scene.get("step_trail"):
		quit(3)
		return
	for place:String in SITES:
		game.day=43
		setup(place,SITES[place])
		var field:Frame=layer()
		check(field and field.pigment==scene.world._painted.colors and not field.wet,"material "+place)
	for plan in [[43,"neve"],[54,"sol-de-inverno"],[4,"chuva"],[1,"primavera"]]:
		await walk(int(plan[0]),str(plan[1]),false)
	await walk(43,"neve-reduzida",true)
	await walk(4,"chuva-reduzida",true)
	await boundaries()
	var answer:={"checks":total,"pilot":pilot,"errors":errors,"pixels":changed_px,"walks":inspected}
	var file:=FileAccess.open(output.path_join("passos.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(answer,"  "))
	var end:=await Shutdown.shutdown(self,scene)
	for e in errors:push_error(e)
	print(total," verificações, ",changed_px," pixels, ",errors.size()," falhas.")
	quit(0 if errors.is_empty() and end.released else 1)

func layer()->Frame:return scene.step_trail.plane
func setup(place:String,at:Vector2)->void:
	scene.step_trail.clear()
	scene.set_region(place,at,false)
	scene.ui.close()
	scene.ui.hide()
	scene._process(1./60)
func hold()->void:
	scene._process(1./60)
	scene.ui.hide()
func refresh()->void:
	await process_frame
	await RenderingServer.frame_post_draw
func shot()->Image:return root.get_texture().get_image()
func recording()->void:
	if not raw:return
	await refresh()
	var im:=shot().get_region(rect)
	im.convert(Image.FORMAT_RGB8)
	raw.store_buffer(im.get_data())

func walk(day:int,word:String,reduced:bool)->void:
	game.day=day
	game.minutes=597
	name_=word
	scene.preferences.values.reduced_effects=reduced
	setup("farm",Vector2(459,689))
	if day==4:
		setup("town",Vector2(450,545))
		if pond.is_zero_approx():pond=find_rain()
		setup("town",pond)
	var layer_:Frame=layer()
	var enabled:=day>42 or day==4 and not reduced
	check((layer_.pigment!=null)==enabled,"ativação")
	if day>42:
		check(layer_.span==(10. if day==43 else 24.),"duração da neve")
	for i in 10:hold()
	var start:Vector2=scene.hero
	var projected:Array[Dictionary]=[]
	var expected:=0
	for film in ["neve","sol-de-inverno","chuva"]:
		if movie and film==word:raw=FileAccess.open(output.path_join(word+".rgb"),FileAccess.WRITE)
	Input.action_press("move_right")
	var touched:=0
	var best:=0
	for i in 174:
		if i==76:Input.action_press("run")
		var prior:float=scene.gait_phase
		var n:=layer_.revision
		hold()
		var before:=floori((prior+.38)*2)
		var after:=floori((scene.gait_phase+.38)*2)
		var difference:=posmod(after-before,2)
		if enabled and difference:
			expected+=1
			var slot:=posmod(layer_.head-1,Frame.LIMIT)
			var p:Vector2=layer_.positions[slot]
			var hero:Vector2=scene.hero
			# The last entry can belong to a resident in this frame.
			if p.distance_to(hero)>7 and layer_.count>=2:
				p=layer_.positions[posmod(slot-1,Frame.LIMIT)]
			check(layer_.revision!=n and p.distance_to(hero)<6.,"sincronizar contato")
			projected.append({"frame":i,"feet":[hero.x,hero.y],"mark":[p.x,p.y],"phase":scene.gait_phase})
		if i%2==0:await recording()
		if enabled and (i%24==19 or (day==4 and i%12==7)):
			var px:=await picture(word,best)
			best=maxi(best,px)
			touched+=px
	Input.action_release("move_right")
	Input.action_release("run")
	if raw:raw.close()
	raw=null
	check(scene.hero.distance_to(start)>260.,"pista da caminhada")
	if enabled:
		check(expected>=11,"quantidade de passos")
		for k in range(1,projected.size()):
			var a:Dictionary=projected[k-1]
			var b:Dictionary=projected[k]
			check((float(a.mark[1])-float(a.feet[1]))*(float(b.mark[1])-float(b.feet[1]))<0.,"pés alternados")
			var dist:float=float(b.mark[0])-float(a.mark[0])
			check(dist>=20. and dist<=36.,"ritmo")
		check(touched>20,"marcas visíveis")
	else:check(layer_.count==0,"piso intacto")
	inspected.append({"sample":word,"count":expected,"pixels":touched,"positions":projected,"distance":scene.hero.distance_to(start)})
	changed_px+=touched

func picture(title:String,best:int)->int:
	await refresh()
	var color:=shot()
	var center:Vector2=scene.get_global_transform_with_canvas()*scene.hero
	var probe:=Rect2i(Vector2i(center)-Vector2i(400,12),Vector2i(400,30)).intersection(Rect2i(Vector2i.ZERO,PLAYER_VIEW))
	layer().hide()
	await refresh()
	var clear:=shot()
	layer().show()
	var a:=clear.get_region(probe).get_data()
	var b:=color.get_region(probe).get_data()
	var count:=0
	for i in range(0,a.size(),4):
		if absi(a[i]-b[i])+absi(a[i+1]-b[i+1])+absi(a[i+2]-b[i+2])>12:count+=1
	if count>best:
		color.save_png(output.path_join(title+"-marcas.png"))
		clear.save_png(output.path_join(title+"-base.png"))
	return count

func find_rain()->Vector2:
	# Find an uninterrupted strip crossing the rain hollows, using the
	# authored climate field. This readback occurs only in the test.
	var soil:Image=scene.world._painted.colors.climate.get_image()
	var best:=-1.
	var origin:=Vector2.ZERO
	for y in range(310,990,8):
		for x in range(84,1060,20):
			var wet:=0.
			for xx in range(x+15,x+410,12):
				wet+=smoothstep(.50,.66,soil.get_pixel((xx+192)/4,(y+192)/4).g)
			if wet<=best:continue
			var clear:=true
			for xx in range(x,x+447,7):
				if not scene.world.walkable(Vector2(xx,y)):
					clear=false
					break
			if clear:
				best=wet
				origin=Vector2(x,y)
	print("Poças ",origin," ",best)
	return origin

func boundaries()->void:
	name_="limites"
	scene.preferences.values.reduced_effects=false
	game.day=43
	setup("farm",Vector2(460,692))
	var plane:Frame=layer()
	var count_:=plane.count
	plane.resident("caminhante",Vector2(442,690),Frame.BOOT,18.)
	plane.resident("caminhante",Vector2(642,690),Frame.BOOT,18.)
	check(plane.count==count_,"mudança instantânea")
	for style in [Frame.FROG,Frame.PAW,Frame.CHILD]:
		var id:=str(style)
		for i in 22:plane.resident(id,Vector2(460+i,688),style,19.)
		check(plane.types[posmod(plane.head-1,Frame.LIMIT)]==style,"forma para "+id)
	for i in 520:plane.impress(Vector2(460+i,688),Vector2.RIGHT,i%2,Frame.BOOT)
	check(plane.count==Frame.LIMIT,"limite")
	var old:=plane.positions[plane.first]
	check(old.x>880,"substituição da mais velha")
	var simulated:=plane.clock
	scene.ui.modal=true
	plane.remember(scene,1.,0.)
	check(plane.clock==simulated,"pausa")
	scene.ui.modal=false
	for i in 54:plane.remember(scene,.21,scene.gait_phase)
	check(plane.count==0,"cobertura pela neve")
	plane.impress(Vector2(460,688),Vector2.UP,1,Frame.BOOT)
	scene.set_region("farm_house",Vector2(412,465),false)
	scene._process(.02)
	check(plane.count==0 and plane.pigment==null and not plane.visible,"dentro de casa")
	game.day=1
	setup("farm",Vector2(459,692))
	check(not plane.visible,"outro dia")
