extends SceneTree
## Measures generation only, not renderer FPS or full-game memory.
const Generator = preload("res://scripts/dungeon_generator.gd")

func _initialize() -> void:
	_generate_batch(100)
	var baseline: int = OS.get_static_memory_usage()
	var started: int = Time.get_ticks_usec()
	_generate_batch(2000)
	var elapsed: int = Time.get_ticks_usec() - started
	var first_batch_memory: int = OS.get_static_memory_usage()
	_generate_batch(2000)
	var second_batch_memory: int = OS.get_static_memory_usage()
	print("Dungeon generation: 2000 floors in %.3f s; mean %.3f ms/floor; retained static-memory delta after first/second batch: %d / %d bytes." % [elapsed / 1000000.0, elapsed / 2000000.0, first_batch_memory - baseline, second_batch_memory - baseline])
	quit(0)

func _generate_batch(count: int) -> void:
	for index in range(count):
		Generator.generate(index * 1777, index % 12 + 1)
