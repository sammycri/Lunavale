extends "res://scripts/review/mining_family_v3.gd"
## Negative-test token only; never registered by Main or a production profile.
var test_fault:=""
func phase_for_elapsed(elapsed: float) -> float:
	return clampf(super.phase_for_elapsed(elapsed)+.01,0,1)if test_fault=="phase"else super.phase_for_elapsed(elapsed)
func key_for_elapsed(elapsed: float) -> int:
	return (super.key_for_elapsed(elapsed)+1)%5 if test_fault=="key"else super.key_for_elapsed(elapsed)
func duration_seconds() -> float:return super.duration_seconds()+.001 if test_fault=="duration"else super.duration_seconds()
func contact_seconds() -> float:return super.contact_seconds()+.001 if test_fault=="contact"else super.contact_seconds()
