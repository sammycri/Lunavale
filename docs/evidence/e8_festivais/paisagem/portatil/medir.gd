extends "res://scripts/release_campaign.gd"
## Performance and walk-through from the complete packaged campaign.
## This script lives solely in a marked temporary copy of the project.
const Paths=preload("res://scripts/probe_paths.gd")
var probe_run:Dictionary={}
var probe_initial:Dictionary={}
var probe_memory:Dictionary={}
var probe_errors:Array[String]=[]
var probe_shots:Dictionary={}
var probe_available:Dictionary={}
var probe_checks:=0
var probe_post:=false

func _ready()->void:
	super()
	set_process(false)
	set_physics_process(false)
	AudioServer.set_bus_mute(0,true)
	probe_go.call_deferred()

func show_opening_prologue()->void:
	# Begin at the normal playable state after the introduction.
	ui.close()

func probe(ok:bool,why:String)->void:
	probe_checks+=1
	if not ok:
		probe_errors.append(why)
		print("Probe failed: ",why)

func probe_go()->void:
	# Always send a diagnostic on the last stable scene on timeout.
	get_tree().create_timer(310.).timeout.connect(probe_expired)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)
	await RenderingServer.frame_post_draw
	probe_residency("title")
	var start:=Time.get_ticks_usec()
	probe(ui.screen_id=="title","Title loaded")
	new_game()
	var sync_us:=Time.get_ticks_usec()-start
	await probe_frame()
	var ready_us:=Time.get_ticks_usec()-start
	probe_initial={"new_game_us":sync_us,"new_game_draw_us":ready_us}
	probe(world.region=="farm" and started,"New story at the farm")
	await probe_run_frames("farm",470,16)
	probe_lighting("farm")
	await probe_photo("farm")
	var day:=Game.day
	for i in 3:Game.sleep_day()
	probe(Game.day==day+3 and Game.day==4,"Arrived at the fourth day")
	set_region("town",Vector2(272,528),false)
	Game.minutes=633.
	await probe_frame()
	hero=Vector2(272,528)
	find_nearest()
	probe(nearest.get("role")=="stall","Stall opens by the road")
	probe(interact_at_pointer(Vector2(272,489)),"Pointer reached stall")
	await probe_frame()
	probe(ui.screen_id=="festival_market","Market ready")
	await probe_photo("market")
	var purse:int=Game.money
	probe_input("interact")
	probe_input("interact")
	probe(ui.screen_id=="festival_bought" and Game.money==purse-48 and Game.festival_display("post").piece,"Paper purchased once from stall")
	probe_input("pause")
	await probe_frame()
	probe(not ui.modal,"Stall closed")
	if ui.modal:ui.close()
	hero=Vector2(128,511)
	find_nearest()
	probe_input("interact")
	await probe_frame()
	probe(ui.screen_id=="festival_game","Festival game opens")
	await probe_photo("table")
	await probe_game()
	probe(Game.save_game(),"Valid progress after receiving a festival piece")
	if ui.modal:ui.close()
	Game.sleep_day()
	probe(Game.day==5 and Game.weather_kind()=="clear","Clear sky on day five")
	Game.minutes=1210.
	set_region("town",Vector2(460,555),false)
	await probe_frame()
	var initial:=hero
	Input.action_press("move_right")
	await probe_run_frames("walk",1210,45)
	Input.action_release("move_right")
	probe(hero.distance_to(initial)>35,"Travel under the lamps")
	probe_run.walk["travel"]=hero.distance_to(initial)
	probe_lighting("town")
	await probe_photo("lamp")
	var entry:=Vector2.ZERO
	for door:Dictionary in world.portals:
		if door.target=="celia_house":
			entry=door.trigger.get_center()
			break
	probe(entry!=Vector2.ZERO,"Door to tea house on square")
	if entry!=Vector2.ZERO:
		hero=entry+Vector2(0,41.)
		Input.action_press("move_up")
		for i in 57:
			await probe_frame()
			if world.region=="celia_house":break
		Input.action_release("move_up")
	probe(world.region=="celia_house","Entered tea house via movement")
	if world.region!="celia_house":set_region("celia_house",Vector2(512,437),false)
	await probe_run_frames("tea_evening",1214,27)
	await probe_photo("tea_evening")
	Game.sleep_day()
	await probe_run_frames("tea_day",486,27)
	probe_lighting("celia_house")
	await probe_photo("tea_day")
	set_region("lake",Vector2(1147,674),false)
	await probe_run_frames("wharf",1222,24)
	probe_lighting("lake")
	await probe_photo("wharf")
	Game.sleep_day()
	set_region("forest",Vector2(742,525),false)
	await probe_run_frames("forest",456,24)
	probe_lighting("forest")
	await probe_photo("forest")
	probe(Game.save_game(),"Valid progress after the route")
	await probe_gardens()
	await probe_vaults()
	await probe_geology()
	await probe_winter_lights()
	probe_initial["assets"]=probe_assets()
	probe_report()

func probe_game()->void:
	if ui.screen_id!="festival_game":return
	var panel:Control=ui.panel.get_child(0)
	probe_input("interact")
	for i in 6:
		await probe_stage(panel,"sort")
		var state:Dictionary=panel.snapshot()
		probe(state.get("phase")=="sort","Sorting letter "+str(i))
		if not state.has("card"):return
		var mark:Vector3i=state.card
		var assigned:=mark.x if mark.z else mark.y
		for j in 4:
			if panel.snapshot().navigation==assigned:break
			probe_input("move_right")
		probe_input("interact")
	await probe_stage(panel,"sign")
	probe(panel.snapshot().phase=="sign","Letters sorted")
	probe_input("interact")
	await probe_stage(panel,"review")
	probe(panel.snapshot().phase=="review","Stamp preview")
	probe_input("interact")
	probe(ui.screen_id=="festival_receipt" and Game.festival_display("post").has_keepsake,"Keepsake saved")
	probe_input("interact")
	probe(not ui.modal,"Finished first festival visit")

func probe_stage(panel:Control,next:String)->void:
	for step in 90:
		if not is_instance_valid(panel) or panel.snapshot().phase==next:return
		await probe_frame()

func probe_residency(name:String)->void:
	var totals:Dictionary={}
	var textures:Array[Array]=[]
	for p:String in Paths.FILES:
		var path:="res://assets/"+p
		if not ResourceLoader.has_cached(path):continue
		var resource:=ResourceLoader.get_cached_ref(path)
		if not resource is Texture2D:continue
		var size:Vector2=resource.get_size()
		var bytes:=int(size.x*size.y*4.)
		textures.append([p,bytes])
		var key:=p.get_slice("/",1) if p.begins_with("art/") else p.get_slice("/",0)
		if key.contains("."):key="legacy"
		totals[key]=int(totals.get(key,0))+bytes
	textures.sort_custom(func(a:Array,b:Array)->bool:return a[1]>b[1])
	probe_memory[name]={"sampled":textures.size(),"rgba8_by_family":totals,"top_rgba8":textures.slice(0,14),
		"texture_bytes":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)}

func probe_adapter()->String:
	if not OS.has_feature("web"):return RenderingServer.get_video_adapter_name()
	var adapter:Variant=JavaScriptBridge.eval("(() => {const c=document.querySelector('canvas').getContext('webgl2');const e=c.getExtension('WEBGL_debug_renderer_info');return e?c.getParameter(e.UNMASKED_RENDERER_WEBGL):c.getParameter(c.RENDERER);})()")
	return str(adapter)

func probe_input(id:String)->void:
	var action:=InputEventAction.new()
	action.action=id
	action.pressed=true
	action.strength=1.
	get_viewport().push_input(action,true)
	action=action.duplicate()
	action.pressed=false
	get_viewport().push_input(action,true)

func probe_gardens()->void:
	var colors:=PackedStringArray()
	new_game()
	set_region("farm_house",Vector2.INF,false)
	probe(Game.add("copper_lamp",1),"Copper lamp supplied to the bag")
	probe(Game.place_house_item("kitchen_corner","copper_lamp").success,"Lamp placed from bag")
	var labels:=["spring","summer","autumn","winter"]
	for season:int in 4:
		var planned:=season*14+3
		for night in maxi(0,planned-Game.day):Game.sleep_day(false)
		probe(Game.day==planned,"Reached seasonal date by sleeping")
		Game.minutes=1223. if season==3 else 488.
		set_region("farm_house",Vector2.INF,false)
		for _i in 3:await probe_frame()
		var room:RefCounted=world.interior_renderer
		var garden:Texture2D=room.get("garden")
		var expected:="res://assets/art/landscape/rooms/yard/farm_house-%d.webp"%season
		probe(garden!=null and garden.resource_path==expected,"Seasonal yard %s"%expected)
		probe(room.get("sill") is Texture2D,"Foundations and steps")
		probe((lightkit.field.get("wick_decor") as PackedVector2Array).size()==1,"Copper lamp installed")
		if season==3:probe(lightkit.night>.6,"Copper lamp lit at night")
		if garden:colors.append(garden.resource_path)
		probe(Game.save_game(),"Valid progress with a furnished seasonal house")
		await probe_photo("yard_"+labels[season])
	probe_available["gardens"]={"textures":colors,"seasons":4}

func probe_resonator(at:Vector2,id:String)->bool:
	for p:Vector2 in [at+Vector2.DOWN*15,at,at+Vector2.RIGHT*18,at+Vector2.LEFT*18,at+Vector2.UP*18]:
		if not world.walkable(p):continue
		hero=p
		find_nearest()
		if nearest.get("id")==id:
			probe_input("interact")
			return true
	probe(false,"Cannot reach "+id)
	return false

func probe_vaults()->void:
	# Independent material proof. Start from the Clóvis gate to exercise
	# all the ordinary in-world interaction callbacks and changing murals.
	new_game()
	Game.clovis=true
	Game.flags["clovis"]=true
	Game.minutes=718.
	for id:String in [Waters.AREA,Leaves.AREA,Echoes.AREA]:
		set_region(id,Vector2.ZERO,false)
		await probe_frame()
		var mural:Node=world.get("vault")
		probe(mural!=null and mural.visible and mural.stage!=null and mural.stage.place==id,"Mounted "+id)
		if not mural or not mural.visible:continue
		probe(not lightkit.present,"Mural uses own lights "+id)
		probe(not mural.pieces.is_empty() and mural.shader.get_shader_parameter("mural")==mural.stage.mural,"Own atlas and shader "+id)
		probe(is_zero_approx(mural.targets().w),"Initially sealed "+id)
		var focus:=Vector2(512,330)
		if id==Waters.AREA:
			probe_resonator(Waters.LEVEL,Waters.LEVEL_ID)
			probe_resonator(Waters.GATE,Waters.RETURN_ID)
			probe_resonator(Waters.LEVEL,Waters.LEVEL_ID)
			probe(Waters.mask(Game.flags)==Waters.RETURN,"Pontoon raised")
			focus=Vector2(531,352)
		elif id==Leaves.AREA:
			for k in Leaves.CONTROL_IDS.size():
				probe_resonator(Leaves.CONTROL_POINTS[k],Leaves.CONTROL_IDS[k])
			probe(Leaves.crossing_ready(Leaves.mask(Game.flags)),"Root bridge raised")
		else:
			for k in 3:
				probe_resonator(Echoes.READINGS[k],Echoes.READER_IDS[k])
			for k in [2,0,1]:
				probe_resonator(Echoes.CONTROLS[k],Echoes.CONTROL_IDS[k])
			probe(Echoes.chord(Game.flags)==3,"Chorus opened the archive")
		hero=world.nearest_walkable(focus)
		update_camera(0.,true)
		for i in 16:await probe_frame()
		probe(mural.phase.w>.99,"Final aperture "+id)
		probe_available[id]={"pieces":mural.pieces.size(),"mural_w":mural.stage.mural.get_width(),"mural_h":mural.stage.mural.get_height(),"phase":str(mural.phase)}
		probe(Game.save_game(),"Valid progress in "+id)
		await probe_photo(id)
	set_region("farm",Vector2(800,510),false)
	await probe_frame()
	probe(world.get("vault")!=null and not world.vault.visible and world.vault.stage==null and lightkit.present,"Vault releases after returning outside")

func probe_geology()->void:
	new_game()
	if ui.modal:ui.close()
	Game.set_flag("talk_rony")
	# Force the locations only to test installed GPU materials, not access
	# to later floors. The entrance route has its own campaign proof.
	for level:int in [1,7,12,-1]:
		var place:=absi(level)
		var abyss:bool=level<0
		if abyss:
			Game.quest_index=Content.QUESTS.size()
			Game.set_flag("home")
			set_region("stone",Vector2(1184,312),false)
			var ready:Dictionary=Game.prepare_abyss_expedition()
			probe(ready.get("valid",false),"Valid contract for the abyss")
		var label:="abyss_1" if abyss else "aurora_"+str(place)
		set_region("mine",Vector2.ZERO,false,place,abyss)
		await probe_frame()
		var layer:Node=world.get("gallery")
		probe(layer!=null and layer.visible,"Geological layer "+label)
		if not layer or not layer.visible:
			probe_errors.append(str([world.region, world.configuration_error,Game.world_seed]))
			continue
		probe(layer.slab!=null and layer.slab.valid(),"Rock palette "+label)
		probe(layer.brush.get_shader_parameter("stone")==layer.slab.index and layer.brush.get_shader_parameter("plan")==layer.field,"Real wall mask "+label)
		probe(layer.brush.get_shader_parameter("pigment")==layer.slab.inks,"Colors on the shader "+label)
		probe(layer.gear.texture!=null and layer.gear.frames.has("abyss" if abyss else "aurora"),"Stairway atlas "+label)
		for gate:Dictionary in world.interactions:
			if gate.id=="ascend":
				hero=world.nearest_walkable(gate.pos+Vector2.DOWN*30.)
				break
		update_camera(0.,true)
		probe_available[label]={"material":layer.rock_type,"stairs":layer.mount.ascending.size(),"slots":layer.gear.frames.size(),"index":[layer.slab.index.get_width(),layer.slab.index.get_height()]}
		await probe_run_frames(label,724.,18)
		probe(Game.save_game(),"Valid progress in "+label)
		await probe_photo(label)
	set_region("farm",Vector2(800,510),false)
	await probe_frame()
	probe(world.gallery!=null and not world.gallery.visible and lightkit.present,"Surface light restored after mine")

func probe_winter_lights()->void:
	new_game()
	if ui.modal:ui.close()
	for night in 45:Game.sleep_day(false)
	probe(Game.day==46 and Game.save_game(),"Reached winter with a valid calendar")
	Game.minutes=1212.
	set_region("marsh",Vector2(819,638),false)
	npc_states.clear()
	for i in 67:update_npcs(.35)
	ui.toast_timer=0
	await probe_frame()
	var hearth=lightkit.field.winter
	probe(hearth.sources.size()==6 and is_equal_approx(hearth.gain,1.),"Winter court illuminated")
	await probe_run_frames("winter_court",1212.,24)
	await probe_photo("winter_court")
	Game.sleep_day()
	Game.minutes=1212.
	await probe_frame()
	probe(hearth.sources.size()==0 and hearth.gain==0.,"Festival lamps retired the next day")

func probe_assets()->Dictionary:
	var missing:=PackedStringArray()
	var groups:Dictionary={}
	for p:String in Paths.FILES:
		var path:="res://assets/"+p
		var tag:="game"
		if p.begins_with("art/landscape/rooms/yard/"):tag="yard"
		elif p.begins_with("art/landscape/"):tag=p.get_slice("/",2)
		elif p.contains("festival"):tag="festival"
		groups[tag]=groups.get(tag,0)+1
		if not FileAccess.file_exists(path) and not ResourceLoader.exists(path):
			missing.append(p)
	probe(missing.is_empty(),"All expected resources and data are in the package")
	probe(groups.get("light",0)>8 and groups.get("rooms",0)>31,"Lighting and building assets included")
	probe(groups.get("yard",0)>=125 and groups.get("depths",0)>=3,"Yard seasons and sanctuary materials included")
	return {"count":Paths.FILES.size(),"groups":groups,"missing":missing}

func probe_lighting(area:String)->void:
	probe(lightkit and lightkit.present,"Active light in "+area)
	if not lightkit or not lightkit.present:return
	var map:=lightkit.field
	probe(not map.casters.is_empty(),"Physical casters "+area)
	var image:=lightkit.view.get_texture().get_image()
	probe(not image.is_empty(),"Real field at "+area)
	if image.is_empty():return
	image.resize(160,110,Image.INTERPOLATE_NEAREST)
	var hi:=Vector4.ZERO
	var reach:=Vector4.ZERO
	for y in image.get_height():
		for x in image.get_width():
			var c:=image.get_pixel(x,y)
			var sample:=Vector4(c.r,c.g,c.b,c.a)
			hi=hi.max(sample)
			reach+=sample
	probe(hi.x>.3 and hi.y>.3,"Rendered shadows and contact "+area)
	if area in ["town","lake","celia_house"]:probe(hi.z>.55,"Rendered nearby lamps "+area)
	if area=="celia_house":
		probe(hi.w>.3,"Pane image falls on the floor")
		probe(lightkit.get("indoors"),"Used domestic kit")
	if area in ["forest","farm","town","lake"]:probe(not lightkit.get("indoors"),"Exterior kit resumed")
	probe_available[area]={"channels":[hi.x,hi.y,hi.z,hi.w],"integrals":[reach.x,reach.y,reach.z,reach.w],"pitch":lightkit.sample_pitch,
		"casters":map.casters.size(),"lights":map.light.size(),"target":[lightkit.view.size.x,lightkit.view.size.y]}

func probe_frame()->void:
	_process(1./30.)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw

func probe_run_frames(name:String,minute:float,length:int)->void:
	print("Probe ",name)
	var id:=get_viewport().get_viewport_rid()
	var duration:=PackedFloat64Array()
	var draw_cpu:=PackedFloat64Array()
	var draw_gpu:=PackedFloat64Array()
	var script_us:=PackedFloat64Array()
	var calls:=PackedFloat64Array()
	for i in length+5:
		var start:=Time.get_ticks_usec()
		Game.minutes=minute
		_process(1./30.)
		var delta:=Time.get_ticks_usec()-start
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if i<5:continue
		duration.append((Time.get_ticks_usec()-start)/1000.)
		script_us.append(delta/1000.)
		draw_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(id))
		draw_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
		calls.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	probe_run[name]={"frames":length,"frame_ms":probe_stats(duration),"update_ms":probe_stats(script_us),
		"cpu_ms":probe_stats(draw_cpu),"gpu_ms":probe_stats(draw_gpu),"calls":probe_stats(calls),
		"texture":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
		"static_memory":Performance.get_monitor(Performance.MEMORY_STATIC),"region":world.region,
		"hero":[hero.x,hero.y]}

func probe_stats(arr:PackedFloat64Array)->Dictionary:
	arr.sort()
	return {"p50":arr[int(.5*arr.size())],"p95":arr[int(.95*arr.size())],"high":arr[-1]}

func probe_photo(name:String)->void:
	probe_residency(name)
	var showing:bool=ui.hud.visible
	# The photo keeps the panels and removes temporary overlays. An invalid
	# save is a hard failure, including if a transient notice has expired.
	probe(Game.last_save_result.get("success",false),"Last save succeeded at "+name)
	ui.toast_timer=0
	ui.hud.hide()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image:=get_viewport().get_texture().get_image()
	probe(not image.is_empty(),"Picture of "+name)
	var bytes:=image.save_png_to_buffer()
	probe_shots[name]={"size":[image.get_width(),image.get_height()],"bytes":bytes.size()}
	if showing:ui.hud.show()
	if OS.has_feature("web"):
		var body:=Marshalls.raw_to_base64(bytes)
		JavaScriptBridge.eval("(window.lunaPhotos ||= []).push(fetch('/pic/"+name+"',{method:'POST',body:'"+body+"'}))",true)
	else:
		var f:=FileAccess.open("user://"+name+".png",FileAccess.WRITE)
		if f:f.store_buffer(bytes)

func probe_expired()->void:
	if probe_post:return
	probe_errors.append("Timed out")
	probe_report()

func probe_report()->void:
	probe_post=true
	var payload:={"engine":Engine.get_version_info().string,"gpu":probe_adapter(),"residency":probe_memory,"platform":OS.get_name(),
		"renderer":RenderingServer.get_current_rendering_method(),
		"status":"ok" if probe_errors.is_empty() else "error","differences":[],"failures":probe_errors,
		"checks":probe_checks,"startup":probe_initial,"runs":probe_run,"photos":probe_shots,"fields":probe_available,
		"release":OS.has_feature("lunavale_release"),"memory_peak":Performance.get_monitor(Performance.MEMORY_STATIC_MAX)}
	var data:=JSON.stringify(payload)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("Promise.all(window.lunaPhotos || []).then(()=>fetch('/bench-result',{method:'POST',body:"+JSON.stringify(data)+"}))",true)
	else:
		var file:=FileAccess.open("user://benchmark.json",FileAccess.WRITE)
		if file:
			file.store_string(data)
			file.close()
	print("Probe finished: ",payload.status," · ",probe_checks," checks")

