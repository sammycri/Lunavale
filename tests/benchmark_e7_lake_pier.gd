extends SceneTree
const Shutdown := preload("res://tests/scene_shutdown.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var isolated := OS.get_environment("LUNAVALE_E7_PIER_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	var output := OS.get_environment("LUNAVALE_E7_PIER_BENCH")
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or output.is_empty():
		push_error("Use um perfil isolado e um arquivo de saída para medir o cais.")
		quit(2)
		return
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_pier_bench_%d" % OS.get_process_id()
	root.add_child(scene)
	scene.set_process(false)
	var world := load("res://tests/timed_lakeshore_world.gd").new() as Node2D
	root.add_child(world)
	world.art = scene.art
	var preparation := PackedFloat64Array()
	for sample in 9:
		var start := Time.get_ticks_usec()
		world.configure("lake")
		preparation.append((Time.get_ticks_usec() - start) / 1000.0)
		await process_frame
		await process_frame
	world.draw_times.clear()
	for sample in 80:
		world.queue_redraw()
		await process_frame
		await process_frame
	var drawing: PackedFloat64Array = world.draw_times
	world.queue_free()
	var is_complete := drawing.size() >= 76
	var teardown := await Shutdown.shutdown(self, scene)
	var report := FileAccess.open(output, FileAccess.WRITE)
	if report != null:
		report.store_string(JSON.stringify({"display":DisplayServer.get_name(),
			"engine":Engine.get_version_info().string,"configure_ms":preparation,
			"configure_p50_ms":_quantile(preparation, 0.5),"draw_recording_ms":drawing,
			"draw_p50_ms":_quantile(drawing, 0.5),"draw_p95_ms":_quantile(drawing, 0.95)}, "\t"))
	print("%s: %d preparações de região e %d gravações CPU da camada visual." % [
		"PASS" if is_complete and teardown.released and report != null else "FAIL", preparation.size(), drawing.size()])
	quit(0 if is_complete and teardown.released and report != null else 1)

func _quantile(samples: PackedFloat64Array, quantile: float) -> float:
	if samples.is_empty():
		return -1.0
	var sorted := samples.duplicate()
	sorted.sort()
	return sorted[mini(sorted.size() - 1, floori(sorted.size() * quantile))]

