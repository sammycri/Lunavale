extends RefCounted
## Committed lunge shared by the animated slimes of the Aurora Mine.
const WINDUP := 0.58
const FLIGHT := 0.20
const RECOVERY := 0.62
const RANGE := 46.0
const REACH := 13.0
const DAMAGE := 8.0
const DEATH := 0.44
const PATH := "res://assets/art/e2_route/aurora_slime.png"
const TEXTURE := preload("res://assets/art/e2_route/aurora_slime.png")
const SIZE := 48
const KEYS := {"idle":0,"windup":1,"attack":2,"recover":3,"hurt":4,"dead":5}

static func step(owner: Node, enemy: Dictionary, delta: float) -> bool:
	match str(enemy.get("attack_phase","")):
		"windup":
			enemy.attack_left = maxf(0.0,float(enemy.attack_left) - delta)
			if enemy.attack_left <= 0.0:
				enemy.attack_phase = "attack"
				enemy.attack_left = FLIGHT
			return true
		"attack":
			_attack(owner,enemy,delta)
			return true
		"recover":
			enemy.attack_left = maxf(0.0,float(enemy.attack_left) - delta)
			if enemy.attack_left <= 0.0:
				enemy.attack_phase = ""
				enemy.cooldown = 0.65
			return true
	if float(enemy.hurt) > 0.0:
		return true
	var feet: Vector2 = enemy.pos
	var offset: Vector2 = owner.hero - feet
	if float(enemy.cooldown) > 0.0 or offset.length() > RANGE or not owner.world.has_line_of_sight(feet,owner.hero):
		return false
	enemy.attack_facing = offset.normalized() if offset != Vector2.ZERO else Vector2.DOWN
	enemy.attack_target = _strike_end(owner.world,feet,enemy.attack_facing)
	if feet.distance_to(enemy.attack_target) < REACH:
		return false
	enemy.attack_hit = false
	enemy.attack_phase = "windup"
	enemy.attack_left = WINDUP
	return true

static func _strike_end(world: Node2D, start: Vector2, direction: Vector2) -> Vector2:
	var steps := ceili(RANGE / 4.0)
	var reachable := start
	for step: int in range(1,steps + 1):
		var next := start + direction * (RANGE * float(step) / steps)
		if Vector2(world.move_actor(reachable,next - reachable)).distance_squared_to(next) > 0.01:
			break
		reachable = next
	return reachable

static func _attack(owner: Node, enemy: Dictionary, delta: float) -> void:
	var previous: Vector2 = enemy.pos
	var used := minf(delta,float(enemy.attack_left))
	var target: Vector2 = enemy.attack_target
	var next := previous.move_toward(target,used * RANGE / FLIGHT)
	enemy.pos = owner.world.move_actor(previous,next - previous)
	enemy.attack_left = maxf(0.0,float(enemy.attack_left) - used)
	var landing: bool = Vector2(enemy.pos).distance_squared_to(target) < 0.25 or enemy.attack_left <= 0.00001
	if landing:
		enemy.attack_phase = "recover"
		enemy.attack_left = RECOVERY
	var player: Vector2 = owner.hero
	var nearest := previous if previous.is_equal_approx(enemy.pos) else Geometry2D.get_closest_point_to_segment(player,previous,enemy.pos)
	if not enemy.attack_hit and player.distance_to(nearest) <= REACH and owner.world.has_line_of_sight(nearest,player):
		enemy.attack_hit = true
		owner.hurt(DAMAGE)

static func recoil(enemy: Dictionary) -> void:
	# Interrupt a visible attack with a successful sword hit.
	enemy.attack_phase = "recover"
	enemy.attack_left = RECOVERY * 0.65

static func pose(enemy: Dictionary) -> String:
	if float(enemy.hurt) > 0.0:
		return "hurt"
	var attack_phase: String = enemy.get("attack_phase","")
	if not attack_phase.is_empty():
		return attack_phase
	return "move" if enemy.get("moving",false) else "idle"

static func draw_warning(owner: CanvasItem, enemy: Dictionary) -> void:
	if enemy.get("attack_phase") != "windup":
		return
	var from: Vector2 = enemy.pos
	var target: Vector2 = enemy.attack_target
	var delta := target - from
	var direction := delta.normalized()
	var across := Vector2(-direction.y,direction.x) * REACH
	var shape := PackedVector2Array()
	for index: int in range(9):
		shape.append((target + across.rotated(-PI * index / 8.0)).round())
	for index: int in range(9):
		shape.append((from - across.rotated(-PI * index / 8.0)).round())
	var phase := 1.0 - float(enemy.attack_left) / WINDUP
	var ink := Color("e2a582")
	ink.a = 0.15 + 0.27 * phase
	owner.draw_colored_polygon(shape,ink)
	shape.append(shape[0])
	owner.draw_polyline(shape,Color("d4a87e"),1.0)
	var arrow := from.direction_to(target) * 5.0
	owner.draw_line(target - arrow + across * 0.36,target,Color("f0c398"),1.0)
	owner.draw_line(target - arrow - across * 0.36,target,Color("f0c398"),1.0)

static func sample(enemy: Dictionary) -> Dictionary:
	var phase := pose(enemy)
	var frame: int = KEYS.get(phase,0)
	var offset_y := 0.0
	var squash := Vector2.ONE
	if phase == "move":
		var gait := fposmod(float(enemy.get("anim_time",0.0)) * 3.4,1.0)
		frame = 1 if gait < 0.20 or gait > 0.88 else 0
		offset_y = roundf(sin(gait * PI) * 4.0)
	elif phase == "attack":
		var t := 1.0 - float(enemy.attack_left) / FLIGHT
		var lift := sin(t * PI)
		offset_y = roundf(lift * 8.0)
		squash = Vector2(1.0 + 0.12 * lift,1.0 - 0.08 * lift)
	elif phase == "windup":
		var charge := smoothstep(0.0,1.0,1.0-float(enemy.attack_left)/WINDUP)
		squash = Vector2(1.0 + charge * 0.12,1.0 - charge * 0.10)
	elif phase == "recover":
		var settle := smoothstep(0.0,1.0,float(enemy.attack_left)/RECOVERY)
		squash = Vector2(1.0 + settle * 0.15,1.0 - settle * 0.13)
	var facing: Vector2 = enemy.get("attack_facing",Vector2.RIGHT)
	return _quads(frame,enemy.pos - Vector2(0,offset_y),phase,facing.x < -0.15,squash)

static func _quads(frame: int, position: Vector2, phase: String, flipped: bool = false, scale: Vector2 = Vector2.ONE) -> Dictionary:
	return {"frame":frame,"path":PATH,"phase":phase,"flipped":flipped,
		"source":Rect2(frame * SIZE,0,SIZE,SIZE),
		"destination":Rect2((position - Vector2(SIZE * 0.5,45)*scale).round(),(Vector2(SIZE,SIZE)*scale).round())}

static func draw(owner: CanvasItem, frame: Dictionary, tint: Color = Color.WHITE) -> void:
	var rect: Rect2 = frame.destination
	if frame.flipped:
		owner.draw_set_transform(Vector2(rect.get_center().x,0),0.0,Vector2(-1,1))
		rect.position.x = -rect.size.x * 0.5
	owner.draw_texture_rect_region(TEXTURE,rect,frame.source,tint)
	if frame.flipped:
		owner.draw_set_transform(Vector2.ZERO)

static func draw_death(owner: CanvasItem, position: Vector2, age: float) -> void:
	var t := clampf(age / DEATH,0.0,1.0)
	var frame := _quads(KEYS.dead,position,"dead")
	draw(owner,frame,Color(1,1,1,1.0 - smoothstep(0.55,1.0,t)))
