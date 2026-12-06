extends RefCounted
## UVs belong to the workshop furniture atlas and follow its screen bounds.
const Furnace:=preload("res://scripts/landscape/light/hearth.gd")
const Sources:={
	"forge": ["forge", Vector2(125.,118.), Rect2(49.,57.,49.,26.), Vector2.ZERO],
	"dora_stone_hearth": ["kitchen",Vector2(153.,101.),Rect2(56.,75.,40.,18.),Vector2(118.,27.)]
}

static func install(id:String,where:Rect2)->Dictionary:
	var s:Array=Sources[id]
	var ratio:Vector2=where.size/Vector2(s[1])
	var box:Rect2=s[2]
	var hot:=Rect2(where.position+box.position*ratio,box.size*ratio)
	var vent:=Vector2.ZERO if Vector2(s[3])==Vector2.ZERO else where.position+Vector2(s[3])*ratio
	return {"type":s[0],"uv":hot,"vent":vent,"fires":[hot],"chimneys":[],"heat":1.0}

static func strength(who:String,minutes:float,weather:String)->float:
	var active:=Furnace.burning(who,minutes,weather)
	return .17+.83*active

static func draw(target:CanvasItem,item:Dictionary,hearth:Dictionary,phase:float,safe:bool,soft:Texture2D,sources:Dictionary)->void:
	var heat:float=hearth.heat
	Furnace.stoke(target,item,hearth,sources,phase,0.,heat,safe,soft)
	var vent:Vector2=hearth.vent
	if vent!=Vector2.ZERO and not safe and heat>.6:
		# Steam slips around the lid at meal times.
		Furnace.billow(target,sources[Furnace.AIR],vent,0,int(phase*9.)%40,.46,.49*smoothstep(.60,.95,heat))

