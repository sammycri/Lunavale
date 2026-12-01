class_name MiningStroke
extends RefCounted
## Value-only authoring contract. Linear working-tip segments, not autoaim.
## Tool rotation/grip are reconstructed from the SAME tip used by collision.
## No production profile is enabled until the complete gesture is reviewed.
const SCALE:=47.0/56.0
const REACH:=25.0
const VISIBILITY_STEP:=0.25 # fixed action-space sampling, independent of render dt
const Work=preload("res://scripts/work_intent.gd")

static func capture(profile: Dictionary, intent: Dictionary) -> Dictionary:
	if not Work.validate(intent) or intent.family!="pickaxe": return {}
	if profile.get("schema_version")!=1 or not profile.get("revision") is String or str(profile.revision).is_empty(): return {}
	if not profile.get("duration") is float or not is_finite(profile.duration) or profile.duration<=0: return {}
	var direction:=Work.DIRECTIONS.find(intent.heading)
	var view: Dictionary=profile.get("directions",{}).get(str(direction),{})
	if view.is_empty() or not view.get("keys") is Array or view.keys.size()<2: return {}
	var previous:=-1.0
	for key: Variant in view.keys:
		if not key is Dictionary or not _number(key.get("phase")) or not _number(key.get("rotation")): return {}
		if key.phase<=previous or key.phase<0 or key.phase>1 or not key.get("tip") is Vector2 or not key.tip.is_finite(): return {}
		var ground: Vector2=key.tip+Vector2(0,12)
		if ground.length()>REACH+0.0001 or ground.dot(intent.heading)<0: return {}
		previous=key.phase
	var tool: Dictionary=view.get("tool",{})
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not tool.get(anchor) is Vector2 or not tool[anchor].is_finite(): return {}
	if not tool.get("path") is String or not str(tool.path).begins_with("res://") or ".." in str(tool.path): return {}
	if not tool.get("canvas") is Vector2 or not tool.canvas.is_finite() or tool.canvas.x<=0 or tool.canvas.y<=0: return {}
	for anchor: String in ["grip_primary","grip_secondary","working_edge"]:
		if not Rect2(Vector2.ZERO,tool.canvas).grow(0.0001).has_point(tool[anchor]): return {}
	return {"revision":profile.revision,"duration":float(profile.duration),"origin":intent.origin,"heading":intent.heading,
		"keys":view.keys.duplicate(true),"tool":tool.duplicate(true)}

static func intervals(stroke: Dictionary, previous_elapsed: float, elapsed: float) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if stroke.is_empty() or not is_finite(previous_elapsed) or not is_finite(elapsed) or elapsed<=previous_elapsed: return result
	var duration: float=stroke.duration
	for index: int in range(stroke.keys.size()-1):
		var a: Dictionary=stroke.keys[index]
		var b: Dictionary=stroke.keys[index+1]
		var begin:=maxf(previous_elapsed,float(a.phase)*duration)
		var finish:=minf(elapsed,float(b.phase)*duration)
		if finish<begin: continue
		if finish==begin and not (index==0 and previous_elapsed<begin and elapsed>=begin): continue
		result.append({"index":index,"from_time":begin,"to_time":finish,"head_from":sample(stroke,begin).tip,"head_to":sample(stroke,finish).tip,
			"full_from_time":float(a.phase)*duration,"full_to_time":float(b.phase)*duration,"full_head_from":Vector2(stroke.origin)+Vector2(a.tip),"full_head_to":Vector2(stroke.origin)+Vector2(b.tip)})
	return result

static func visibility_probes(stroke: Dictionary, previous_elapsed: float, elapsed: float) -> Array[Dictionary]:
	# Geometry remains continuous. Visibility is sampled at an explicit quarter-
	# pixel precision anchored to authored nodes, rather than to render updates.
	# A newly introduced resource cannot replay any earlier sample or tip entry.
	var result: Array[Dictionary]=[]
	if stroke.is_empty() or elapsed<=previous_elapsed: return result
	for index: int in range(stroke.keys.size()-1):
		var a: Dictionary=stroke.keys[index]
		var b: Dictionary=stroke.keys[index+1]
		var count:=maxi(1,ceili(Vector2(a.tip).distance_to(b.tip)/VISIBILITY_STEP))
		for step: int in range(count+1):
			if index>0 and step==0: continue
			var fraction:=float(step)/count
			var time:=lerpf(float(a.phase),float(b.phase),fraction)*float(stroke.duration)
			if time<=previous_elapsed+0.00000001 or time>elapsed+0.00000001: continue
			result.append({"index":index,"time":time,"head":Vector2(stroke.origin)+Vector2(a.tip).lerp(b.tip,fraction)})
	return result

static func sample(stroke: Dictionary, elapsed: float) -> Dictionary:
	if stroke.is_empty() or not is_finite(elapsed): return {}
	var keys: Array=stroke.keys
	var phase:=clampf(elapsed/float(stroke.duration),0,1)
	var left: Dictionary=keys[0]
	var right: Dictionary=keys[-1]
	for index: int in range(keys.size()-1):
		if phase<=float(keys[index+1].phase):
			left=keys[index];right=keys[index+1];break
	var fraction:=clampf((phase-float(left.phase))/(float(right.phase)-float(left.phase)),0,1)
	var tip: Vector2=stroke.origin+Vector2(left.tip).lerp(right.tip,fraction)
	var rotation:=lerp_angle(float(left.rotation),float(right.rotation),fraction)
	var tool: Dictionary=stroke.tool
	var primary:=tip-(Vector2(tool.working_edge)-Vector2(tool.grip_primary)).rotated(rotation)*SCALE
	var secondary:=primary+(Vector2(tool.grip_secondary)-Vector2(tool.grip_primary)).rotated(rotation)*SCALE
	return {"tip":tip,"origin":primary,"secondary":secondary,"rotation":rotation,"scale":SCALE,
		"active":phase>=float(keys[0].phase) and phase<=float(keys[-1].phase)}

static func end_time(stroke: Dictionary) -> float:
	return float(stroke.keys[-1].phase)*float(stroke.duration)

static func visual_time(stroke: Dictionary, elapsed: float, contact_elapsed: float = -1.0) -> float:
	# Generic impact response: stop on the already reached pose, then extract by
	# reversing only the traversed portion. No live target position is accepted.
	var begin:=float(stroke.keys[0].phase)*float(stroke.duration)
	var end:=end_time(stroke)
	var impact:=clampf(contact_elapsed,begin,end) if contact_elapsed>=0 else end
	if elapsed<=end: return minf(elapsed,impact)
	return lerpf(impact,begin,clampf((elapsed-end)/(float(stroke.duration)-end),0,1))

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value))
