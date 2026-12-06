extends "res://tests/test_festival_calendar_run.gd"
## Operates on the disposable project prepared by preparar.py.
## Samples all observed process frames, bucketed by region and calendar day.
var times := {}
var steps := {}
var epoch := 0
var prev := 0
var memory: Array[Dictionary]
var areas: PackedStringArray
var active_area := ""
var frame_index := 0
var last_sample := 0
var runtime := false
var peak_frame_usec:=0
var next_marker:=0
var logfile: FileAccess

func _initialize()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not FileAccess.file_exists("res://longevidade-fixture.json") or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Use preparar.py numa cópia separada com perfil isolado.")
		quit(2)
		return
	runtime="--cadence" in OS.get_cmdline_user_args()
	if runtime:Engine.max_fps=30
	epoch=Time.get_ticks_usec()
	process_frame.connect(_sample)
	logfile=FileAccess.open(output.path_join("progresso.jsonl"),FileAccess.WRITE)
	super._initialize()

func collect_span(category:String,elapsed:int)->void:
	if not steps.has(category):steps[category]={}
	var bins:Dictionary=steps[category]
	var tick:=roundi(elapsed/100.0)
	bins[tick]=int(bins.get(tick,0))+1

func _sample()->void:
	var now:=Time.get_ticks_usec()
	var span:=now-prev
	prev=now
	if not is_instance_valid(app) or not is_instance_valid(game):return
	frame_index+=1
	var locale:String=app.world.region
	var transition:=active_area!=locale
	if transition:
		areas.append(locale)
		active_area=locale
	if frame_index>1:
		if not times.has(locale):times[locale]={}
		var histogram:Dictionary=times[locale]
		var bucket:=roundi(span/100.0)
		histogram[bucket]=int(histogram.get(bucket,0))+1
		peak_frame_usec=maxi(span,peak_frame_usec)
	if transition or now-last_sample>10000000:
		var sample:Dictionary={"wall":snappedf((now-epoch)/1000000.0,.01),"frame":frame_index,
			"day":game.day,"minute":floori(game.minutes),"place":locale,"transition":transition,
			"static":OS.get_static_memory_usage(),
			"texture":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
			"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
			"orphans":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
			"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			"draw_calls":int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			"peak_frame_usec":peak_frame_usec}
		memory.append(sample)
		last_sample=now
		logfile.store_line(JSON.stringify(sample))
		logfile.flush()
		peak_frame_usec=0

func _finalize()->void:
	if not logfile:return
	logfile.close()
	var stats:={"frame_count":frame_index,"elapsed_sec":snappedf((Time.get_ticks_usec()-epoch)/1000000.0,.01),
		"cadence":runtime,"renderer":RenderingServer.get_video_adapter_name(),"histogram_100us":times,"steps_100us":steps,
		"areas":areas,"measurements":memory,"project":JSON.parse_string(FileAccess.get_file_as_string("res://longevidade-fixture.json"))}
	var f:=FileAccess.open(output.path_join("quadros.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(stats))
	f.close()
