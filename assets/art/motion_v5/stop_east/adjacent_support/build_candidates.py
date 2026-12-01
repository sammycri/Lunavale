"""Metadata selection only. Never edits sprites or publishes/approves a clip.

Each new release needs independent temporal AND real-controller review.
"""
from pathlib import Path
import copy
import hashlib
import json

ROOT = Path(__file__).resolve().parents[5]
BASE = ROOT / "assets/art/motion_v5/stop_east"
BENCH = BASE / "pose1/retake03"
RUN = json.loads((ROOT / "assets/art/motion_v4/catalog.json").read_text(encoding="utf-8"))["actors"]["hero"]["states"]["run"]["right"]


def build(source, parent_name):
    parent_path = BASE / parent_name
    parent = json.loads(parent_path.read_text(encoding="utf-8"))
    following = (source + 1) % 8
    assert RUN["fps"] == 20
    assert parent["clip"]["frames"][0] == RUN["frames"][following]
    output = BASE / ("pose%d" % source)
    output.mkdir(exist_ok=False)
    duration = float(parent["duration_seconds"])
    times = [float(p) * duration for p in parent["clip"]["phase_starts"]]
    prefix = .035
    extra = max(0, .04 - times[1])
    total = prefix + duration + extra
    starts = [0] + [(prefix + t + (extra if i else 0)) / total for i, t in enumerate(times)]
    frames = [copy.deepcopy(RUN["frames"][source])] + copy.deepcopy(parent["clip"]["frames"])
    labels = ["run%d original" % source, "run%d original" % following]
    labels += ["E%d fonte%s" % (following, Path(f["path"]).stem) for f in parent["clip"]["frames"][1:-1]]
    labels += ["idle original"]
    candidate = {
        "dataset_id": "hero_stop_east_source%d_adjacent_support01" % source,
        "review_status": "pending_adjacent_support_temporal_and_controller_review",
        "duration_seconds": total,
        "clip": {"fps": 30, "frames": frames, "phase_starts": starts,
                 "transition_from": {"state": "run", "frames": [source]}},
        "scope": "Exact native adjacent release %d to %d, then specifically reviewed parent. Sharing requires new temporal/controller acceptance; no inferred coverage or publication." % (source, following),
        "selection": {"parent": parent_path.relative_to(ROOT).as_posix(),
                      "parent_sha256": hashlib.sha256(parent_path.read_bytes()).hexdigest(),
                      "adjacent_native_prefix_seconds": prefix,
                      "parent_entry_hold_seconds": times[1] + extra,
                      "new_bitmaps": 0, "included_cost": 0, "usd": 0, "labels": labels},
    }
    (output / "candidate.json").write_text(json.dumps(candidate, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for name in ("render_pilot.gd", "gallery.gd"):
        text = (BENCH / name).read_text(encoding="utf-8")
        text = text.replace("/pose1/retake03/", "/pose%d/" % source)
        text = text.replace("/stop_east_pose1_retake03/", "/stop_east_pose%d/" % source)
        text = text.replace("pose1", "pose%d" % source).replace("run1", "run%d" % source)
        if name == "gallery.gd":
            text = text.replace("1.5+float(tick-26)", "%s+float(tick-26)" % (source + .5))
            text = text.replace("64+column*128", "60+column*(840.0/maxi(1,candidate.clip.frames.size()-1))")
            text = text.replace("1→2 nativos; compartilhamento E2", "%d→%d nativos; compartilhamento E%d" % (source, following, following))
        else:
            text = text.replace("outgoing.source_frame==1", "outgoing.source_frame==%d" % source)
        (output / name).write_text(text, encoding="utf-8")
    (output / "derivation.json").write_text(json.dumps({
        "generator": Path(__file__).relative_to(ROOT).as_posix(),
        "generator_sha256": hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
        "timing": "35ms native prefix; parent entry held at least40ms; remaining intervals preserved.",
        "bitmaps_modified": False, "approval_inherited": False,
    }, indent=2) + "\n", encoding="utf-8")
    print("Prepared E/source%d -> %d, %.4fs; independent review pending, zero sprite edits." % (source, following, total))


if __name__ == "__main__":
    for source, parent in ((3, "pose4/candidate.json"), (5, "candidate_settle_02.json"),
                           (7, "pose0/sequence_01/candidate.json")):
        build(source, parent)
