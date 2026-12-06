extends RefCounted

const Guide = preload("guide.gd")
const BASE := "user://passeios"
const MAX_NUMBER := 999999


static func isolated() -> bool:
	var expected := OS.get_environment("LUNAVALE_FESTIVAL_HOME").replace("\\","/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	if OS.get_name()=="Windows":
		expected=expected.to_lower()
		actual=actual.to_lower()
	return expected.is_absolute_path() and expected.length()>3 and actual.begins_with(expected+"/")


static func _root(id: String) -> String:
	return BASE.path_join(id) if isolated() and not Guide.entry(id).is_empty() else ""


static func _file(id: String, number: int) -> String:
	var root := _root(id)
	return root.path_join("%06d"%number) if number>0 and number<=MAX_NUMBER and root else ""


static func slots(id: String) -> Array[Dictionary]:
	var visits: Array[Dictionary] = []
	var root := _root(id)
	if root.is_empty() or not DirAccess.dir_exists_absolute(root):
		return visits
	var folders := DirAccess.get_directories_at(root)
	folders.sort()
	folders.reverse()
	for folder in folders:
		var number := int(folder)
		if folder != "%06d"%number or number<1:
			continue
		var dir := _file(id,number)
		var meta := ConfigFile.new()
		if meta.load(dir.path_join("visit.cfg"))!=OK:
			continue
		var source_id: Variant = meta.get_value("visit","event","")
		var day: Variant = meta.get_value("visit","arrival",0)
		if not source_id is String or source_id!=id or not day is int or int(day)<1:
			continue
		if Guide.upcoming(Guide.entry(id),day-1)!=day:
			continue
		if not FileAccess.file_exists(dir.path_join("state.json")) and not FileAccess.file_exists(dir.path_join("state.json.bak")):
			continue
		visits.append({"path":dir,"number":number,"day":day})
	return visits


static func find_slot(id: String, number: int) -> String:
	for slot in slots(id):
		if slot.number==number:
			return slot.path
	return ""


static func create_slot(id: String, prior: int=0) -> String:
	var directory := _root(id)
	if not directory or DirAccess.make_dir_recursive_absolute(directory)!=OK:
		return ""
	var source := find_slot(id,prior) if prior>0 else ""
	if prior<0 or prior>0 and not source: return ""
	var latest := 0
	for folder: String in DirAccess.get_directories_at(directory):
		if folder.length()==6 and folder.is_valid_int():
			latest=maxi(latest,int(folder))
	var destination := _file(id,latest+1)
	if not destination or DirAccess.make_dir_absolute(destination)!=OK:
		return ""
	# The copy is private to a single arrival. The marker is written last,
	# so interrupted visits never become selectable or overwrite older ones.
	if source:
		for name in ["state.json","state.json.bak"]:
			var f: String = source.path_join(name)
			if FileAccess.file_exists(f) and DirAccess.copy_absolute(f,destination.path_join(name))!=OK:
				return ""
	return destination


static func publish(id: String, dir: String, day: int) -> bool:
	if dir.is_empty() or dir != _file(id,int(dir.get_file())) or FileAccess.file_exists(dir.path_join("visit.cfg")):
		return false
	var meta := ConfigFile.new()
	meta.set_value("visit","event",id)
	meta.set_value("visit","arrival",day)
	if meta.save(dir.path_join("visit.tmp"))!=OK: return false
	return DirAccess.rename_absolute(dir.path_join("visit.tmp"),dir.path_join("visit.cfg"))==OK
