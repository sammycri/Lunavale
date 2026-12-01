extends RefCounted
## Shared teardown for accelerated scene tests. Does not change gameplay or mute
## engine warnings: callers must fail when released is false, and inspect stderr.

const PRE_FREE_SECONDS: float = 0.1
const MIN_POST_FREE_SECONDS: float = 0.35
const RELEASE_TIMEOUT_MS: int = 2000

static func shutdown(tree: SceneTree, scene: Node) -> Dictionary:
	if not is_instance_valid(scene):
		return {"released":false,"retained":["Scene was invalid before teardown"],"tracked_resources":0,"wait_after_free_ms":0}
	var audio_refs: Array[Dictionary] = []
	scene.process_mode = Node.PROCESS_MODE_DISABLED
	for node: Node in scene.find_children("*", "", true, false):
		if not (node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D):
			continue
		if node.stream:
			audio_refs.append({"ref":weakref(node.stream),"label":str(node.get_path())+" stream"})
		if node.has_stream_playback():
			audio_refs.append({"ref":weakref(node.get_stream_playback()),"label":str(node.get_path())+" playback"})
		node.stop()
		node.stream = null
	await tree.create_timer(PRE_FREE_SECONDS).timeout
	var retained_before_free: Array[String] = _retained(audio_refs)
	var scene_ref: WeakRef = weakref(scene)
	scene.queue_free()
	scene = null
	await tree.process_frame
	var release_started: int = Time.get_ticks_msec()
	# Replaced playbacks may already be absent from their player's current state.
	# Give AudioServer cleanup time after node destruction even when no tracked
	# reference remains. Known resources are additionally checked, not just delayed.
	await tree.create_timer(MIN_POST_FREE_SECONDS).timeout
	var retained: Array[String] = []
	while true:
		retained = _retained(audio_refs)
		if scene_ref.get_ref()!=null:
			retained.append("Scene queued for deletion")
		var elapsed_ms: int = Time.get_ticks_msec()-release_started
		# SceneTreeTimer may include part of its creation frame in the countdown;
		# enforce the minimum against the monotonic clock as well.
		if (retained.is_empty() and elapsed_ms>=ceili(MIN_POST_FREE_SECONDS*1000.0)) or elapsed_ms>=RELEASE_TIMEOUT_MS:
			break
		await tree.create_timer(0.01).timeout
	var elapsed: int = Time.get_ticks_msec()-release_started
	if OS.is_stdout_verbose():
		print("Scene teardown: %d audio weak references, %d retained before deletion, %d ms after deletion, %d retained at exit."%[audio_refs.size(),retained_before_free.size(),elapsed,retained.size()])
	return {"released":retained.is_empty(),"retained":retained,"tracked_resources":audio_refs.size(),"retained_before_free":retained_before_free,"wait_after_free_ms":elapsed}

static func _retained(references: Array[Dictionary]) -> Array[String]:
	var result: Array[String] = []
	for entry: Dictionary in references:
		if entry.ref.get_ref()!=null:
			result.append(entry.label)
	return result
