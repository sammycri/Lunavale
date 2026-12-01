extends RefCounted
## Review-only generic collision approach. No target/resource/PNG/intent lookup.
## Preserve complete legal substeps and axis sliding; on rejection, advance only
## the proven legal prefix. Production World remains unchanged.
const STEP=4.0
const BISECTIONS=8
static func move(from: Vector2, displacement: Vector2, allowed: Callable) -> Vector2:
 if not from.is_finite() or not displacement.is_finite() or not allowed.is_valid():return from
 var result=from
 var steps=maxi(1,ceili(displacement.length()/STEP))
 var increment=displacement/float(steps)
 for index: int in range(steps):
  result=_axis(result,Vector2(increment.x,0),allowed)
  result=_axis(result,Vector2(0,increment.y),allowed)
 return result
static func _axis(from: Vector2, increment: Vector2, allowed: Callable) -> Vector2:
 var destination=from+increment
 if allowed.call(destination):return destination
 if increment==Vector2.ZERO or not allowed.call(from):return from
 var legal=0.0
 var blocked=1.0
 for iteration: int in range(BISECTIONS):
  var fraction=(legal+blocked)*0.5
  if allowed.call(from+increment*fraction):legal=fraction
  else:blocked=fraction
 return from+increment*legal
