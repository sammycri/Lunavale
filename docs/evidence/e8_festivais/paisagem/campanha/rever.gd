extends "res://tests/play_e7_twenty_days.gd"
## Continue one day from a morning checkpoint produced by validar.py.
func _start()->void:
	var day:=12
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--day="):day=int(arg.trim_prefix("--day="))
	if "--rever-dia" not in OS.get_cmdline_user_args() or day<4 or day>20:
		quit(2)
		return
	OS.set_environment("LUNAVALE_PLAY20_PROFILE",OS.get_environment("LUNAVALE_E8_PROFILE"))
	OS.set_environment("LUNAVALE_PLAY20_OUT",OS.get_environment("LUNAVALE_E8_OUTPUT"))
	OS.set_environment("LUNAVALE_PLAY20_RESUME",str(day))
	await super._start()
