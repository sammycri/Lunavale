extends "../base/paisagem.gd"

func sample(key: String, minute: int) -> void:
	var costs := {}
	var slow := []
	for i in warmup+samples:
		var t := Time.get_ticks_usec()
		game.minutes=minute
		scene._process(1.0/60)
		scene.stamp("end")
		var us := Time.get_ticks_usec()-t
		if i>=warmup:
			var row: Dictionary = scene._breakdown
			for k: String in row:
				if not costs.has(k):
					costs[k]=PackedFloat64Array()
				var part: PackedFloat64Array = costs[k]
				part.append(row[k]/1000.0)
				costs[k]=part
			if us>14000:
				slow.append({"step":i-warmup,"ms":us/1000.0,"parts_us":row.duplicate()})
		await process_frame
		await RenderingServer.frame_post_draw
	var stats := {}
	for k: String in costs:
		stats[k]=percentiles(costs[k])
	slow.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a.ms>b.ms)
	measurements.append({"view":key,"breakdown":stats,"over14ms":slow.size(),"largest":slow.slice(0,6)})
	print(key," ",slow.size()," / ",samples)

