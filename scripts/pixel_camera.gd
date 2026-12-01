class_name ValePixelCamera
extends RefCounted
## Follow in continuous world space; quantize only the final viewport origin.
## Camera2D built-in smoothing must be disabled to preserve that origin.
const VisualSpace := preload("res://scripts/visual_space.gd")
const FOLLOW_SPEED := 8.0
const BODY_HALF_WIDTH := 14.0
const SAFE_MARGIN := 4.0
const WIDE_EDGE_APPROACH := 64.0
var scroll := Vector2.ZERO
var initialized := false

static func play_rect(safe: Rect2, fishing: bool = false) -> Rect2:
	# Reserve actual HUD/touch columns and a clear band below the quest text.
	var side := minf(220,safe.size.x*0.24)
	var top := minf(148 if fishing else 180,safe.size.y*(0.29 if fishing else 0.34))
	var bottom := minf(92 if fishing else 135,safe.size.y*(0.18 if fishing else 0.25))
	return Rect2(safe.position+Vector2(side,top),safe.size-Vector2(side*2,top+bottom))

func update(feet: Vector2, delta: float, viewport_size: Vector2, safe: Rect2, world_size: Vector2,
		reset: bool = false, world_focus: Rect2 = Rect2(), fixed_small_map: bool = false) -> Dictionary:
	if not feet.is_finite() or not world_size.is_finite() or world_size.x <= 0.0 or world_size.y <= 0.0 \
			or not viewport_size.is_finite() or viewport_size.x < 400.0 or viewport_size.y < 320.0 \
			or not safe.position.is_finite() or not safe.size.is_finite() or not safe.has_area():
		return {"valid":false}
	var focused := world_focus.has_area() and world_focus.position.is_finite() and world_focus.end.is_finite()
	var play := play_rect(safe,focused)
	var body := Rect2(feet - Vector2(BODY_HALF_WIDTH, VisualSpace.HERO_HEIGHT),
		Vector2(BODY_HALF_WIDTH * 2.0, VisualSpace.HERO_HEIGHT + 3.0))
	var focus := world_focus if focused else body
	var guard := play if focused else safe.grow(-SAFE_MARGIN)
	if focus.size.x > guard.size.x or focus.size.y > guard.size.y:
		return {"valid":false,"reason_code":"focus_exceeds_play_area"}
	var desired := (focus.get_center() if focused else feet - Vector2(0.0, 20.0)) - play.get_center()
	var minimum_focus := focus.end - guard.end
	var maximum_focus := focus.position - guard.position
	# The HUD leaves room around the hero when following inside the map. Near
	# its edge only the body and display cutouts require additional terrain.
	var remaining := world_size - viewport_size
	var lower := minimum_focus
	var upper := maximum_focus
	for axis in 2:
		var map_start := minf(0.0, remaining[axis])
		var map_end := maxf(0.0, remaining[axis])
		if remaining[axis] < 0.0:
			if fixed_small_map:
				map_start = remaining[axis] * 0.5
				map_end = map_start
				desired[axis] = map_start
			elif not focused:
				# A wide view shows both bounds. Keep the approached passage at
				# the side of the window rather than pinning the player to its center.
				var approach := minf(WIDE_EDGE_APPROACH, world_size[axis] * 0.25)
				var ratio := clampf(inverse_lerp(approach, world_size[axis] - approach, feet[axis]), 0.0, 1.0)
				desired[axis] = remaining[axis] * ratio
		if minimum_focus[axis] > map_end:
			lower[axis] = minimum_focus[axis]
			upper[axis] = minimum_focus[axis]
		elif maximum_focus[axis] < map_start:
			lower[axis] = maximum_focus[axis]
			upper[axis] = maximum_focus[axis]
		else:
			lower[axis] = maxf(map_start, minimum_focus[axis])
			upper[axis] = minf(map_end, maximum_focus[axis])
		desired[axis] = clampf(desired[axis], lower[axis], upper[axis])
	if reset or not initialized:
		scroll=desired
		initialized=true
	else:
		scroll=scroll.lerp(desired,1.0-exp(-FOLLOW_SPEED*maxf(delta,0)))
	# Enforce visibility immediately, including resize, notch changes and dash.
	scroll = scroll.clamp(lower, upper)
	var raster_scroll := scroll.round()
	return {"valid":true,"position":raster_scroll+viewport_size*0.5,"scroll":raster_scroll,
		"continuous_scroll":scroll,"play_rect":play,"screen_feet":feet-raster_scroll,
		"focus_screen":Rect2(focus.position-raster_scroll,focus.size),
		"body_screen":Rect2(body.position-raster_scroll,body.size)}
