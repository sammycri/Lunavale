extends SceneTree
## Differential runtime check of the original and compiled optional strides.
const HEADINGS := ["down","down_right","right","up_right","up","up_left","left","down_left"]
const DELTA := 1.0/60.0
var reference: RefCounted
var proposal: RefCounted
var report := {"failures":0,"examples":[],"actors":[],"draws":0,"composed":0,"steps":0,"loads":0,"evictions":0}
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var motion := {"pos":Vector2(690,531),"moving":false,"distance":0.0}
var info: Dictionary

func _initialize() -> void: run.call_deferred()

func error(reason: String) -> void:
	report.failures+=1
	if report.examples.size()<10:
		var e:=info.duplicate()
		e["reason"]=reason
		report.examples.append(e)

func box(cell: Dictionary) -> Rect2i:
	var r: Array=cell.rect
	return Rect2i(r[0],r[1],r[2],r[3])

func examine(id: String, heading: String, idle_only: bool) -> void:
	var before: Dictionary=reference.idle_pose(id,heading) if idle_only else reference.pose(id)
	var after: Dictionary=proposal.idle_pose(id,heading) if idle_only else proposal.pose(id)
	report.draws += 1
	if before.is_empty() and after.is_empty():return
	if before.is_empty() or after.is_empty():
		error("missing cell")
		return
	var expected_img: Image=reference.footing[id]._atlas
	var actual_img: Image=proposal.footing[id]._atlas
	var original:=expected_img.get_region(box(before))
	var mapped:=actual_img.get_region(box(after))
	if before.offset!=after.offset or original.get_data()!=mapped.get_data():
		error("pose")
	if idle_only:
		return
	var a: Dictionary=reference.active[id]
	var b: Dictionary=proposal.active[id]
	for k: String in ["heading","position","stance","frame","start","stop","natural","contact","released","shift"]:
		if a.get(k)!=b.get(k):error(k)
	var va: Dictionary=a.get("visual",{})
	var vb: Dictionary=b.get("visual",{})
	if va.is_empty() and vb.is_empty():return
	if va.is_empty() or vb.is_empty():
		error("composed image missing")
		return
	report.composed += 1
	if va.get("visible_pixels")!=vb.get("visible_pixels"):
		error("visible sole")
	if va.texture.get_image().get_data()!=vb.texture.get_image().get_data():
		error("composed pixels")

func frame(id: String, index: int, speed: float, dialog: bool=false) -> void:
	var heading: String=HEADINGS[index%8]
	motion.moving=speed>0
	motion.pos+=Vector2.DOWN.rotated(-index*TAU/8)*speed*DELTA
	motion.distance=motion.distance+speed*DELTA if motion.moving else 0.0
	info={"actor":id,"heading":heading,"step":report.steps}
	reference.update_resident(id,motion,heading,DELTA)
	proposal.update_resident(id,motion,heading,DELTA)
	examine(id,heading,false)
	if dialog:
		examine(id,HEADINGS[(index+3)%8],true)
		examine(id,heading,false)
	var bank: RefCounted=proposal._pages[id]
	if bank._entries.size()>2:error("cache growth")
	report.steps+=1

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2);return
	reference=load("res://old_stride.gd").new()
	proposal=load("res://scripts/e3_resident_stride.gd").new()
	var dirs: Dictionary=load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	for id: String in dirs:
		var folder: String=dirs[id]
		if not reference._load_pack(folder) or not proposal._load_pack(folder) or not proposal._pages.has(id):
			error("pack missing "+id)
			continue
		report.loads+=1
		motion={"pos":Vector2(690,531),"moving":false,"distance":0.0}
		for index in 8:
			examine(id,HEADINGS[index],true)
			for i in 64:frame(id,index,54,i==15)
			for i in 9:frame(id,index+1,0)
		# Turn without stopping. Repeated headings re-open evicted pages.
		for turn in 16:
			for j in 13:frame(id,turn,72)
		for i in 12:frame(id,2,0)
		reference.clear()
		proposal.clear()
		if not proposal._pages.is_empty() or proposal.actors.has(id) or proposal.footing.has(id) or proposal.texture_for(id):
			error("pack retained")
		report.evictions+=1
		report.actors.append(id)
		print(id, " · ",report.failures)
		await process_frame
	var f:=FileAccess.open(output.path_join("gaits.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  "))
	f.close()
	quit(0 if not report.failures else 1)

