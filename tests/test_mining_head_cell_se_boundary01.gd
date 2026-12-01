extends "res://tests/test_mining_head_cell_se01.gd"
## Sample the first reachable tile entry after the conserved far stance.
## A visible gap is a finding that can hold the contract even with native damage.

func _case8(row: Dictionary) -> bool:
	if not await super._case8(row):
		return false
	if probe_condition!="center":
		return true
	var before: Vector2=main.hero
	var trail: Array[Dictionary]=[]
	driver.dt=1.0/60.0
	driver.steer(Vector2(1,1).normalized())
	for step: int in range(1,9):
		driver.step()
		var selected: Dictionary=main.mining_head_cell_snapshot()
		trail.append({"step":step,"feet":main.hero,"selection":selected})
		if selected.get("reached")==Vector2i(29,11):
			break
	driver.release_all()
	driver.step()
	if not _check(main.hero!=before and trail[-1].selection.get("reached")==Vector2i(29,11),"Native steps enter the first accepted cell"):
		return false
	var stance: Vector2=main.hero
	driver.dt=1.0/rate
	var old_observations: int=observations.size()
	var previous_counts: Dictionary=capture_stage_counts8.duplicate(true)
	var old_case_capture: bool=case_capture
	case_capture=false
	var trial: Dictionary={"case":"first_semantic_boundary_"+str(rate)}
	if not await _gesture8(trial,true,Vector2i(29,11)):
		return false
	case_capture=old_case_capture
	var finding: Dictionary=visual_results8.pop_back()
	var strike: Dictionary=strike_rows.pop_back()
	observations.resize(old_observations)
	capture_stage_counts8=previous_counts
	var report: Dictionary={
		"source_sha256":FileAccess.get_sha256(get_script().resource_path),
		"rate":rate,"before":before,"feet":stance,"trail":trail,
		"visual_status":finding.visual_status,"visible_gap":finding.visible_gap,
		"debit":strike.charged,"ore_HP_after":strike.HP_after,
		"scope":"Diagnostic of first native movement step into the copper cell. Focused actual viewport still pending."
	}
	var out:=FileAccess.open(output_root+"/boundary_%d.json"%rate,FileAccess.WRITE)
	if not _check(out!=null,"Write boundary result"):
		return false
	out.store_string(JSON.stringify(report,"	",true,true))
	out.close()
	print("HEAD CELL SE BOUNDARY | "+JSON.stringify(report))
	return true
