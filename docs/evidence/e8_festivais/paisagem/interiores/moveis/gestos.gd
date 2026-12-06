extends SceneTree
## Project the native pose captures for exactly their registered durations.
const PAGES:=[
	["rony","bento","clovis","davi","sol"],
	["sora","sora_scope","lia","amelia","teo"],
	["iara","gaspar","nara","nilo","rui"],
	["caio","ines","flora","joana","mara"],
	["dora","dora_hearth","baltazar","ema","otavio"],
]
func _initialize()->void:
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var report:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(output.path_join("oficios.json")))
	if report.jobs.size()!=25:
		quit(1)
		return
	var n:=0
	var folder:=output.path_join("reel")
	DirAccess.make_dir_recursive_absolute(folder)
	for names:Array in PAGES:
		var imgs:Dictionary
		var period:Dictionary
		for id:String in names:
			var samples:Array[Image]
			var duration:=0.
			for frame:int in int(report.jobs[id].poses):
				var img:=Image.load_from_file(output.path_join(id+"-%02d.png"%frame))
				img.convert(Image.FORMAT_RGB8)
				samples.append(img)
				duration+=float(report.jobs[id].durations[frame])
			imgs[id]=samples
			period[id]=duration
		var whole:=Image.create_empty(640,300,false,Image.FORMAT_RGB8)
		whole.fill(Color("152823"))
		for tick in 132:
			for slot in names.size():
				var id:String=names[slot]
				var dt:=fposmod(tick/24.,period[id])
				var frame:=0
				while dt>=float(report.jobs[id].durations[frame]) and frame+1<imgs[id].size():
					dt-=float(report.jobs[id].durations[frame])
					frame+=1
				var where:=Vector2i(4+212*(slot%3)+(106 if slot>2 else 0),7+146*(slot/3))
				whole.blit_rect(imgs[id][frame],Rect2i(0,0,208,138),where)
			if whole.save_png(folder.path_join("%04d.png"%n))!=OK:
				quit(2)
				return
			n+=1
	print(n," quadros · ",n/24.," segundos.")
	quit()
