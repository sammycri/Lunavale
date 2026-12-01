extends RefCounted
## Independent literal oracle for normal Main mining. The production pointer
## selects which public contract applies; no runtime timing/key helper supplies
## expected values. Explicit E/stroke reviews are tested by their own suites.
static func expected(main: Node, captured_heading: Vector2) -> Dictionary:
	var published: Dictionary=main.mining_family_production_snapshot()
	# An enabled but invalid publication must fail the caller's start/capture
	# checks. Never disguise it as disabled fallback by testing `valid` here.
	var family_enabled: bool=bool(published.get("enabled",false))
	return {"family_enabled":family_enabled,"duration_seconds":0.475 if family_enabled else 0.420,
		"contact_seconds":(0.190 if captured_heading.y>0.0 else 0.140) if family_enabled else 0.210}

static func capture_matches(main: Node, clock: Dictionary) -> bool:
	return main.active_mining_east_pilot==null and (main.active_mining_family!=null)==bool(clock.family_enabled) \
		and main.tool_action_timer==float(clock.duration_seconds) and main.attack_timer==float(clock.duration_seconds) \
		and main.tool_timeline_duration()==float(clock.duration_seconds) and main.tool_timeline_contact()==float(clock.contact_seconds)
