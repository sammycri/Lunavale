"""Recover observed completed jobs by ID; never submit a generation or edit pixels.

Run after saving get_character to character_latest.txt. Existing raw files are
reused by recorded URL and SHA, rather than silently replaced after a crash.
The only crop is an atlas rectangle shared by every frame, and requires an
exact neutral reference match plus transparent margins across all nine frames.
"""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import re
import sys

from PIL import Image
import requests

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]
MOTION_DIRECTIONS = {
    "south": "down", "south-east": "down_right", "east": "right",
    "north-east": "up_right", "north": "up", "north-west": "up_left",
    "west": "left", "south-west": "down_left",
}


def recover(selection, raw_job_urls=False):
    assert re.fullmatch(r"[a-z-]+(?:/retry_[0-9]{2})?", selection), "Explicit safe direction/attempt required"
    direction = selection.split("/")[0]
    assert direction in MOTION_DIRECTIONS and direction != "east"
    directory = HERE / selection
    request = json.loads((directory / "request.json").read_text(encoding="utf-8-sig"))
    receipt = json.loads((directory / "receipt.json").read_text(encoding="utf-8-sig"))
    receipt_text = "\n".join(item["text"] for item in receipt["content"] if item["type"] == "text")
    job_id = re.search(r"job_ids: " + re.escape(direction) + r"=([0-9a-f-]+)", receipt_text)[1]
    if raw_job_urls:
        # Explicit alternate read API, using the exact completed result receipt.
        # This is never a new generation or an automatic missing-source repair.
        result = json.loads((directory / "result_receipt.json").read_text(encoding="utf-8"))
        details = "\n".join(item["text"] for item in result["content"] if item["type"] == "text")
        assert "status: completed" in details and "job_id: " + job_id in details and "frames: 9" in details
        match = re.search(r"download: (https:\S+\?index=0)", details)
        if not match:
            raise RuntimeError("Completed raw-job download URL is required")
        url_template = match[1].removesuffix("index=0") + "index={i}"
    else:
        character = (HERE / "character_latest.txt").read_text(encoding="utf-8-sig")
        section = re.search(r"^  " + re.escape(request["animation_name"]) + r" —[^\n]*\n(.*?)(?=^  [^ ]|\Z)", character, re.M | re.S)
        if not section:
            raise RuntimeError(f"No completed animation section for {direction}; do not regenerate: {job_id}")
        match = re.search(r"^    " + re.escape(direction) + r": (https:\S+) \(i=0\.\.8\)", section[1], re.M)
        if not match:
            raise RuntimeError(f"No completed nine-frame URL for {direction}; preserve job: {job_id}")
        url_template = match[1]
    source_dir = directory / "source_frames"
    source_dir.mkdir(exist_ok=True)
    previous = json.loads((directory / "downloads.json").read_text()) if (directory / "downloads.json").exists() else {}
    previous_by_name = {frame["path"]: frame for frame in previous.get("frames", [])}

    def fetch(index):
        path = source_dir / f"{index:02}.png"
        url = url_template.replace("{i}", str(index))
        if path.exists():
            payload = path.read_bytes()
            if path.name in previous_by_name:
                assert hashlib.sha256(payload).hexdigest() == previous_by_name[path.name]["sha256"]
        else:
            response = requests.get(url, timeout=(15, 60))
            response.raise_for_status()
            payload = response.content
            path.write_bytes(payload)
        with Image.open(path) as image:
            image.load()
            assert image.mode == "RGBA", (direction, index, image.mode)
            return {"path": path.name, "url": url, "sha256": hashlib.sha256(payload).hexdigest(),
                    "canvas": list(image.size), "alpha_bbox": image.getchannel("A").getbbox(),
                    "opaque_pixels": sum(a > 0 for a in image.getchannel("A").tobytes())}

    with ThreadPoolExecutor(max_workers=4) as workers:
        frames = list(workers.map(fetch, range(9)))
    downloads = {"job_id": job_id, "pixel_operations": "None; original response bytes", "frames": frames}
    (directory / "downloads.json").write_text(json.dumps(downloads, indent=2), encoding="utf-8")
    context_path = HERE / "neutral_context.json"
    context = json.loads(context_path.read_text(encoding="utf-8-sig"))
    for source, expected in context["sources"].items():
        assert hashlib.sha256((PROJECT / source.removeprefix("res://")).read_bytes()).hexdigest() == expected, "Merged idle metadata changed; recapture context explicitly"
    neutral = context["directions"][direction]
    reference_path = PROJECT / neutral["path"].removeprefix("res://")
    assert hashlib.sha256(reference_path.read_bytes()).hexdigest() == neutral["source_sha256"]
    assert neutral["rect"] == [0, 0, 64, 64], "Neutral reference needs explicit non-full-canvas handling"
    reference = Image.open(reference_path).convert("RGBA")
    images = [Image.open(source_dir / frame["path"]).convert("RGBA") for frame in frames]
    assert all(image.size == images[0].size for image in images), "No framewise canvas normalization"
    width, height = images[0].size
    # One possible padding position shared by the entire clip. Ignore RGB under
    # alpha zero: it has no visible identity or registration significance.
    positions = []
    for top in range(height - 64 + 1):
        for left in range(width - 64 + 1):
            if any(images[0].getpixel((x + left, y + top))[3] != reference.getpixel((x, y))[3]
                   or (reference.getpixel((x, y))[3] and images[0].getpixel((x + left, y + top)) != reference.getpixel((x, y)))
                   for y in range(64) for x in range(64)):
                continue
            bbox = images[0].getchannel("A").getbbox()
            if bbox and bbox[0] >= left and bbox[1] >= top and bbox[2] <= left + 64 and bbox[3] <= top + 64:
                positions.append([left, top])
    assert len(positions) == 1, (direction, "Neutral reference registration is not uniquely exact", positions)
    left, top = positions[0]
    outside = []
    for index, image in enumerate(images):
        bbox = image.getchannel("A").getbbox()
        if bbox and (bbox[0] < left or bbox[1] < top or bbox[2] > left + 64 or bbox[3] > top + 64):
            outside.append(index)
    terminal_alpha_differences = sum(a != b for a, b in zip(images[0].getchannel("A").tobytes(), images[8].getchannel("A").tobytes()))
    terminal_visible_differences = sum(images[0].getpixel((x, y)) != images[8].getpixel((x, y))
                                       for y in range(height) for x in range(width)
                                       if images[0].getpixel((x, y))[3] or images[8].getpixel((x, y))[3])
    audit = {"direction": direction, "reference": "res://" + reference_path.relative_to(PROJECT).as_posix(),
             "reference_sha256": hashlib.sha256(reference_path.read_bytes()).hexdigest(),
             "neutral_reference_visible_rgba_and_alpha_match": positions,
             "proposed_common_rect": [left, top, 64, 64], "frames_with_alpha_outside": outside,
             "all_frames_same_canvas": True, "pixel_edits": False,
             "inherited_constant_registration_offset": neutral["registration_offset"],
             "neutral_context_sha256": hashlib.sha256(context_path.read_bytes()).hexdigest(),
             "generated_terminal_alpha_differences": terminal_alpha_differences,
             "generated_terminal_visible_rgba_differences": terminal_visible_differences,
             "closing_policy": "Use exact neutral source00 at end; generated08 preserved for review, unused in candidate"}
    (directory / "registration_audit.json").write_text(json.dumps(audit, indent=2), encoding="utf-8")
    if outside:
        raise RuntimeError(f"Cannot use common64px crop for {direction}; frames {outside}; preserve sources, review without normalizing")
    clip_frames = []
    for index in list(range(8)) + [0]:
        path = source_dir / f"{index:02}.png"
        clip_frames.append({"path": "res://" + path.relative_to(PROJECT).as_posix(), "rect": [left, top, 64, 64],
                            "pivot": neutral["pivot"], "registration_offset": neutral["registration_offset"], "hand": [32, 42], "hand_authored": False})
    candidate = {"review_status": "candidate_temporal_review_pending", "dataset_id": "hero_dash_v5_" + selection.replace("/", "_").replace("-", "_") + "_01",
                 "direction": direction, "motion_direction": MOTION_DIRECTIONS[direction],
                 "clip": {"fps": 30, "frames": clip_frames},
                 "provenance": {"source_job": job_id, "source_frames_unchanged": True, "scale_height": neutral["scale_height"],
                                "registration_policy": "One unchanged constant offset inherited from the actual merged production idle, never a per-frame compensation",
                                "registration_offset": neutral["registration_offset"],
                                "neutral_context_sha256": hashlib.sha256(context_path.read_bytes()).hexdigest(),
                                "common_crop": [left, top, 64, 64], "registration_audit": "registration_audit.json",
                                "timing_status": "All generated action poses are shown for art review; controller phase_starts not yet authored"}}
    (directory / "candidate.json").write_text(json.dumps(candidate, indent=2), encoding="utf-8")
    print(json.dumps({"direction": direction, "selection": selection, "job": job_id, "frames": len(frames), "canvas": [width, height],
                      "common_crop": [left, top, 64, 64], "reference_exact": True, "alpha_outside": outside}))


if __name__ == "__main__":
    raw_job_urls = "--raw-job-urls" in sys.argv
    for selection in sys.argv[1:]:
        if selection != "--raw-job-urls":
            recover(selection, raw_job_urls=raw_job_urls)
