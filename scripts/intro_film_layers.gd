extends RefCounted
## Registered paper-cut animation in the native pixel space of the paintings.
## Each scene is loaded on demand, with an exact rest pose for reduced motion.
const Valley := preload("res://scripts/title_landscape.gd")
const NATIVE := Vector2(768,432)
var _white := PackedColorArray([Color.WHITE])
const MATTE := Color("#101c22")
const ROOT := "res://assets/art/opening/film_layers/"
var _valley: RefCounted
var _plate_name := ""
var _base: Texture2D
var _planes: Array[Dictionary] = []

func draw(canvas: CanvasItem, key: String, screen: Rect2, crop: Rect2, clock: float, reduced_motion: bool) -> bool:
	if not crop.has_area() or not screen.has_area():
		return false
	var picture := Rect2(screen.position-crop.position*screen.size/crop.size,screen.size/crop.size)
	if key == "window":
		if _valley == null:
			_valley = Valley.new()
		_valley.draw(canvas,picture,clock,reduced_motion)
		_matte(canvas,screen)
		return true
	var plate := "journey" if key == "bridge" else key
	if _plate_name != plate:
		_select(plate)
	if _base == null:
		return false
	var scale_factor := picture.size / NATIVE
	canvas.draw_texture_rect_region(_base,screen,Rect2(crop.position*NATIVE,crop.size*NATIVE))
	var train := Vector2.ZERO
	if plate == "departure" and not reduced_motion:
		# The landscape slips behind the frame of the bus. The passenger stays inside.
		train = Vector2(-minf(clock*2.4,20.0),0)
		canvas.draw_texture_rect(_base,Rect2(picture.position+train*scale_factor,picture.size),false)
	for plane: Dictionary in _planes:
		var texture: Texture2D = plane.texture
		var area: Rect2 = plane.area
		if reduced_motion:
			canvas.draw_texture_rect(texture,Rect2(picture.position+area.position*scale_factor,area.size*scale_factor),false)
			continue
		if plane.motion == &"registration":
			continue
		if plane.motion == &"graphite":
			var extent := area.size*Vector2(smoothstep(9.20,10.75,clock),1)
			if extent.x > 0:
				canvas.draw_texture_rect_region(texture,Rect2(picture.position+area.position*scale_factor,extent*scale_factor),
					Rect2(Vector2.ZERO,extent))
			continue
		if plane.motion == &"prototype":
			# The youngster's farmhouse resolves on the phosphor in raster bands.
			# A steady lower status strip remains visible while the drawing loads.
			var unit := picture.size/NATIVE
			var readout := minf(area.size.y,20)
			canvas.draw_texture_rect_region(texture,Rect2(picture.position+(area.position+Vector2(0,area.size.y-readout))*unit,
				Vector2(area.size.x,readout)*unit),Rect2(0,area.size.y-readout,area.size.x,readout))
			var reveal := smoothstep(0.95,5.78,clock)
			var lines := minf(area.size.y-readout,ceilf((area.size.y-readout)*reveal/2.0)*2.0)
			if lines > 0:
				canvas.draw_texture_rect_region(texture,Rect2(picture.position+area.position*unit,Vector2(area.size.x,lines)*unit),
					Rect2(0,0,area.size.x,lines))
			continue

		if plane.motion == &"platformer":
			_game(canvas,texture,area,picture,clock)
			continue
		var local_points: PackedVector2Array = plane.points
		var fractions: PackedVector2Array = plane.uvs
		var transformed := PackedVector2Array()
		transformed.resize(local_points.size())
		for i in local_points.size():
			var offset := _movement(plane.motion,fractions[i],local_points[i],clock)
			if plane.motion == &"wave":
				offset += train
			transformed[i] = picture.position+(local_points[i]+offset)*scale_factor
		RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(),plane.indices,transformed,
			_white,fractions,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())
	_matte(canvas,screen)
	return true

func _select(key: String) -> void:
	_plate_name = key
	_base = null
	_planes.clear()
	var path := ROOT + key + ".tres"
	if not ResourceLoader.exists(path):
		return
	var data: Resource = load(path)
	if data == null:
		return
	_base = data.get_meta("base")
	for record: Dictionary in data.get_meta("layers"):
		var texture: Texture2D = record.texture
		var area := Rect2(record.at,texture.get_size())
		var cols := clampi(ceili(area.size.x/29.0),3,30)
		var rows := clampi(ceili(area.size.y/23.0),5,22)
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		var indices := PackedInt32Array()
		for y in rows+1:
			for x in cols+1:
				var uv := Vector2(float(x)/cols,float(y)/rows)
				points.append(area.position+uv*area.size)
				uvs.append(uv)
				if y < rows and x < cols:
					var i := y*(cols+1)+x
					indices.append_array(PackedInt32Array([i,i+1,i+cols+1,i+1,i+cols+2,i+cols+1]))
		_planes.append({"motion":record.motion,"points":points,"uvs":uvs,"indices":indices,"texture":texture,"area":area})

func _movement(motion: StringName, f: Vector2, pixel: Vector2, t: float) -> Vector2:
	var up := 1.0-f.y
	match motion:
		&"call_friend":
			# A friend leans forward, searching for him inside the doorway.
			var look := smoothstep(0.5,2.5,t)-smoothstep(4.7,6.5,t)
			return Vector2(up*(2.3*look+0.75*sin(t*1.5)),up*(-1.25*look+0.63*sin(t*1.8)))
		&"hopscotch":
			var air := 0.0
			var bend := 0.0
			for landing: float in [2.15,3.05,9.25,10.15]:
				var phase := clampf((t-landing+0.54)/0.54,0,1)
				air = maxf(air,sin(phase*PI))
				var crouch := smoothstep(landing-0.84,landing-0.66,t)-smoothstep(landing-0.66,landing-0.53,t)
				crouch += smoothstep(landing,landing+0.1,t)-smoothstep(landing+0.1,landing+0.31,t)
				bend = maxf(bend,crouch)
			var foot := smoothstep(217,270,pixel.y)
			return Vector2(air*(2.5+1.2*foot),-air*(10.8+1.4*foot)+up*(3.0*bend+0.6*sin(t*1.45)))
		&"yard_keys":
			var reach := smoothstep(548,603,pixel.x)
			var pause := 1.0-smoothstep(6.4,7.0,t)+smoothstep(8.7,9.4,t)
			return Vector2(0.45*reach*sin(t*1.54),reach*pause*2.25*pow(maxf(0,sin(t*5.6)),3))
		&"open_palm":
			var reach := smoothstep(273,333,pixel.x)
			var inviting := smoothstep(0.4,1.7,t)-smoothstep(4.8,6.3,t)
			return Vector2(reach*(-2.6*inviting+0.75*sin(t*1.2)),reach*(-3.1*inviting-1.15*sin(t*1.5)))
		&"pencil":
			# The wrist approaches the envelope on the second beat. During the
			# graphite stroke the nib and the leading edge of the ink coincide.
			var touch := smoothstep(8.22,9.20,t)
			var line := smoothstep(9.20,10.75,t)
			var lift := smoothstep(10.75,11.45,t)
			var settle := smoothstep(12.95,14.65,t)
			var grip := smoothstep(411,434,pixel.x)*(1.0-smoothstep(449,467,pixel.x))
			var free := maxf(smoothstep(272,292,pixel.y),grip*smoothstep(247,257,pixel.y))
			var dx := (-3.0*touch+13.0*line)*(1.0-settle)
			var dy := 11.0*(touch-lift)+(1.0-touch)*0.8*sin(t*1.14)
			return free*Vector2(dx,dy)
		&"fountain":
			return Vector2(1.7*sin(t*2.15+pixel.y*0.32),0.65*sin(t*1.78+pixel.x*0.16))
		&"telephone_cable", &"plug_in":
			# Both sides of the RJ11 collar follow this exact displacement.
			# The portion resting at the edge of the table keeps its slack.
			var insert := smoothstep(0.32,1.2,t)
			var latch := sin(clampf((t-1.2)/0.35,0,1)*PI)
			var socket := Vector2(18.2*insert-0.85*latch,-1.5*insert)
			if motion == &"telephone_cable":
				var tension := 1.0-smoothstep(275,402,pixel.y)
				return socket*tension
			var reach := smoothstep(235,548,pixel.x)
			var finger := 1.0-smoothstep(520,545,pixel.x)
			return socket*reach+Vector2(0,finger*reach*0.38*sin(t*1.25))
		&"reflect":
			var neck := smoothstep(137,219,pixel.x)*(1.0-smoothstep(188,290,pixel.y))
			var nod := smoothstep(4.4,5.9,t)-smoothstep(6.1,7.65,t)
			return Vector2(neck*(1.3*nod+0.65*sin(t*0.9)),up*(-1.55*sin(t*1.52))+neck*2.5*nod)
		&"asleep":
			# His face and crossed wrists rest on the notebooks; the shoulder rises.
			var chest := (1.0-smoothstep(210,305,pixel.x))*smoothstep(153,193,pixel.y)*(1.0-smoothstep(249,286,pixel.y))
			return Vector2(chest*0.7*sin(t*1.05),-2.75*chest*sin(t*1.10))
		&"circuit_probes":
			var fingers := smoothstep(485,562,pixel.x)
			var touch := smoothstep(0.8,2.1,t)-smoothstep(4.2,6.0,t)
			return Vector2(fingers*(-2.7*touch+0.55*sin(t*1.5)),fingers*(3.2*touch+0.6*sin(t*1.8)))
		&"steam":
			return Vector2(up*(3.8*sin(2.0*t+pixel.y*0.094)+1.4*sin(1.1*t+pixel.y*0.11)),
				up*(-2.1+1.55*sin(t*1.32+pixel.y*0.08)))
		&"grieving":
			var shoulder := smoothstep(0,100,pixel.x)*up
			return Vector2(shoulder*0.8*sin(t*0.71),shoulder*1.4*sin(t*0.94))
		&"family_print":
			# Both thumbs stay on the paper. Only the wrists absorb the lift.
			var wrist := 1.0-smoothstep(369,427,pixel.y)
			var lift := smoothstep(0.55,3.2,t)-0.62*smoothstep(5.75,8.6,t)
			var angle := lift*-0.012+sin(t*0.78)*0.0018
			var pivot := Vector2(557,320)
			var turn := (pixel-pivot).rotated(angle)-(pixel-pivot)
			return wrist*(turn+Vector2(0.55*lift,-4.2*lift+0.45*sin(t*0.96)))

		&"breathe":
			return Vector2(0.95*up*sin(t*0.97),-1.9*up*sin(t*1.64))
		&"speaker":
			var hand := (1.0-smoothstep(530,553,pixel.x))*smoothstep(176,194,pixel.y)*(1.0-smoothstep(209,222,pixel.y))
			return Vector2(up*1.4*sin(t*0.75)-hand*2.1*sin(t*1.6),up*0.9*sin(t*1.7)-hand*3.0*sin(t*1.6))
		&"audience":
			var clap := up*sin(pixel.x*0.044+t*3.7)
			return Vector2(1.1*up*sin(t*1.1+pixel.x*0.031),clap*2.0)
		&"chair":
			return Vector2(-1.9*up*sin(t*0.65),0)
		&"ivy", &"branch":
			var tip := f.y if motion == &"ivy" else f.x
			var breeze := sin(t*1.05+pixel.x*0.016)+0.24*sin(t*2.25+pixel.y*0.025)
			return Vector2(2.7*tip*breeze,1.6*tip*sin(t*1.11+pixel.x*0.019))
		&"keyboard":
			var reach := smoothstep(246,345,pixel.x)
			var tap := pow(maxf(0,sin(t*4.45)),4.0)
			return Vector2(0.6*reach*sin(t*1.15),reach*(2.8*tap-0.6*sin(t*1.4)))
		&"lanyard":
			var end := 1.0-f.x
			return Vector2(-0.85*end*sin(t*0.79),0.45*end*sin(t*1.05))
		&"box_breath":
			var torso := 1.0-smoothstep(309,430,pixel.x)
			return Vector2(torso*up*1.5*sin(t*0.66),-2.25*up*torso*sin(t*1.28))
		&"stride", &"back_leg", &"front_leg":
			# One step spans 0.71 s. During stance the shoe travels back at
			# the same speed that the hips travel forward, anchoring it to the boards.
			var step_seconds := 0.71
			var speed := 24.0
			var travelled := minf(t,8.0)*speed
			var slope := maxf(0.0,376.0+travelled-410.0)*0.094
			var root := Vector2(travelled,slope)
			var gait := fposmod((t-0.55)/(step_seconds*2.0),1.0)
			var bob := -1.75*pow(sin(gait*TAU),2.0)
			if motion == &"stride":
				return root+Vector2(0,bob)
			if motion == &"back_leg":
				gait = fposmod(gait+0.5,1.0)
			var in_stance := gait < 0.5
			var phase := fmod(gait*2.0,1.0)
			var radius := speed*step_seconds/2.0
			var ankle_x := lerpf(radius,-radius,phase) if in_stance else lerpf(-radius,radius,smoothstep(0,1,phase))
			var ankle_y := 0.0 if in_stance else -5.2*sin(phase*PI)
			var rest_x := -16.0 if motion == &"back_leg" else 17.0
			var bone := smoothstep(215.0,240.0,pixel.y)
			var knee := sin(bone*PI)*(0.0 if in_stance else 2.6*sin(phase*PI))
			return root+Vector2((ankle_x-rest_x)*bone+knee,lerpf(bob,ankle_y,bone))
		&"wave":
			var wrist := (1.0-f.y)*smoothstep(203,225,pixel.x)
			return Vector2(wrist*2.75*sin(t*4.2),wrist*0.7*(cos(t*4.2)-1.0))
		&"carriage":
			return Vector2(0,0.35*sin(t*5.6))
		&"phone":
			return Vector2(up*1.25*sin(t*0.81),up*1.15*sin(t*1.42))
	return Vector2.ZERO

func _game(canvas: CanvasItem, texture: Texture2D, area: Rect2, picture: Rect2, t: float) -> void:
	# The first attempt misses the ledge. After the key press the jump clears
	# the entire gap; the lit sprite stays inside the glass when it falls.
	var delta := Vector2.ZERO
	if t < 2.5:
		delta.x = smoothstep(1.1,2.5,t)*7.0
	elif t < 4.25:
		var miss := clampf((t-2.5)/1.45,0.0,1.0)
		delta = Vector2(7.0+15.0*miss,-sin(miss*PI)*9.0+miss*miss*47.0)
	elif t < 5.1:
		return
	elif t < 9.2:
		delta.x = lerpf(-10,8,smoothstep(6.6,9.2,t))
	elif t < 11.3:
		var leap := smoothstep(9.2,11.3,t)
		delta = Vector2(lerpf(8,73,leap),-sin(leap*PI)*32.0)
	else:
		delta.x = 73+smoothstep(11.5,14.9,t)*14.0
	var dest := Rect2(area.position+delta.round(),area.size)
	var visible := dest.intersection(Rect2(317,90,163,117))
	if not visible.has_area():
		return
	var scale_factor := picture.size/NATIVE
	canvas.draw_texture_rect_region(texture,Rect2(picture.position+visible.position*scale_factor,visible.size*scale_factor),
		Rect2(visible.position-dest.position,visible.size))

func _matte(canvas: CanvasItem, screen: Rect2) -> void:
	# Meshes use the original native coordinates; cover the overscan before
	# the film draws atmosphere, type and transport controls on its own canvas.
	var extent: Vector2 = canvas.size
	if screen.position.y > 0:
		canvas.draw_rect(Rect2(0,0,extent.x,screen.position.y),MATTE)
	if screen.end.y < extent.y:
		canvas.draw_rect(Rect2(0,screen.end.y,extent.x,extent.y-screen.end.y),MATTE)
	if screen.position.x > 0:
		canvas.draw_rect(Rect2(0,0,screen.position.x,extent.y),MATTE)
	if screen.end.x < extent.x:
		canvas.draw_rect(Rect2(screen.end.x,0,extent.x-screen.end.x,extent.y),MATTE)
