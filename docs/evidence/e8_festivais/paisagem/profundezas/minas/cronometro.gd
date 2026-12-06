extends RefCounted
static var active:=false
static var rows:={}
var tag:String
var start:int
static func begin()->void:
	rows.clear()
	active=true
static func finish()->Dictionary:
	active=false
	return rows.duplicate()
func _init(where:String)->void:
	if active:
		start=Time.get_ticks_usec()
		tag=where
func _notification(what:int)->void:
	if what==NOTIFICATION_PREDELETE and active and start>0:
		var total:=Time.get_ticks_usec()-start
		if total>300:
			rows[tag]=rows.get(tag,0)+total

