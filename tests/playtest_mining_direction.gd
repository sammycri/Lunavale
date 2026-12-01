extends "res://tests/playtest_north_human.gd"
## One explicitly pinned starter candidate. No catalog, Main or saves.
const DirectionSource=preload("res://tests/mining_direction_review_source.gd")
const LABELS={"right":"leste","down_right":"sudeste","down":"sul","down_left":"sudoeste","left":"oeste","up_left":"noroeste","up":"norte","up_right":"nordeste"}

func run() -> void:
	var options: Dictionary={}
	var capture:=false
	var smoke:=false
	for option: String in OS.get_cmdline_user_args():
		if option=="--capture-cycle" and not capture:capture=true
		elif option=="--smoke-test" and not smoke:smoke=true
		elif "=" in option:
			var key:=option.get_slice("=",0)
			if key not in ["--review-fixture","--review-fixture-sha","--evidence-root"] or options.has(key):push_error("Invalid duplicate/unknown option");quit(1);return
			options[key]=option.substr(key.length()+1)
		else:push_error("Unknown option:"+option);quit(1);return
	if not options.has_all(["--review-fixture","--review-fixture-sha"]) or (capture and smoke) or ((capture or smoke) and not options.has("--evidence-root")) or (options.has("--evidence-root") and not capture and not smoke):push_error("Explicit pinned fixture and fresh capture output required");quit(1);return
	if DisplayServer.get_name()=="headless":push_error("Graphical renderer required");quit(1);return
	var loaded: Dictionary=DirectionSource.read(str(options["--review-fixture"]),str(options["--review-fixture-sha"]))
	if not loaded.get("valid",false):push_error("Candidate:"+str(loaded.get("reason_code")));quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.title="Lunavale · revisão experimental · "+str(LABELS[loaded.direction])
	var review:=Review.new();review.renderer=Renderer;review.idle_path=loaded.idle_path
	review.actor_layout=[[Vector2(230,365),1],[Vector2(700,335),4]]
	review.key_starts.assign(loaded.key_starts);review.view_name=LABELS[loaded.direction]
	review.fixture_path=options["--review-fixture"];review.fixture_sha=options["--review-fixture-sha"]
	review.loader_path="res://tests/mining_direction_review_source.gd";review.review_path="res://tests/playtest_mining_direction.gd"
	review.durations_ms.clear()
	for index: int in 5:review.durations_ms.append(roundi(1000*((loaded.key_starts[index+1] if index<4 else loaded.duration_seconds)-loaded.key_starts[index])))
	review.textures=loaded.textures;review.samples.assign(loaded.samples);review.equipment.assign(loaded.equipment_by_key)
	root.add_child(review)
	if capture or smoke:
		for frame: int in 5:await process_frame
		if capture:await capture_cycle(review,loaded,options["--evidence-root"])
		else:await run_smoke(review,options["--evidence-root"])
