extends RefCounted
## Place small projecting facets over roof corners, not on traversable
## ground. Caps taper into the same rock toward their lower edge.
const Fit:=preload("fixtures.gd")
var shims:Array[Dictionary]

static func open(cells:Array,x:int,y:int)->bool:
	return y>=0 and x>=0 and y<cells.size() and x<cells[y].size() and int(cells[y][x])==1

static func random_at(x:int,y:int,stamp:int)->float:
	var v:=((x*33287)^(y*19877)^(stamp*3182))&65535
	v=(v*48271)&65535
	return v/65535.

func cast(data:Dictionary,tag:String,stamp:int)->void:
	shims.clear()
	var rows:Array=data.tiles
	for y in rows.size():
		for x in rows[y].size():
			if int(rows[y][x])==1:continue
			var front:=open(rows,x,y-1)
			var west:=open(rows,x-1,y)
			var east:=open(rows,x+1,y)
			if not front and not west and not east:continue
			if open(rows,x,y+1) or open(rows,x,y+2):continue
			var unit:=random_at(x,y,stamp)
			var corner:=front and (west or east)
			if not corner and unit>.09:continue
			var heel:=Vector2(x*32+16,y*32)
			var mirror:bool=east or (not west and (x+y*3)%2==0)
			var s:=rand_size(x,y,stamp)
			if corner:s=.93
			if west:heel.x=x*32+12*s
			elif east:heel.x=x*32+32-11*s
			heel.y+=62.*s-(6. if front else 13.)
			shims.append({"id":("lean_r_" if mirror else "lean_")+tag,"foot":heel,"scale":s})

static func rand_size(x:int,y:int,stamp:int)->float:
	return .62+random_at(x+9,y+71,stamp)*.39

func render(canvas:CanvasItem,fixtures:Fit)->void:
	for p in shims:
		fixtures.draw(canvas,p.id,p.foot,Color(.65,.62,.65,.52),p.scale)
