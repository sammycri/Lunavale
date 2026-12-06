extends RefCounted
## All tops are painted in the same projection. A change in wall direction
## switches the coping stones' visible plane and keeps the face vertical.
const Plan := preload("res://scripts/landscape/settlement/yard_plan.gd")
const ATLAS := preload("res://assets/art/landscape/settlement/quintais.png")
const PREFIX := "courtyard/"
var pieces: Array[Dictionary] = []

func install(world: Node2D) -> void:
	pieces.clear()
	for site: Array in Plan.SITES.get(world.region,[]):
		stand(world,site[0],Vector2(site[1],site[2]))
	for block: Array in Plan.WALLS.get(world.region,[]):
		var line: Array = block[1]
		var first := Vector2(line[0][0],line[0][1])
		var a := first
		for i in range(1,line.size()):
			var b := Vector2(line[i][0],line[i][1])
			var n := maxi(1,roundi(a.distance_to(b)/34.0))
			for j in n:
				wall(world,a.lerp(b,float(j)/n).round(),a.lerp(b,float(j+1)/n).round())
			a=b
		stand(world,"cap_a",first)
		stand(world,"cap_c",a)

func stand(world: Node2D, key: String, at: Vector2) -> void:
	if not Plan.FRAMES.has(key):
		return
	var src: Rect2 = Plan.FRAMES[key]
	var width := roundf(src.size.x*0.71)
	var depth := clampf(src.size.y*.24,5,14)
	var shape := Rect2(at-Vector2(width*.5,depth),Vector2(width,depth))
	if world.region=="farm":
		for x in range(floori(shape.position.x/32),ceili(shape.end.x/32)):
			for y in range(floori(shape.position.y/32),ceili(shape.end.y/32)):
				if Game.plots.has("%d,%d" % [x,y]) or Game.farm_sprinklers.has("%d,%d" % [x,y]):
					return
	register_part(world,at,shape,{"key":key,"source":src})

func wall(world: Node2D,a:Vector2,b:Vector2)->void:
	var dy := absf(a.y-b.y)
	var dx := absf(a.x-b.x)
	var horizontal := dx >= dy
	var tag: String = ("wall_" if horizontal else "rise_")+["a","b","c"][pieces.size()%3]
	var src: Rect2 = Plan.FRAMES[tag]
	if (a.x > b.x if horizontal else a.y > b.y):
		var c := a
		a=b
		b=c
	var v := PackedVector2Array()
	if horizontal:
		v=PackedVector2Array([a+Vector2(-2,-22),b+Vector2(2,-22),b+Vector2(2,0),a+Vector2(-2,0)])
	else:
		v=PackedVector2Array([a+Vector2(-8,-18),a+Vector2(8,-18),b+Vector2(8,0),b+Vector2(-8,0)])
	var uv:=PackedVector2Array([src.position,src.position+Vector2(src.size.x,0),src.end,src.position+Vector2(0,src.size.y)])
	for i in 4:uv[i]/=ATLAS.get_size()
	var ground := Rect2(a,Vector2.ZERO).expand(b).grow_individual(3,7,3,0)
	register_part(world,(a+b)*.5,ground,{"key":tag,"source":src,"points":v,"uv":uv})

func register_part(world: Node2D,at:Vector2,shape:Rect2,item:Dictionary)->void:
	var n:=pieces.size()
	pieces.append(item)
	var src:Rect2=item.source
	world.props.append({"asset":"furnishing_courtyard","furnishing":PREFIX+str(n),"pos":at,"size":src.size,"sort_y":at.y,"ground":false,"tint":Color.WHITE,"footprints":[shape],"yard_key":item.key})
	world.obstacles.append(shape)

func draw(canvas:CanvasItem,kind:String,at:Vector2)->void:
	var index:=int(kind.trim_prefix(PREFIX))
	var piece:=pieces[index]
	if piece.has("points"):
		canvas.draw_primitive(piece.points,PackedColorArray([Color.WHITE,Color.WHITE,Color.WHITE,Color.WHITE]),piece.uv,ATLAS)
	else:
		var src:Rect2=piece.source
		var corner:=(at-Vector2(src.size.x*.5,src.size.y)).round()
		canvas.draw_texture_rect_region(ATLAS,Rect2(corner,src.size),src)

static func item(canvas:CanvasItem,key:String,at:Vector2,size:Vector2=Vector2.ZERO)->void:
	var src:Rect2=Plan.FRAMES[key]
	if size.is_zero_approx():size=src.size
	var target:=Rect2((at-Vector2(size.x*.5,size.y)).round(),size)
	canvas.draw_texture_rect_region(ATLAS,target,src)

static func garden_bed(canvas:CanvasItem, at:Vector2, stage:String)->void:
	item(canvas,"bed",at,Vector2(96,35))
	if stage.is_empty():
		return
	var crop:=FarmVisuals.stage("turnip",stage)
	if crop.is_empty():
		return
	for dx in [-30,0,30]:
		var root:=at+Vector2(dx,-19)
		canvas.draw_texture_rect(crop.texture,Rect2((root-crop.pivot).round(),crop.size),false)

