"""Build a remaining starter view with explicit native artifact revision.

Reads PNG pixels for containment; never writes or transforms game artwork.
Each receipt frame declares its atlas slot, equipment_rect and local anchors.
"""
import argparse
import copy
import hashlib
import json
import math
import struct
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "assets/art"
BASE = ART / "action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json"
BASE_SHA = "59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec"
DIRECTIONS = {"up_right": "NE", "up_left": "NW", "left": "W", "right": "E"}
KEYS = ("load", "advance", "contact", "settle", "recover")


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def resource(path):
    return "res://" + path.resolve().relative_to(ROOT).as_posix()


def disk(path):
    if not isinstance(path, str) or not path.startswith("res://assets/art/") or ".." in path or "\\" in path:
        raise ValueError("Bounded art path required")
    result = (ROOT / path.removeprefix("res://")).resolve()
    result.relative_to(ART)
    return result


def rectangle(value):
    if not isinstance(value, list) or len(value) != 4 or any(type(v) is not int or v < 0 for v in value) or min(value[2:]) <= 0:
        raise ValueError("Integer positive rectangle required")
    return value


def anchor(value, size):
    if not isinstance(value, list) or len(value) != 2 or any(type(v) not in (int, float) or not math.isfinite(v) for v in value):
        raise ValueError("Finite local anchor pair required")
    if not (0 <= value[0] < size[0] and 0 <= value[1] < size[1]):
        raise ValueError("Anchor lies outside local equipment rectangle")
    return value


def build(folder, direction, source_revision=1):
    if type(source_revision) is not int or not 1 <= source_revision <= 99:
        raise ValueError("Native source revision must be1..99")
    if direction not in DIRECTIONS:
        raise ValueError("Only remaining NE/NW/W/E starter directions are accepted")
    dataset = "BL01105_" + DIRECTIONS[direction] + "_Lunavale_starter01"
    prefix = DIRECTIONS[direction].lower()
    folder = folder.resolve()
    folder.relative_to(ART / "action_v6")
    if not folder.is_dir():
        raise ValueError("Existing authored candidate folder required")
    output = folder / "fixture_pending01.json"
    receipt_output = folder / "fixture_pending01_build_receipt.json"
    if output.exists() or output.is_symlink() or receipt_output.exists() or receipt_output.is_symlink():
        raise FileExistsError("Use a new revision; never overwrite fixture or receipt")
    if digest(BASE) != BASE_SHA:
        raise ValueError("Literal body baseline changed")
    receipt_path = folder / ("tool01/receipt%02d.json" % source_revision)
    source = folder / ("tool01/source%02d.png" % source_revision)
    source_sha, receipt_sha = digest(source), digest(receipt_path)
    receipt = json.loads(receipt_path.read_text(encoding="utf-8"))
    png = source.read_bytes()
    if png[:16] != b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR" or struct.unpack(">IIBB", png[16:26]) != (200, 56, 8, 6):
        raise ValueError("Native 200x56 RGBA8 PNG atlas required")
    if receipt.get("png_sha256") != source_sha or not isinstance(receipt.get("frames"), list) or len(receipt["frames"]) != 5:
        raise ValueError("Receipt must bind PNG and five per-key records")
    if receipt.get("direction", direction) != direction:
        raise ValueError("Receipt direction differs from requested view")
    with Image.open(source) as native:
        native.load()
        if native.mode != "RGBA" or native.size != (200, 56):
            raise ValueError("Native RGBA pixels required without conversion")
        alpha = native.getchannel("A")
        baseline = json.loads(BASE.read_text(encoding="utf-8"))
        literal = baseline["directions"][direction]
        clip = copy.deepcopy(literal["clip"])
        clip.update(dataset_id=dataset, review_status="pending", rigid_trajectory="")
        equipment, sources, containment = {}, {}, []
        for index, (key, frame) in enumerate(zip(KEYS, clip["frames"], strict=True)):
            declared = receipt["frames"][index]
            if not isinstance(declared, dict) or declared.get("index") != index:
                raise ValueError("Five ordered per-key receipt frames required")
            slot = [index * 40, 0, 40, 56]
            if rectangle(declared.get("rect")) != slot:
                raise ValueError("Receipt slot must be literal 40x56 atlas region")
            original = literal["clip"]["frames"][index]
            base_view = baseline["equipment"]["starter"][original["tool"]["view_id"]]
            rect = rectangle(declared.get("equipment_rect"))
            if rect != [index * 40, 0, *base_view["rect"][2:]]:
                raise ValueError("Per-key equipment size must equal literal baseline geometry")
            anchors = {name: anchor(declared.get(name), rect[2:]) for name in ("grip_primary", "grip_secondary", "working_edge")}
            if any(anchors[name] != base_view[name] for name in ("grip_primary", "grip_secondary")):
                raise ValueError("Per-key grips must retain their literal baseline geometry")
            bbox = alpha.crop((slot[0], 0, slot[0] + 40, 56)).getbbox()
            if bbox is None or not (0 <= bbox[0] < bbox[2] <= rect[2] and 0 <= bbox[1] < bbox[3] <= rect[3]):
                raise ValueError("All nontransparent art must lie inside its equipment rectangle")
            rgba_sha = hashlib.sha256(native.crop((slot[0], 0, slot[0] + 40, 56)).tobytes()).hexdigest()
            if "RGBA_sha256" in declared and declared["RGBA_sha256"] != rgba_sha:
                raise ValueError("Receipt RGBA slot hash differs from native pixels")
            view_id = prefix + "_" + key
            view = copy.deepcopy(base_view)
            view.update(id=dataset + "_" + key, dataset_id=dataset, review_status="pending", path=resource(source), rect=rect, **anchors)
            if view.get("segments") != base_view.get("segments") or view["scale_height"] != base_view["scale_height"]:
                raise ValueError("Literal segments or scale changed")
            frame["tool"]["view_id"] = view_id
            expected_frame = copy.deepcopy(original)
            expected_frame["tool"]["view_id"] = view_id
            if frame != expected_frame:
                raise ValueError("Body/rig/rotation/depth/provenance metadata changed")
            equipment[view_id] = view
            containment.append(dict(index=index, equipment_rect=rect, native_slot_bbox=list(bbox), RGBA_sha256=rgba_sha, alpha_threshold="any alpha > 0", grips=anchors))
            for layer in frame["layers"]:
                path = layer["path"]
                actual = digest(disk(path))
                if actual != baseline["source_hashes"][path]:
                    raise ValueError("Literal body PNG changed")
                sources[path] = actual
    sources[resource(source)] = source_sha
    idle = "res://assets/art/motion_v3/hero/idle/" + direction + ".png"
    sources[idle] = digest(disk(idle))
    frozen = {resource(BASE): BASE_SHA, resource(receipt_path): receipt_sha, **sources}
    if any(digest(disk(path)) != sha for path, sha in frozen.items()):
        raise ValueError("An input changed while reading; no outputs written")
    fixture = dict(schema_version=1, dataset_id=dataset, actor="hero", family="pickaxe", direction=direction,
                   tier="starter", tier_index=0, review_status="pending", duration_seconds=literal["duration_seconds"],
                   contact_seconds=literal["contact_seconds"], idle_path=idle, clip=clip, equipment=equipment, source_hashes=sources,
                   provenance=dict(body_profile_path=resource(BASE), body_profile_sha256=BASE_SHA,
                                   tool_receipt_path=resource(receipt_path), tool_receipt_sha256=receipt_sha),
                   scope="One own remaining starter projection; literal body, rig, per-key grips and segments. No production changes.",
                   artistic_cycle_approval=False, rig_approval=False, approved_contact=False,
                   approved_for_isolated_Main_playtest=False, approved_complete_family=False, publication=False)
    text = json.dumps(fixture, ensure_ascii=False, indent=2) + "\n"
    build_receipt = dict(builder=resource(Path(__file__)), builder_sha256=digest(Path(__file__)),
                         fixture_path=resource(output), fixture_sha256=hashlib.sha256(text.encode("utf-8")).hexdigest(),
                         base_sha256=BASE_SHA, input_hashes=frozen, source_hashes=sources, per_key_containment=containment,
                         PNG_edited=False, PNG_inspection="Pillow read only; no transform/save", engine_executed=False, publication=False)
    with output.open("x", encoding="utf-8", newline="\n") as stream:
        stream.write(text)
    with receipt_output.open("x", encoding="utf-8", newline="\n") as stream:
        stream.write(json.dumps(build_receipt, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps(build_receipt))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path)
    parser.add_argument("direction", choices=list(DIRECTIONS))
    parser.add_argument("--source-revision", type=int, choices=range(1, 100), default=1, metavar="1..99")
    args = parser.parse_args()
    build(ROOT / args.folder, args.direction, args.source_revision)
