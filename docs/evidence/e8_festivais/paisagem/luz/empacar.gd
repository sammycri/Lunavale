extends SceneTree
## Crop and sample the three lamps from the original transparent sheet.
## Measure the glass planes on the original. A second UV-aligned layer
## distributes the light of a small wick over each plane.
const RECORDS := {
	"town": [Rect2i(96,11,342,1101),Vector2i(34,108),Vector2(353,387),[
		[[319,343],[389,343],[378,434],[329,435]],
	]],
	"lake": [Rect2i(546,157,353,956),Vector2i(38,103),Vector2(808,500),[
		[[778,459],[842,460],[840,535],[779,534]],
	]],
	"marsh": [Rect2i(1012,258,281,855),Vector2i(32,97),Vector2(1202,531),[
		[[1180,488],[1228,487],[1220,571],[1190,571]],
		[[1145,488],[1168,487],[1172,565],[1153,557]],
		[[1244,487],[1262,487],[1248,559],[1234,567]],
	]],
}

func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or DirAccess.make_dir_recursive_absolute(args[0])!=OK:
		quit(2)
		return
	var sheet:=Image.load_from_file("res://docs/evidence/e8_festivais/paisagem/luz/postes.png")
	if not sheet:quit(1);return
	for name:String in RECORDS:
		var data:Array=RECORDS[name]
		var bounds:Rect2i=data[0]
		var size:Vector2i=data[1]
		var light:Vector2=data[2]
		var base:=sheet.get_region(bounds)
		base.premultiply_alpha()
		base.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
		var mask:=Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
		var panes:Array[PackedVector2Array]=[]
		for pane:Array in data[3]:
			var points:=PackedVector2Array()
			for point:Array in pane:points.append(Vector2(point[0],point[1]))
			panes.append(points)
		for y in size.y:
			for x in size.x:
				var v:=base.get_pixel(x,y)
				if v.a<=.30:
					base.set_pixel(x,y,Color.TRANSPARENT)
					continue
				v=Color(minf(1,v.r/v.a),minf(1,v.g/v.a),minf(1,v.b/v.a),1)
				base.set_pixel(x,y,v)
				var p:=Vector2(bounds.position)+(Vector2(x+.5,y+.5)*Vector2(bounds.size)/Vector2(size))
				for pane in panes:
					if Geometry2D.is_point_in_polygon(p,pane):
						var d:float=((p-light)*Vector2(.026,.015)).length()
						var glass:=Color("fca052").lerp(Color("fff5ce"),(1-smoothstep(.05,1.15,d))*.95)
						mask.set_pixel(x,y,glass)
		var bracket:=base.duplicate() as Image
		var pendant:=Image.create_empty(size.x,size.y,false,Image.FORMAT_RGBA8)
		for py in size.y:
			for px in size.x:
				var lower:=false
				match name:
					"town":lower=(px>=20 and py>=19) or (px>=16 and py>=24)
					"lake":lower=(px>=22 and py>=21) or (px>=17 and py>=26)
					"marsh":lower=(px>=18 and py>=14) or (px>=10 and py>=18)
				if lower:
					pendant.set_pixel(px,py,base.get_pixel(px,py))
					bracket.set_pixel(px,py,Color.TRANSPARENT)
		if not save(args[0],name+"_post",bracket) or not save(args[0],name+"_pendant",pendant):
			quit(1);return
		if not save(args[0],name,base) or not save(args[0],name+"_glass",mask):
			quit(1);return
	if save(args[0],"through_leaves",ray()):quit()
	else:quit(1)

func ray()->Image:
	var img:=Image.create_empty(152,96,false,Image.FORMAT_RGBA8)
	for y in 96:
		for x in 152:
			var t:=x/151.
			var z:=(y/95.-.5)/(0.71+.43*t)+.5
			var a:=0.0
			for peak:Vector4 in [Vector4(.24,.05,.42,.74),Vector4(.41,.102,1.0,.99),Vector4(.59,.035,.68,.87),Vector4(.73,.05,.46,.66)]:
				var cluster:=1.-smoothstep(.0,peak.y+t*.027,absf(z-peak.x))
				a+=cluster*peak.z*smoothstep(.0,.19,t)*(1.-smoothstep(.28,peak.w,t))
			img.set_pixel(x,y,Color(1.,1.,1.,a))
	return img

func save(dest:String,id:String,image:Image)->bool:
	var out:=ImageTexture.create_from_image(image)
	image.resource_scene_unique_id="Light_"+id
	out.resource_scene_unique_id="Glass_"+id
	return ResourceSaver.save(out,dest.path_join(id+".res"),ResourceSaver.FLAG_COMPRESS)==OK
