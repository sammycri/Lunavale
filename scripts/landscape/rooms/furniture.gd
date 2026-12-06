extends RefCounted
## Furnish an authored room while keeping original story objects, actions and actor work surfaces in place.
const Atlas:=preload("res://scripts/landscape/rooms/furniture/atlas.gd")
const Plans:=preload("res://scripts/landscape/rooms/furniture/arrangements.gd")
const Cabinet:=preload("res://scripts/e4_field_exhibits.gd")
const Lens:=preload("res://scripts/landscape/settlement/reveal.gd")
const Cutouts:=preload("res://assets/art/landscape/rooms/furniture/mattes.res")
const CACHE_SIZE:=7
static var _recent:Dictionary


static func attach(data:Dictionary,house_level:int)->void:
	if not data.has("room_shell") or data.has("furnished"):return
	var base:=str(data.region)
	if not Atlas.SHEETS.has(base):return
	data["furnished"]=true
	for prop:Dictionary in data.props:
		_reposition(data,prop)
		if prop.get("player_decor",false) and _assign(prop,"keeps",str(prop.asset)):continue
		if str(prop.id)==Cabinet.MARKER and _assign(prop,"archive_case",Cabinet.MARKER):continue
		if not _assign(prop,base,str(prop.id)) and base=="farm_house" and house_level>0:
			_assign(prop,"farm_house_east",str(prop.id))
	_arrange(data,base)
	if base=="farm_house" and house_level>0:
		_arrange(data,"farm_house_"+str(house_level))


static func _reposition(data:Dictionary,prop:Dictionary)->void:
	var moves:Dictionary=Plans.MOVES.get(str(data.region),{})
	if not moves.has(prop.id):return
	var coords:Array=moves[prop.id]
	var destination:=Vector2(coords[0],coords[1])
	var offset:Vector2=destination-prop.pos
	prop["relocated"]=true
	prop.pos=destination
	if not prop.ground:prop.sort_y=destination.y
	for i in prop.footprints.size():
		var footprint:Rect2=prop.footprints[i]
		var index:int=data.obstacles.find(footprint)
		footprint.position+=offset
		prop.footprints[i]=footprint
		if index!=-1:data.obstacles[index]=footprint
	for marker:Dictionary in data.markers:
		if marker.id==prop.id:
			marker.pos+=offset


static func _arrange(data:Dictionary,layout:String)->void:
	var count:=0
	for piece:Array in Plans.SETS.get(layout,[]):
		count+=1
		var id:=str(piece[0])
		var sheet:=str(piece[5]) if piece.size()>5 else str(data.region)
		if not Atlas.SHEETS.has(sheet) or not Atlas.SHEETS[sheet].pieces.has(id):continue
		var solid:=int(piece[3])>0
		var feet:=Vector2(piece[1],piece[2])
		var contact: Array[Rect2]
		if solid:
			var footprint:=Vector2(piece[3],piece[4])
			contact.append(Rect2((feet-Vector2(footprint.x*.5,footprint.y)).round(),footprint))
		var prop:Dictionary={
			"asset":"fitting","id":"fitted_%s_%d"%[id,count],"pos":feet,"tint":Color.WHITE,
			"ground":not solid,"sort_y":feet.y if solid else -100001.,
			"interior_prop":true,"footprints":contact,"fitted":true,
		}
		_assign(prop,sheet,id)
		prop["size"]=prop.furniture.rect.size
		data.props.append(prop)
		data.obstacles.append_array(contact)


static func _assign(prop:Dictionary,sheet:String,id:String)->bool:
	if not Atlas.SHEETS.has(sheet) or not Atlas.SHEETS[sheet].pieces.has(id):return false
	var source:Rect2=Atlas.SHEETS[sheet].pieces[id]
	var pos:Vector2=prop.pos
	var area:=Rect2((pos-Vector2(source.size.x*.5,source.size.y)).round(),source.size)
	prop["size"]=source.size
	prop["furniture"]={"path":Atlas.SHEETS[sheet].path,"source":source,"rect":area}
	return true


static func image(path:String)->Texture2D:
	if _recent.has(path):return _recent[path]
	var sheet:=load(path) as Texture2D
	if not sheet:return null
	if _recent.size()>=CACHE_SIZE:_recent.erase(_recent.keys()[0])
	_recent[path]=sheet
	return sheet


static func draw(owner:CanvasItem,prop:Dictionary)->bool:
	if not prop.has("furniture"):return false
	var desc:Dictionary=prop.furniture
	var sheet:=image(desc.path)
	if not sheet:return false
	var tint:Color=prop.get("tint",Color.WHITE)
	tint.a*=float(prop.get("occlusion_alpha",1.0))
	if tint.a>.999:owner.draw_texture_rect_region(sheet,desc.rect,desc.source,tint)
	else:Lens.draw(owner,sheet,desc.rect,owner.get("hero"),tint,1.,desc.source)
	return true


static func contents(prop:Dictionary,receipts:Dictionary)->Array[Dictionary]:
	# Works are brought in one at a time. Empty brass tags belong to the case itself.
	var result:Array[Dictionary]
	var order:=["wings","waters","memory"]
	for i in order.size():
		var id:String=order[i]
		if not receipts.has(Cabinet.receipt(id)):continue
		var at:Vector2=prop.furniture.rect.position+Vector2(27+i*33,23)
		var region:Rect2=Atlas.SHEETS.archive_case.pieces[id]
		result.append({"id":id,"source":region,"rect":Rect2((at-region.size*.5).round(),region.size)})
	return result


static func exhibit(owner:CanvasItem,prop:Dictionary,receipts:Dictionary)->void:
	draw(owner,prop)
	var book:=image(prop.furniture.path)
	for item:Dictionary in contents(prop,receipts):
		owner.draw_texture_rect_region(book,item.rect,item.source)


static func page(owner:CanvasItem,point:Vector2)->void:
	var art:Rect2=Atlas.SHEETS.keeps.pieces.rony_logbook
	owner.draw_texture_rect_region(image(Atlas.SHEETS.keeps.path),Rect2(point-Vector2(6,9),art.size),art)


static func changed_footing(plan:Dictionary,feet:Vector2)->bool:
	for p:Dictionary in plan.props:
		if not p.get("relocated",false) and not p.get("fitted",false):continue
		for box:Rect2 in p.footprints:
			if box.grow_individual(9,5,9,5).has_point(feet):return true
	return false


static func obscure(prop:Dictionary,body:Rect2)->bool:
	var desc:Dictionary=prop.furniture
	var box:Rect2=desc.rect
	if prop.ground or box.size.y<37.:return false
	var torso:=body.grow_individual(-5,-3,-5,-5)
	var area:=Rect2i(box.intersection(torso))
	if not area.has_area():return false
	var shift:=Vector2i((desc.source as Rect2).position-box.position)
	var data:Dictionary=Cutouts.sets[desc.path]
	var width:=int(data.width)
	var bits:PackedByteArray=data.bits
	# Sparse samples of the central body. Empty pixels between chair legs do not count.
	var count:=0
	for y in range(area.position.y,area.end.y,3):
		for x in range(area.position.x,area.end.x,3):
			var pixel:=(y+shift.y)*width+x+shift.x
			if bits[pixel>>3]&(1<<(pixel&7)):
				count+=1
				if count==7:return true
	return false
