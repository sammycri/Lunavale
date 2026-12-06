extends "res://scripts/festivals/craft_surface.gd"
const Round=preload("res://scripts/festivals/broth_round.gd")
const Picture=preload("res://scripts/festivals/broth_picture.gd")
const DUO=preload("res://assets/art/e3_davi_ema/dialogue.png")
const JOANA=preload("res://assets/art/e3_joana_amelia/dialogue.png")
const CREAM:=Color("#fff1cd")
const BROWN:=Color("#613823")
const POT:=Vector2(265,148)
const SOUP:=Vector2(266,117)
const CUP:=Vector2(471,146)
const COUNTER:=Vector2(103,133)
const PANTRY:=["Alho","Cebolinha","Pão"]
var r:Round:
	get:return clock as Round

func wants_ambient() -> bool:return true

func place(i:int) -> Vector2:
	return Vector2(237+i*147,156)

func spice(i:int) -> Vector2:
	return Vector2(255+i*131,213)

func hit(ix:int) -> Rect2:
	if r.phase==&"measure":
		return Rect2(172,68,190,169) if ix==0 else Rect2(389,78,180,156)
	if r.phase==&"topping":
		return Rect2(spice(ix)-Vector2(58,34),Vector2(116,77))
	return Rect2(place(ix)-Vector2(65,59),Vector2(130,131))

func _steam(at_:Vector2,width:float,opacity:=1.0) -> void:
	if r.reduced:return
	for i in 4:
		var f:=fposmod(age*.39+i*.271,1.0)
		var line:=PackedVector2Array()
		for j in 6:
			line.append(at_+Vector2((i-1.5)*width+4*sin(f*7+j*.46),-3-43*f-j*3))
		draw_polyline(line,Color(1,.93,.75,.43*sin(PI*f)*opacity),1.6)

func _snow() -> void:
	if r.reduced or weather not in ["snow","snowfall","snowstorm"]:return
	for i in 24:
		var x:=73+fposmod(i*111.21+age*3.1,480.0)
		var y:=fposmod(i*83.14+age*(19+i%6),51.0)+17
		draw_circle(Vector2(x,y),1.25,Color(.89,.95,1,.67))

func _nameplate(name_:String,at_:Vector2,wide:=94.0) -> void:
	var b:=Rect2(at_-Vector2(wide*.5,11),Vector2(wide,22))
	draw_rect(b,BROWN)
	draw_rect(b.grow(-2),Color("#bc8051"),false,1)
	text_at(name_,b,14,CREAM)

func _visitor(who:int,x:float,frame_:int,seated:float,tint:=Color.WHITE) -> void:
	# The visitor sits behind the countertop. Keep the shoulders and arms
	# in view, with a single occlusion seam along the front of the bench.
	var height:=lerpf(82,68,seated)
	var rect:=Rect2(Vector2(84*frame_,92 if who==0 else 0),Vector2(84,height))
	var extent:=Vector2(84,roundf(height))
	draw_texture_rect_region(JOANA if who==2 else DUO,Rect2(Vector2(x-42,82-extent.y),extent),rect,tint)

func _receipt(w:Dictionary,alpha:=1.0) -> void:
	var front:=Rect2(41,100,124,132)
	draw_rect(Rect2(front.position+Vector2(2,3),front.size),Color(SHADOW,SHADOW.a*alpha))
	draw_rect(front,Color(CREAM,alpha))
	draw_rect(front.grow(-3),Color(.55,.32,.16,.66*alpha),false,1)
	text_at("Pedido de "+Round.PEOPLE[r.client],Rect2(44,102,116,21),15,Color(BROWN,alpha))
	Picture.draw_serving(self,Vector2(104,164),w,.76,Color(1,1,1,alpha))
	_measures(Vector2(103,216),w.level,alpha)

func _measures(pos:Vector2,amount:float,alpha:=1.0) -> void:
	for i in 4:
		var p:=pos+Vector2(i*15-23,0)
		draw_circle(p,5,Color(BROWN,alpha))
		if amount>i:draw_circle(p,3,Color(1,.73,.21,alpha*minf(1,amount-i)))
		else:draw_line(p-Vector2(2,0),p+Vector2(2,0),Color(CREAM,alpha),1)

func _mat(at_:Vector2,scale_:=1.0,tint:=Color.WHITE) -> void:
	var s:=Vector2(106,35)*scale_
	shadow(at_+Vector2(2,3),Vector2(51,14)*scale_)
	paint("broth_mat",Rect2(at_-s*.5,s),tint)

func _finished_table() -> void:
	var preview:=r.phase==&"welcome"
	for i in 3:
		var x:=146+i*173
		var seated:=1.0 if not preview or r.year>1 or i<2 else 0.0
		_visitor(i,x,0 if preview else 2,seated)
		_mat(Vector2(x,181))
		var rec:Dictionary
		if preview:
			var v:Vector3i=Round.MENU[posmod(r.year-1,2)][i]
			rec={"vessel":v.x,"level":0,"topping":-1}
			if i==2 and r.knows:rec=r.previous
		else:rec=r.delivered[i]
		Picture.draw_serving(self,Vector2(x,148),rec)
		if rec.level>0:_steam(Vector2(x,125),7)
		_nameplate(Round.PEOPLE[i],Vector2(x,217))

func _empty() -> void:
	for i in 3:
		var pos:=place(i)
		_mat(pos+Vector2(0,31))
		Picture.draw_serving(self,pos,{"vessel":i,"level":0,"topping":-1})
		_nameplate(Round.VESSELS[i],pos+Vector2(0,61))
		if selected==i:select_corners(hit(i).grow(-6))

func _ladle(p:float,add:bool,aim:Vector2,level:float) -> void:
	var hand:=SOUP
	var tilt:=0.0
	var full:=false
	var stream:=0.0
	var pour_to:=aim if add else SOUP
	if p>=0:
		if add:
			var reach:=smoothstep(.05,.42,p)-smoothstep(.73,1,p)
			hand=SOUP.lerp(aim-Vector2(13,28),reach)-Vector2(0,26*sin(PI*reach))
			tilt=(smoothstep(.4,.53,p)-smoothstep(.67,.82,p))*.92
			stream=smoothstep(.48,.55,p)-smoothstep(.63,.69,p)
			full=p<.56
		else:
			var reach:=smoothstep(0,.29,p)-smoothstep(.31,.68,p)
			hand=SOUP.lerp(aim,reach)-Vector2(0,24*sin(PI*reach)+23*(smoothstep(.51,.69,p)-smoothstep(.85,1,p)))
			tilt=(smoothstep(.58,.73,p)-smoothstep(.82,.96,p))*.93
			stream=smoothstep(.69,.77,p)-smoothstep(.82,.89,p)
			full=p>.28 and p<.77
	if r.reduced:hand=SOUP;tilt=0;stream=0;full=false
	if stream>.02:
		var start:=hand+Vector2(9,4)
		draw_polyline(PackedVector2Array([start,start+Vector2(3,4),pour_to]),Color(1,.74,.24,stream),3)
	pose(hand,tilt)
	paint("broth_ladle",Rect2(-13,-60,76,74))
	if full:
		paint("broth_pool",Rect2(-8,-7,18,12))
	pose()

func _pantry(p:float,topping:int,dest:Vector2,animate:bool) -> void:
	for i in 3:
		var at_:=spice(i)
		var box:=Rect2(at_-Vector2(49,20),Vector2(98,51))
		draw_rect(box,BROWN)
		draw_rect(box.grow(-2),Color("#ce9a57"),false,1)
		object("broth_topping_%d"%i,at_-Vector2(0,5),Color.WHITE,.83)
		text_at(PANTRY[i],Rect2(at_.x-43,at_.y+9,86,18),14,CREAM)
		if selected==i:select_corners(box)
	if animate and not r.reduced and topping>=0 and p<.68:
		var t:=smoothstep(0,.68,p)
		var start:=spice(topping)
		var mid:=start.lerp(dest,t)-Vector2(0,sin(PI*t)*56)
		object("broth_topping_%d"%topping,mid,Color.WHITE,lerpf(.85,.6,t))

func scene() -> void:
	paint("broth_desk",Rect2(Vector2.ZERO,PAGE))
	_snow()
	var ph:=r.phase
	if ph in [&"welcome",&"review"]:
		_finished_table()
		return
	var p:=r.progress()
	var delivering:=ph in [&"serving",&"received"]
	var receipt:=1.0 if ph==&"received" else (p if delivering else 0.0)
	var face:=2 if receipt>.84 else (1 if receipt>.60 else 0)
	var seated:=1.0 if r.client!=2 or r.year>1 else smoothstep(.56,.97,receipt)
	_visitor(r.client,103,face,seated)
	if receipt<.38:_receipt({"vessel":1,"level":2,"topping":1} if ph==&"demo" else r.recipe(),1-smoothstep(0,.38,receipt))
	if ph==&"vessel":
		_empty()
		return
	var v:=r.vessel
	var topping:=r.topping
	var with_spice:=ph in [&"topping",&"sprinkle"]
	var animate:=ph==&"sprinkle"
	var level:=float(r.level)
	var ladle_p:=-1.0
	if ph==&"pouring":
		ladle_p=p
		level+=smoothstep(.49,.68,p)
	if ph==&"returning":
		ladle_p=p
		level-=smoothstep(.25,.39,p)
	if ph==&"demo":
		var t:=clampf((p-.09)/.20,0,2)
		v=1
		level=floorf(t)+smoothstep(.49,.68,fposmod(t,1))
		if p>.09 and t<2:ladle_p=fposmod(t,1)
		with_spice=p>.57
		animate=with_spice
		if with_spice:p=clampf((p-.59)/.24,0,1);topping=1
	if with_spice and p<.68:topping=-1
	var pos:=CUP
	var tray:=smoothstep(.05,.8,receipt)
	if ph==&"placing":pos=place(v).lerp(CUP,smoothstep(0,1,p))
	if delivering:pos=CUP.lerp(COUNTER,tray)+Vector2(0,54*sin(PI*tray))
	# Lift the serving around the pot, not through the iron.
	shadow(POT+Vector2(0,38),Vector2(51,11))
	object("broth_pot",POT,Color.WHITE,.93)
	_steam(SOUP,10)
	_mat(pos+Vector2(0,28))
	var work:={"vessel":v,"level":level,"topping":topping}
	Picture.draw_serving(self,pos,work)
	var pool:=Picture.surface(v,pos,1.0,maxf(.01,level)).get_center()
	if level>0:_steam(pool,6,minf(.69,level))
	_ladle(ladle_p,ph!=&"returning",pool,level)
	if with_spice:
		_pantry(p,1 if ph==&"demo" else r.topping,pool,animate)
	elif not delivering:
		_measures(pos+Vector2(0,55),level)
	if ph==&"measure":
		_nameplate("+  Servir",Vector2(POT.x,226))
		_nameplate("−  Devolver",Vector2(CUP.x,226))
		if selected>=0:select_corners(hit(selected).grow(-5))
	if ph==&"received":_nameplate(Round.PEOPLE[r.client],Vector2(103,198))
