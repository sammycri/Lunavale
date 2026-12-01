"""Build one pending S/starter fixture after root supplies its native PNG/receipt.

Metadata only: no PNG edit, import, engine, catalog, pointer or approval mutation.
Do not run until the root confirms the artwork/receipt are ready.
"""
from __future__ import annotations

import copy
import hashlib
import json
import struct
from pathlib import Path

ROOT = next(path for path in Path(__file__).resolve().parents if (path / "project.godot").is_file())
BASE_PATH = "assets/art/action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json"
BASE_SHA = "59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec"
FOLDER = ROOT / "assets/art/action_v6/mining_south_projection01"
SOURCE = FOLDER / "tool01/source01.png"
RECEIPT = FOLDER / "tool01/receipt01.json"
OUTPUT = FOLDER / "fixture_pending01.json"
BUILD_RECEIPT = FOLDER / "fixture_pending01_build_receipt.json"
DATASET = "BL01105_S_Lunavale_starter01"
EDGES = [[21, 16], [24, 13], [24, 9], [24, 9], [22, 14]]
KEYS = ["load", "advance", "contact", "settle", "recover"]


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def resource(path: Path) -> str:
    return "res://" + path.resolve().relative_to(ROOT).as_posix()


def disk(path: str) -> Path:
    if not path.startswith("res://assets/art/") or ".." in path or "\\" in path:
        raise ValueError(f"Unbounded art reference: {path}")
    resolved = (ROOT / path.removeprefix("res://")).resolve()
    resolved.relative_to(ROOT)
    return resolved


def png_header(path: Path) -> tuple[int, int, int, int]:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n" or len(data) < 33 or data[12:16] != b"IHDR":
        raise ValueError(f"Native PNG header unavailable: {path}")
    width, height, depth, color, compression, filtering, interlace = struct.unpack(">IIBBBBB", data[16:29])
    if compression != 0 or filtering != 0 or interlace not in (0, 1):
        raise ValueError("Unsupported native PNG header")
    return width, height, depth, color


def write_new(path: Path, value: dict) -> str:
    data = (json.dumps(value, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    # Exclusive creation preserves every previous attempt; never replace it.
    with path.open("xb") as stream:
        stream.write(data)
    return hashlib.sha256(data).hexdigest()


def main() -> None:
    if OUTPUT.exists() or BUILD_RECEIPT.exists():
        raise FileExistsError("Preserve previous pending fixture/build receipt; use a new revision.")
    if not SOURCE.is_file() or not RECEIPT.is_file():
        raise FileNotFoundError("Root native S tool PNG and receipt must both exist before this builder runs.")
    if digest(ROOT / BASE_PATH) != BASE_SHA:
        raise ValueError("Literal59858 baseline changed")
    if png_header(SOURCE) != (200, 56, 8, 6):
        raise ValueError("S tool must be its original200x56 RGBA8 atlas, no fitting/rescale")
    receipt = json.loads(RECEIPT.read_text(encoding="utf-8"))
    tool_sha = digest(SOURCE)
    expected_rects = [[index * 40, 0, 40, 56] for index in range(5)]
    if receipt.get("png_sha256") != tool_sha:
        raise ValueError("S source PNG differs from its artwork receipt")
    if receipt.get("grip_primary") != [14, 32] or receipt.get("grip_secondary") != [14, 24] or receipt.get("working_edges") != EDGES:
        raise ValueError("S source receipt anchors differ from the root-authored contract")
    if [frame.get("rect") for frame in receipt.get("frames", [])] != expected_rects:
        raise ValueError("S source receipt must identify the five literal40x56 views")
    baseline = json.loads((ROOT / BASE_PATH).read_text(encoding="utf-8"))
    source_direction = baseline["directions"]["down"]
    if source_direction["duration_seconds"] != 0.475 or source_direction["contact_seconds"] != 0.190:
        raise ValueError("S475/190 baseline clock changed")
    clip = copy.deepcopy(source_direction["clip"])
    clip.update(dataset_id=DATASET, review_status="pending", rigid_trajectory="")
    if len(clip["frames"]) != 5:
        raise ValueError("Exactly five literal S body keys required")
    equipment = {}
    sources = {}
    for index, frame in enumerate(clip["frames"]):
        old_frame = source_direction["clip"]["frames"][index]
        for name in ("layers", "sockets", "palm_provenance", "start_phase"):
            if frame[name] != old_frame[name]:
                raise ValueError(f"Literal body evidence changed: K{index}/{name}")
        old_view = baseline["equipment"]["starter"][old_frame["tool"]["view_id"]]
        view_id = "south_" + KEYS[index]
        view = copy.deepcopy(old_view)
        view.update(id=f"{DATASET}_{view_id}", dataset_id=DATASET, review_status="pending",
                    path=resource(SOURCE), rect=expected_rects[index],
                    grip_primary=[14, 32], grip_secondary=[14, 24], working_edge=EDGES[index])
        # Segment partition, rotation, origin, depth and every body pixel stay
        # literal. This does not certify perspective, contact or the rig.
        if view.get("segments") != old_view.get("segments"):
            raise ValueError("Literal S equipment segment partition changed")
        frame["tool"]["view_id"] = view_id
        equipment[view_id] = view
        for layer in frame["layers"]:
            source_path = layer["path"]
            actual = digest(disk(source_path))
            if actual != baseline["source_hashes"].get(source_path):
                raise ValueError(f"S body source hash differs from59858: {source_path}")
            sources[source_path] = actual
    sources[resource(SOURCE)] = tool_sha
    idle = "res://assets/art/motion_v3/hero/idle/down.png"
    sources[idle] = digest(disk(idle))
    fixture = {
        "schema_version": 1, "dataset_id": DATASET, "actor": "hero", "family": "pickaxe",
        "direction": "down", "view_name": "S", "tier": "starter", "tier_index": 0,
        "review_status": "pending", "duration_seconds": 0.475, "contact_seconds": 0.190,
        "idle_path": idle, "clip": clip, "equipment": equipment, "source_hashes": sources,
        "scope": "Single S/starter optical composition candidate. Literal59858 body/rig metadata and new separate Lunavale tool projections. No fake family, tiers, Main approval or publication.",
        "provenance": {
            "body_profile_path": resource(ROOT / BASE_PATH), "body_profile_sha256": BASE_SHA,
            "tool_receipt_path": resource(RECEIPT), "tool_receipt_sha256": digest(RECEIPT),
            "identity": "Own Lunavale two narrow curved prongs: long main point and shorter curved counterpoint, no broad blade/adze/flange.",
            "literal_preservation": ["layers", "sockets", "palm_provenance", "start_phase", "contact_native", "tool.origin", "tool.rotation", "tool.visible", "tool.depth", "equipment.segments"],
        },
        "artistic_cycle_approval": False, "rig_approval": False, "approved_contact": False,
        "approved_for_isolated_Main_playtest": False, "approved_complete_family": False,
        "approved_for_metadata_promotion": False, "publication": False,
    }
    fixture_sha = write_new(OUTPUT, fixture)
    build = {"builder": resource(Path(__file__)), "builder_sha256": digest(Path(__file__)),
             "fixture_path": resource(OUTPUT), "fixture_sha256": fixture_sha,
             "base_profile_sha256": BASE_SHA, "source_hashes": sources,
             "source_count": len(sources), "tool_receipt_sha256": digest(RECEIPT),
             "PNG_edited": False, "engine_executed": False, "artistic_approval": False,
             "publication": False}
    write_new(BUILD_RECEIPT, build)
    print(json.dumps({"fixture": resource(OUTPUT), "sha256": fixture_sha,
                      "source_count": len(sources), "scope": "pending S/starter metadata only"}))


if __name__ == "__main__":
    main()
