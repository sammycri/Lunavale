extends SceneTree
## Root-authored pure species extension controls. No Main or production acceptance.
const Old = preload("res://scripts/review/melee_contact_e03.gd")
const Contact = preload("res://scripts/review/melee_contact_e04.gd")
var checks := 0
var failures: Array[String] = []
var output := ""
func check(ok: bool, label: String) -> void:
    checks += 1
    if not ok: failures.append(label); push_error(label)
func _initialize() -> void: run.call_deferred()
func run() -> void:
    for arg: String in OS.get_cmdline_user_args():
        if arg.begins_with("--evidence-root=") and output.is_empty(): output=arg.trim_prefix("--evidence-root=")
        else: quit(2); return
    if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output): quit(2); return
    DirAccess.make_dir_recursive_absolute(output)
    var profile:=Contact.capture("right",0)
    check(Contact.valid_profile(profile) and not Contact.valid_profile(Old.capture("right",0)),"Versioned species extension is explicit")
    check(Contact.capture("left",0).is_empty() and Contact.capture("right",1).is_empty(),"No other view/tier silently approved")
    # These brackets are independent analytic controls. Bat corner has vertical
    # offset1 at blade endpoint, so x limit is40+sqrt(8), not43.
    var limits: Dictionary={"slime":46.0,"bat":42.82842712474619,"machine":48.0,"guardian":65.0}
    for origin: Vector2 in [Vector2.ZERO,Vector2(669.8662109375,640),Vector2(-1024.25,815.375)]:
        for kind: String in limits:
            var limit: float=limits[kind]
            var inside: float=42.8125 if kind=="bat" else limit-1.0/64.0
            var outside: float=42.84375 if kind=="bat" else limit+1.0/64.0
            for context: Dictionary in [{"feet":Vector2(24,0),"hit":true},{"feet":Vector2(inside,0),"hit":true},{"feet":Vector2(outside,0),"hit":false},{"feet":Vector2(90,0),"hit":false},{"feet":Vector2(-45,0),"hit":false},{"feet":Vector2(24,90),"hit":false},{"feet":Vector2(24,-90),"hit":false}]:
                var result:=Contact.evaluate(profile,origin,kind,origin+Vector2(context.feet))
                check(result.valid and result.hit==context.hit,"Species analytic control "+str([origin,kind,context]))
                if result.hit: check(Contact.closed_contains(result.body,result.impact_point),"Actual world-body witness "+kind)
        for x: int in range(-60,91,5):
            for y: int in [-30,0,30]:
                var feet:=origin+Vector2(x,y)
                var a:=Old.evaluate(Old.capture("right",0),origin,"slime",feet)
                var b:=Contact.evaluate(profile,origin,"slime",feet)
                a.erase("profile");a.erase("revision");b.erase("profile");b.erase("revision")
                check(a==b,"Original slime full geometry/witness literal equality "+str([origin,x,y]))
    check(not Contact.evaluate(profile,Vector2.ZERO,"unknown",Vector2.ZERO).valid,"No generic unknown-species fallback")
    check(not Contact.evaluate(profile,Vector2.INF,"bat",Vector2.ZERO).valid,"Nonfinite origin refused")
    check(not Contact.evaluate(profile,Vector2.ZERO,"guardian",Vector2.INF).valid,"Nonfinite enemy refused")
    var report: Dictionary={"schema":"lv_melee_E_candidate_species_pure01","checks":checks,"failures":failures,"Main_executed":false,"normal_publication":false,"independent_acceptance":false,"scope":"Only pure four-species bodies plus exact old slime geometry equivalence. No AI/rewards/Main or source approval."}
    var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t"));file.close()
    print("MELEE SPECIES PURE | checks=",checks," failures=",failures.size())
    quit(0 if failures.is_empty() else 1)
