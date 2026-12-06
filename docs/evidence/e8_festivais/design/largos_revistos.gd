extends "res://docs/evidence/e8_festivais/base/verificar_largos.gd"
## Re-run after art review moved the two town fixtures away from the smith's entrance.
func sites() -> Dictionary:
	var selection := SITES.duplicate(true)
	selection.town = [4,Vector2(128,496),Vector2(272,512)]
	return selection
