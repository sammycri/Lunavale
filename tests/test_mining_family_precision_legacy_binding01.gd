extends "res://tests/test_mining_family_precision_v3.gd"
## The original sweep measures the semantic rig's V3 hand anchors.
## The default V4 frame-bundle contract is verified in its own successor.

const SIGNED_PROFILE := "res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const SIGNED_SHA := "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--family-profile="):
			push_error("The historical precision sweep owns its exact V3 profile")
			quit(2)
			return
	if FileAccess.get_sha256(SIGNED_PROFILE) != SIGNED_SHA:
		push_error("The signed V3 precision source has changed")
		quit(1)
		return
	profile_path = SIGNED_PROFILE
	super._run()
