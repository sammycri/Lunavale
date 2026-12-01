extends SceneTree
const Fishing = preload("res://scripts/fishing_session.gd")
var checks: int = 0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition: failures.append(message)

func _await_bite(session: RefCounted, dt: float = 1.0 / 60.0) -> void:
	for step: int in range(3000):
		if session.state == "bite" or not session.is_active(): return
		session.tick(dt)
	_check(false, "Fishing never reached a bite")

func _run() -> void:
	_test_lifecycle()
	_test_input_edges()
	_test_seed_and_framerate()
	_test_fair_windows()
	_test_herbal_bait()
	if failures.is_empty():
		print("PASS: %d fishing checks: cast/nibbles/bite, early/late/cancel, input edges, deterministic seeds, frame rates and fair windows." % checks)
		quit(0)
	else:
		for failure: String in failures: push_error(failure)
		quit(1)

func _test_herbal_bait() -> void:
	for seed_value in range(32):
		var basic := Fishing.new()
		var baited := Fishing.new()
		basic.start(seed_value, 3, 2)
		baited.start(seed_value, 3, 2, true)
		_await_bite(basic)
		_await_bite(baited)
		_check(baited.elapsed < basic.elapsed and is_equal_approx(baited.bite_window, basic.bite_window),
			"Herbal bait shortens the wait and preserves the reaction window")
		_check(not baited.set_reel_pressed(true) and baited.state == "bite",
			"Herbal bait still requires releasing the cast input")

func _test_lifecycle() -> void:
	var session := Fishing.new()
	var events := {"count": 0, "success": 0}
	session.finished.connect(func(success: bool, _reason: String):
		events.count += 1
		if success: events.success += 1)
	session.start(29, 0, 1)
	_check(session.state == "casting" and session.is_active(), "Cast did not initialize")
	_await_bite(session)
	_check(session.bobber_depth == 1.0 and session.snapshot().can_reel, "Bite must visibly submerge the float")
	_check(session.reel() and session.state == "hooked", "Press during bite did not catch fish")
	_check(events.count == 1 and events.success == 1, "Successful session emitted incorrect result")
	session.reel()
	session.cancel()
	session.tick(300.0)
	_check(events.count == 1, "Terminal session emitted duplicate reward")
	for early_state: String in ["casting", "waiting", "nibbling"]:
		session.start(7)
		while session.state != early_state: session.tick(0.01)
		_check(not session.reel() and session.result_reason == "early", "Early pull in %s should spook fish" % early_state)
	session.start(18)
	_await_bite(session)
	session.tick(session.bite_window)
	_check(session.state == "escaped" and session.result_reason == "late", "Late catch did not escape")
	_check(not session.reel(), "Escaped fish could still be caught")
	session.start(18)
	session.cancel()
	_check(session.state == "cancelled" and not session.is_active(), "Cancel left active fishing")
	session.start(18)
	session.tick(1000.0)
	_check(session.state == "escaped" and session.result_reason == "late", "Large delta skipped expiry")
	session.start(18)
	var before: Dictionary = session.snapshot()
	session.tick(-1.0)
	session.tick(NAN)
	session.tick(INF)
	_check(before == session.snapshot(), "Invalid time corrupted fishing")

func _test_input_edges() -> void:
	var session := Fishing.new()
	session.start(3)
	for step: int in range(2000):
		session.set_reel_pressed(true)
		session.tick(1.0 / 60.0)
		if not session.is_active(): break
	_check(session.state == "escaped" and session.result_reason == "late", "Holding cast must neither spook nor auto-catch fish")
	session.start(3)
	session.set_reel_pressed(false)
	_await_bite(session)
	_check(session.set_reel_pressed(true) and session.state == "hooked", "Fresh input after release did not catch")
	_check(not session.set_reel_pressed(true), "Held press caused repeated catch")
	session.start(3)
	session.set_reel_pressed(false)
	_check(not session.set_reel_pressed(true) and session.result_reason == "early", "Fresh early press must fail")

func _test_seed_and_framerate() -> void:
	for seed_value: int in range(32):
		var a := Fishing.new()
		var b := Fishing.new()
		a.start(seed_value, 4, 3)
		b.start(seed_value, 4, 3)
		for step: int in range(120):
			a.tick(0.05)
			b.tick(0.05)
			_check(a.snapshot() == b.snapshot(), "Seed did not reproduce timeline")
		var slow := Fishing.new()
		var fast := Fishing.new()
		slow.start(seed_value)
		fast.start(seed_value)
		for step: int in range(160):
			slow.tick(0.05)
			for substep: int in range(5): fast.tick(0.01)
			_check(slow.state == fast.state and absf(slow.elapsed - fast.elapsed) < 0.00001, "Frame rate changed bite timeline")

func _test_fair_windows() -> void:
	for rarity: int in range(1, 6):
		for skill: int in [0, 5, 10]:
			for seed_value: int in range(12):
				var session := Fishing.new()
				session.start(seed_value, skill, rarity)
				_check(session.bite_window >= 0.8 and session.bite_window <= 1.4, "Reaction window outside accessibility limits")
				var saw_nibble: bool = false
				while session.state != "bite" and session.is_active():
					if session.state == "nibbling":
						saw_nibble = true
						_check(session.bobber_depth < 0.4, "Fake bite concealed the float")
					session.tick(0.1)
				_check(saw_nibble and session.elapsed < 10.0, "No readable preparation before bite")
				session.tick(0.5)
				_check(session.reel(), "Generated an impossible 500ms reaction at low frame rate")
