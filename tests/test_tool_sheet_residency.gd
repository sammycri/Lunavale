extends SceneTree
## Selective residency conserves the published logical bank. Failure of
## a re-request is reported as an unavailable texture, never an unpinned swap.
const Sheets := preload("res://scripts/tool_sheet_residency.gd")
const SRC := "res://assets/art/rod_actions_v1/aligned01/down_right.png"
const IDLE := "res://assets/art/motion_v3/hero/idle/down_right/00.png"
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	test.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures.append(label)

func test() -> void:
	var signature := FileAccess.get_sha256(SRC)
	var idle_digest := FileAccess.get_sha256(IDLE)
	var src: Texture2D = load(SRC)
	var idle: Texture2D = load(IDLE)
	var bank := {SRC:src, IDLE:idle}
	var cache := bank.duplicate()
	var pins := {SRC:signature, IDLE:idle_digest}
	var views := {"down_right":{SRC:true, IDLE:true}}
	var bytes := src.get_width()*src.get_height()*4
	check(signature.length()==64 and idle_digest.length()==64, "source hashes")
	check(Sheets.archive(bank,views,pins,cache)==0, "partial family is ineligible")
	for dir: String in Sheets.CARDINAL:
		views[dir]={}
	views.left[SRC]=true
	check(Sheets.archive(bank,views,pins,cache)==0 and bank[SRC]==src, "cardinal sharing prevents eviction")
	views.left={}
	check(Sheets.archive(bank,views,{},cache)==0, "unsigned images are ineligible")
	bank[SRC]=idle
	check(Sheets.archive(bank,views,pins,cache)==0, "overridden paths remain intact")
	bank[SRC]=src
	check(Sheets.archive(bank,views,pins,cache)==bytes, "only diagonal sheet reclaimed")
	check(not cache.has(SRC) and cache[IDLE]==idle and bank[IDLE]==idle, "cache coherence and eight-way idle")
	var archived: Texture2D = bank[SRC]
	check(archived is Sheets.Archived and archived.get_size()==src.get_size(), "logical dimensions")
	check(Sheets.archive(bank,views,pins,cache)==0, "idempotence")
	check(Sheets.fetch(bank,SRC)==src and bank[SRC]==src, "cached source reused with pin")
	check(Sheets.fetch(bank,"missing")==null, "missing lookup")
	cache[SRC]=idle
	check(Sheets.archive(bank,views,pins,cache)==bytes and cache[SRC]==idle, "other owners retained")
	archived=bank[SRC]
	archived.source="res://assets/art/rod_actions_v1/does_not_exist.png"
	check(Sheets.fetch(bank,SRC)==null and bank[SRC]==archived, "missing original rejected")
	archived.source=SRC
	archived.sha="0".repeat(64)
	check(Sheets.fetch(bank,SRC)==null and bank[SRC]==archived, "changed source rejected")
	archived.sha=signature
	archived.size_native=Vector2.ONE
	check(Sheets.fetch(bank,SRC)==null, "wrong imported extent rejected")
	archived.size_native=src.get_size()
	check(Sheets.fetch(bank,SRC)==src, "valid retry")
	var token: WeakRef=weakref(src)
	archived=null
	src=null
	Sheets.archive(bank,views,pins,cache)
	check(not token.get_ref() and not ResourceLoader.has_cached(SRC), "releases texture after last owner")
	var retained: Texture2D=Sheets.fetch(bank,SRC)
	check(retained and retained.resource_path==SRC and retained.get_size()==Vector2(768,1024), "restored with original coordinates")
	check(Sheets.fetch(bank,SRC)==retained, "no reload on subsequent request")
	print(checks," sheet residency checks · ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
