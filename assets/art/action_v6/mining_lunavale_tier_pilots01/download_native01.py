"""Download original native artifacts byte-for-byte; never transform their content."""
from concurrent.futures import ThreadPoolExecutor, as_completed
from hashlib import sha256
import json
from pathlib import Path
import urllib.request

HERE = Path(__file__).resolve().parent
JOBS = {"east01": ("d0b98d73-92ae-46b2-9267-74cc97688be3", "e"),
        "south01": ("666eeda8-fdf9-4352-9521-7de2b6e5c89b", "s"),
        "north01": ("fd2eafb7-7be8-450b-951b-a0ce8284df5b", "n")}
pending = []
for job, (drawing, prefix) in JOBS.items():
    base = "https://api.pixellab.ai/mcp/pixel-tools/" + drawing + "/"
    pending.append((job, base + "recipe.json", HERE / job / "recipe_native01.json"))
    for tier in ("copper", "iron", "lunar"):
        view = prefix + "-" + tier
        out = HERE / job / "native_sources01" / view
        out.mkdir(parents=True, exist_ok=False)
        for name in ("full.png", "layers.npz", "animation.gif"):
            pending.append((job, base + "assets/" + view + "/" + name, out / name))
for _, _, target in pending:
    assert not target.exists(), target

def fetch(item):
    job, url, target = item
    request = urllib.request.Request(url, headers={"User-Agent": "Lunavale-native-artifact-review/1"})
    with urllib.request.urlopen(request, timeout=90) as response:
        data = response.read()
        status = response.status
        content_type = response.headers.get("Content-Type")
    assert status == 200 and len(data) > 0
    with target.open("xb") as file:
        file.write(data)
    assert target.read_bytes() == data
    return {"job": job, "url": url, "path": target.relative_to(HERE).as_posix(),
            "sha256": sha256(data).hexdigest(), "bytes": len(data),
            "HTTP_status": status, "content_type": content_type, "saved_verbatim": True}

records = []
with ThreadPoolExecutor(max_workers=9) as pool:
    futures = [pool.submit(fetch, item) for item in pending]
    for future in as_completed(futures):
        records.append(future.result())
records.sort(key=lambda record: record["path"])
receipt = {"scope": "Original byte downloads after three root-executed native drawings",
    "jobs": [{"job": job, "drawing_id": drawing, "views": [prefix+"-"+tier for tier in ("copper","iron","lunar")],
              "service_result_path": job+"/service_result01.json",
              "service_result_sha256": sha256((HERE/job/"service_result01.json").read_bytes()).hexdigest()}
             for job,(drawing,prefix) in JOBS.items()],
    "downloads": records, "downloaded_files": len(records),
    "native_operations_by_root": 3, "AI_generations": 0, "USD_actual": 0,
    "native_operations_by_download_author": 0, "engine_calls": 0,
    "images_reencoded_or_edited": False, "artistic_acceptance": False, "publication": False}
with (HERE / "download_receipt01.json").open("x", encoding="utf-8", newline="\n") as file:
    file.write(json.dumps(receipt, indent=2) + "\n")
print(json.dumps({"downloaded_files": len(records), "receipt_sha256": sha256((HERE/"download_receipt01.json").read_bytes()).hexdigest(),
                  "PNG_originals": [{"path": record["path"], "sha256": record["sha256"]}
                    for record in records if record["path"].endswith(".png")]}, indent=2))
