"""Preserve a completed native bench capture; crops are evidence, never game art."""
import argparse
import hashlib
import json
import shutil
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def disk(value):
    if not isinstance(value, str) or not value.startswith("res://") or ".." in value or "\\" in value:
        raise ValueError("Bounded resource path required")
    path = (ROOT / value.removeprefix("res://")).resolve()
    path.relative_to(ROOT)
    return path

def preserve(report, dossier):
    report, dossier = report.resolve(), dossier.resolve()
    report.relative_to(ROOT / "test-results")
    dossier.relative_to(ROOT / "docs/evidence")
    if dossier.exists():
        raise FileExistsError("Fresh evidence folder required; preserve earlier attempts")
    data = json.loads(report.read_text(encoding="utf-8"))
    frames = data["frames"]
    if len(frames) != 73:
        raise ValueError("Expected two native60Hz cycles and73 originals")
    for row in frames:
        path = disk(row["path"])
        if digest(path) != row["sha256"]:
            raise ValueError("Native original changed")
        with Image.open(path) as image:
            if image.size != (960, 540):
                raise ValueError("Expected full native960x540 original")
    for name, sha in data["source_hashes"].items():
        if digest(disk(name)) != sha:
            raise ValueError("Frozen source changed")
    snapshots = [("tests/playtest_mining_direction.gd", "review_sha256"),
                 ("tests/mining_direction_review_source.gd", "loader_sha256"),
                 ("tests/playtest_north_human.gd", "shared_review_sha256")]
    for name, key in snapshots:
        if digest(ROOT / name) != data[key]:
            raise ValueError("Executed review source changed before snapshot")
    selected = [frames[0]]
    for cycle in (0, 1):
        for key in range(5):
            group = [r for r in frames if r["cycle"] == cycle and r["key"] == key]
            if len(group) < 2:
                raise ValueError("Missing native key samples")
            selected.extend((group[0], group[-1]))
        idle = [r for r in frames if r["cycle"] == cycle and r["key"] == -1]
        if len(idle) < 2:
            raise ValueError("Missing native return samples")
        selected.extend((idle[0], idle[-1]))
    if len(selected) != 25:
        raise ValueError("Expected25 distinct boundary selections")
    dossier.mkdir(parents=True)
    shutil.copyfile(report, dossier / "report01.json")
    for name, _ in snapshots:
        shutil.copyfile(ROOT / name, dossier / Path(name).name)
    for index in (0, 9, 25):
        shutil.copyfile(disk(frames[index]["path"]), dossier / ("frame_%03d.png" % index))
    board = Image.new("RGB", (1000, 1450), "#20282b")
    draw = ImageDraw.Draw(board)
    for index, row in enumerate(selected):
        with Image.open(disk(row["path"])) as original:
            crop = original.crop((180, 270, 280, 405)).resize((200, 270), Image.Resampling.NEAREST)
        x, y = index % 5 * 200, index // 5 * 290
        board.paste(crop, (x, y + 20))
        draw.text((x + 3, y + 3), "c%s t%s K%s" % (row["cycle"], row["tick"], row["key"]), fill="white")
    board.save(dossier / "critical_native2x.png")
    receipt = dict(scope="Literal73GPU verification; fixed native-region analytical crops only, no game source editing or approval.",
                   report_sha256=digest(report), native_GPU_originals_verified=73, selected_states=25,
                   board_sha256=digest(dossier / "critical_native2x.png"), crop=[180, 270, 280, 405], analytical_scale=2,
                   source_PNGs=len(data["source_hashes"]), recorder_sha256=digest(Path(__file__)), publication=False)
    (dossier / "analysis_receipt01.json").write_bytes((json.dumps(receipt, indent=2) + "\n").encode())
    print(json.dumps(receipt))

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("dossier", type=Path)
    options = parser.parse_args()
    preserve(ROOT / options.report, ROOT / options.dossier)
