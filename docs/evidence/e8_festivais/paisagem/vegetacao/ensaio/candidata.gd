extends RefCounted
## Exercise the same opening and world as the release without changing its entry point.
const SCRIPT:="res://scripts/release_campaign.gd"
const OPTIONS:={"light":"res://scripts/landscape/light/campaign.gd",
	"empty":"res://docs/evidence/e8_festivais/paisagem/vegetacao/ensaio/base.gd",
	"plants":"res://scripts/landscape/vegetation/campaign.gd",
	"before":"res://scripts/festivals/campaign.gd"}


static func source(mode:String)->Script:
	if mode=="release":return load(SCRIPT)
	var text:=FileAccess.get_file_as_string(SCRIPT)
	var result:=GDScript.new()
	result.source_code='extends "'+str(OPTIONS[mode])+'"\n'+text.substr(text.find("\n")+1)
	if result.reload()!=OK:return null
	return result

