extends SceneTree
const Motion=preload("res://scripts/review/partial_step_motion01.gd")
var checks=0
var failures=[]
var max_gap=0.0
func _initialize():run.call_deferred()
func check(value: bool,message: String):
 checks+=1
 if not value and failures.size()<40:failures.append(message)
func legacy(from: Vector2,displacement: Vector2,allowed: Callable)->Vector2:
 var result=from
 var steps=maxi(1,ceili(displacement.length()/4.0))
 var increment=displacement/float(steps)
 for index: int in range(steps):
  if allowed.call(result+Vector2(increment.x,0)):result.x+=increment.x
  if allowed.call(result+Vector2(0,increment.y)):result.y+=increment.y
 return result
func run():
 var open=func(_p: Vector2):return true
 var room=func(p: Vector2):return p.x>9 and p.x<119 and p.y>5 and p.y<123
 for origin: Vector2 in [Vector2(64,64),Vector2(64.375,64.4375),Vector2(64.03125,64.96875)]:
  for hz: int in [30,60,144]:
   for speed: float in [112,176,420]:
    for angle: int in range(32):
     var direction=Vector2.from_angle(TAU*float(angle)/32.0)
     var displacement=direction*speed/float(hz)
     check(Motion.move(origin,displacement,open)==legacy(origin,displacement,open),"Open path literal old float result")
     var at=origin
     for tick: int in range(600):
      var after=Motion.move(at,displacement,room)
      check(room.call(after),"Room collision never enters blocked footprint")
      check(after.distance_to(at)<=displacement.length()+0.0001,"Partial collision approach cannot exceed input distance")
      at=after
     if absf(direction.x)>0.001:
      var gap=119-at.x if direction.x>0 else at.x-9
      max_gap=maxf(max_gap,gap)
      check(gap<=4.0/256.0+0.0001,"Horizontal legal prefix reaches subpixel boundary")
     if absf(direction.y)>0.001:
      var gap=123-at.y if direction.y>0 else at.y-5
      max_gap=maxf(max_gap,gap)
      check(gap<=4.0/256.0+0.0001,"Vertical legal prefix reaches subpixel boundary")
 var result={"schema":"generic_partial_step_motion_probe01","checks":checks,"failure_examples":failures,"max_room_gap":max_gap,"step":4,"bisections":8,"production_changed":false,"scope":"Synthetic room and unobstructed controls only,3origins3rates3speeds32angles. Generic callback no ore/alpha/hit; actualWorld/Main,resourcecorners and otherworldboundaries still pending."}
 DirAccess.make_dir_recursive_absolute("res://test-results/e1_partial_step_motion_20261030/pure01")
 var file=FileAccess.open("res://test-results/e1_partial_step_motion_20261030/pure01/report01.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(result,"\t"));file.close();print(JSON.stringify(result));quit(0 if failures.is_empty() else 1)
