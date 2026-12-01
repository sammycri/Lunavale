"""Close only this documentary package and verify the literal referenced sources."""
from pathlib import Path
import hashlib
import json

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")


def verify_index(relative):
    base = ROOT/relative
    index = base/"index.json"
    content = json.loads(index.read_text(encoding="utf-8"))
    issues=[]
    for item in content["files"]:
        p = base/item["path"]
        if not p.is_file() or sha(p) != item["sha256"]:
            issues.append(item["path"])
    return dict(path=relative,index_sha256=sha(index),entries=len(content["files"]),exact=not issues,issues=issues)


summary=json.loads((HERE/"summary.json").read_text(encoding="utf-8"))
source_observations=[]
for view in summary["views"]:
    mask=json.loads((HERE/(view["id"]+"_mask.json")).read_text(encoding="utf-8"))
    source=ROOT/view["source"]
    copy=HERE/"sources"/(view["id"]+"_literal.png")
    authority=ROOT/mask["authority"]
    source_observations.append(dict(source=view["source"],expected_sha256=view["source_sha256"],source_sha256_now=sha(source),literal_copy_sha256=sha(copy),authority_sha256_now=sha(authority),source_and_copy_exact=sha(source)==sha(copy)==view["source_sha256"],authority_exact=sha(authority)==mask["authority_sha256"]))
old=[verify_index(p) for p in [
    "assets/art/motion_v5/stop_west/bridge_w0_revision01",
    "assets/art/motion_v5/stop_west/bridge_w0_pilot01",
    "assets/art/motion_v5/stop_west/bridge_mask_w0_plan01",
    "assets/art/motion_v5/stop_west/bridge_w0_revision_plan02",
    "assets/art/action_v5/pickaxe_south/rig_plan01",
    "assets/art/action_v5/pickaxe_north/projection_keyposes04",
]]
assert all(v["source_and_copy_exact"] and v["authority_exact"] for v in source_observations)
assert all(v["exact"] for v in old), old
known="5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06"
project_sha=sha(ROOT/"project.godot")
write(HERE/"preservation.json",dict(scope="Documentary mask inventory only. These are read observations, not engine/gameplay tests.",sources=source_observations,previous_closed_indices=old,project_read_only_sha256=project_sha,project_matches_known_user_bytes=project_sha==known,service_calls=0,included=0,usd=0))
files=[]
for p in sorted(HERE.rglob("*")):
    if p.is_file() and p.name != "index.json":
        files.append(dict(path=p.relative_to(HERE).as_posix(),sha256=sha(p),bytes=p.stat().st_size))
write(HERE/"index.json",dict(scope="Four-view tail masks only; no edited tool PNG, service operation, engine run or implementation approval",files=files))
print(json.dumps(dict(files=len(files),index_sha256=sha(HERE/"index.json"),old_indices=[dict(entries=x["entries"],exact=x["exact"],path=x["path"]) for x in old],project_matches_known=project_sha==known),indent=2))
