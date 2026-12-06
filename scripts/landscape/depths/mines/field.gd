extends RefCounted
## Padded 32px cells. R contains exact geometry bits; G is approximate
## distance to an open floor; B/A hold warm and mineral lighting. The
## shader reads R at cell centers and interpolates G/B/A across cells.
const PAD:=4
const TILE:=32
const IN:=1
const N:=2
const S:=4
const E:=8
const W:=16
const S2:=32
const SW:=64
const SE:=128
const STEP:=40
const DIAG:=57

static func prepare(data:Dictionary,lights:Array[Vector4])->Image:
	var h:=int(data.height)+2*PAD
	var w:=int(data.width)+2*PAD
	var open:=PackedByteArray()
	open.resize(w*h)
	var cells:Array=data.tiles
	for y:int in int(data.height):
		var offset:=(y+PAD)*w+PAD
		for x:int in int(data.width):
			open[offset+x]=int(int(cells[y][x])==1)
	var glimmer:=PackedByteArray()
	glimmer.resize(w*h*4)
	var dist:=span(open,w,h)
	for row in h:
		for col in w:
			var k:=row*w+col
			glimmer[k*4+1]=dist[k]
			if row<1 or row>=h-2 or col<1 or col>=w-1:continue
			var flag:=open[k]
			flag|=open[k-w]*N+open[k+w]*S+open[k+1]*E+open[k-1]*W
			flag|=open[k+2*w]*S2+open[k+w-1]*SW+open[k+w+1]*SE
			glimmer[k*4]=flag
	for lamp in lights:
		var fx:=lamp.x/32.+PAD-.5
		var fy:=lamp.y/32.+PAD-.5
		for y:int in range(maxi(0,floori(fy)-6),mini(h,ceili(fy)+7)):
			var dy:=fy-y
			# The opening onto the path is brighter than the stone
			# buried on the far side of the same fitting.
			if dy>0.:dy*=1.58
			for x:int in range(maxi(0,floori(fx)-6),mini(w,ceili(fx)+7)):
				var dx:=fx-x
				var a:=exp(-(dx*dx+dy*dy)/7.65)
				var k:=4*(y*w+x)
				glimmer[k+2]=mini(255,glimmer[k+2]+roundi(a*lamp.z*243.))
				glimmer[k+3]=mini(255,glimmer[k+3]+roundi(a*lamp.w*245.))
	return Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,glimmer)

static func span(open:PackedByteArray,w:int,h:int)->PackedByteArray:
	var cost:=PackedByteArray()
	cost.resize(w*h)
	cost.fill(255)
	for y in range(1,h-1):
		for x in range(1,w-1):
			var k:=y*w+x
			if open[k]:
				cost[k]=0
				continue
			var straight:=mini(cost[k-1],cost[k-w])+STEP
			var diagonal:=mini(cost[k-w-1],cost[k-w+1])+DIAG
			cost[k]=mini(255,mini(straight,diagonal))
	for y in range(h-2,0,-1):
		for x in range(w-2,0,-1):
			var k:=y*w+x
			if open[k]:continue
			var straight:=mini(cost[k+1],cost[k+w])+STEP
			var diagonal:=mini(cost[k+w-1],cost[k+w+1])+DIAG
			cost[k]=mini(cost[k],mini(straight,diagonal))
	return cost

