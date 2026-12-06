extends Node2D
## The metal is visible with the light extinguished. Only the cut-out
## glass changes when the household lights its lamps at supper time.
const Sheet:=preload("res://assets/art/landscape/light/rooms/lamps.res")
const InteriorMap:=preload("res://scripts/landscape/rooms/light/field.gd")
const Horizon:=preload("res://scripts/landscape/rooms/light/glass.gdshader")
const CELL:=Vector2(24,40)
var field:InteriorMap
var panes:=Node2D.new()
var glazing:=ShaderMaterial.new()
var soft:Texture2D
var light:=0.0
var dust:=0.0
var time:=0.
var safe:=false
var painting:=0
var weather:=Vector2.ZERO

func setup(geometry:InteriorMap)->void:
	field=geometry
	glazing.shader=Horizon
	panes.material=glazing
	z_index=-1
	z_as_relative=false
	panes.draw.connect(draw_glass)
	panes.show_behind_parent=true
	add_child(panes)
	soft=InteriorMap.gradient([0,.13,.48,1.],[1.,.77,.17,0.])
	hide()

func update_room(phase:float,reduced:bool,fresh:bool)->void:
	if field.house.is_empty():
		hide()
		return
	show()
	var now:=int(phase*20.)
	if safe!=reduced:
		safe=reduced
		glazing.set_shader_parameter("reduced",safe)
		fresh=true
	if fresh:panes.queue_redraw()
	if fresh or now!=painting:
		time=0. if safe else phase
		painting=now
		if weather!=Vector2.ZERO:glazing.set_shader_parameter("second",time)
		queue_redraw()

func sky_color(color:Vector3,night:float,power:float,shaft:float,conditions:Vector2)->void:
	glazing.set_shader_parameter("horizon",color)
	glazing.set_shader_parameter("night",night)
	weather=conditions
	glazing.set_shader_parameter("weather",weather)
	light=power
	dust=shaft
	if visible and safe:queue_redraw()

func _draw()->void:
	if not field:return
	for fixture in field.hangers:
		var origin:=Vector2(fixture.at).round()
		var frame:=Rect2(origin,(CELL*field.Scale).round())
		var src:=Rect2(Vector2(fixture.type*CELL.x,0),CELL)
		draw_texture_rect_region(Sheet,frame,src)
		if light<=.012:continue
		var pulse:=1.0 if safe else .981+.019*sin(2.*time+fixture.wick.x*.09)*cos(time*3.3)
		var strength:float=pulse*light
		if not safe:
			var r:=Vector2(16,17)
			draw_texture_rect(soft,Rect2(fixture.wick-r,2*r),false,Color(Color("ffd286"),strength*.34))
		src.position.y+=CELL.y
		draw_texture_rect_region(Sheet,frame,src,Color(1.,1.,1.,strength))
	if safe or dust<.45:return
	for slot in field.windows:
		var t:=field.projection(slot)
		var count:=clampi(int(slot.rect.size.x/14.),4,10)
		for k in count:
			var i:=float(k)
			var y:=fposmod(.629*i+time*(.041+.007*float(k%3)),1.)
			var x:=fposmod(.456*i+.037,1.)+.033*sin(time*.36+i)
			var p:=t*Vector2(x,y)
			if not Rect2(slot.floor).has_point(p):continue
			var v:=sin(y*PI)*(.54+.39*sin(time*1.07+i))*dust
			draw_rect(Rect2(p.round(),Vector2.ONE),Color(1.,1.,.74,v))

func draw_glass()->void:
	if not field or not field.glass:return
	for slot in field.windows:
		var rect:Rect2=slot.rect
		panes.draw_texture_rect_region(field.glass,rect,slot.uv)

