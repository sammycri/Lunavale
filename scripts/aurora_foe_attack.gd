extends RefCounted
## Committed attacks return to the shared navigator after recovery. Telegraphs
## are built from the same recorded geometry used for damage.

const PROFILES := {
	"seam_digger": {"reach": 84.0, "travel": 96.0, "width": 10.0, "half_arc": 0.0, "trail": true, "braced": true,
		"windup": 0.86, "active": 0.39, "recover": 0.88, "cooldown": 0.68, "damage": 9.0,
		"color": Color("dfb77a"), "sound": "stone_break"},
	"shard_spitter": {"reach": 156.0, "travel": 174.0, "width": 6.0, "half_arc": 0.0, "shot_speed": 233.0,
		"windup": 0.86, "active": 0.23, "recover": 0.93, "cooldown": 0.86, "damage": 10.0,
		"color": Color("91d8e7"), "sound": "stone_tap"},
	"slate_warden": {"reach": 51.0, "travel": 59.0, "half_arc": 0.83,
		"windup": 0.75, "active": 0.19, "recover": 1.02, "cooldown": 0.66, "damage": 13.0,
		"color": Color("e7a078"), "sound": "stone_slam"},
	"bat": {"reach": 53.0, "travel": 72.0, "width": 11.0, "half_arc": 0.0,
		"windup": 0.56, "active": 0.27, "recover": 0.64, "cooldown": 0.55, "damage": 9.0,
		"color": Color("edba8b"), "sound": "bat_dive"},
	"machine": {"reach": 46.0, "travel": 53.0, "width": 0.0, "half_arc": 1.02,
		"windup": 0.82, "active": 0.16, "recover": 0.78, "cooldown": 0.60, "damage": 12.0,
		"color": Color("ffc489"), "sound": "stone_slam"},
	"quartz_borer": {"reach": 64.0, "travel": 80.0, "width": 0.0, "half_arc": 0.46, "braced": true,
		"windup": 0.92, "active": 0.22, "recover": 1.08, "cooldown": 0.64, "damage": 15.0,
		"color": Color("f5b971"), "sound": "guard_sweep"},
	"spore_moth": {"reach": 65.0, "travel": 75.0, "width": 0.0, "half_arc": 0.0, "radial": true, "inner": 28.0,
		"windup": 1.08, "active": 0.20, "recover": 0.92, "cooldown": 0.58, "damage": 12.0,
		"color": Color("cdeab0"), "sound": "guard_pulse"},
}
const GUARDIANS := {
	4: {"variant": "beams", "patterns": [
		{"id": "sweep", "reach": 67.0, "travel": 75.0, "width": 0.0, "half_arc": 1.35,
			"windup": 0.86, "active": 0.19, "recover": 0.90, "cooldown": 0.51, "damage": 13.0,
			"color": Color("f7b783"), "sound": "guard_sweep"},
	]},
	8: {"variant": "sentinel", "patterns": [
		{"id": "charge", "reach": 86.0, "travel": 105.0, "width": 16.0, "half_arc": 0.0,
			"windup": 0.86, "active": 0.38, "recover": 0.91, "cooldown": 0.57, "damage": 16.0,
			"color": Color("9edee2"), "sound": "guard_charge"},
		{"id": "pulse", "reach": 61.0, "travel": 62.0, "width": 0.0, "half_arc": 0.0, "radial": true,
			"windup": 0.94, "active": 0.18, "recover": 0.80, "cooldown": 0.52, "damage": 14.0,
			"color": Color("9edee2"), "sound": "guard_pulse"},
	]},
	12: {"variant": "root", "patterns": [
		{"id": "ring", "reach": 85.0, "travel": 101.0, "width": 0.0, "half_arc": 0.0, "radial": true, "inner": 34.0,
			"windup": 1.00, "active": 0.20, "recover": 0.88, "cooldown": 0.40, "damage": 17.0,
			"color": Color("edb5d8"), "sound": "guard_pulse"},
		{"id": "sweep", "reach": 76.0, "travel": 86.0, "width": 0.0, "half_arc": 1.38,
			"windup": 0.78, "active": 0.18, "recover": 0.80, "cooldown": 0.40, "damage": 16.0,
			"color": Color("f3b6d4"), "sound": "guard_sweep"},
		{"id": "charge", "reach": 92.0, "travel": 113.0, "width": 18.0, "half_arc": 0.0,
			"windup": 0.85, "active": 0.37, "recover": 0.96, "cooldown": 0.49, "damage": 18.0,
			"color": Color("edb5d8"), "sound": "guard_charge"},
	]},
}
const RING_STEPS := 32
const DEATH := 0.58
const PROBE_STEP := 4.0
const ARC_SEGMENTS := 20

static func variant(enemy: Dictionary, floor: int) -> String:
	return _guardian_pattern(enemy, floor).variant if enemy.kind == "guardian" else enemy.get("aurora_species", enemy.get("abyss_species", enemy.kind))

static func aurora_species(roster: Dictionary, floor: int) -> Dictionary:
	var species := {}
	if floor in [2, 3, 6, 10]:
		_assign_species(species, roster, floor, "slime", "seam_digger")
	if floor in [5, 6, 7, 10, 11]:
		_assign_species(species, roster, floor, "bat", "shard_spitter")
	if floor in [9, 10, 11]:
		_assign_species(species, roster, floor, "machine", "slate_warden")
	return species

static func guard_heading(enemy: Dictionary) -> Vector2:
	return enemy.get("aurora_attack", {}).get("heading", enemy.get("guard_direction", enemy.get("motion_facing", Vector2.DOWN)))

static func blocks_sword(enemy: Dictionary, attacker: Vector2) -> bool:
	if enemy.get("aurora_species") != "slate_warden" or enemy.get("aurora_attack", {}).get("phase", "") in ["recover", "hurt"]:
		return false
	var toward: Vector2 = Vector2(enemy.pos).direction_to(attacker)
	return guard_heading(enemy).dot(toward) >= cos(deg_to_rad(55.0))

## Derive at most one replacement of each base species from the complete roster.
## Saved floor IDs, stats and reward receipts still belong to the original entries.
static func abyss_species(roster: Dictionary, floor: int, biome: String) -> Dictionary:
	var species := {}
	if floor >= 3 and biome in ["fault", "rootvault"]:
		_assign_species(species, roster, floor, "machine", "quartz_borer")
	if floor >= 5 and biome in ["cistern", "rootvault"]:
		_assign_species(species, roster, floor, "bat", "spore_moth")
	return species

static func _assign_species(species: Dictionary, roster: Dictionary, floor: int, base: String, replacement: String) -> void:
	var candidates := PackedStringArray()
	for id: String in roster:
		if roster[id].kind == base:
			candidates.append(id)
	if not candidates.is_empty():
		candidates.sort()
		species[candidates[floor % candidates.size()]] = replacement

static func _guardian_pattern(enemy: Dictionary, floor: int) -> Dictionary:
	return GUARDIANS.get(int(enemy.get("guardian_profile_floor", floor)), GUARDIANS[4])

static func is_committed(enemy: Dictionary) -> bool:
	return enemy.get("aurora_attack", {}).get("phase", "") in ["windup", "attack"]

static func is_braced(enemy: Dictionary) -> bool:
	return is_committed(enemy) and enemy.aurora_attack.get("profile", {}).get("braced", false)

static func step(owner: Node, enemy: Dictionary, delta: float) -> bool:
	var action: Dictionary = enemy.get("aurora_attack", {})
	if action.is_empty():
		if enemy.hurt > 0.0:
			return true
		if enemy.get("aurora_species") == "slate_warden":
			var toward := Vector2(enemy.pos).direction_to(owner.hero)
			if not toward.is_zero_approx():
				var head := guard_heading(enemy)
				enemy.guard_direction = head.rotated(clampf(head.angle_to(toward), -1.9 * delta, 1.9 * delta))
				if absf(Vector2(enemy.guard_direction).angle_to(toward)) > 0.24:
					return false
		if enemy.cooldown > 0.0:
			return false
		return _begin(owner.world, enemy, owner.hero, _next_profile(enemy, owner.world.floor_index))
	var profile: Dictionary = action.get("profile", {})
	match action.phase:
		"windup":
			action.left = maxf(0.0, float(action.left) - delta)
			if action.left <= 0.0:
				action.phase = "attack"
				action.left = profile.active
				match str(profile.sound):
					"stone_break": owner.gameplay_cue("foe_dig", "stone_break")
					"stone_tap": owner.gameplay_cue("foe_spit", "stone_tap")
					_: owner.sfx(profile.sound)
				if profile.has("shot_speed"):
					owner.aurora_shards.append({"position": action.from, "end": action.end,
						"heading": action.heading, "speed": profile.shot_speed, "radius": profile.width,
						"damage": profile.damage, "shooter": enemy})
				elif not action.has("end") and _inside_sweep(owner.world, action, owner.hero):
					action.contact = true
					owner.hurt(profile.damage)
		"attack":
			_strike(owner, enemy, action, profile, delta)
		"recover", "hurt":
			action.left = maxf(0.0, float(action.left) - delta)
			if action.left <= 0.0:
				enemy.erase("aurora_attack")
				enemy.cooldown = profile.cooldown if action.phase == "recover" else 0.22
	return true

static func _next_profile(enemy: Dictionary, floor: int) -> Dictionary:
	if enemy.kind != "guardian":
		return PROFILES[variant(enemy, floor)]
	var patterns: Array = _guardian_pattern(enemy, floor).patterns
	return patterns[posmod(int(enemy.get("guardian_cycle", 0)), patterns.size())]

static func _begin(world: Node, enemy: Dictionary, hero: Vector2, profile: Dictionary) -> bool:
	var from: Vector2 = enemy.pos
	if from.distance_to(hero) > float(profile.reach) or not world.has_line_of_sight(from, hero):
		return false
	var heading := from.direction_to(hero)
	if heading.is_zero_approx():
		heading = enemy.get("motion_facing", Vector2.DOWN)
	if enemy.get("aurora_species") == "slate_warden":
		heading = guard_heading(enemy)
	var action := {"phase": "windup", "left": profile.windup, "from": from, "heading": heading,
		"profile": profile, "contact": false}
	if profile.get("radial", false):
		_set_round_area(world, enemy, action)
	elif float(profile.half_arc) > 0.0:
		action.area = _sweep_outline(world, enemy, from, heading, profile.travel, profile.half_arc)
	else:
		var end := _clipped_end(world, enemy, from, heading, profile.travel)
		if from.distance_to(end) < 8.0:
			return false
		action.end = end
		action.area = _lane_outline(from, end, profile.width)
	enemy.aurora_attack = action
	return true

static func _strike(owner: Node, enemy: Dictionary, action: Dictionary, profile: Dictionary, delta: float) -> void:
	var used := minf(delta, float(action.left))
	action.left = maxf(0.0, float(action.left) - used)
	if action.has("end") and not profile.has("shot_speed"):
		var from: Vector2 = enemy.pos
		var end: Vector2 = action.end
		var toward := from.move_toward(end, used * float(profile.travel) / float(profile.active))
		var actual: Vector2 = owner.world.move_dungeon_enemy(enemy, toward - from)
		enemy.pos = actual
		# Stop on new obstruction. A slide along a wall would leave the marked lane.
		if actual.distance_squared_to(toward) > 0.01:
			enemy.pos = from
			action.left = 0.0
		elif actual.distance_squared_to(end) < 0.01:
			action.left = 0.0
		var feet: Vector2 = enemy.pos
		var closest := from if from.is_equal_approx(feet) else Geometry2D.get_closest_point_to_segment(owner.hero, from, feet)
		if not action.contact and closest.distance_to(owner.hero) <= float(profile.width) \
				and owner.world.has_line_of_sight(closest, owner.hero):
			action.contact = true
			owner.hurt(profile.damage)
	if action.left <= 0.0:
		action.phase = "recover"
		action.left = profile.recover
		if enemy.kind == "guardian":
			enemy.guardian_cycle = int(enemy.get("guardian_cycle", 0)) + 1

## Resolve the swept flight against cover before testing the player's feet.
## The shard belongs to the room after release and can outlive its shooter.
static func advance_shard(owner: Node, shard: Dictionary, delta: float) -> bool:
	var start: Vector2 = shard.position
	var next: Vector2 = start.move_toward(shard.end, shard.speed * delta)
	var count := maxi(1, ceili(start.distance_to(next) / PROBE_STEP))
	for index in range(1, count + 1):
		var point := start.lerp(next, float(index) / count)
		if not owner.world.walkable(point) or not owner.world.enemy_can_engage(shard.shooter, point):
			return true
		var last: Vector2 = shard.position
		var closest := last if point.is_equal_approx(last) else Geometry2D.get_closest_point_to_segment(owner.hero, last, point)
		shard.position = point
		if closest.distance_to(owner.hero) <= float(shard.radius) and owner.world.has_line_of_sight(closest, owner.hero) \
				and owner.world.enemy_can_engage(shard.shooter, owner.hero):
			owner.hurt(shard.damage)
			return true
	return next.is_equal_approx(shard.end)

static func draw_shard(owner: CanvasItem, shard: Dictionary) -> void:
	var feet: Vector2 = Vector2(shard.position).round()
	var heading: Vector2 = shard.heading
	var normal := heading.orthogonal()
	var center := feet + Vector2(0, -6)
	owner.draw_line(feet - heading * 3.0, feet + heading * 2.0, Color("2a2b33aa"), 2.0)
	owner.draw_line(center - heading * 11.0, center, Color("65b7c4"), 2.0)
	owner.draw_colored_polygon(PackedVector2Array([center + heading * 5.0, center + normal * 3.0,
		center - heading * 5.0, center - normal * 3.0]), Color("46738c"))
	owner.draw_line(center - heading * 2.0 - normal, center + heading * 4.0, Color("c5f9f1"), 2.0)

static func recoil(enemy: Dictionary) -> void:
	var previous: Dictionary = enemy.get("aurora_attack", {})
	if is_braced(enemy) or (enemy.kind == "guardian" and previous.get("phase") in ["windup", "attack", "recover"]):
		return
	enemy.aurora_attack = {"phase": "hurt", "left": 0.16 if enemy.kind == "guardian" else 0.31,
		"heading": previous.get("heading", enemy.get("motion_facing", Vector2.DOWN)), "contact": false}

static func _clipped_end(world: Node, enemy: Dictionary, origin: Vector2, direction: Vector2, length: float) -> Vector2:
	var steps := ceili(length / PROBE_STEP)
	var end := origin
	for index in range(1, steps + 1):
		var point := origin + direction * (length * float(index) / steps)
		if not world.walkable(point) or not world.enemy_can_engage(enemy, point):
			break
		end = point
	return end

static func _sweep_outline(world: Node, enemy: Dictionary, at: Vector2, heading: Vector2,
		length: float, half_arc: float) -> PackedVector2Array:
	var points := PackedVector2Array([at])
	for index in range(ARC_SEGMENTS + 1):
		var angle := lerpf(-half_arc, half_arc, float(index) / ARC_SEGMENTS)
		var ray := heading.rotated(angle)
		var tip := _clipped_end(world, enemy, at, ray, length)
		points.append(at + ray * 0.75 if tip.is_equal_approx(at) else tip)
	return points

static func _lane_outline(from: Vector2, end: Vector2, width: float) -> PackedVector2Array:
	var heading := from.direction_to(end)
	var across := Vector2(-heading.y, heading.x) * width
	var points := PackedVector2Array()
	for index in range(13):
		points.append(end + across.rotated(-PI * index / 12.0))
	for index in range(13):
		points.append(from - across.rotated(-PI * index / 12.0))
	return points

static func _set_round_area(world: Node, enemy: Dictionary, action: Dictionary) -> void:
	var at: Vector2 = action.from
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	var profile: Dictionary = action.profile
	var safe_radius := float(profile.get("inner", 0.0))
	for index in range(RING_STEPS):
		var direction := Vector2.from_angle(TAU * index / RING_STEPS)
		var edge := _clipped_end(world, enemy, at, direction, profile.travel)
		if edge.is_equal_approx(at):
			edge = at + direction * 0.75
		outer.append(edge)
		if safe_radius > 0.0:
			inner.append(at + direction * minf(safe_radius, at.distance_to(edge)))
	action.area = outer
	if safe_radius > 0.0:
		action.hole = inner

static func _inside_sweep(world: Node, action: Dictionary, point: Vector2) -> bool:
	if action.has("hole") and Geometry2D.is_point_in_polygon(point, action.hole):
		return false
	return (point.distance_squared_to(action.from) < 1.0 or Geometry2D.is_point_in_polygon(point, action.area)) \
		and world.has_line_of_sight(action.from, point)

static func draw_warning(owner: CanvasItem, enemy: Dictionary) -> void:
	var action: Dictionary = enemy.get("aurora_attack", {})
	if action.is_empty() or action.phase not in ["windup", "attack"]:
		return
	var profile: Dictionary = action.profile
	var color: Color = profile.color
	var progress := 1.0 - float(action.left) / float(profile.windup) if action.phase == "windup" else 1.0
	if profile.get("trail", false):
		_draw_burrow(owner, action, progress)
		return
	if profile.has("shot_speed"):
		if action.phase == "windup":
			var ray: Vector2 = action.end - action.from
			var limit := maxi(1, ceili(ray.length() / 12.0))
			for index in range(limit):
				var near: Vector2 = action.from + ray * float(index) / limit
				var tip: Vector2 = near + ray / limit * (0.36 + 0.46 * progress)
				owner.draw_line(near, tip, Color(color, 0.42 + 0.46 * progress), 1.0)
		return
	var edge: PackedVector2Array = action.area.duplicate()
	var ink := Color(color, 0.09 + 0.24 * progress)
	if action.has("hole"):
		_draw_ring(owner, edge, action.hole, ink, color)
	else:
		owner.draw_colored_polygon(edge, ink)
	edge.append(edge[0])
	owner.draw_polyline(edge, Color(color, 0.78), 1.0)
	if action.has("end"):
		var heading: Vector2 = action.heading
		var from: Vector2 = action.from
		var end: Vector2 = action.end
		for fraction: float in [0.42, 0.65, 0.88]:
			var tip := from.lerp(end, fraction)
			var tail := tip - heading * 5.0
			var across := heading.orthogonal() * 4.0
			owner.draw_polyline(PackedVector2Array([tail - across, tip, tail + across]), color, 1.0)
	elif not profile.get("radial", false):
		var front: Vector2 = edge[1 + (ARC_SEGMENTS >> 1)]
		var origin: Vector2 = action.from
		owner.draw_line(origin.lerp(front, 0.62), front, color, 1.0)

static func _draw_burrow(owner: CanvasItem, action: Dictionary, progress: float) -> void:
	var start: Vector2 = action.from
	var end: Vector2 = action.end
	var normal := Vector2(action.heading).orthogonal()
	var segments := maxi(2, ceili(start.distance_to(end) / 6.0))
	var front := maxi(1, ceili(segments * (0.20 + 0.80 * progress)))
	var last := start
	for index in range(1, front + 1):
		var offset := 1.5 if index % 2 == 0 else -1.5
		var point := start.lerp(end, float(index) / segments)
		var crack := (point + normal * offset).round()
		owner.draw_line(last, crack, Color("392c2b"), 3.0)
		owner.draw_line(last - Vector2(0, 1), crack - Vector2(0, 1), Color("cb955c"), 1.0)
		if index % 2 == 0:
			owner.draw_rect(Rect2(crack + normal * offset * 2.5, Vector2(3, 2)), Color("dbac6f"))
		last = crack

static func _draw_ring(owner: CanvasItem, outer: PackedVector2Array, inner: PackedVector2Array, fill: Color, edge: Color) -> void:
	for index in range(outer.size()):
		var next := (index + 1) % outer.size()
		if not outer[index].is_equal_approx(inner[index]):
			owner.draw_primitive(PackedVector2Array([outer[index], inner[index], outer[next]]),
				PackedColorArray([fill]), PackedVector2Array())
		if not outer[next].is_equal_approx(inner[next]):
			owner.draw_primitive(PackedVector2Array([inner[index], inner[next], outer[next]]),
				PackedColorArray([fill]), PackedVector2Array())
	var outline := inner.duplicate()
	outline.append(outline[0])
	owner.draw_polyline(outline, Color(edge, 0.86), 1.0)
