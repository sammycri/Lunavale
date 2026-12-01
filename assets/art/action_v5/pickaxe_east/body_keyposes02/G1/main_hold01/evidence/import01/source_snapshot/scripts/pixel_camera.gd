class_name ValePixelCamera
extends RefCounted
## Follow in continuous world space; quantize only the final viewport origin.
## Camera2D built-in smoothing must be disabled to preserve that origin.
const FOLLOW_SPEED := 8.0
const ACTION_EXTENT := Vector4(60,85,60,45)
var scroll := Vector2.ZERO
var initialized := false

static func play_rect(safe: Rect2, fishing: bool = false) -> Rect2:
	# Reserve actual HUD/touch columns and a clear band below the quest text.
	var side := minf(220,safe.size.x*0.24)
	var top := minf(148 if fishing else 180,safe.size.y*(0.29 if fishing else 0.34))
	var bottom := minf(92 if fishing else 135,safe.size.y*(0.18 if fishing else 0.25))
	return Rect2(safe.position+Vector2(side,top),safe.size-Vector2(side*2,top+bottom))

static func feet_rect(safe: Rect2) -> Rect2:
	var area := play_rect(safe)
	return area.grow_individual(-ACTION_EXTENT.x,-ACTION_EXTENT.y,-ACTION_EXTENT.z,-ACTION_EXTENT.w)

func update(feet: Vector2, delta: float, viewport_size: Vector2, safe: Rect2, world_size: Vector2, reset: bool = false, world_focus: Rect2 = Rect2()) -> Dictionary:
	if not feet.is_finite() or not world_size.is_finite() or not viewport_size.is_finite() or viewport_size.x<=0 or viewport_size.y<=0 or safe.size.x<400 or safe.size.y<320:
		return {"valid":false}
	var focused := world_focus.has_area() and world_focus.position.is_finite() and world_focus.end.is_finite()
	var play := play_rect(safe,focused)
	var foot_area := feet_rect(safe)
	if foot_area.size.x<=0 or foot_area.size.y<=0: return {"valid":false}
	var focus := world_focus if focused else Rect2(feet-Vector2(ACTION_EXTENT.x,ACTION_EXTENT.y),Vector2(ACTION_EXTENT.x+ACTION_EXTENT.z,ACTION_EXTENT.y+ACTION_EXTENT.w))
	if focus.size.x>play.size.x or focus.size.y>play.size.y: return {"valid":false,"reason_code":"focus_exceeds_play_area"}
	var desired := focus.get_center()-play.get_center()
	# A small visual border outside map geometry keeps edge actions out of the
	# HUD. It changes framing only, never world position, collisions or portals.
	var lower := Vector2(20,28)-foot_area.position
	var upper := world_size-Vector2(20,20)-foot_area.end
	for axis in 2:
		if lower[axis]>upper[axis]:
			var middle := (lower[axis]+upper[axis])*0.5
			lower[axis]=middle
			upper[axis]=middle
		desired[axis]=clampf(desired[axis],lower[axis],upper[axis])
	if reset or not initialized:
		scroll=desired
		initialized=true
	else:
		scroll=scroll.lerp(desired,1.0-exp(-FOLLOW_SPEED*maxf(delta,0)))
	# Enforce visibility immediately, including resize, notch changes and dash.
	var minimum_scroll := focus.end-play.end
	var maximum_scroll := focus.position-play.position
	for axis in 2:
		scroll[axis]=clampf(scroll[axis],lower[axis],upper[axis])
		scroll[axis]=clampf(scroll[axis],minimum_scroll[axis],maximum_scroll[axis])
	var raster_scroll := scroll.round()
	return {"valid":true,"position":raster_scroll+viewport_size*0.5,"scroll":raster_scroll,"continuous_scroll":scroll,"play_rect":play,"feet_rect":foot_area,"screen_feet":feet-raster_scroll,"focus_screen":Rect2(focus.position-raster_scroll,focus.size)}
