extends Control
## Demonstrations are silent illustrations. Time and the collected pieces
## are independent, so selecting a basket never marks it as delivered.
const Street = preload("res://scripts/festivals/tradition_street.gd")
const Art = preload("res://scripts/festivals/illustrations.gd")
const Paint = preload("res://scripts/festivals/paint.gd")
const PAPER := Vector2(384,144)
const PINS := {"grip":Vector2(6,9), "pinch":Vector2(4,7),
	"hold":Vector2(10,14),"reach":Vector2(6,7)}
var slot:=0
var mask:=0
var chosen: int=-1
var held: int=-1
var enrolled:=false
var motion:=true
var clock:=0.0
var focus_age:=0.0
var prev_focus: int=-1
var _ticks:=0
var _size:Vector2
var _paper:=Vector2.ZERO

func _ready()->void:
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)

func choose(k:int)->void:
	if chosen==k:return
	prev_focus=chosen
	chosen=k
	focus_age=0.0
	queue_redraw()

func tick(dt:float)->void:
	if not motion:return
	clock += dt
	focus_age+=dt
	var frame:=int(clock*16)
	if _ticks!=frame:
		_ticks=frame
		queue_redraw()

func _draw()->void:
	var scale_to:=minf(size.x/PAPER.x,size.y/PAPER.y)
	if scale_to<=0:return
	_size=PAPER*scale_to
	_paper=(size-_size)*.5
	draw_set_transform(_paper,0,Vector2.ONE*scale_to)
	# Each background uses the interior rows of its source strip. This
	# excludes the shared border where downsampling could mix two seasons.
	var bounds:=Rect2(Vector2.ZERO,PAPER)
	draw_texture_rect_region(Art.texture("old_backdrops"),bounds,Rect2(0,slot*144+1,384,142))
	match slot:
		Street.FAIR:_baskets()
		Street.LIGHTS:_dusk()
		Street.VIGIL:_notebook()
		Street.ROOTS:_plants()
	draw_set_transform(Vector2.ZERO)

# Most additions belong to the front plane. Keep the page clipped to its
# aspect ratio independently of the width of the parent panel's stage.
func _cut(key:String,origin:Vector2,sz:Vector2,tint:=Color.WHITE)->void:
	var tex:=Art.texture(key)
	if tex==null:return
	var r:=Rect2(origin.round(),sz.round())
	var clipped:=r.intersection(Rect2(Vector2.ZERO,PAPER))
	if clipped.has_area():
		var ratio:=tex.get_size()/r.size
		draw_texture_rect_region(tex,clipped,Rect2((clipped.position-r.position)*ratio,clipped.size*ratio),tint)

func _hand(name:String,pin:Vector2,s:float=0.90)->void:
	var tex:=Art.texture("old_"+name)
	var k:=_size.x/PAPER.x
	draw_set_transform(_paper+pin*k,-0.64,Vector2.ONE*k*s)
	draw_texture(tex,-PINS[name])
	draw_set_transform(_paper,0,Vector2.ONE*k)

func _shadow(p:Vector2,w:float)->void:
	for k in range(4):
		var n:=w*(.64+.36*sin((k+1)*.62))
		draw_rect(Rect2(p.x-n*.5,p.y-2.0+k,n,1),Color(.19,.10,.12,.38))

func _baskets()->void:
	var active:=chosen if held<0 else held
	var t:=smoothstep(.05,.42,focus_age) if motion else 1.0
	var grasp:=smoothstep(.34,.62,focus_age) if motion else 1.0
	var grip:=Vector2.ZERO
	for i in range(3):
		var p:=Vector2(68+i*116,124)
		var set_out:bool=(mask&(1<<i))!=0
		if set_out and mask!=7:
			# The missing basket has a reachable destination in the square.
			var far:=Vector2(210+i*37,90)
			Paint.fit(self,"old_stand",far,Vector2(37,16))
			Paint.fit(self,Street.FRUIT[i],far+Vector2(0,-10),Vector2(24,19))
			continue
		_shadow(p,65)
		if i==active:p.y-=floorf(10*grasp)
		Paint.sprite(self,Street.FRUIT[i],p)
		if i==active:
			grip=p-Vector2(-15,Art.texture(Street.FRUIT[i]).get_height()-8)
	if active>=0 and mask!=7:
		var from:=Vector2(128,181) if prev_focus<0 else Vector2(68+prev_focus*116,71)
		_hand("reach" if t<.85 else "grip",Street._arc(from,grip,t,10),0.95)

func _dusk()->void:
	# Move the taper to the lantern, then show the float over the lit water.
	var t:=clock if motion else 5.0
	var lit:=1.0 if enrolled else smoothstep(.53,.83,t)
	var left:=Vector2(55,104)
	_shadow(left,41)
	if lit>0:
		Street.glow(self,left+Vector2(0,-45),Vector2(100,108),.72*lit)
	Paint.sprite(self,"old_paper",left,Color(.45,.56,.68).lerp(Color.WHITE,lit))
	if not enrolled and t<1.66:
		var k:=smoothstep(.02,.56,t)*(1-smoothstep(.80,1.62,t))
		var pinch:=Vector2(145,166).lerp(left+Vector2(29,-10),k)
		# The wick leans left into the seam of the lamp.
		var src:=Art.texture("old_wick")
		var y:=clampf(pinch.y-32,0,144)
		var width:=float(src.get_width())
		draw_texture_rect(src,Rect2(pinch.x-18,y,-width,41),false)
		_hand("pinch",pinch)
	if lit<.01:return
	Street.glow(self,Vector2(259,100),Vector2(106,60),lit*.36)
	for i in range(20):
		var y:=72+i*3%54
		var x:=232+i*13%38+roundf(sin(t*2.5+i)*3)
		draw_rect(Rect2(x,y,12+i%8,1+i%2),Color(1,.85,.52,lit*.71))
	if (not enrolled and t<1.4):return
	var cast:=smoothstep(1.35,1.98,t) if not enrolled else 1.0
	var bob:=2*sin(t*2.8)
	var f:=Street._arc(Vector2(98,85),Vector2(254,102+bob),cast,42)
	if mask==7:
		f+=Vector2(-45,-16)
		Paint.sprite(self,"old_fish",Vector2(256,97+bob))
	draw_polyline(PackedVector2Array([Vector2(25,10),Vector2(f.x*.52,45),f-Vector2(0,19)]),Color("ebdbac"),1.0)
	Paint.fit(self,"old_float",f,Vector2(10,27))
	if motion and cast>0.93:
		var q:=fposmod(t,1.8)/1.8
		var side:=10+q*16
		for sign_side in [-1,1]:
			draw_rect(Rect2(f.x+side*sign_side,f.y-1,6,1),Color(.76,.91,1,1-q))

func _notebook()->void:
	var page:=Vector2(194,140)
	Paint.sprite(self,"old_book",page)
	var points:=[Vector2(149,69),Vector2(149,106),Vector2(235,88)]
	var clocked:=clock if motion else 1.8
	var inspecting:=int(clocked/3.0)%3
	var age:=fposmod(clocked,3.0)
	for i in range(3):
		var p:Vector2=points[i]
		var done:bool=(mask&(1<<i))!=0
		var shade:=Color.WHITE if done else Color(.40,.32,.23,.56)
		Paint.sprite(self,Street.BUGS[i],p,shade)
		# Small lines of hatch suggest graphite captions.
		for j in range(3):
			draw_rect(Rect2(p.x-10+j*7,p.y+2,4,1),Color("977b61"))
	if mask!=7:
		var p:=Vector2(60,95)
		var show:=smoothstep(0,1.6,age) if motion else 1.0
		var end:=1-smoothstep(2.66,3.0,age)
		p.y-=show*(8.0 if inspecting==1 else 34.0)
		if inspecting==0:Street.glow(self,p-Vector2(0,12),Vector2(62,54),show*.80*end)
		Paint.sprite(self,Street.BUGS[inspecting],p,Color(1,1,1,show*end))
		var target:Vector2=points[inspecting]
		target+=Vector2(13,1)
		var draw:=smoothstep(1.45,1.91,age)*(1.0-smoothstep(2.24,2.94,age))
		if not motion:draw=1.0
		var point:=Vector2(255,146).lerp(target,draw)
		if draw>0.1:
			draw_line(point,point+Vector2(33,-40),Color("6c4232"),4)
			draw_line(point+Vector2(2,-4),point+Vector2(35,-42),Color("ecb567"),2)
			_hand("pinch",point+Vector2(8,-10))

func _plants()->void:
	var first:=-1
	for i in range(3):
		if not(mask&(1<<i)):
			first=i; break
	var t:=smoothstep(.64,1.80,clock) if motion else .53
	var held_at:=Vector2.ZERO
	for i in range(3):
		var base:=Vector2(64+i*119,129)
		Paint.fit(self,"old_soil",base,Vector2(105,46))
		var p:=base-Vector2(0,31)
		if (mask&(1<<i)):
			Street.draw_plant(self,Street.TREES[i],p,58,1.0,Color.WHITE)
		elif i==first:
			var target:=p
			held_at=Street._arc(Vector2(p.x+33,103),target,t,17)
			Street.draw_plant(self,Street.TREES[i],held_at,55,smoothstep(.65,1,t),Color.WHITE)
		else:
			# Waiting stock still has its exposed root plug.
			Street.draw_plant(self,Street.TREES[i],base+Vector2(-20,2),47,0.0,Color.WHITE)
	if first>=0:
		var recoil:=smoothstep(1.78,2.65,clock) if motion else 0.0
		var palm:=(held_at+Vector2(3,1)).lerp(Vector2(335,198),recoil)
		if recoil<.98:_hand("hold" if t<.84 else "reach",palm)
		else:Paint.fit(self,"old_spade",Vector2(350,138),Vector2(38,38))
