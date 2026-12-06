extends "mapas.gd"
## Fingerprint all simulation-facing structures in both campaign builds.
## Data and playfield are sampled before scene elapsed time can advance.
var remembered:Array[WeakRef]
var plots:=0
var pixels:=0
var start:=0

func capture(tag:String)->void:
	var w:Node2D=scene.world
	if w.region!="mine":
		errors.append(tag+" did not open")
		return
	var footprint:Dictionary = {
		"size":w.bounds,"hero":scene.hero,"props":w.props,"doors":w.portals,
		"interact":w.interactions,"obstacles":w.obstacles,"rocks":w.resources,
		"dungeon":w.data,"roster":w.dungeon_view,"live":scene.enemies,
		"boss":w.guardian_arena,"blue":w.blue_chamber,"core":w.core_layout,"pool":w.aurora_pool,
	}
	var walls:=PackedByteArray()
	for y:int in range(4,roundi(w.bounds.y),8):
		for x:int in range(4,roundi(w.bounds.x),8):
			var p:=Vector2(x,y)
			walls.append(int(w.walkable(p)) | int(w.water_at(p))<<1)
	var hash:=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(walls)
	var count:=walls.size()
	var value:=JSON.stringify(encode(footprint))
	report[tag]={"sampled":count,"field":hash.finish().hex_encode(),"gameplay":value.sha256_text()}
	var expected:bool="--expect" in OS.get_cmdline_user_args()
	if expected:
		if not w.get("gallery") or not w.gallery.visible or not w.gallery.slab:
			errors.append(tag+" lacks live renderer")
			return
		check_map(w,tag)
	if "--diagnose" in OS.get_cmdline_user_args():
		FileAccess.open(output.path_join(tag+".json"),FileAccess.WRITE).store_string(value)
	plots+=1
	pixels+=count
	if plots%6==0 or not start:
		var now:=Time.get_ticks_msec()
		if not start:start=now
		print(tag,": ",plots," ",pixels," ",float(now-start)/1000.)
	if w.endless and w.floor_index==24:
		# Inspect release only after the complete expedition.
		scene.set_region("town",Vector2.ZERO,false)
		for f in 3:await process_frame
		for saved in remembered:
			if saved.get_ref()!=null:errors.append("Retained gallery")
	await process_frame

func check_map(w:Node2D,tag:String)->void:
	var gallery:Node2D=w.gallery
	var tiles:Array=w.data.tiles
	var shape:Image
	# The headless dummy texture holds its first upload only. Validate
	# the CPU producer here, then the actual texture in the GL build.
	if DisplayServer.get_name()=="headless":
		shape=preload("res://scripts/landscape/depths/mines/field.gd").prepare(w.data,gallery.mount.lights)
	else:
		shape=gallery.field.get_image()
	for y in tiles.size():
		for x in tiles[y].size():
			var key:int=roundi(shape.get_pixel(x+4,y+4).r*255.)
			if bool(key&1)!= (int(tiles[y][x])==1):
				errors.append(tag+" field mismatch")
				return
	var north:=0
	for mark:Dictionary in w.interactions:
		if mark.id=="ascend":
			north+=1
			var p:Vector2=mark.pos
			var x:=floori(p.x/32.)
			var y:=floori(p.y/32.)
			if int(tiles[y][x])!=1 or int(tiles[y-1][x])==1 or not gallery.mount.ascending.has(p):
				errors.append(tag+" staircase is not on northern wall")
	if north!=1:errors.append(tag+" missing stairs")
	remembered.append(weakref(gallery.slab))
	remembered.append(weakref(gallery.field))
	remembered.append(weakref(gallery.gear))
