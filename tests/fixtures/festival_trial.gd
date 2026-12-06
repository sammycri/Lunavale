extends RefCounted

## Preview a set of dates inside a temporary profile. Nothing writes the
## selection to a save file. The normal game never loads this fixture.
const Catalog = preload("res://scripts/festivals/catalog.gd")


static func from_args() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--try="):
			return include(arg.trim_prefix("--try=").split(","))
	return true


static func include(added: PackedStringArray) -> bool:
	var dir := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	var user := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if dir.is_empty() or not user.begins_with(dir+"/"):
		push_error("A prévia de novas festas exige um perfil temporário.")
		return false
	var all: Array[String] = Catalog.AVAILABLE.duplicate()
	for id: String in added:
		if Catalog.get_event(id).is_empty():
			push_error("Festa desconhecida · "+id)
			return false
		if id not in all:
			all.append(id)
	Catalog._trial = all
	return true
