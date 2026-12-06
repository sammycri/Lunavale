extends RefCounted
## Heat is visible at its source. Forges work mostly during the day, kitchen
## ranges at meals, and a domestic stove in the morning and evening. A cold
## spell carries more smoke above the rooftops. All positions belong to the
## actual chimney or firebox recorded on the facade.

const AIR := "res://assets/art/landscape/light/billow.res"
const EMBERS := "res://assets/art/landscape/light/embers.res"
const BILLOW := [[37,62,0,10,10],[46,55,248,8,5],[64,46,523,6,4]]
const FIRE := Vector2(20,18)
const LAST := {"forge":1179, "archive":1325, "seeds":1230, "bindery":1360,"kitchen":1270,
	"celia":1344, "station":1403, "post":1306}

static func burning(art:String,clock:float,condition:String)->float:
	var t:=fposmod(clock,1440)
	var cold:=.49 if condition=="snow" else .14 if condition=="rain" else 0.
	if art=="forge":
		# Smithy banks the last coals well after closing.
		return .18+.82*smoothstep(332,426,t)*(1.-smoothstep(1080,1262,t))
	var dawn:=smoothstep(258,421,t)*(1.-smoothstep(464,650,t))
	var noon:=smoothstep(577,705,t)*(1.-smoothstep(753,928,t))
	var supper:=smoothstep(948,1096,t)*(1.-smoothstep(1153,1360,t))
	if art=="kitchen":return minf(1.0,.30+dawn*.86+noon*.72+supper*.72)
	var variation:=float(posmod(art.hash(),7))/7.
	return minf(1.,.07+cold*.8+(.4+variation*.56)*dawn+.24*noon+(.84-variation*.37)*supper)

static func panes(art:String,clock:float)->float:
	var t:=fposmod(clock,1440)
	var closing:=float(LAST.get(art,1281+posmod(art.hash(),98)))
	if art.begins_with("house") or "farm" in art or "inn" in art or "tavern" in art:return 1.
	var start:float=265.+posmod(art.hash(),58)
	# Windows light late into the evening in some rooms. A few keep a
	# reading lamp. The streets retain their lamps until sunrise.
	var lit:=smoothstep(start,start+47,t)*(1.-smoothstep(closing-7,minf(1439.,closing+14),t))
	return .07+.93*lit

static func stoke(canvas: CanvasItem,raw:Dictionary,room:Dictionary,sheets:Dictionary,sec:float,wind:float,heat:float,safe:bool,halo:Texture2D)->void:
	var translucent:=float(raw.get("occlusion_alpha",1.))
	var offset:=Vector2(raw.pos).dot(Vector2(.0139,.0156))
	var frame:=5 if safe else int((sec+offset)*16.)%24
	for opening:Rect2 in room.fires:
		var high:=opening.size.y*(.37+.63*heat)
		var firebox:=Rect2(Vector2(opening.position.x,opening.end.y-high),Vector2(opening.size.x,high))
		if not safe:
			var spread:=opening.size*Vector2(1.9,1.45)
			canvas.draw_texture_rect(halo,Rect2(opening.get_center()-spread,spread*2),false,Color(1.,.47,.12,.24*heat*translucent))
		canvas.draw_texture_rect_region(sheets[EMBERS],firebox,
			Rect2(Vector2(frame%8,floor(frame/8.))*FIRE,FIRE),Color(1.,.96,.9,translucent*(heat*.55+.45)))
	if safe or heat<.12:return
	var band:=clampi(floori(wind),0,2)
	var fraction:=wind-band
	for p:Vector2 in room.chimneys:
		var plume:=int((sec+offset+p.x*.013)*11.)%40
		var factor:=.62+.38*heat
		var opacity:=heat*.78*translucent
		billow(canvas,sheets[AIR],p,band,plume,factor,opacity*(1.-fraction))
		if fraction>.001:billow(canvas,sheets[AIR],p,band+1,plume,factor,opacity*fraction)

static func billow(canvas:CanvasItem,tex:Texture2D,p:Vector2,weather:int,frame:int,scale_factor:float,opacity:float)->void:
	var cell:Array=BILLOW[weather]
	var size:=Vector2(cell[0],cell[1])
	var cols:int=cell[3]
	var start:=Vector2(frame%cols,floorf(frame/float(cols)))*size+Vector2(0,cell[2])
	var port:=Rect2((p-Vector2(cell[4],size.y-1)*scale_factor).round(),(size*scale_factor).round())
	canvas.draw_texture_rect_region(tex,port,Rect2(start,size),Color(1.,1.,1.,opacity))
