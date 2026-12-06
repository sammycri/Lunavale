extends Node2D
const Palette=preload("materials.gd")
const Fittings=preload("fixtures.gd")
const Field=preload("field.gd")
const Gallery=preload("gallery.gd")
const MaterialSource=preload("strata.gdshader")
const DEPTHS:=[Color("171f21"),Color("22191f"),Color("0c1724"),Color("201520"),Color("0c1d20"),Color("1a1427")]
var brush:=ShaderMaterial.new()
var mount:=Gallery.new()
var host:Node
var slab:Palette
var field:ImageTexture
var gear:Fittings
var rock_type:=""
var size:=Vector2.ZERO
var still:=false
var labels:=false
var stamp:=-1
var endless:=false
var elapsed:=0.

func _init()->void:
	z_index=-1
	name="Stratigraphy"
	material=brush
	brush.shader=MaterialSource
	hide()

func install(world:Node2D,id:String)->bool:
	var i:=Fittings.LAYERS.find(id)
	if i<0:return false
	if rock_type!=id or not slab:
		if not ResourceLoader.exists(Fittings.field(id)):return false
		slab=load(Fittings.field(id))
	if not gear:
		if not ResourceLoader.exists(Fittings.field("machines")):return false
		gear=load(Fittings.field("machines")) as Fittings
	if not slab or not slab.valid() or not gear:
		push_error("Incompatible mining art: %s"%id)
		return false
	var data:Dictionary=world.data
	var seed_hint:int=int(data.get("seed",data.get("floor_seed",0)))+world.floor_index*761
	rock_type=id
	endless=world.endless
	size=world.bounds
	mount.design(data,world.interactions,id,seed_hint)
	var shape:=Field.prepare(data,mount.lights)
	if field and field.get_size()==Vector2(shape.get_size()):
		field.update(shape)
	else:field=ImageTexture.create_from_image(shape)
	var night:Color=DEPTHS[i]
	var turn:=Vector2(int(Gallery.seed_unit(12,seed_hint)*448),int(Gallery.seed_unit(72,seed_hint)*288))
	brush.set_shader_parameter("darkness",Vector3(night.r,night.g,night.b))
	brush.set_shader_parameter("theme",i)
	brush.set_shader_parameter("stone",slab.index)
	brush.set_shader_parameter("pigment",slab.inks)
	brush.set_shader_parameter("shift",turn)
	brush.set_shader_parameter("plan",field)
	var app:=world.get_parent()
	host=app if app and app.has_method("set_region") else null
	stamp=-1
	if host:tick(host.elapsed,host.preferences.values)
	else:tick(0.,{})
	set_process(host!=null)
	show()
	queue_redraw()
	return true

func suspend(keep:bool)->void:
	host=null
	hide()
	set_process(false)
	if not keep:
		rock_type=""
		slab=null
		field=null
		gear=null
		brush.set_shader_parameter("stone",null)
		brush.set_shader_parameter("pigment",null)
		brush.set_shader_parameter("plan",null)
		mount=Gallery.new()

func _draw()->void:
	if slab and field:draw_rect(Rect2(Vector2.ZERO,size).grow(4096.),Color.WHITE)

func floor_fittings(canvas:Node2D)->void:
	if gear:mount.render(canvas,gear,elapsed,not still)

func _process(_delta:float)->void:
	if host:tick(host.elapsed,host.preferences.values)

func tick(now:float,prefs:Dictionary)->void:
	labels=bool(prefs.get("high_contrast",false))
	var quiet:=bool(prefs.get("reduced_effects",false))
	if stamp<0 or quiet!=still:
		still=quiet
		brush.set_shader_parameter("motion",0.0 if still else 1.)
	var step:=0 if still else int(now*24.)
	if step==stamp:return
	var new_pose:=stamp<0 or step/3!=stamp/3
	stamp=step
	elapsed=step/24.
	brush.set_shader_parameter("seconds",elapsed)
	if new_pose and mount.rotating:get_parent().queue_redraw()

func stairs(on:CanvasItem,marker:Dictionary)->void:
	var p:Vector2=marker.pos
	var up:=str(marker.id)=="ascend"
	var key:="down"
	var scale:=.92
	if up:
		key="abyss" if endless else "aurora"
		scale=mount.ascending.get(p,.94)
		if mount.narrow.has(p):key+="_narrow"
	var at:=p+Vector2(0,15 if up else 14)
	gear.contact(on,at,41.)
	gear.draw(on,key,at,Color.WHITE,scale)
	var at_arrow:=p+Vector2(-14 if mount.narrow.has(p) else -25,11)
	gear.draw(on,"arrow" if up else "arrow_down",at_arrow)

	if labels:
		var s:="Subir" if up else "Descer"
		var anchor:=at+Vector2(-40,15)
		on.draw_string_outline(ThemeDB.fallback_font,anchor,s,HORIZONTAL_ALIGNMENT_CENTER,80,14,5,Color("162932"))
		on.draw_string(ThemeDB.fallback_font,anchor,s,HORIZONTAL_ALIGNMENT_CENTER,80,14,Color("fff8db"))

func chest(on:CanvasItem,foot:Vector2)->void:
	gear.contact(on,foot,31.)
	gear.draw(on,"coffer_dark" if endless else "coffer",foot+Vector2(0,4))

func last(on:CanvasItem,point:Vector2,recorded:bool)->void:
	gear.contact(on,point,41.)
	gear.draw(on,"last",point+Vector2(0,10),Color.WHITE if recorded else Color(.90,.86,.96))
	if recorded:gear.glow(on,point+Vector2(0,-14),Vector2(43,49),Color(.95,.71,1.,.43))
