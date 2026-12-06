extends RefCounted
## Coordinates shared by the trial and the small route in the album.
## The normalized bounds refer to the entire 1152x384 illustration.
const GATES := [0.16,0.38,0.60,0.82]
const CENTERS := [[-.48,.42,-.24,.50],[.34,-.52,.53,-.35]]


static func channel_point(bounds:Rect2, progress:float, lateral:float) -> Vector2:
	return bounds.position+bounds.size*Vector2((62.0+1028.0*progress)/1152.0,(192.0+120.0*lateral)/384.0)


static func remembered(wake:Array, p:float) -> float:
	# Only four measurements survive in the save. The intermediate
	# course in a remembrance is an interpolation between these points.
	if wake.size()<4:return 0.0
	var last:=0.0
	var start:=0.0
	for i in 4:
		var next:=float(wake[i])*.01
		if p<=GATES[i]:
			return lerpf(last,next,smoothstep(start,GATES[i],p))
		last=next
		start=GATES[i]
	return lerpf(last,0.0,smoothstep(start,1,p))
