extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot01/"
const Geometry=preload("res://scripts/resource_geometry.gd")
const Space=preload("res://scripts/visual_space.gd")
var checks:=0
var failures: Array[String]=[]
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)
func _initialize() -> void:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"candidate_geometry.json"))
	_check(FileAccess.get_sha256(data.path)==data.source_sha256,"Original PNG bytes match receipt source manifest")
	var image:=Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(data.path))==OK and image.get_size()==Vector2i(40,40),"Original native40x40 PNG")
	var compiled:=Geometry.compile_native_profile("copper",data)
	_check(compiled.valid,"New profile compiles: "+str(compiled.get("reason_code","")))
	var pivot:=Vector2(data.pivot_native[0],data.pivot_native[1])
	var sampled: Dictionary={}
	for name: String in ["footprint_polygon_native","face_polygon_native"]:
		var polygon:=PackedVector2Array()
		for point: Array in data[name]: polygon.append(Vector2(point[0],point[1])+pivot)
		var count:=0
		for yi: int in range(160):
			for xi: int in range(160):
				var point:=Vector2(float(xi)/4,float(yi)/4)
				if not Geometry2D.is_point_in_polygon(point,polygon): continue
				count+=1
				_check(image.get_pixel(int(point.x),int(point.y)).a>=128.0/255.0,"Authored "+name+" samples occupied rock")
		_check(count>0,"Nonempty sampled "+name)
		sampled[name]=count
	var output:=FileAccess.open(BASE+"evidence/geometry_audit.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"scope":"Pure candidate metadata compilation and opacity sampling only, no installation, World, LOS, movement, contact, physical or artistic acceptance. Height/pivot/base semantic choices remain root review.","checks":checks,"failures":failures,"samples":sampled,"compiled":compiled,"world_scale":Space.WORLD_SCALE},"\t"))
	output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d source/geometry checks; no physical or aesthetic approval"%checks)
	quit(0 if failures.is_empty() else 1)
