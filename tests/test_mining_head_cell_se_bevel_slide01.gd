extends "res://tests/test_mining_head_cell_se_bevel01.gd"
## Probe the actual collision slide and the explicit pointer before expansion.

func _case8(row: Dictionary) -> bool:
	if not await super._case8(row):
		return false
	var ore: Dictionary=_resource(ore_id)
	var report: Dictionary={}
	if probe_condition=="center":
		var before_hp: int=game.get_resource_hp(ore_id,2)
		var before_energy: float=game.energy
		await driver.mouse_click_world(Grid.center(ore_origin))
		var selection: Dictionary=main.mining_head_cell_snapshot(main.active_work_intent)
		if not _check(main.tool_action_timer>0 and selection.requested==ore_origin and selection.reached!=ore_origin and not selection.accepted,
			"Explicit pointer to unreached SE cell keeps gesture and refuses redirect"):
			return false
		var outline: Dictionary=main.mining_target_cell_snapshot()
		if not _check(outline.cell==ore_origin and not outline.eligible,"Explicit request outlines the requested tile without admitting effect"):
			return false
		for tick: int in range(ceili(.475*rate)+1):
			driver.step()
		if not _check(game.get_resource_hp(ore_id,2)==before_hp and is_equal_approx(game.energy,before_energy) and main.contact_fx_snapshot().events.is_empty(),
			"Out of reach pointer costs no energy and damages nothing"):
			return false
		report={"pointer":selection,"outline":outline,"attempted":true}
	elif probe_condition=="first_collision":
		driver.dt=1.0/60.0
		driver.steer(Vector2(1,1).normalized())
		var trace: Array[Dictionary]=[]
		var reached_end:=false
		var gaps:=0
		for step: int in range(1,13):
			driver.step()
			var sample: Dictionary=_probe_small(ore)
			trace.append(sample)
			if not sample.preview_matches:
				reached_end=true
				break
			if float(sample.optical.get("nearest_gap",INF))>.0001:
				gaps+=1
		driver.release_all()
		driver.step()
		report={"trace":trace,"reachable_samples":trace.size()-int(reached_end),"gaps":gaps,"reached_end":reached_end}
		_check(reached_end and trace.size()>=3 and gaps==0,"Held movement past ore remains visibly closed at every admitted sampled point")
	else:
		return true
	var out:=FileAccess.open(output_root+"/guard_"+row.case+".json",FileAccess.WRITE)
	if not _check(out!=null,"Native pointer/slide guard preserved"):
		return false
	out.store_string(JSON.stringify(report,"	",true,true))
	out.close()
	return failures.is_empty()
