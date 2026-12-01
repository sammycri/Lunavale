extends "res://tests/review_watering_south_west_cycles03.gd"
## One batch SOURCE gallery, no Main or per-material gameplay harness.
const PROFILE4="res://assets/art/action_v6/watering_sw_family01/profile_pending01.json"
const FREEZE4="res://docs/evidence/e1_watering_sw_materials_20261030/source_freeze01.json"
const TIERS4=["starter","copper","iron","lunar"]
const DIRECTIONS4=["down","left"]
var pins4: Dictionary={}
func hashes4() -> Dictionary:
	var values: Dictionary={}
	for path: String in pins4:values[path]=FileAccess.get_sha256(path)
	values[FREEZE4]=FileAccess.get_sha256(FREEZE4)
	return values
func finish4(report: Dictionary,code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot save material source report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER S/W4 SOURCE01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(code)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture/one evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_SW4_source_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("New bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE4))
	if not frozen is Dictionary or not frozen.get("files") is Dictionary:check(false,"Explicit source freeze required");finish4({"setup_aborted":true},2);return
	pins4=frozen.files.duplicate(true)
	for path: Variant in pins4:
		if not path is String or not path.begins_with("res://") or ".." in path or not pins4[path] is String:check(false,"Bounded typed source pin required");finish4({"setup_aborted":true},2);return
		check(FileAccess.get_sha256(path)==str(pins4[path]),"Literal closed source before decoder:"+path)
	if not failures.is_empty():finish4({"setup_aborted":true},2);return
	var before: Dictionary=hashes4()
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROFILE4))
	if not parsed is Dictionary or not parsed.get("equipment") is Dictionary or not parsed.equipment.get("watering") is Dictionary or not parsed.get("fluid_by_direction") is Dictionary or not parsed.get("timelines_by_direction") is Dictionary or not parsed.get("accepted_stills_by_direction") is Dictionary:check(false,"Merged source hierarchy malformed");finish4({"setup_aborted":true},2);return
	var raw: Dictionary=parsed
	# Reuse the complete accepted schema guard for each actual direction/tier.
	# The guard's starter namespace is a validation adapter ONLY. Actual decoding
	# below reads the unmodified raw.equipment.watering[tier][view].
	for direction: String in DIRECTIONS4:
		for tier: String in TIERS4:
			if not raw.equipment.watering.get(tier) is Dictionary or not raw.fluid_by_direction.get(direction) is Dictionary or not raw.timelines_by_direction.get(direction) is Array:check(false,"Direction/tier source fields missing");finish4({"setup_aborted":true},2);return
			var schema_raw: Dictionary=raw.duplicate(true)
			schema_raw.equipment.watering["starter"]=raw.equipment.watering[tier]
			schema_raw["fluid"]=raw.fluid_by_direction[direction];schema_raw["timeline"]=raw.timelines_by_direction[direction];schema_raw["accepted_stills"]=raw.accepted_stills_by_direction[direction]
			var issues: Array[String]=source_schema_issues(schema_raw,direction)
			if issues.is_empty():issues=cycle_issues(schema_raw,direction)
			if not issues.is_empty():check(false,"Complete material source schema before decoder");finish4({"setup_aborted":true,"issues":issues,"direction":direction,"tier":tier},2);return
	var poses4: Array[Dictionary]=[]
	var pages4: Array=[]
	var phase_samples4: Array[Dictionary]=[]
	for tier: String in TIERS4:
		var page: Array[Dictionary]=[]
		for direction: String in DIRECTIONS4:
			var clip: Dictionary=raw.actors.hero.families.watering.directions[direction]
			var idle: Dictionary=Actor.sample("hero","idle",direction,0)
			check(not idle.is_empty() and idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO,"Current normal canonical idle contract:"+direction)
			var samples: Array[Dictionary]=[]
			var equipment: Array[Dictionary]=[]
			for key: int in range(12):
				var sample: Dictionary=Motion.decode_sample("hero","watering",direction,float(TIMES[key])/420.0,clip)
				var view: String=str(sample.tool.view_id)
				var item: Dictionary=Motion.decode_equipment(raw.equipment.watering[tier][view])
				check(sample.get("valid",false) and item.get("valid",false) and int(sample.frame)==key,"Actual direction/tier/key decoder")
				check(sample.layers.size()==6,"Exactly six literal shared body layers, no per-tier redraw")
				var starter: Dictionary=raw.equipment.watering.starter[view]
				var gear: Dictionary=raw.equipment.watering[tier][view]
				for field: String in starter:
					if field not in["path","id"]:check(starter[field]==gear[field],"All material rig/geometry/density fields literal:"+field)
				samples.append(sample);equipment.append(item)
				for height: float in[47.0,56.0]:
					for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
						var pose: Dictionary=Render.prepare(sample,item,feet,height)
						check(pose.get("valid",false),"Native pure material source composition")
						if not pose.get("valid",false):continue
						if sample.tool.visible:check(pose.primary_error<=2 and pose.secondary_error<=2,"Both unchanged actual grip tolerances")
						var factor: float=height/56.0
						var origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
						for command: Dictionary in pose.commands:
							if command.kind=="body":check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"Literal normal raster contract")
						poses4.append({"tier":tier,"direction":direction,"key":key,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"flow":raw.fluid_by_direction[direction].frame_visible[key],"tool_visible":sample.tool.visible})
				if key>0:check(int(Motion.decode_sample("hero","watering",direction,(float(TIMES[key])/1000.0-.000001)/.420,clip).frame)==key-1,"One microsecond BEFORE every authored key")
			for hz: int in[30,60,144]:
				for step: int in range(ceili(.420*float(hz))+1):
					var elapsed: float=minf(float(step)/float(hz),.420)
					var sampled: Dictionary=Motion.decode_sample("hero","watering",direction,elapsed/.420,clip)
					var sampled_gear: Dictionary=Motion.decode_equipment(raw.equipment.watering[tier][str(sampled.tool.view_id)])
					check(Render.prepare(sampled,sampled_gear,Vector2(449.1785583496094,561.1785278320312),47).get("valid",false),"Pure phase material sample; not Main/FPS")
					var flow: bool=elapsed>=.210 and elapsed<.290
					check(flow==bool(raw.fluid_by_direction[direction].frame_visible[int(sampled.frame)]),"Pure phase explicit flow half-open210..290")
					phase_samples4.append({"tier":tier,"direction":direction,"hz":hz,"elapsed":elapsed,"key":int(sampled.frame),"flow":flow})
			page.append({"name":("S" if direction=="down" else "W")+"/"+tier,"direction":direction,"samples":samples,"equipment":equipment,"flows":raw.fluid_by_direction[direction].frame_visible,"palm_depths":[15,25] if direction=="down" else[-5,20]})
		pages4.append(page)
	check(poses4.size()==576,"2directions x4tiers x12keys x3feet x2heights")
	var PNGs4: Array[String]=[]
	var endpoints4: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		root.add_child(gallery);root.grab_focus()
		for tier_index: int in range(4):
			var datasets: Array[Dictionary]=[]
			for data: Dictionary in pages4[tier_index]:datasets.append(data)
			gallery.datasets=datasets;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			check(gallery.drawn.size()==24 and not gallery.drawn.has(false),"24actual47key composites per material with strong textures")
			check(not focus_lost and DisplayServer.window_is_focused(),"Native focus valid")
			var im: Image=root.get_texture().get_image()
			var full: String=output_root+"/"+str(TIERS4[tier_index])+"_SW_24keys_actual47.png"
			check(im.get_size()==Vector2i(1280,960) and im.save_png(full)==OK,"Original full native viewport");PNGs4.append(full)
			for view: int in range(2):
				var first: Image=im.get_region(Rect2i(79,135+440*view,54,54))
				var last: Image=im.get_region(Rect2i(1144,355+440*view,54,54))
				var difference: int=rgba_count(first,last)
				check(difference==0,"Alltiers full54RGBA normal endpoint equivalence")
				endpoints4.append({"tier":TIERS4[tier_index],"direction":DIRECTIONS4[view],"K0_vs_K11_RGBA_differences":difference})
				if view==0:
					for endpoint: int in range(2):
						var reference:=Image.new()
						var loaded: bool=reference.load_png_from_buffer(FileAccess.get_file_as_bytes(NORMAL_S_REFERENCE[endpoint]))==OK
						check(loaded,"Pinned standalone normal reference loads")
						if loaded:
							reference.convert(Image.FORMAT_RGBA8)
							check(rgba_count(reference,first if endpoint==0 else last)==0,"S exact normal standalone regression retained")
				var board:=Image.create_empty(1152,448,false,Image.FORMAT_RGBA8)
				for key: int in range(12):
					var col: int=key%6
					var row: int=view*2+floori(float(key)/6.0)
					var crop: Image=im.get_region(Rect2i(58+213*col,109+220*row,96,112));crop.resize(192,224,Image.INTERPOLATE_NEAREST)
					board.blit_rect(crop,Rect2i(0,0,192,224),Vector2i(col*192,floori(float(key)/6.0)*224))
				var path: String=output_root+"/"+str(TIERS4[tier_index])+"_"+str(DIRECTIONS4[view])+"_actual47_nearest2x.png"
				check(board.save_png(path)==OK,"Literal nearest2x actual47; no height94 redraw");PNGs4.append(path)
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes4();check(before==after,"Allbody/starter/clock/rig/Core/normal/E/N/proofs remain literal")
	finish4({"scope":"Joint S/W4 SOURCE batch only; no individual Main/gameplay/global family/publication","poses":poses4,"phase_samples":phase_samples4,"PNGs":PNGs4,"endpoint_comparisons":endpoints4,"capture":capture,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"normal_publication":false,"Main_executed":false,"source_phase_sampling_is_Main_or_FPS":false},0 if failures.is_empty() else 1)
