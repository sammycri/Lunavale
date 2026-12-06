extends RefCounted
## Loose illustrated pages for household decisions and objects in the world.
## Data keys are independent of the localised caption and the interaction text.
## Open height is capped by the caller and the safe area. Short papers take
## only the space they need, leaving the setting around the object in sight.
const Print:=preload("res://scripts/interface/postcard.gd")
const EDITIONS={
	"arrival":["opening",&"home"],
	"restart":["warning",&"home"],
	"rescue":["house",&"bed"],
	"house":["house",&"living"],
	"decor":["house",&"living"],
	"sleep":["bed",&"bed"],
	"seeds":["farm",&"seeds"],
	"memory":["device",&"computer"],
	"farm_work":["craft",&"garden"],
	"carpentry":["craft",&"bench"],
	"coop":["farm",&"coop"],
	"companion":["pet",&"companion"],
	"meal":["kitchen",&"meal"],
	"garden":["farm",&"garden"],
	"well":["well",&"garden"],
	"expedition":["cave",&"log"],
	"lift":["cave",&"lift"],
	"descent":["cave",&"log"],
	"crystal":["cave",&"crystal"],
	"repair":["craft",&"bench"],
	"mail":["letters",&"mail"],
	"survey":["travel",&"survey"],
	"lesson":["book",&"school"],
	"sowing":["farm",&"seeds"],
	"freight":["craft",&"freight"],
	"channels":["travel",&"survey"],
	"stars":["book",&"stars"],
	"field":["book",&"herbarium"],
	"archive":["collection",&"album"],
	"fabric":["craft",&"bench"],
	"ledger":["cave",&"log"],
	"finale":["keepsake",&"home"],
	"water":["sanctuary",&"water"],
	"leaf":["sanctuary",&"leaf"],
	"echo":["sanctuary",&"echo"],
	"stairs":["cave",&"stairs"],
}

static func trim(ui:CanvasLayer,scroll:ScrollContainer,columns:Control,maximum:Vector2)->void:
	var fitter:=Fit.new()
	fitter.page=ui.panel
	fitter.ui=ui
	fitter.scroll=scroll
	fitter.columns=columns
	fitter.limit=maximum.y
	ui.panel.add_child(fitter)
	columns.minimum_size_changed.connect(fitter.schedule)
	var surround:=ui.panel.get_node("Leaf/Mat") as Control
	surround.minimum_size_changed.connect(fitter.schedule)
	scroll.resized.connect(fitter.schedule)
	fitter.schedule()

class Fit extends Node:
	var page:Control
	var scroll:ScrollContainer
	var columns:Control
	var ui:CanvasLayer
	var limit:float
	var scheduled:=false
	var count:=0
	var frame:=-1
	func schedule()->void:
		if scheduled:return
		scheduled=true
		measure.call_deferred()
	func measure()->void:
		scheduled=false
		if not is_inside_tree() or not is_instance_valid(ui) or ui.panel!=page:return
		if page.is_queued_for_deletion() or scroll.size.x<50:return
		var current:=Engine.get_process_frames()
		if current!=frame:
			frame=current
			count=0
		count+=1
		if count>16:return
		var surround:=page.get_node("Leaf/Mat") as Control
		var target:=clampf(surround.get_combined_minimum_size().y-scroll.get_combined_minimum_size().y+columns.get_combined_minimum_size().y+3,155,limit)
		if is_equal_approx(target,ui._panel_preferred.y):return
		ui._panel_preferred.y=target
		ui._layout_panel()
