"""Read-only evidence audit and native-pixel review sheets; no working-art edits."""
from pathlib import Path
from collections import Counter
import hashlib
import json
import re
import shutil
import subprocess

from PIL import Image, ImageChops, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def vector(value):
    return tuple(float(n) for n in re.findall(r"-?\d+(?:\.\d+)?", value))


def crop(file, record):
    feet = vector(record["position"])
    camera = vector(record["canvas_origin"])
    x, y = round(feet[0]+camera[0]), round(feet[1]+camera[1])
    rect = (x-48, y-80, x+48, y+24)
    image = Image.open(file).convert("RGB").crop(rect)
    return image, rect


def main():
    report = json.loads((HERE/"result.json").read_text(encoding="utf-8"))
    assert report["failures"] == []
    assert report["sources_before"] == report["sources_after"]
    assert report["checks"] == 659 and not report["personal_save_accessed"]
    snapshots = []
    for resource, expected in report["sources_before"].items():
        rel = resource.removeprefix("res://")
        source, target = ROOT/rel, HERE/"source_snapshot"/rel
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            assert sha(source) == expected, f"Cannot recover captured source from changed disk: {rel}"
            shutil.copyfile(source, target)
        assert sha(target) == expected
        snapshots.append({"path": rel, "sha256": expected, "bytes": target.stat().st_size})
    assert len(snapshots) == len(report["sources_before"])
    snapshot_report = {"sources": snapshots,
        "scope": "Watched capture sources, byte-identical before/after and snapshot; not all loaded repository files. Initial snapshot creation required matching current disk. Later audits use frozen snapshots, not a changed runtime.",
        "all_matched": True}
    (HERE/"snapshot_report.json").write_text(json.dumps(snapshot_report, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    files = sorted((HERE/"frames").glob("*.png"))
    assert len(files) == len(report["frames"]) == report["frame_count"]
    assert all(r["focused"] for r in report["frames"])
    assert len(report["edges"]) == 42
    for file in files + sorted((HERE/"seams").glob("*.png")):
        with Image.open(file) as im:
            assert im.size == (960, 540)
    source = Image.open(ROOT/"assets/art/motion_v3/hero/dash/right/07.png").convert("RGBA")
    colors = {p[:3] for p in source.get_flattened_data() if p[3]}
    pairs = []
    cadence = {}
    observed_poses = {}
    for rate in (30, 60, 144):
        edges = [r for r in report["edges"] if r["rate"] == rate]
        sheet = Image.new("RGB", (960, 130), (25, 30, 35))
        draw = ImageDraw.Draw(sheet)
        for col, case in enumerate(("finite", "pause", "movement", "dash", "map")):
            a = next(r for r in edges if r["case"] == case and r["event"] == "outgoing")
            b = next(r for r in edges if r["case"] == case and r["event"] == "entry")
            assert a["position"] == b["position"]
            assert a["sample_path"] == b["sample_path"]
            assert a["registration"] == b["registration"] == "(0.0, 1.0)"
            assert a["motion"]["state"] == "run" and a["sample_frame"] == 7
            assert b["motion"]["state"] == "run_stop_review" and b["motion"]["phase"] == 0
            first, ra = crop(HERE/"seams"/(a["name"]+".png"), a)
            second, rb = crop(HERE/"seams"/(b["name"]+".png"), b)
            occupancy = sum(pixel in colors for pixel in first.get_flattened_data())
            assert occupancy >= 300, "Empty/nonactor crop cannot prove a seam"
            assert ImageChops.difference(first, second).getbbox() is None
            sheet.paste(first, (col*192, 26))
            sheet.paste(second, (col*192+96, 26))
            draw.text((col*192+2, 0), f"{rate}Hz {case}", fill="white")
            draw.text((col*192+2, 12), "outgoing      entry", fill="white")
            pairs.append({"rate": rate, "case": case, "position": a["position"],
                "camera_outgoing": a["canvas_origin"], "camera_entry": b["canvas_origin"],
                "crop_outgoing": ra, "crop_entry": rb, "source_palette_pixels": occupancy,
                "different_pixels": 0})
        sheet.save(HERE/f"{rate}_entry_pairs_1x.png")
        rows = [r for r in report["frames"] if r["rate"] == rate]
        paused = [r for r in rows if r["case"] == "pause" and r["modal"]]
        assert paused and len({r["phase"] for r in paused}) == len({r["position"] for r in paused}) == 1
        positions = {r["case"]: r["position"] for r in edges if r["event"] == "entry"}
        assert all(r["position"] == positions[r["case"]] for r in rows if r["state"] == "run_stop_review")
        for case, event, state in (("movement", "movement_interrupt", "walk"),
                                   ("dash", "dash_interrupt", "dash"), ("map", "map_interrupt", "idle")):
            point = next(r for r in edges if r["case"] == case and r["event"] == event)
            assert point["motion"]["state"] == state
        ticks = Counter(round((b["seconds"]-a["seconds"])*rate) for a, b in zip(rows, rows[1:]))
        assert set(ticks).issubset({1} if rate == 30 else {2} if rate == 60 else {4, 5})
        cadence[rate] = dict(ticks)
        selected = [r for r in rows if r["case"] == "finite"][-12:]
        board = Image.new("RGB", (len(selected)*96, 130), (25, 30, 35))
        draw = ImageDraw.Draw(board)
        candidate = json.loads((HERE/"source_snapshot"/report["candidate_path"].removeprefix("res://")).read_text(encoding="utf-8"))
        starts = candidate["clip"]["phase_starts"]
        poses = []
        for col, record in enumerate(selected):
            image, _ = crop(HERE/"frames"/f'{record["frame"]:05d}.png', record)
            board.paste(image, (col*96, 26))
            draw.text((col*96+2, 0), f'f{record["frame"]} {record["state"]}', fill="white")
            draw.text((col*96+2, 12), f'p{record["phase"]:.3f}', fill="white")
            if record["state"] == "run_stop_review":
                poses.append(max(i for i, start in enumerate(starts) if record["phase"] >= start))
        observed_poses[rate] = poses
        board.save(HERE/f"{rate}_settle_sequence_1x.png")
    movie = HERE/"review.mp4"
    media = json.loads(subprocess.check_output(["C:/ffmpeg/bin/ffprobe.exe", "-v", "error",
        "-select_streams", "v:0", "-show_entries", "stream=width,height,nb_frames,r_frame_rate",
        "-of", "json", str(movie)], text=True))["streams"][0]
    assert media == {"width": 960, "height": 540, "r_frame_rate": "30/1", "nb_frames": str(report["frame_count"])}
    audit = {"scope": "E/source7 retake02 controller candidate only; no other release, production catalog, mining or repository-wide stability claim.",
        "checks": report["checks"], "snapshots": len(snapshots), "frames": len(files),
        "edge_pngs": len(report["edges"]), "rates_frames": dict(Counter(r["rate"] for r in report["frames"])),
        "cadence_simulation_ticks": cadence, "finite_candidate_poses_sampled_in_30fps_movie": observed_poses,
        "entry_pairs": pairs, "movie": media, "movie_sha256": sha(movie)}
    (HERE/"audit.json").write_text(json.dumps(audit, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    print(json.dumps({"audit": "PASS", "snapshots": len(snapshots), "frames": len(files),
                      "movie_sha256": sha(movie), "sampled_poses": observed_poses}, ensure_ascii=False))


if __name__ == "__main__":
    main()
