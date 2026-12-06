extends RefCounted

const DIRECT := "res://docs/evidence/e8_festivais/paisagem/"
const PROFILE := DIRECT+"vegetacao/prototipo/flora.json"
const Plan = preload("ruas.gd")
const Geometry = preload("res://scripts/visual_prop_geometry.gd")
const Space = preload("res://scripts/visual_space.gd")
const Trees := ["forest_tree","ornamental_tree","farm_orchard_apple","whispering_fig"]
const BIOME={
	"forest":{"daisy":"chanterelle","laurel":"hart_fern","buttercup":"bluebell","star_moss":"chanterelle","medicinal":"bluebell"},
	"stone":{"laurel":"juniper","elder":"broom","fern":"juniper","star_moss":"saxifrage","fern_bank":"broom","medicinal":"saxifrage"},
	"grove":{"rose":"bee_balm","daisy":"thyme","medicinal":"lavender","buttercup":"thyme","lupine":"lavender","elder":"bee_balm"},
	"farm":{"elder":"thyme","lupine":"lavender","medicinal":"bluebell"},
}
const SHRUB := ["shrub","forest_understory"]
var _region := ""
var _world:Node
var _lots:Dictionary
var _paths:Image
var _doors:PackedVector2Array
var _sites:Array[Rect2]
var _action:PackedVector2Array
var _trunks:PackedVector2Array
var _small:PackedVector2Array
var count:Dictionary
static var specs:Dictionary
static var pictures:Dictionary
static var parts:Dictionary


func install(w:Node)->void:
	_world=w
	_region=w.region
	if not Plan.GROVES.has(_region):return
	if specs.is_empty():specs=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if parts.is_empty():parts=JSON.parse_string(FileAccess.get_file_as_string(DIRECT+"casario/quadras.json"))
	_lots=parts.get(_region,{})
	var path:=DIRECT+"terreno/planos/"+_region+".png"
	_paths=Image.load_from_file(path) if FileAccess.file_exists(path) else null
	_doors.clear()
	_action.clear()
	_sites.clear()
	_trunks.clear()
	_small.clear()
	count.clear()
	for p:Dictionary in w.portals:_doors.append((p.trigger as Rect2).get_center())
	for key:Dictionary in w.interactions:
		if key.has("pos"):_action.append(key.pos)
	for obj:Dictionary in w.props:
		var id:=str(obj.get("visual_id",obj.get("asset","")))
		if id in Trees:
			_trunks.append(obj.pos)
			var n:=absi(hash(Vector2i(obj.pos)))
			var tree:=_locate(obj.pos,n)
			if _region=="farm":
				if (obj.pos as Vector2).distance_to(Vector2(300,892))<10:tree="shelter_oak"
				elif (obj.pos as Vector2).distance_to(Vector2(425,963))<10:tree="elder_linden"
			if id=="farm_orchard_apple":tree="orchard_apple"
			if id=="whispering_fig":tree="whispering_fig"
			if _region=="town":
				if (obj.pos as Vector2).distance_to(Vector2(121,240))<30:tree="young_cherry"
				elif (obj.pos as Vector2).distance_to(Vector2(222,190))<30:tree="pale_pear"
				elif (obj.pos as Vector2).distance_to(Vector2(1510,333))<30:tree="bent_cherry"
				elif (obj.pos as Vector2).distance_to(Vector2(1376,811))<30:tree="red_apple"
			_dress(obj,tree)
		elif id in SHRUB:
			_small.append(obj.pos)
			obj["visual_id"]="brush"
			_dress(obj,"laurel")
		else:
			var rect:=_extent(obj,id)
			if rect.size.x>=42 and rect.size.y>=39 and not obj.get("ground",false):
				_sites.append(rect)
	for item:Array in Plan.COPS.get(_region,[]):
		_put(_at(item[1],item[2]),item[0],"orchard",true)
	var index:=0
	for strip:Array in Plan.GROVES.get(_region,[]):
		_grove(strip,index)
		index+=1
	if w.navigation_only:return
	for strip:Array in Plan.FRINGES.get(_region,[]):
		_run(strip,index,false)
		index+=1
	_shore()
	var n:=0
	for root:Vector2 in _trunks:
		n+=1
		if n%4!=0:continue
		var at:=root+Vector2(14 if n%2 else -23,-3+n%7)
		var kind:String=Plan.FAMILIES.foot[n%Plan.FAMILIES.foot.size()]
		_put(at,kind,"foot",false)
	w.navigation_revision+=1


func _shore()->void:
	var points:PackedVector2Array=_world.water_polygon
	if points.size()<3:return
	var random:=RandomNumberGenerator.new()
	random.seed=74064
	var arc:=0.0
	for i in range(points.size()):
		var p:=points[i]
		var delta:=points[(i+1)%points.size()]-p
		var length:=delta.length()
		var normal:=delta.normalized().orthogonal()
		if Geometry2D.is_point_in_polygon(p+delta*.5+normal*4,points):normal=-normal
		var t:=float(random.randi_range(0,16))
		while t<length:
			var distance:=arc+t
			var at:=p+delta*t/length
			var density:=sin(distance*.015)+.47*cos(distance*.044)
			if Rect2(Vector2.ZERO,_world.bounds).grow(-18).has_point(at) and density>-.6:
				var species:Array=Plan.FAMILIES.reedbank if sin(distance*.017)>0 else Plan.FAMILIES.irisbank
				var pixel:Vector2=at+normal*random.randf_range(9,20)
				_put(pixel.round(),species[random.randi()%species.size()],"reedbank",false)
				if random.randi()%6==0:
					pixel=(at-normal*random.randf_range(18,39)).round()
					if _world.water_at(pixel):_put(pixel,"lily_pad","pad",false)
			t+=random.randf_range(11,25)
		arc+=length


func _extent(obj:Dictionary,id:String) -> Rect2:
	if _lots.get("buildings",{}).has(id):
		var target:Array=_lots.buildings[id]
		var siz:=Vector2(target[1],target[2])
		return Rect2(obj.pos-Vector2(target[3]*siz.x,siz.y),siz)
	if obj.has("native_visual"):return Geometry.alpha_bounds(obj.native_visual,obj.pos,Space.WORLD_SCALE)
	if obj.has("size"):return Rect2(obj.pos-Vector2(obj.size.x*.5,obj.size.y),obj.size)
	return Rect2()


func _at(x:float,y:float)->Vector2:
	return Vector2(floorf(x/32)*32+16,floorf(y/32)*32+16)


func _locate(at:Vector2,n:int) -> String:
	var best:=INF
	var species:=Plan.FAMILIES.leaf as Array
	for district:Array in Plan.LOCAL[_region]:
		var dist:=at.distance_squared_to(Vector2(district[1],district[2]))
		if dist>=best:continue
		best=dist
		species=Plan.FAMILIES[district[0]]
	return str(species[n%species.size()])


func _grove(data:Array,number:int)->void:
	var family:=str(data[0])
	var species:Array=Plan.FAMILIES[family]
	var origin:=Vector2(data[1],data[2])
	var radius:=Vector2(data[3],data[4])
	var random:=RandomNumberGenerator.new()
	random.seed=18270+number*28617
	for i:int in int(data[5]):
		var at:=origin+Vector2.from_angle(random.randf()*TAU)*radius*sqrt(random.randf())
		var id:=str(species[random.randi()%species.size()])
		_put(_at(at.x,at.y),id,family,true)


func _run(data:Array,number:int,tree:bool)->void:
	var class_name_:String=data[0]
	var stride:=float(data[1])
	var variants:Array=Plan.FAMILIES[class_name_]
	var phase:=float(number)*28.353
	var step:=0
	var length:=0.0
	for i in range(2,data.size()-1):
		var a:=Vector2(data[i][0],data[i][1])
		var b:=Vector2(data[i+1][0],data[i+1][1])
		var dir:=a.direction_to(b)
		var distance:=a.distance_to(b)
		while length<distance:
			phase+=4.169
			var along:=a+dir*length
			along+=dir.orthogonal()*sin(phase)*(12 if tree else 14)
			var p:=_at(along.x,along.y) if tree else along.round()
			var k:=int(abs(sin(phase*6.137)*117.14)+step*291+number)
			var kind:=str(variants[k%variants.size()])
			_put(p,kind,class_name_,tree)
			step+=1
			length+=stride*(.95+.15*cos(phase*2.094))
		length-=distance


func _can_set(at:Vector2,shape:Rect2,tree:bool)->bool:
	var inside:=Rect2(Vector2.ZERO,_world.bounds).grow(-6).has_point(at)
	if inside and _world.touches_water(at):return false
	if inside and _paths:
		if 255*_paths.get_pixelv(Vector2i(at*.5)).r<(10 if tree else 6):return false
	elif _world.distance_to_path(at) < (12 if tree else 4):return false
	if tree:
		if _region=="farm" and inside and at.x>80 and at.x<1500 and at.y>177 and at.y<1030:
			if _world.can_cultivate(Vector2i(floor(at.x/32),floor(at.y/32))):return false
		for area:Rect2 in _world.layout.forage:
			if area.grow(12).has_point(at):return false
		for trunk in _trunks:
			if at.distance_squared_to(trunk)<38*38:return false
		for wall:Array in _lots.get("walls",[]):
			var points:Array=wall[1]
			for i in range(points.size()-1):
				var a:=Vector2(points[i][0],points[i][1])
				var b:=Vector2(points[i+1][0],points[i+1][1])
				if at.distance_to(Geometry2D.get_closest_point_to_segment(at,a,b))<12:return false
		for foot:Rect2 in _world.obstacles:
			if foot.grow(8).has_point(at):return false
	else:
		for other in _small:
			if at.distance_squared_to(other)<14*14:return false
	for door in _doors:
		if at.distance_to(door)<(36 if tree else 12):return false
		if shape.grow(4).has_point(door):return false
	for action in _action:
		if at.distance_to(action)<(22 if tree else 8):return false
	if tree:
		for area in _sites:
			if at.y<area.end.y:continue
			var shared:=shape.intersection(area).get_area()
			if shared>minf(area.get_area()*.21,shape.get_area()*.37):return false
	return true


func _put(at:Vector2,id:String,family:String,tree:bool)->void:
	id=str(BIOME.get(_region,{}).get(id,id))
	var model:Dictionary=specs.get(id,{})
	if model.is_empty():return
	var shape:Rect2=Geometry.alpha_bounds(model,at,Space.WORLD_SCALE)
	if family!="pad" and not _can_set(at,shape,tree):return
	var props:=_world.props as Array
	var inside:=Rect2(Vector2.ZERO,_world.bounds).has_point(at)
	var solid:=tree and inside
	var obj:={"visual_id":"ornamental_tree" if tree else "brush","pos":at,"sort_y":at.y,
		"footprints":[],"occlusion_alpha":1.0,"flora_group":family}
	if solid:
		var foot:Array=Geometry.footprints(model,at,Space.WORLD_SCALE)
		_world.obstacles.append_array(foot)
		obj.footprints=foot
	if tree:_trunks.append(at)
	else:_small.append(at)
	_dress(obj,id)
	if family=="deep":obj["canopy_tint"]=Color("#c0d3d2")
	elif family=="foot":obj["canopy_tint"]=Color("#acc5bb")
	props.append(obj)


func _dress(obj:Dictionary,id:String) -> void:
	var spec:Dictionary=specs[id]
	obj["native_visual"]=spec
	obj["plant_kind"]=id
	obj.erase("canopy_bounds")
	count[id]=int(count.get(id,0))+1
	if _world.art and not _world.navigation_only:
		if not pictures.has(id):
			pictures[id]=ImageTexture.create_from_image(Image.load_from_file(spec.path))
		_world.art.textures[spec.path]=pictures[id]


func shadows(w:Node2D)->void:
	if not Plan.GROVES.has(w.region):return
	for obj:Dictionary in w.props:
		if not obj.has("plant_kind"):continue
		var id:String=obj.plant_kind
		var tex:Texture2D=pictures.get(id)
		if not tex:continue
		var size:=tex.get_size()*Space.WORLD_SCALE
		var raw_pivot:Array=specs[id].pivot_native
		var pivot:=Vector2(raw_pivot[0],raw_pivot[1])*Space.WORLD_SCALE
		var alpha:=.21 if obj.visual_id in Trees else .20
		w.draw_set_transform_matrix(Transform2D(Vector2(.78,.04),Vector2(-.29,-.14),obj.pos))
		w.draw_texture_rect(tex,Rect2(-pivot,size),false,Color(.15,.22,.23,alpha))
		w.draw_set_transform(Vector2.ZERO)






