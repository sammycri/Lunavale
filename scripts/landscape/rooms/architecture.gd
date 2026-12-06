extends RefCounted
const Library := preload("res://scripts/landscape/rooms/library.gd")

static func rectangle(coords:Array)->Rect2:
	return Rect2(coords[0],coords[1],coords[2],coords[3])

static func attach(data:Dictionary,level:int)->void:
	if data.is_empty():return
	var key := str(data.region)
	if key=="farm_house" and level>0:
		key+="_"+str(level)
	if not Library.ROOMS.has(key):return
	var spec:Dictionary=Library.ROOMS[key]
	if data.rooms.size()!=spec.floors.size():
		push_error("Planta diferente da pintura de "+key)
		return
	for i in data.rooms.size():
		if not (data.rooms[i] as Rect2).is_equal_approx(rectangle(spec.floors[i])):
			push_error("Cômodo incompatível com a pintura de "+key)
			return
	var windows:Array[Rect2]=[]
	var lamps:Array[Vector2]=[]
	for r:Array in spec.windows:
		windows.append(rectangle(r))
	for p:Array in spec.lamps:
		lamps.append(Vector2(p[0],p[1]))
	data["room_shell"]={"key":key,"path":spec.path,"rect":rectangle(spec.rect),"windows_path":spec.windows_path,"windows":windows,"lamps":lamps}
