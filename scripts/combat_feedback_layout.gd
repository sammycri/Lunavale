extends RefCounted
## Presentation-only placement and finite opaque-source bounds cache.
const MARGIN := 2.0
const GAP := 4.0
const CENTERED_TRAVEL := 16.0

var source_bounds: Dictionary = {}
var transform := Transform2D.IDENTITY
var safe := Rect2()
var hero_feet := Vector2.ZERO
var blockers: Array[Rect2] = []
var bars: Dictionary = {}
var numbers: Array[Dictionary] = []
var legacy_texts := 0
var texture_reads := 0
var base_blocker_count := 0

static func fits(rect: Rect2, region: Rect2, avoid: Array[Rect2]) -> bool:
	if not region.encloses(rect):
		return false
	for item: Rect2 in avoid:
		if rect.intersects(item):
			return false
	return true

static func place(preferred: Rect2, region: Rect2, avoid: Array[Rect2]) -> Rect2:
	if not preferred.has_area() or not region.has_area() or preferred.size.x>region.size.x or preferred.size.y>region.size.y:
		return Rect2()
	if fits(preferred,region,avoid):
		return preferred
	var min_pos: Vector2 = region.position
	var max_pos: Vector2 = region.end-preferred.size
	var target: Vector2 = preferred.position.clamp(min_pos,max_pos)
	var candidate := Rect2(target,preferred.size)
	if fits(candidate,region,avoid):
		return candidate
	# The nearest free rectangle starts at the clamped preference, a safe
	# boundary, or an obstacle edge. No unbounded search or frame history.
	var xs: Array[float] = [target.x,min_pos.x,max_pos.x]
	var ys: Array[float] = [target.y,min_pos.y,max_pos.y]
	for item: Rect2 in avoid:
		if not item.intersects(region):
			continue
		for x: float in [item.position.x-preferred.size.x,item.end.x]:
			if x>=min_pos.x and x<=max_pos.x and not xs.has(x):
				xs.append(x)
		for y: float in [item.position.y-preferred.size.y,item.end.y]:
			if y>=min_pos.y and y<=max_pos.y and not ys.has(y):
				ys.append(y)
	var best := Rect2()
	var best_shift := INF
	for x: float in xs:
		for y: float in ys:
			var at := Vector2(x,y)
			var displacement: float = at.distance_squared_to(preferred.position)
			if displacement>=best_shift:
				continue
			candidate=Rect2(at,preferred.size)
			if fits(candidate,region,avoid):
				best=candidate
				best_shift=displacement
	return best

func begin(screen_transform: Transform2D, screen_safe: Rect2, hero_world: Vector2) -> void:
	transform=screen_transform
	hero_feet=transform*hero_world
	safe=screen_safe.grow(-MARGIN)
	blockers.clear()
	bars.clear()
	numbers.clear()
	legacy_texts=0
	base_blocker_count=0

func block(screen_rect: Rect2) -> void:
	if screen_rect.has_area():
		blockers.append(screen_rect.grow(MARGIN))

func seal_blockers() -> void:
	base_blocker_count=blockers.size()

func screen(world: Rect2) -> Rect2:
	return transform*world

func local(screen_rect: Rect2) -> Rect2:
	return transform.affine_inverse()*screen_rect

func opaque_rect(path: String, source: Rect2, resolver: Callable) -> Rect2:
	var key := path + "|" + str(source)
	if not source_bounds.has(key):
		texture_reads+=1
		var texture: Texture2D = resolver.call(path) as Texture2D
		var image: Image = texture.get_image() if texture!=null else null
		var used := Rect2()
		if image!=null and Rect2(Vector2.ZERO,Vector2(image.get_size())).encloses(source):
			used=Rect2(image.get_region(Rect2i(source)).get_used_rect())
		source_bounds[key]=used
	return source_bounds[key]

func image_bounds(path: String, source: Rect2, destination: Rect2, resolver: Callable) -> Rect2:
	var opaque := opaque_rect(path,source,resolver)
	if not opaque.has_area():
		return Rect2()
	var factor: Vector2 = destination.size/source.size
	return Rect2(destination.position+opaque.position*factor,opaque.size*factor)

func hero_bounds(commands: Array, resolver: Callable) -> Array[Rect2]:
	var result: Array[Rect2] = []
	var body := Rect2()
	for command: Dictionary in commands:
		var bounds := image_bounds(command.path,command.source,command.destination,resolver)
		if not bounds.has_area():
			continue
		if command.kind=="body":
			body=bounds if not body.has_area() else body.merge(bounds)
		else:
			var rig := Transform2D(float(command.rotation),Vector2.ONE*float(command.factor),0.0,command.origin)
			result.append(rig*bounds)
	if body.has_area():
		result.push_front(body)
	return result

func _place_near_anchor(anchor: Rect2, avoid: Array[Rect2]) -> Rect2:
	if fits(anchor,safe,avoid):
		return anchor
	# Preserve the enemy's horizontal registration when the next free spot
	# is close in the same column. The full safe region remains a fallback.
	var column := Rect2(anchor.position-Vector2(0,CENTERED_TRAVEL),anchor.size+Vector2(0,CENTERED_TRAVEL*2.0))
	var vertical := place(anchor,safe.intersection(column),avoid)
	return vertical if vertical.has_area() else place(anchor,safe,avoid)

func place_bar(identity: String, preferred: Rect2, enemy: Rect2, feet_world: Vector2) -> Rect2:
	var avoid: Array[Rect2] = blockers.duplicate()
	var target := screen(enemy)
	var feet: Vector2 = transform*feet_world
	var wanted := screen(preferred)
	var anchor := wanted
	# Feet and the ordinary bar envelope remain stable through a swing.
	# Close foreground enemies get an under-foot bar from the first frame.
	var near_column: bool = absf(feet.x-hero_feet.x)<=wanted.size.x*.5+target.size.x*.5+12.0
	var below: bool = feet.y>hero_feet.y+MARGIN and near_column and wanted.position.y<hero_feet.y+12.0
	if below:
		anchor.position.y=maxf(feet.y,target.end.y)+GAP if target.has_area() else feet.y+GAP
	if target.has_area():
		avoid.append(target.grow(MARGIN))
	var choice := _place_near_anchor(anchor,avoid) if not target.has_area() or target.intersects(safe) else Rect2()
	bars[identity]={"preferred":wanted,"anchor":anchor,"placed":choice,"enemy":target,"feet":feet,"below":below}
	if choice.has_area():
		block(choice)
	return local(choice) if choice.has_area() else Rect2()

func place_number(identity: String, preferred: Rect2, world_rise: Vector2) -> Rect2:
	var avoid: Array[Rect2] = blockers.duplicate()
	var bar: Dictionary = bars.get(identity,{})
	var target: Rect2 = bar.get("enemy",Rect2())
	if target.has_area():
		avoid.append(target.grow(MARGIN))
	var wanted := screen(preferred)
	var anchor := wanted
	var placed_bar: Rect2 = bar.get("placed",Rect2())
	var rise: Vector2 = transform.basis_xform(world_rise)
	if placed_bar.has_area():
		if bool(bar.below) and target.has_area():
			var side_x: float = target.position.x-wanted.size.x-GAP if bar.feet.x<hero_feet.x-MARGIN else target.end.x+GAP
			anchor.position=Vector2(side_x,target.end.y-wanted.size.y*.6)+rise
		else:
			anchor.position=Vector2(placed_bar.get_center().x-wanted.size.x*.5,placed_bar.position.y-wanted.size.y-GAP)+rise
	var choice := _place_near_anchor(anchor,avoid)
	numbers.append({"enemy":identity,"preferred":wanted,"anchor":anchor,"placed":choice})
	if choice.has_area():
		block(choice)
	return local(choice) if choice.has_area() else Rect2()

func snapshot() -> Dictionary:
	return {
		"safe":safe,"bars":bars.duplicate(true),"numbers":numbers.duplicate(true),
		"blockers":blockers.duplicate(),"base_blocker_count":base_blocker_count,"source_bounds_cache":source_bounds.size(),
		"texture_reads":texture_reads,"unchanged_legacy_texts":legacy_texts,
	}

