extends "res://scripts/review/main_net_se_vertical01.gd"
## Reuse the accepted private SE contact/lifecycle and select the second visual clock.
const RetimedSource = preload("res://scripts/review/net_se_vertical_source02.gd")

func _ready() -> void:
	var enabled := net_review_enabled
	net_review_enabled = false
	super._ready()
	net_review_enabled = enabled
	if enabled:
		net_review_source = RetimedSource.new()
		if not net_review_source.valid:
			net_review_errors.append(str(net_review_source.error))
