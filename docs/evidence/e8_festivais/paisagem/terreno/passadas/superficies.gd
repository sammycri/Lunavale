extends SceneTree
const Stamp:=preload("res://scripts/landscape/terrain/steps/paint.gd")
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var canvas:SubViewport
var layer:Stamp
var failures:=PackedStringArray()
var n:=0
var samples:Array=[]
const SIZE:=Vector2i(192,144)
class Earth extends Resource:
	var bleed:=0
	var water:=true
	var climate:Texture2D
	var field:Texture2D
func _initialize()->void:run.call_deferred()

func expect(c:bool, msg:String)->void:
	n+=1
	if not c:failures.append(msg)

func run()->void:
	if output=="" or DisplayServer.get_name()=="headless":
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	canvas=SubViewport.new()
	canvas.size=SIZE
	canvas.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(canvas)
	var base:=ColorRect.new()
	base.size=Vector2(SIZE)
	base.color=Color("a0afbf")
	canvas.add_child(base)
	layer=Stamp.new()
	canvas.add_child(layer)
	var sky:=texture(Color(.85,.84,0.,1.))
	var material=Earth.new()
	material.field=texture(Color(.2,0.,0.,1.))
	material.climate=sky
	var original:Image=await capture()
	for wet in [false,true]:
		for type in ["chão","água","seco","meio a meio","reduzido"]:
			var where:=("molhado " if wet else "neve ")+str(type)
			material.climate=sky
			material.field=texture(Color(.2,0.,0.,1.))
			if type=="água":material.field=texture(Color(.76,0.,0.,1.))
			if type=="seco":material.climate=texture(Color(.08,.14,.8,1.))
			if type=="meio a meio":
				var im:Image=material.climate.get_image()
				im.fill_rect(Rect2i(0,0,96,144),Color(.08,.14,.8,1.))
				material.climate=ImageTexture.create_from_image(im)
			layer.drop()
			layer.mount(material,43,wet,not wet,type=="reduzido")
			for j in 4:
				for i in 8:
					layer.impress(Vector2(12+i*24,24+j*25),Vector2.RIGHT.rotated(i*PI/4.),i%2,j)
			layer.clock=.115
			layer.queue_redraw()
			var field:Image=await capture()
			var left:=different(original,field,0,96)
			var right:=different(original,field,96,192)
			var visible:bool=not(type in ["seco","água"] or (wet and type=="reduzido"))
			expect((right>0)==visible,where+" direita")
			expect((left>0)==(visible and type!="meio a meio"),where+" esquerda")
			if type=="chão":
				field.save_png(output.path_join("formas-"+("agua" if wet else "neve")+".png"))
				for j in 4:
					for i in 8:
						var area:=Rect2i(i*24,12+j*25,24,23)
						expect(original.get_region(area).get_data()!=field.get_region(area).get_data(),"%s %d %d"%[where,i,j])
			samples.append({"case":where,"left":left,"right":right})
	var file:=FileAccess.open(output.path_join("superficies.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"checks":n,"errors":failures,"samples":samples},"  "))
	canvas.queue_free()
	await process_frame
	await process_frame
	print(n," verificações, ",failures)
	quit(0 if failures.is_empty() else 1)

func texture(c:Color)->Texture2D:
	var im:=Image.create_empty(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
	im.fill(c)
	return ImageTexture.create_from_image(im)
func capture()->Image:
	for t in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	return canvas.get_texture().get_image()
func different(src:Image,current:Image,l:int,r:int)->int:
	var a:=src.get_region(Rect2i(l,0,r-l,144)).get_data()
	var b:=current.get_region(Rect2i(l,0,r-l,144)).get_data()
	var value:=0
	for i in range(0,a.size(),4):
		if a[i]!=b[i] or a[i+1]!=b[i+1] or a[i+2]!=b[i+2]:value+=1
	return value
