extends RefCounted
## Prepare walk cycles where they are likely to be needed on the far side
## of a threshold. Archives share their ownership with the ordinary stride
## system and decode in three bounded steps. Actor state remains untouched.
const Stride:=preload("res://scripts/e3_resident_stride.gd")
const Archive:=preload("res://scripts/resident_stride_archive.gd")
const Score:=preload("res://scripts/festivals/sound.gd")
const Calendar:=preload("res://scripts/festivals/catalog.gd")
const BUDGET:=24*1024*1024
var to:=""
var day_index:=-1
var pool:Dictionary
var skipped:Dictionary
var bytes:=0
var music:Array[Resource]
var paths:Array[String]
var working:Archive
var last_frame:=-1
var enabled:=true

func clear()->void:
	to=""
	day_index=-1
	pool.clear()
	skipped.clear()
	music.clear()
	paths.clear()
	working=null
	bytes=0

func look(target:String, region:String, states:Dictionary, day:int)->void:
	if not enabled:return
	var frame:=Engine.get_process_frames()
	if frame==last_frame:return
	last_frame=frame
	if target!=to or day!=day_index:
		clear()
		day_index=day
		to=target
		var event:=Calendar.event_on(day)
		if not event.is_empty() and event.region==to:
			var id:=str(event.id)
			if Score.SCORES.has(id):paths.append(Score.SCORES[id])
			if Score.PLACES.has(id):paths.append(Score.PLACES[id])
	if to.is_empty() or to==region:return
	if not paths.is_empty():
		music.append(load(paths.pop_back()))
		return
	if working:
		var ok:=false
		if not working.image:
			ok=working.prepare_image()
			if ok:return
		else:ok=working.prepare_texture()
		if not ok:pool.erase(working.info.actor);skipped[working.info.actor]=true
		working=null
		return
	# Schedules can change while the player is approaching the boundary.
	# Check every third frame before starting another decode, regardless
	# of input method or frame rate.
	if frame%3!=0:return
	for id:String in Stride.OPTIONAL_ART:
		if pool.has(id) or skipped.has(id):continue
		var state:Dictionary=states.get(id,{})
		if state.get("area","")!=to:continue
		var path:=str(Stride.OPTIONAL_ART[id])+Archive.FILE_NAME
		if not ResourceLoader.exists(path):
			skipped[id]=true
			continue
		var res:=load(path) as Archive
		if res and res.matches_actor(id):
			var size:=int(res.info.atlas_size[0])*int(res.info.atlas_size[1])*4
			if bytes+size<=BUDGET:
				pool[id]=res
				bytes+=size
				working=res
				return
		skipped[id]=true
		return
