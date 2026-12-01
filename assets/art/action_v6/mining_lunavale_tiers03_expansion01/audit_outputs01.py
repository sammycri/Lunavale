"""Inspect real verbatim PixelLab outputs and write contracts/witness/handoff only.

No renderer, service, engine, raster write, PNG modification or artistic approval.
All pixel arrays are reads of originals; path support is coordinate arithmetic.
"""
from collections import deque
from hashlib import sha256
import json
from pathlib import Path
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "project.godot").is_file())
TIERS = ("copper", "iron", "lunar")
CANONICAL = {"SE": "down_right", "SW": "down_left", "W": "left", "NW": "up_left", "NE": "up_right"}


def load(p):
    return json.loads(Path(p).read_text(encoding="utf-8-sig"))


def digest(p):
    return sha256(Path(p).read_bytes()).hexdigest()


def local(p):
    return ROOT / str(p).removeprefix("res://")


def ref(p):
    return {"path": p.relative_to(ROOT).as_posix(), "sha256": digest(p)}


def save(p, value):
    with p.open("x", encoding="utf-8", newline="\n") as target:
        target.write(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def pixels(p):
    with Image.open(p) as image:
        return np.array(image.convert("RGBA"))


def rgba(value):
    return tuple(bytes.fromhex(value.removeprefix("#"))) + (255,)


def mask(a, color):
    return np.all(a == color, axis=2)


def bbox(a):
    y, x = np.where(a)
    return [int(x.min()), int(y.min()), int(x.max()) + 1, int(y.max()) + 1] if len(x) else None


def components(a):
    remain = set(map(tuple, np.argwhere(a)))
    count = 0
    while remain:
        count += 1
        todo = deque([remain.pop()])
        while todo:
            y, x = todo.popleft()
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    q = y + dy, x + dx
                    if q in remain:
                        remain.remove(q)
                        todo.append(q)
    return count


def line_support(a, b):
    x, y = a
    ex, ey = b
    dx, dy = abs(ex - x), -abs(ey - y)
    sx, sy = (1 if x < ex else -1), (1 if y < ey else -1)
    err = dx + dy
    while True:
        yield x, y
        if (x, y) == (ex, ey):
            break
        step = 2 * err
        if step >= dy:
            err += dy
            x += sx
        if step <= dx:
            err += dx
            y += sy


def main():
    bindings_path = HERE / "source_bindings01.json"
    bindings = load(bindings_path)
    if [b['direction'] for b in bindings['sources']] != list(CANONICAL):
        raise ValueError('Expected exactly five authored directions in pinned order')
    preflight_path = HERE / "preflight01.json"
    preflight = load(preflight_path)
    output_paths = [HERE / "native_witness01.json", HERE / "production_handoff01.json"]
    output_paths += [HERE / d / "contract01.json" for d in CANONICAL]
    if any(p.exists() for p in output_paths):
        raise ValueError("Refusing to overwrite final audit JSONs")
    checks, views, contracts = [], [], []
    frozen = {}
    downloads = {}

    def check(name, test, **detail):
        checks.append({"name": name, "passed": bool(test), **detail})

    def freeze(p, expected=None):
        actual = digest(p)
        if expected is not None and actual != expected:
            raise ValueError("Frozen input hash mismatch: " + str(p))
        frozen[p] = actual

    freeze(bindings_path)
    freeze(preflight_path)
    for key in ("starter_gate", "starter_manifest", "expansion_gate"):
        freeze(local(bindings[key]["path"]), bindings[key]["sha256"])
    if load(local(bindings['expansion_gate']['path']))['approved_for_tier_expansion'] is not True:
        raise ValueError('Pinned nine-source visual gate does not permit five-direction authorship')
    for b in bindings["sources"]:
        for key in ("fixture", "native_recipe", "native_png", "candidate_recipe", "service_call"):
            freeze(local(b[key]["path"]), b[key]["sha256"])
        d = b["direction"]
        receipt_path = HERE / d / "download_receipt01.json"
        freeze(receipt_path)
        receipt = load(receipt_path)
        if receipt["direction"] != d or receipt["native_operations"] != 1 or receipt["AI_generations"] != 0:
            raise ValueError("Unexpected service accounting: " + d)
        for item in receipt["downloads"]:
            p = local(item["path"])
            if p in downloads or not item["saved_verbatim"] or item["HTTP_status"] != 200:
                raise ValueError("Duplicate or unsuccessful verbatim download")
            freeze(p, item["sha256"])
            if p.stat().st_size != item["bytes"]:
                raise ValueError("Downloaded size mismatch")
            downloads[p] = item
        native_path = HERE / d / "recipe_native01.json"
        if native_path not in downloads:
            raise ValueError("Missing native recipe receipt")
        native = load(native_path)
        authored = load(local(b["candidate_recipe"]["path"]))
        check(d + " actual native scene literal", native["scene"] == authored["scene"])
        for field in ("canvas", "frame_count", "columns", "durations_ms"):
            check(d + " native job " + field, native["job"][field] == authored["job"][field])
        check(d + ' actual native view order', [v['id'] for v in native['job']['views']] == [v['id'] for v in authored['job']['views']])
        fixture = load(local(b["fixture"]["path"]))
        original_recipe = load(local(b["native_recipe"]["path"]))
        check(d + " fixture canonical direction", fixture["direction"] == CANONICAL[d])
        check(d + " body clip literal binding", b["clip_literal"] == fixture["clip"])
        check(d + " equipment literal binding", b["equipment_contract_literal"] == fixture["equipment"])
        for p, expected in fixture["source_hashes"].items():
            freeze(local(p), expected)
        width, height = b["native_canvas"]
        palette = authored["scene"]["palette"]
        ink = rgba(palette["ink"])
        wood_colors = [rgba(palette[k]) for k in ("wood_dark", "wood_mid", "wood_light")]
        old_metal = [rgba(original_recipe["scene"]["palette"][k]) for k in ("steel_dark", "steel_mid", "steel_light")]
        contract = {
            "direction": CANONICAL[d], "direction_name": d,
            "fixture": b["fixture"]["path"], "fixture_sha256": b["fixture"]["sha256"],
            "revision": 3, "source_refs": {}, "slot": [width, height],
            "atlas_each_view": [width * 5, height],
            "views": [s["native_view_id"] for s in b["intended_material_sources"]],
            "tiers": list(TIERS), "keys": [],
            "native_transport_ms": native["job"]["durations_ms"],
            "gameplay_duration_contact_ms": [round(fixture["duration_seconds"] * 1000), round(fixture["contact_seconds"] * 1000)],
            "palette": palette, "allowed_changes": "Authored internal metal color planes only; exact alpha, wood, ink, anchors, edge, body and assembly contract.",
            "mask_implementation": "Single native tool layer; no collar, overlay raster, added body or local renderer.",
            "model_not_native_output": False,
            "postraster_and_artistic_QA_pending": True, "publication": False,
        }
        source_sheet = pixels(local(b["native_png"]["path"]))
        check(d + ' original source full slot dimensions', source_sheet.shape == (height, width * 5, 4))
        check(d + ' three unique planned material views', len(b['intended_material_sources']) == 3 and {v['tier'] for v in b['intended_material_sources']} == set(TIERS) and len({v['native_view_id'] for v in b['intended_material_sources']}) == 3)
        for material in b["intended_material_sources"]:
            tier, view_id = material["tier"], material["native_view_id"]
            folder = HERE / d / "native_sources01" / view_id
            png, npz, gif = [folder / name for name in ("full.png", "layers.npz", "animation.gif")]
            if any(p not in downloads for p in (png, npz, gif)):
                raise ValueError("Missing real native view outputs: " + view_id)
            sheet = pixels(png)
            check(view_id + " real atlas dimensions", sheet.shape == (height, width * 5, 4))
            if sheet.shape != (height, width * 5, 4):
                raise ValueError("Bad real atlas shape")
            with np.load(npz, allow_pickle=False) as archive:
                check(view_id + " NPZ tool only", archive.files == ["tool"])
                if archive.files != ["tool"]:
                    raise ValueError("Unexpected native layers")
                tool = archive["tool"]
            check(view_id + " NPZ five RGBA8 frames", tool.dtype == np.uint8 and tool.shape == (5, height, width, 4))
            if tool.shape != (5, height, width, 4):
                raise ValueError("Bad real layer shape")
            allowed = {rgba(v) for k, v in palette.items() if k == "ink" or k.startswith("wood_") or k.startswith(tier + "_")}
            check(view_id + " actual opaque palette", set(map(tuple, sheet[sheet[:, :, 3] > 0])) <= allowed)
            check(view_id + " hard alpha", set(np.unique(sheet[:, :, 3])) <= {0, 255})
            frames = []
            for key, body_frame in enumerate(fixture["clip"]["frames"]):
                eq_id = body_frame["tool"]["view_id"]
                original = fixture["equipment"][eq_id]
                x, y, w, h = original["rect"]
                src = pixels(local(original["path"]))[y:y+h, x:x+w]
                actual_full = sheet[:, key * width:(key + 1) * width]
                actual = actual_full[:h, :w]
                source_full = source_sheet[:, key * width:(key + 1) * width]
                if src.shape != actual.shape:
                    raise ValueError("Literal crop shape incompatible")
                prefix = view_id + " K" + str(key)
                alpha, actual_alpha = src[:, :, 3] > 0, actual[:, :, 3] > 0
                check(prefix + " NPZ exact actual PNG", np.array_equal(tool[key], actual_full))
                check(prefix + " full slot alpha exact starter", np.array_equal(source_full[:, :, 3], actual_full[:, :, 3]))
                check(prefix + " full slot ink exact starter", np.array_equal(mask(source_full, ink), mask(actual_full, ink)))
                full_wood = np.any(np.stack([mask(source_full, c) for c in wood_colors]), axis=0)
                actual_full_wood = np.any(np.stack([mask(actual_full, c) for c in wood_colors]), axis=0)
                check(prefix + " full slot wood exact", np.array_equal(full_wood, actual_full_wood) and np.array_equal(source_full[full_wood], actual_full[full_wood]))
                crop_support = np.zeros((height, width), dtype=bool)
                crop_support[:h, :w] = True
                check(prefix + " full slot alpha inside literal crop", not np.any((actual_full[:, :, 3] > 0) & ~crop_support))
                check(prefix + " alpha exact starter", np.array_equal(alpha, actual_alpha))
                check(prefix + " ink exact starter", np.array_equal(mask(src, ink), mask(actual, ink)))
                wood = np.any(np.stack([mask(src, c) for c in wood_colors]), axis=0)
                actual_wood = np.any(np.stack([mask(actual, c) for c in wood_colors]), axis=0)
                check(prefix + " wood exact RGBA and support", np.array_equal(wood, actual_wood) and np.array_equal(src[wood], actual[wood]))
                metal = np.any(np.stack([mask(src, c) for c in old_metal]), axis=0)
                check(prefix + " material occupies original metal only", np.array_equal(metal, actual_alpha & ~actual_wood & ~mask(actual, ink)))
                check(prefix + " alpha bbox literal", bbox(alpha) == bbox(actual_alpha))
                check(prefix + " components literal", components(alpha) == components(actual_alpha))
                check(prefix + " clear native crop border", not actual_alpha[0].any() and not actual_alpha[-1].any() and not actual_alpha[:, 0].any() and not actual_alpha[:, -1].any())
                for field in ("grip_primary", "grip_secondary", "working_edge"):
                    px, py = original[field]
                    check(prefix + " " + field + " actual original opaque", bool(alpha[py, px]) and bool(actual_alpha[py, px]))
                check(prefix + " tail rows literal", bbox(alpha)[3] - 1 - original["grip_primary"][1] == bbox(actual_alpha)[3] - 1 - original["grip_primary"][1])
                if "segments" in original:
                    coverage = np.zeros_like(alpha)
                    for segment in original["segments"]:
                        sx, sy, sw, sh = segment["rect"]
                        coverage[sy:sy+sh, sx:sx+sw] = True
                    check(prefix + " actual alpha inside literal segments", not np.any(actual_alpha & ~coverage))
                pose = authored["scene"]["views"][view_id]["frames"][key]
                mark = authored["scene"]["views"][view_id]["poses"][pose]["tool"]["draw"][-1]
                support = set()
                for a, bpt in zip(mark["points"], mark["points"][1:]):
                    support.update(line_support(a, bpt))
                fy, fx = np.where(mask(actual, rgba(palette[mark["color"]])))
                actual_support = set(zip(map(int, fx), map(int, fy)))
                check(prefix + " authored internal plane support exact", actual_support == support)
                check(prefix + " new plane inside original metal", all(metal[py, px] for px, py in actual_support))
                if key == 3 and d != "NE":
                    check(prefix + " contact settle same raster", np.array_equal(actual_full, sheet[:, 2 * width:3 * width]))
                elif key == 3:
                    check(prefix + ' authored northeast distinct settle preserved', pose == 'settle' and not np.array_equal(actual_full, sheet[:, 2 * width:3 * width]))
                eq_literal = {
                    "key": key, "view_id": eq_id,
                    "equipment_id": original["id"], "equipment_dataset_id": original["dataset_id"],
                    "source": original["path"],
                    **{field: original[field] for field in ("rect", "grip_primary", "grip_secondary", "working_edge", "scale_height")},
                    "segments_present": "segments" in original, "segments_literal": original.get("segments"),
                    "tool_literal": body_frame["tool"], "sockets_literal": body_frame["sockets"],
                    "source_crop_bbox_local_exclusive": bbox(alpha),
                    "alpha_last_row_after_primary": bbox(alpha)[3] - 1 - original["grip_primary"][1],
                }
                contract["keys"].append({
                    "tier": tier, "revision": 3, "material_dataset_id": material["material_dataset_id"],
                    "key": key, "native_view_id": view_id, "pose": pose,
                    "starter_equipment_literal": eq_literal, "body_frame_literal": body_frame,
                    "guard": {"equipment_literal": original, "body_tool_transform_literal": body_frame["tool"], "body_sockets_literal": body_frame["sockets"], "alpha_literal_required": True, "working_edge_and_projected_reach_unchanged_required": True, "body_clearance_approved": False},
                    "source": "res://" + png.relative_to(ROOT).as_posix(), "source_sha256": digest(png),
                    "source_rect": [key * width, 0, w, h],
                    "internal_plane_operation": mark,
                })
                frames.append({
                    "key": key, "view_id": eq_id, "rect": original["rect"],
                    "grip_primary": original["grip_primary"], "grip_secondary": original["grip_secondary"],
                    "working_edge": original["working_edge"], "segments_present": "segments" in original,
                    "crop_RGBA_sha256": sha256(actual.tobytes()).hexdigest(),
                    "alpha_sha256": sha256(actual_alpha.tobytes()).hexdigest(),
                    "new_alpha_pixels": int(np.sum(actual_alpha & ~alpha)),
                    "removed_alpha_pixels": int(np.sum(alpha & ~actual_alpha)),
                    "opaque_pixels": int(actual_alpha.sum()), "components": components(actual_alpha),
                    "internal_plane_pixels": len(actual_support), "anchor_metal_RGBA_not_claimed_equal": True,
                })
            views.append({
                "view": view_id, "tier": tier, "revision": 3, "direction": CANONICAL[d],
                "material_dataset_id": material["material_dataset_id"],
                "PNG_path": "res://" + png.relative_to(ROOT).as_posix(), "PNG_sha256": digest(png),
                "NPZ_path": "res://" + npz.relative_to(ROOT).as_posix(), "NPZ_sha256": digest(npz),
                "GIF_path": "res://" + gif.relative_to(ROOT).as_posix(), "GIF_sha256": digest(gif),
                "frames": frames,
            })
        assert len(contract["keys"]) == 15
        contract["source_refs"] = {p.relative_to(ROOT).as_posix(): value for p, value in frozen.items() if p not in downloads or HERE / d in p.parents}
        contracts.append((HERE / d / "contract01.json", contract))
    check('fifteen actual sources and seventy-five explicit bindings', len(views) == 15 and sum(len(v['frames']) for v in views) == 75)
    for p, expected in frozen.items():
        check("input unchanged after " + p.relative_to(ROOT).as_posix(), digest(p) == expected)
    for p, contract in contracts:
        save(p, contract)
    witness_path = HERE / "native_witness01.json"
    result = {
        "scope": "Actual native byte witness only; not independent QA, material identity, composition, rig or publication approval.",
        "date": "2026-10-24", "auditor_sha256": digest(__file__),
        "source_bindings_sha256": digest(bindings_path), "preflight_sha256": digest(preflight_path),
        "download_receipts": [ref(HERE / d / "download_receipt01.json") for d in CANONICAL],
        "contracts": [ref(p) for p, _ in contracts], "checks": checks,
        "passed": sum(c["passed"] for c in checks), "failed": sum(not c["passed"] for c in checks),
        "views": views, "view_count": len(views), "binding_count": sum(len(v["frames"]) for v in views),
        "source_PNGs_modified": False, "local_raster_rendering": False, "engine_calls": 0,
        "material_identity_final": False, "tier_expansion": False, "publication": False,
    }
    save(witness_path, result)
    refs = [ref(p) for p in frozen]
    refs += [ref(Path(__file__)), ref(witness_path)] + [ref(p) for p, _ in contracts]
    handoff = {
        "schema": "mining_lunavale_tier03_expansion_native_production_handoff01", "date": "2026-10-24",
        "scope": "Fifteen actual SE/SW/W/NW/NE native candidate sources and75 literal body/equipment bindings. Independent byte gate and composition/art approval pending.",
        "revision": 3, "jobs": [{"folder": d, "direction": CANONICAL[d], "drawing_id": load(HERE / d / "download_receipt01.json")["drawing_id"], "contract": ref(HERE / d / "contract01.json"), "native_recipe": ref(HERE / d / "recipe_native01.json"), "download_receipt": ref(HERE / d / "download_receipt01.json")} for d in CANONICAL],
        "refs": refs, "witness_failed": result["failed"], "view_count": 15, "binding_count": 75,
        "source_PNGs_modified": False, "native_operations": 5, "AI_generations": 0,
        "independent_bytes_gate_pending": True, "artistic_approval": False,
        "tier_expansion": False, "publication": False,
    }
    save(HERE / "production_handoff01.json", handoff)
    print(json.dumps({"passed": result["passed"], "failed": result["failed"], "views": len(views), "bindings": result["binding_count"], "witness_sha256": digest(witness_path), "handoff_sha256": digest(HERE / "production_handoff01.json"), "failed_checks": [c for c in checks if not c["passed"]]}, indent=2))
    return 1 if result["failed"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
