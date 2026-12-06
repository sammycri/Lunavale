extends "res://docs/evidence/e8_festivais/design/largos_revistos.gd"
## The linen line now ends 32px further south, below the ordinary path signs.
func sites() -> Dictionary:
	var selection := super.sites()
	selection.grove=[13,Vector2(624,704),Vector2(864,656)]
	return selection
