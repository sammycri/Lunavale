extends "res://tests/fixtures/festival_campaign.gd"
## Switch restricted to this disposable test view.
var old_prepare := false

func prepare_base_resident_art(id:String) -> bool:
	return true if old_prepare else super.prepare_base_resident_art(id)
