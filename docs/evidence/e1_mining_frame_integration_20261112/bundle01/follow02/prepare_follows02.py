"""Stage the full mining controller and its opt-in directional follow-throughs."""
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"main01"))
import run_bundle_main01 as bundle
from run_bundle_main01 import ROOT, frame

CHANGE = frame.lanes.base.replace
CUFF = ROOT/"assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body.png"
EXTENDED_CUFF = CUFF.with_name("body_extended.png")
WEST_DIAGONAL = HERE.parents[1]/"west_gap04/west_variants05.json"
WEST_REACH = CUFF.parent.parent/"west_reach01"
NORTHWEST_FRONT = CUFF.parent.parent/"northwest_front01"
NORTHWEST_WINDUP = CUFF.parent.parent/"northwest_windup01"
NORTHEAST_SUPPLEMENT = CUFF.parent.parent/"northeast_supplement01"


def install(body):
    body = bundle.install(body)
    body = CHANGE(body,
        """				if captured.valid and intent.heading == Vector2.LEFT and not admission.is_empty():
					_freeze_west_follow(captured.capture, admission)""",
        """				if captured.valid and not admission.is_empty():
					_freeze_mining_follow(captured.capture,admission,actor_direction(intent.heading))""")
    start = body.index("func _freeze_west_follow(")
    stop = body.index("func _frame_observe_target(",start)
    return body[:start] + """func _freeze_mining_follow(family: MiningFrameFamilyScript, admission: Dictionary, view: String) -> void:
	var size: Vector2i = Rect2i(admission.footprint).size
	if view != "left":
		var sizes := [Vector2i.ONE,Vector2i(2,2)] if view in ["down","down_right","down_left","up"] else [Vector2i(2,2)]
		if view not in ["down","down_right","down_left","up","up_left","up_right"] or size not in sizes:
			return
	for resource: Dictionary in world.resources:
		if resource.id != admission.resource_id:
			continue
		var geometry := tile_resource_pose(resource)
		var resolver := _frame_texture_for.bind(family)
		match view:
			"left":
				family.choose_west_follow(geometry,_mining_frame_contact,resolver)
			"down":
				family.choose_south_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"down_right":
				family.choose_southeast_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"down_left":
				family.choose_southwest_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"up":
				family.choose_north_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"up_left":
				if not family.choose_northwest_w03(geometry,Rect2i(admission.footprint),admission.cell,_mining_frame_contact,resolver):
					family.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"up_right":
				family.choose_northeast_reach(geometry,admission.cell,_frame_observe_target(resource,geometry),_mining_frame_contact,resolver)
		return

""" + body[stop:]


def install_front(body):
    body = install(body)
    before = '\t\t\t\tif not family.choose_northwest_w03(geometry,Rect2i(admission.footprint),admission.cell,_mining_frame_contact,resolver):'
    first = '''\t\t\t\tif family.choose_northwest_front(geometry,Rect2i(admission.footprint),admission.cell,_mining_frame_contact,resolver):
\t\t\t\t\treturn
'''
    return CHANGE(body,before,first+before)


def prepare(authored, output, names, edit_test, extra=(), *, west_diagonal=False, west_reach=False,
            northwest_front=False, directional_finish=False):
    bundle.prepare(authored,target=output,names=names,transform=install_front if northwest_front else install)
    _, fixture_name, test_name = names
    fixture_path = ROOT/"tests"/fixture_name
    fixture = bundle.read(fixture_path)
    fixture = CHANGE(fixture,'''	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _check''','''	var cuff: Dictionary = load_fixture.family.configure_south_cuff(main.art.motion_texture)
	if not _check(cuff.get("valid",false),"Candidate south cuff matches the signed source: "+str(cuff)):
		return false
	var southeast: Dictionary = load_fixture.family.configure_southeast_cuffs(main.art.motion_texture)
	if not _check(southeast.get("valid",false),"Candidate southeast cuffs match the signed sources: "+str(southeast)):
		return false
	var north: Dictionary = load_fixture.family.configure_north_follow(main.art.motion_texture)
	if not _check(north.get("valid",false),"Candidate north reach matches the signed sources: "+str(north)):
		return false
	var edge: Dictionary = load_fixture.family.configure_northwest_w03(main.art.motion_texture)
	if not _check(edge.get("valid",false),"Candidate northwest edge matches the signed sources: "+str(edge)):
		return false
	var northeast: Dictionary = load_fixture.family.configure_northeast_reach(main.art.motion_texture)
	if not _check(northeast.get("valid",false),"Candidate northeast reach and recovery match the signed sources: "+str(northeast)):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _check''')
    if west_reach:
        fixture = CHANGE(fixture,'''\tvar snapshot: Dictionary = main.mining_family_production_snapshot()''','''\tvar west_reach: Dictionary = load_fixture.family.configure_west_reach(main.art.motion_texture)
\tif not _check(west_reach.get("valid",false),"Candidate west reach and recovery match the signed sources: "+str(west_reach)):
\t\treturn false
\tvar snapshot: Dictionary = main.mining_family_production_snapshot()''')
        extra = (*extra, ROOT/"scripts/mining_frame_west_reach.gd", WEST_REACH/"impact.png",
                 WEST_REACH/"recovery.png", WEST_REACH/"registration01.json")
    if northwest_front:
        fixture = CHANGE(fixture,'''\tvar snapshot: Dictionary = main.mining_family_production_snapshot()''','''\tvar front: Dictionary = load_fixture.family.configure_northwest_front(main.art.motion_texture)
\tif not _check(front.get("valid",false),"Candidate northwest front matches the signed atlas: "+str(front)):
\t\treturn false
\tvar snapshot: Dictionary = main.mining_family_production_snapshot()''')
        extra = (*extra, ROOT/"scripts/mining_frame_northwest_front.gd", NORTHWEST_FRONT/"body_140ms.png")
    if directional_finish:
        for method in ("configure_northwest_w03", "configure_northeast_reach"):
            fixture = CHANGE(fixture,f"{method}(main.art.motion_texture)",f"{method}(main.art.motion_texture,true)")
        extra = (*extra, ROOT/"scripts/mining_frame_northwest_windup.gd", ROOT/"scripts/mining_frame_northeast_supplement.gd",
                 NORTHWEST_WINDUP/"body_0ms.png", NORTHWEST_WINDUP/"body_100ms.png",
                 NORTHEAST_SUPPLEMENT/"grips.png", NORTHEAST_SUPPLEMENT/"vertex.png", NORTHEAST_SUPPLEMENT/"recovery.png")
    fixture_path.write_bytes(fixture.encode())
    test_path = ROOT/"tests"/test_name
    test_path.write_bytes(edit_test(bundle.read(test_path)).encode())
    pin = output/"sources01.json"
    pins = json.loads(pin.read_bytes())["pins"]
    if authored and west_diagonal:
        manifest = output/"fixture_bundle_west04.json"
        profile = json.loads(manifest.read_bytes())
        path = frame.resource(WEST_DIAGONAL)
        sha = sha256(WEST_DIAGONAL.read_bytes()).hexdigest()
        profile["directions"]["left"] = {"path":path,"sha256":sha}
        manifest.write_bytes((json.dumps(profile,indent=2)+"\n").encode())
        pins[frame.resource(manifest)] = sha256(manifest.read_bytes()).hexdigest()
        pins[path] = sha
        pins[frame.resource(ROOT/"scripts/mining_frame_west.gd")] = sha256((ROOT/"scripts/mining_frame_west.gd").read_bytes()).hexdigest()
    se_cuffs = tuple((CUFF.parent.parent/"southeast_cuffs02").glob("*.png"))
    north = tuple((CUFF.parent.parent/"north_reach01").glob("*.png"))
    northwest = tuple((CUFF.parent.parent/"northwest_edge01").glob("*.png"))
    northeast = tuple((CUFF.parent.parent/"northeast_reach01").glob("*.png"))
    assert len(se_cuffs) == 2 and len(north) == 3 and len(northwest) == 3 and len(northeast) == 2
    for path in (fixture_path,test_path,CUFF,EXTENDED_CUFF,*se_cuffs,*north,*northwest,*northeast,Path(__file__),ROOT/"scripts/mining_frame_northeast_reach.gd",ROOT/"scripts/mining_frame_northwest_edge.gd",ROOT/"scripts/mining_frame_north.gd",ROOT/"scripts/mining_frame_south.gd",
                 ROOT/"scripts/mining_frame_southwest.gd",ROOT/"scripts/mining_frame_contact.gd",
                 ROOT/"scripts/review/contact_fx_witness_depth01.gd",*extra):
        pins[frame.resource(path)] = sha256(path.read_bytes()).hexdigest()
    pin.write_bytes((json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n").encode())

