"""Recover the existing paid/included job; never generate or modify pixels."""
import hashlib
from io import BytesIO
import json
from pathlib import Path
from PIL import Image
import requests

HERE=Path(__file__).resolve().parent
URL="https://api.pixellab.ai/mcp/images/889a07b7-642b-4e66-8297-0a6b9872fd55/download"
path=HERE/"source_original.png"
if not path.exists():
    response=requests.get(URL,timeout=(15,60))
    response.raise_for_status()
    payload=response.content
    image=Image.open(BytesIO(payload)); image.load()
    assert image.format=="PNG" and image.size==(40,40), (image.format,image.size)
    path.write_bytes(payload)
else:
    payload=path.read_bytes()
image=Image.open(path).convert("RGBA")
alpha=image.getchannel("A")
manifest={"job_id":"889a07b7-642b-4e66-8297-0a6b9872fd55","asset_id":"672e7ceb-2075-540c-9634-78ae8213ee7d","url":URL,
          "source":"source_original.png","sha256":hashlib.sha256(payload).hexdigest(),"bytes":len(payload),"canvas":list(image.size),
          "alpha_bbox_ltrb":alpha.getbbox(),"visible_pixels":sum(a>0 for a in alpha.tobytes()),
          "visible_colors":len({pixel for pixel in image.get_flattened_data() if pixel[3]}),
          "pixel_operations":"None; original server PNG bytes, no crop/scale/palette/position edits", "included_generations_charged":1,"usd":0}
if (HERE/"source_manifest.json").exists():
    old=json.loads((HERE/"source_manifest.json").read_text(encoding="utf-8"))
    assert old["sha256"]==manifest["sha256"], "Existing source changed; do not replace or regenerate"
(HERE/"source_manifest.json").write_text(json.dumps(manifest,indent=2),encoding="utf-8")
print(json.dumps(manifest,indent=2))
