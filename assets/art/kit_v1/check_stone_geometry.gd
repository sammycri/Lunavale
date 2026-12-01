extends SceneTree
## Conservative source geometry checks, not approval of artistic quality.
const PATH := "res://assets/art/kit_v1/geometry/stone_03.json"
var checks:=0
var failures: Array[String]=[]
func _initialize() -> void: _run()
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message)
func _polygon(raw: Array, pivot: Vector2) -> PackedVector2Array:
	var result:=PackedVector2Array()
	for pair: Array in raw: result.append(pivot+Vector2(pair[0],pair[1]))
	return result
func _run() -> void:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var image:=Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(data.path))==OK,"Native source PNG decoded for authoring inspection")
	var pivot:=Vector2(data.pivot_native[0],data.pivot_native[1])
	var base:=_polygon(data.footprint_polygon_native,pivot)
	var face:=_polygon(data.face_polygon_native,pivot)
	var scale:=47.0/56.0
	var base_samples:=0
	var face_samples:=0
	_check(image.get_size()==Vector2i(40,40),"Native40canvas must remain unchanged")
	_check(FileAccess.get_sha256(data.path)==data.source_sha256,"Geometry refers to exact source bytes")
	for iy in 160:
		for ix in 160:
			var point:=Vector2(ix,iy)/4.0
			var in_base:=Geometry2D.is_point_in_polygon(point,base)
			var in_face:=Geometry2D.is_point_in_polygon(point,face)
			if not in_base and not in_face: continue
			var opaque:=image.get_pixel(floori(point.x),floori(point.y)).a>=0.5
			if in_base:
				base_samples+=1
				_check(opaque,"Support outside source alpha: "+str(point))
			if in_face:
				face_samples+=1
				_check(opaque,"Working face outside source alpha: "+str(point))
				_check(Geometry2D.is_point_in_polygon(point+Vector2(0,float(data.face_height_world)/scale),base),"Upper face does not project into support: "+str(point))
	for failure: String in failures: push_error(failure)
	var report: Dictionary={"checks":checks,"failures":failures,"base_samples":base_samples,"face_samples":face_samples,"source_sha256":data.source_sha256,"geometry_sha256":FileAccess.get_sha256(PATH),"sampling":"Quarter-native-pixel grid; alpha sampled at enclosing source pixel; face projected by12logical/(47/56)","scope":"Source occupancy/semantic plane only, not gameplay approaches or artistic approval"}
	var file:=FileAccess.open("res://assets/art/kit_v1/evidence/stone_geometry.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t")); file.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d stone source geometry checks (%d support/%d face samples)"%[checks,base_samples,face_samples])
	quit(0 if failures.is_empty() else 1)
