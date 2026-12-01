"""Read the native Workbench sheet as an atlas; never resample source pixels."""
import hashlib
import json
from pathlib import Path
import requests
from PIL import Image

directory = Path(__file__).resolve().parent
project = directory.parents[4]
output_url = "https://api.pixellab.ai/mcp/pixel-tools/318a8eaa-5e1c-4b95-9318-376940fadf78/frames.png"
response = requests.get(output_url, timeout=(10,45))
response.raise_for_status()
sheet_path = directory / "palette_sheet.png"
sheet_path.write_bytes(response.content)
sheet = Image.open(sheet_path).convert("RGBA")
assert sheet.width % 64 == 0 and sheet.height % 80 == 0
columns = sheet.width // 64
assert columns * (sheet.height // 80) == 9
reference = Image.open(project / "assets/art/motion_v3/hero/idle/right/00.png").convert("RGBA")
assert reference.size == (64,64)
changes = json.loads((directory / "palette_changes.json").read_text())[0]
mapping = {tuple(bytes.fromhex(k[1:]))+(255,): tuple(bytes.fromhex(v[1:]))+(255,) for k,v in changes["colors"].items()}
changed = 0
audits = []
for i in range(9):
    original = Image.open(directory / f"source_frames/{i:02}.png").convert("RGBA")
    cell = sheet.crop(((i % columns)*64,(i // columns)*80,(i % columns+1)*64,(i // columns+1)*80))
    count = 0
    for y in range(80):
        for x in range(64):
            before = original.getpixel((x,y))
            after = cell.getpixel((x,y))
            assert before[3] == after[3], (i,x,y,"alpha changed")
            if before[3] and before != after:
                assert 2 <= i <= 6 and 9 <= x <= 40 and 27 <= y <= 79
                assert before in mapping and after == mapping[before], (i,x,y,before,after)
                count += 1
            if y < 8 or y >= 72:
                assert after[3] == 0, (i,x,y,"common border is occupied")
    changed += count
    audits.append({"frame":i,"palette_pixels_changed":count,"alpha_changed":False})
    if i == 0:
        for y in range(64):
            for x in range(64):
                a=reference.getpixel((x,y)); b=cell.getpixel((x,y+8))
                assert a[3]==b[3] and (a[3]==0 or a==b), "Reference registration differs"
assert changed == 326
source_path = "res://" + sheet_path.relative_to(project).as_posix()
frames = []
for i in [0,1,2,3,4,5,6,7,0]:
    frames.append({"path":source_path,"rect":[(i % columns)*64,(i // columns)*80+8,64,64],"pivot":[32,60],"registration_offset":[0,0],"hand":[32,42],"hand_authored":False})
candidate = {"review_status":"pending_independent_in_engine_review","dataset_id":"hero_dash_v5_east_02","clip":{"fps":30,"frames":frames},"provenance":{"source_job":"c796a15b-eca9-4fa2-b8de-4e8a2487bba5","workbench_id":"318a8eaa-5e1c-4b95-9318-376940fadf78","sheet_sha256":hashlib.sha256(response.content).hexdigest(),"sheet_canvas":list(sheet.size),"native_cells":[64,80],"common_empty_border_crop":[0,8,64,64],"crop_policy":"One identical empty-border crop for every frame, verified alpha empty outside. Visible neutral reference equals original at offset0,8; no framewise bbox alignment or pixel edits in this importer.","closing_policy":"Reuse exact reference frame0 as the final neutral frame; generated frame8 has the same alpha but51 visible palette differences and remains preserved, unused.","palette_changes":audits,"palette_pixels_changed":changed,"scale_height":56}}
(directory / "candidate.json").write_text(json.dumps(candidate,indent=2),encoding="utf-8")
(directory.parent / "candidate.json").write_text(json.dumps(candidate,indent=2),encoding="utf-8")
print(json.dumps({"sheet":list(sheet.size),"changed":changed,"frames":len(frames),"neutral_reference_equal":True,"common_border_empty":True,"path":str(sheet_path)},indent=2))
