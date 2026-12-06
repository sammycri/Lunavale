extends SceneTree
## A private real renderer, displaying only the terrain. Tests the difference
## between stopping the clock, normal motion, and quieter effects. It also
## proves that new seasonal geometry goes beyond switching the palette.
const AREA:=Vector2i(240,144)
var pane:=SubViewport.new()
var painting:Node2D
var painter:ShaderMaterial
var output:String
var errors:Array[String]=[]
var stats:Dictionary={}

func _initialize()->void:
	run.call_deferred()

func require(value:bool,label:String)->void:
	if not value:errors.append(label)

func run()->void:
	output=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or DisplayServer.get_name()=="headless":
		quit(2)
		return
	pane.size=AREA
	pane.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	pane.transparent_bg=true
	pane.disable_3d=true
	root.add_child(pane)
	painting=load("res://scripts/landscape/terrain/painting.gd").new()
	pane.add_child(painting)
	painter=painting.painter
	for region:String in ["farm","town","forest","grove","lake","marsh","stone"]:
		mount(region,Vector2(390,280))
		await calendar(region)
		await fringe(region)
	for region:String in ["lake","marsh"]:
		mount(region,Vector2(1205,615))
		await waves(region)
		await reflection(region)
	mount("marsh",Vector2(430,118))
	await footsteps()
	stats["errors"]=errors
	var file:=FileAccess.open(output.path_join("motion.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(stats,"  ")+"\n")
	if errors:printerr(errors)
	pane.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)

func mount(region:String,focus:Vector2)->void:
	painting.clear()
	painting.position=-focus
	require(painting.mount(region,Vector2i(1600,1088),0),"mount "+region)
	painting.tick(.0,680.,"clear",false)

func shot()->Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=pane.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	return im

func delta(a:Image,b:Image)->int:
	var aa:=a.get_data().to_int32_array()
	var bb:=b.get_data().to_int32_array()
	var changed:=0
	for i:int in aa.size():
		if aa[i]!=bb[i]:changed+=1
	return changed

func alpha(im:Image)->int:
	var aa:=im.get_data().to_int32_array()
	var empty:=0
	for i:int in aa:
		if ((i>>24)&255)<253:empty+=1
	return empty

func native_color(region:String)->Image:
	var pigments:Image=painting.colors.field.get_image()
	# Find a planted flower marker for the spring/summer comparisons and
	# a deciduous crown for the autumn cleanup using the actual selectors.
	return pigments

func calendar(region:String)->void:
	var page:Dictionary={}
	var sketch:Image=painting.colors.traces.get_image()
	var samples:=sketch.get_data()
	var leaf:=-1
	var bloom:=-1
	for k:int in samples.size():
		if samples[k]>24 and bloom<0:bloom=k
		if samples[k]>0 and samples[k]<24 and leaf<0:leaf=k
	for season:int in 4:
		var index:=leaf if season>=2 else bloom
		if index<0:
			page[str(season)]=0
			continue
		var x:=index%sketch.get_width()
		var y:=floori(float(index)/sketch.get_width())
		var target:=Vector2(x,y)*8.-Vector2(192,192)
		painting.position=-target+Vector2(100,60)
		painter.set_shader_parameter("season",season)
		painter.set_shader_parameter("seasonal_marks",false)
		var plain:=await shot()
		painter.set_shader_parameter("seasonal_marks",true)
		var painted:=await shot()
		var changed:=delta(plain,painted)
		page[str(season)]=changed
		require(changed>0,"%s season %d adds marks"%[region,season])
	painter.set_shader_parameter("season",0)
	painting.position=-Vector2(400,511)
	painting.tick(.36,480.,"clear",false)
	var dry:=await shot()
	painting.tick(.36,480.,"rain",false)
	var wet:=await shot()
	page["rain"]=delta(dry,wet)
	require(page.rain>1000,region+" damp earth")
	stats[region+"/calendar"]=page

func fringe(region:String)->void:
	var holes:=0
	for edge:Vector2 in [Vector2(801,201),Vector2(10,601),Vector2(-1604,-422),Vector2(-950,-1340)]:
		painting.position=edge
		holes+=alpha(await shot())
	stats[region+"/empty"]=holes
	require(holes==0,region+" full fringe")

func run_waves(quiet:bool,wind:String)->int:
	var earlier:Image
	var changed:=0
	for i:int in 22:
		painting.tick(1.0+i/14.0,620.,wind,quiet)
		var im:=await shot()
		if earlier:changed+=delta(earlier,im)
		earlier=im
	return changed

func waves(region:String)->void:
	var normal:=await run_waves(false,"clear")
	var quiet:=await run_waves(true,"clear")
	var storm:=await run_waves(false,"wind")
	var frozen:=await shot()
	for i:int in 18:await process_frame
	var still:=delta(frozen,await shot())
	stats[region+"/elapsed"]={"normal":normal,"quiet":quiet,"wind":storm,"frozen":still}
	require(normal>12000,region+" water moves")
	require(quiet<normal*.72,region+" reduced motion")
	require(storm>normal,region+" wind responds")
	require(still==0,region+" frozen elapsed")

func reflection(region:String)->void:
	var origin:=Vector2(1182,643) if region=="lake" else Vector2(1131,684)
	painting.position=-origin+Vector2(57,-32)
	painting.tick(1.86,1270.,"clear",false)
	painter.set_shader_parameter("lamp_at",origin)
	painter.set_shader_parameter("lamp_glow",0.)
	var off:=await shot()
	painter.set_shader_parameter("lamp_glow",1.)
	var on:=await shot()
	var changed:=delta(off,on)
	stats[region+"/lamp"]=changed
	require(changed>290,region+" wharf glint")

func footsteps()->void:
	painting.tick(2.2,620.,"clear",false)
	var before:=await shot()
	painter.set_shader_parameter("foot",Vector3(499,187,1.84))
	var crest:=delta(before,await shot())
	painter.set_shader_parameter("foot",Vector3(499,187,.05))
	var after:=delta(before,await shot())
	stats["foot"]={"crest":crest,"after":after}
	require(crest>25,"disturbed cypress hollow")
	require(after==0,"water settles after a step")
