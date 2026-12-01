extends "res://tests/playtest_north_human.gd"
## Single S/starter candidate. Shares controls/renderer, not N art or timing.
const DirectionSource=preload("res://tests/mining_direction_review_source.gd")
const SOUTH_FIXTURE="res://assets/art/action_v6/mining_south_projection01/fixture_pending01.json"
const SOUTH_SHA="f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734"

func run() -> void:
	var smoke:=false
	var capture:=false
	var folder:=""
	for option: String in OS.get_cmdline_user_args():
		if option=="--smoke-test":smoke=true
		elif option=="--capture-cycle":capture=true
		elif option.begins_with("--evidence-root="):folder=option.trim_prefix("--evidence-root=")
		else:push_error("Opção desconhecida:"+option);quit(1);return
	if smoke and capture:push_error("Choose smoke or cycle capture");quit(1);return
	if not folder.is_empty() and not smoke and not capture:push_error("Evidence output requires smoke or capture");quit(1);return
	if folder.is_empty():folder="res://test-results/south_lunavale_cycle02" if capture else "res://test-results/south_lunavale_smoke02"
	if DisplayServer.get_name()=="headless":push_error("Abra esta revisão com renderização gráfica.");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	DisplayServer.window_set_title("Lunavale · revisão experimental da mineração sul")
	var loaded: Dictionary=DirectionSource.read(SOUTH_FIXTURE,SOUTH_SHA)
	if not loaded.get("valid",false):push_error("Fonte S:"+str(loaded.get("reason_code")));quit(1);return
	var review:=Review.new();review.renderer=Renderer;review.idle_path=loaded.idle_path
	review.actor_layout=[[Vector2(230,365),1],[Vector2(700,335),4]]
	review.key_starts.assign(loaded.key_starts);review.view_name="sul"
	review.fixture_path=SOUTH_FIXTURE;review.fixture_sha=SOUTH_SHA
	review.loader_path="res://tests/mining_direction_review_source.gd";review.review_path="res://tests/playtest_south_human.gd"
	review.durations_ms.assign([150,40,40,170,75])
	review.textures=loaded.textures;review.samples.assign(loaded.samples);review.equipment.assign(loaded.equipment_by_key)
	root.add_child(review)
	if capture:
		for frame: int in 5:await process_frame
		await capture_cycle(review,loaded,folder)
	if smoke:
		for frame: int in 5:await process_frame
		await run_smoke(review,folder)
