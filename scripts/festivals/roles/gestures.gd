extends RefCounted
## Six individually painted actions per actor. The sole at (36,66) is stable,
## also when an actor extends an arm out of the original body bounds.
const FILES={
	"traditions":["res://assets/art/festivals/people_traditions.png",["celia_fair","bento_fair","iara_lights","nara_lights","ema_vigil","rony_vigil","celia_roots","dora_roots"]],
	"broth":["res://assets/art/festivals/people_broth.png",["dora","ema","joana","davi","rony","joana_sentada"]],
	"stones":["res://assets/art/festivals/people_stones.png",["mara","rui","bento","otavio","clovis"]],
	"boats":["res://assets/art/festivals/people_boats.png",["nara","iara","gaspar","sora"]],
	"linen":["res://assets/art/festivals/people_linen.png",["flora","ines","caio","lia","sol"]],
}
const SIZE=Vector2(72,72)
const FOOT=Vector2(36,66)
const HEIGHT=56.0
const DURATION={
	"celia_fair":[2.55,0.26,0.19,1.09,0.37,0.26],
	"bento_fair":[2.87,0.19,0.26,0.63,0.36,0.25],
	"iara_lights":[2.2,0.23,0.19,1.11,0.23,0.29],
	"nara_lights":[2.36,0.31,0.21,0.89,0.42,0.31],
	"ema_vigil":[2.88,0.23,0.22,1.03,0.31,0.38],
	"rony_vigil":[1.34,0.16,0.18,0.57,0.36,0.36],
	"celia_roots":[2.71,0.31,0.29,1.11,0.49,0.29],
	"dora_roots":[1.79,0.23,0.19,0.83,0.32,0.27],
	"dora":[2.1,0.19,0.21,0.86,0.27,0.35],
	"ema":[2.45,0.17,0.29,0.43,0.31,0.23],
	"joana":[2.69,0.26,0.32,1.08,0.41,0.22],
	"davi":[2.31,0.17,0.26,0.47,0.19,0.33],
	"rony":[1.86,0.19,0.23,0.51,0.18,0.44],
	"joana_sentada":[3.06,0.26,0.29,1.12,0.46,0.36],
	"mara":[2.7,0.25,0.19,1.01,0.28,0.36],
	"rui":[2.91,0.17,0.18,0.31,0.22,0.51],
	"bento":[2.13,0.27,0.18,0.29,0.22,0.41],
	"otavio":[2.55,0.29,0.3,1.26,0.36,0.26],
	"clovis":[3.24,0.32,0.2,1.68,0.39,0.42],
	"nara":[2.68,0.25,0.18,0.93,0.38,0.24],
	"iara":[2.04,0.32,0.21,0.71,0.2,0.32],
	"gaspar":[3.31,0.21,0.25,1.02,0.31,0.36],
	"sora":[1.7,0.19,0.16,0.5,0.23,0.38],
	"flora":[2.72,.18,.23,.92,.27,.26],
	"ines":[1.98,.23,.26,.58,.32,.28],
	"caio":[3.09,.25,.28,1.23,.39,.28],
	"lia":[2.22,.15,.20,.86,.22,.21],
	"sol":[3.56,.18,.27,.83,.31,.19],
}
var festival:=""
var texture:Texture2D
var actors:Dictionary={}

static func celia_portrait(cue:String)->Array[Dictionary]:
	if cue not in ["berry","seedling"]:return []
	var frames:Array[Dictionary]=[]
	var atlas:Texture2D=load("res://assets/art/festivals/people_celia_bust.png")
	var y:int=0 if cue=="berry" else 112
	for i in range(6):
		var frame:=AtlasTexture.new()
		frame.atlas=atlas
		frame.region=Rect2(i*112,y,112,112)
		frames.append({"texture":frame,"seconds":[.38,.23,.20,.81,.31,.37][i]})
	return frames

func choose(id:String)->void:
	if festival==id:
		return
	festival=id
	texture=null
	actors.clear()
	if id not in FILES:
		return
	texture=load(FILES[id][0])
	var cast:Array=FILES[id][1]
	for row:int in cast.size():
		var total:=0.0
		var actor:String=cast[row]
		for portion:float in DURATION[actor]:
			total+=portion
		actors[actor]={"row":row,"span":total}

func pose(id:String,seconds:float)->int:
	if id not in actors:return 0
	var cursor:=fposmod(seconds,float(actors[id].span))
	var clock:Array=DURATION[id]
	for index:int in clock.size():
		cursor-=float(clock[index])
		if cursor<0:return index
	return 0

func draw(canvas:CanvasItem,id:String,foot:Vector2,height:float,elapsed:float,tint:Color)->bool:
	if not texture or id not in actors:
		return false
	var scale:=height/HEIGHT
	var pos:=Vector2(pose(id,elapsed),actors[id].row)*SIZE
	canvas.draw_texture_rect_region(texture,Rect2((foot-FOOT*scale).round(),(SIZE*scale).round()),Rect2(pos,SIZE),tint)
	return true
