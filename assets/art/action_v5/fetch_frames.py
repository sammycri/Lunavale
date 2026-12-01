"""Download immutable PixelLab source frames. No image drawing/editing/resizing."""
import argparse
import concurrent.futures
import hashlib
import json
from pathlib import Path
import requests

parser = argparse.ArgumentParser()
parser.add_argument("url_pattern", help="Returned PixelLab URL containing {i}")
parser.add_argument("output", type=Path)
parser.add_argument("--count", type=int, required=True)
args = parser.parse_args()
args.output.mkdir(parents=True, exist_ok=True)

def fetch(index):
    url = args.url_pattern.replace("{i}", str(index))
    path = args.output / f"{index:02d}.png"
    if path.exists():
        raise FileExistsError(f"Source already exists: {path}")
    # PixelLab's supported download clients include requests; its CDN rejects
    # urllib's default User-Agent with403. No authentication workaround/header.
    response = requests.get(url, timeout=90)
    response.raise_for_status()
    blob = response.content
    if not blob.startswith(b"\x89PNG\r\n\x1a\n"):
        raise ValueError(f"Not a PNG: {url}")
    path.write_bytes(blob)
    return {"index": index, "path": str(path), "url": url,
            "sha256": hashlib.sha256(blob).hexdigest(), "bytes": len(blob)}

with concurrent.futures.ThreadPoolExecutor(max_workers=4) as executor:
    records = list(executor.map(fetch, range(args.count)))
(args.output / "downloads.json").write_text(
    json.dumps({"operation": "unmodified download", "frames": records}, indent=2),
    encoding="utf-8")
print(json.dumps({"downloaded": len(records), "output": str(args.output)}))
