"""Source-art integrity audit; movement still requires GPU review."""
from pathlib import Path
from PIL import Image
import hashlib
import json

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[2]
manifest = json.loads((ROOT / "catalog.json").read_text(encoding="utf-8"))
report = {}
for actor, entry in manifest["actors"].items():
    state_report = {}
    for state, directions in entry["states"].items():
        clips = {}
        for direction, clip in directions.items():
            bounds, digests, ground, canvases, pivots = [], [], [], [], []
            for frame in clip["frames"]:
                path = PROJECT / frame.get("path", clip.get("path", "")).removeprefix("res://")
                image = Image.open(path)
                x, y, width, height = frame["rect"]
                region = image.crop((x, y, x + width, y + height))
                alpha = region.getchannel("A").point(lambda value: 255 if value > 100 else 0)
                bounds.append(alpha.getbbox())
                digests.append(hashlib.sha256(region.tobytes()).hexdigest())
                ground.append(alpha.getbbox()[3] + frame.get("registration_offset", [0, 0])[1] - frame["pivot"][1])
                canvases.append((width, height))
                pivots.append(tuple(frame["pivot"]))
            clips[direction] = {
                "frames": len(bounds),
                "distinct_frames": len(set(digests)),
                "fixed_canvas": len(set(canvases)) == 1,
                "fixed_pivot": len(set(pivots)) == 1,
                "edge_clipping": any(x0 == 0 or y0 == 0 or x1 == canvases[i][0] or y1 == canvases[i][1] for i, (x0, y0, x1, y1) in enumerate(bounds)),
                "ground_offsets": ground,
            }
        state_report[state] = clips
    report[actor] = state_report
(ROOT / "asset_audit.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
print(json.dumps({actor: {state: {"directions": len(directions), "frames": sum(clip["frames"] for clip in directions.values()), "clipped": sum(clip["edge_clipping"] for clip in directions.values())} for state, directions in states.items()} for actor, states in report.items()}))
assert all(clip["fixed_canvas"] and clip["fixed_pivot"] and not clip["edge_clipping"] for states in report.values() for directions in states.values() for clip in directions.values())
assert all(all(ground == 0 for ground in clip["ground_offsets"]) for states in report.values() for state, directions in states.items() if state in ("idle", "walk") for clip in directions.values())
assert all(clip["ground_offsets"][-1] == 0 for states in report.values() for state, directions in states.items() if state == "dash" for clip in directions.values())
