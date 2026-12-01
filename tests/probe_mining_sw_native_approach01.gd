extends "res://tests/test_mining_head_cell_sw01.gd"
## Traverse the real approach independently of the proposed cell decision.

func _case8(row: Dictionary) -> bool:
	if probe_condition!="center":
		return true
	if not await super._case8(row):
		return false
	var ore: Dictionary=_resource(ore_id)
	var steps: Array[Dictionary]=[_probe_small(ore)]
	driver.dt=1.0/60.0
	driver.steer(Vector2(-1,1).normalized())
	for index: int in range(1,15):
		driver.step()
		steps.append(_probe_small(ore))
	driver.release_all()
	driver.step()
	var path:=output_root+"/native_approach.json"
	var out:=FileAccess.open(path,FileAccess.WRITE)
	if not _check(out!=null,"Native SW approach report"):
		return false
	out.store_string(JSON.stringify({"ore_id":ore_id,"origin":ore_origin,"footprint":footprint_size(),"steps":steps},"	",true,true))
	out.close()
	return true

func _finish8() -> void:
	await _destroy_main()
	var restored:=false
	if owns_override:
		restored=game.unpack(old_pack)
		game.save_override=old_override
	_check(restored and str(game.save_override)==old_override,"Private game restored")
	_check(small_rows.size()==1,"One approached ore inspected")
	var out:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if out==null:quit(2);return
	out.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures},"	",true,true))
	out.close()
	quit(0 if failures.is_empty() else 1)
