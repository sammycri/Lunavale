class_name ValeFishingSession
extends RefCounted
## Fishing happens in the world. A fresh press when the float sinks lands the fish.
## The complete timeline is fixed at cast time, independent of frame rate.
signal state_changed(new_state: String)
signal finished(success: bool, reason: String)

const ASSISTANCE_SECONDS := 0.75

var state: String = "cancelled"
var elapsed: float = 0.0
var phase_elapsed: float = 0.0
var phase_duration: float = 0.0
var bite_window: float = 1.1
var bobber_depth: float = 0.0
var ripple_strength: float = 0.0
var result_reason: String = ""
var _timeline: Array[Dictionary] = []
var _phase: int = 0
var _reel_held: bool = true

static func reaction_window(skill: int, rarity: int, assistance: bool = false) -> float:
	var base := clampf(1.2 + clampi(skill, 0, 10) * 0.035 - clampi(rarity, 1, 5) * 0.08, 0.8, 1.4)
	return base + ASSISTANCE_SECONDS if assistance else base

func start(rng_seed: int, skill: int = 0, rarity: int = 1, herbal_bait: bool = false, assistance: bool = false) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	elapsed = 0.0
	phase_elapsed = 0.0
	_phase = 0
	_reel_held = true # The button that cast the rod must be released first.
	result_reason = ""
	bite_window = reaction_window(skill, rarity, assistance)
	_timeline = [{"state": "casting", "duration": 0.48}]
	var wait_scale := 0.8 if herbal_bait else 1.0
	var nibbles: int = rng.randi_range(1, 3)
	for index: int in range(nibbles):
		var wait_time := rng.randf_range(1.1, 2.0) if index == 0 else rng.randf_range(0.6, 1.2)
		_timeline.append({"state": "waiting", "duration": wait_time * wait_scale})
		_timeline.append({"state": "nibbling", "duration": rng.randf_range(0.32, 0.52)})
	_timeline.append({"state": "waiting", "duration": rng.randf_range(0.7, 1.4) * wait_scale})
	_timeline.append({"state": "bite", "duration": bite_window})
	_enter_phase()

func is_active() -> bool:
	return state in ["casting", "waiting", "nibbling", "bite"]

func tick(delta: float) -> void:
	if not is_active() or not is_finite(delta) or delta <= 0.0:
		return
	var remaining: float = delta
	while remaining > 0.0 and is_active():
		var step: float = minf(remaining, maxf(0.0, phase_duration - phase_elapsed))
		phase_elapsed += step
		elapsed += step
		remaining -= step
		if phase_elapsed + 0.000001 >= phase_duration:
			if state == "bite":
				_finish(false, "late", "escaped")
			else:
				_phase += 1
				_enter_phase()
	_update_float()

func reel() -> bool:
	## A discrete input action. UI adapters should use set_reel_pressed for edges.
	if not is_active():
		return false
	if state == "bite":
		_finish(true, "caught", "hooked")
		return true
	_finish(false, "early", "escaped")
	return false

func set_reel_pressed(pressed: bool) -> bool:
	var fresh_press: bool = pressed and not _reel_held
	_reel_held = pressed
	return reel() if fresh_press else false

func cancel() -> void:
	if is_active():
		_finish(false, "cancelled", "cancelled")

func snapshot() -> Dictionary:
	return {
		"state": state, "elapsed": elapsed,
		"phase_progress": clampf(phase_elapsed / maxf(phase_duration, 0.001), 0.0, 1.0),
		"bobber_depth": bobber_depth, "ripple_strength": ripple_strength,
		"bite_remaining": maxf(0.0, bite_window - phase_elapsed) if state == "bite" else 0.0,
		"can_reel": state == "bite", "reason": result_reason,
		"hint": _hint(),
	}

func _enter_phase() -> void:
	state = str(_timeline[_phase].state)
	phase_duration = float(_timeline[_phase].duration)
	phase_elapsed = 0.0
	_update_float()
	state_changed.emit(state)

func _finish(success: bool, reason: String, final_state: String) -> void:
	state = final_state
	result_reason = reason
	_update_float()
	state_changed.emit(state)
	finished.emit(success, reason)

func _update_float() -> void:
	match state:
		"casting":
			bobber_depth = 0.0
			ripple_strength = 0.0
		"waiting":
			bobber_depth = 0.05 + sin(elapsed * 3.0) * 0.035
			ripple_strength = 0.12
		"nibbling":
			bobber_depth = 0.12 + absf(sin(phase_elapsed * 17.0)) * 0.18
			ripple_strength = 0.48
		"bite":
			# Immediate, unambiguous disappearance; nibbles never hide the float.
			bobber_depth = 1.0
			ripple_strength = 1.0
		_:
			bobber_depth = 0.0
			ripple_strength = 0.0

func _hint() -> String:
	match state:
		"casting": return "Lançando a linha…"
		"waiting": return "Espere a boia afundar."
		"nibbling": return "Só uma beliscada… espere afundar!"
		"bite": return "AFUNDOU! Recolha agora!"
		"hooked": return "Fisgou!"
		"escaped": return "Cedo demais: a boia precisa afundar." if result_reason == "early" else "O peixe escapou. Tente outra vez!"
	return "Linha recolhida."
