"""Prepare one literal native copy request. No service or PNG writing."""
import base64
from hashlib import sha256
import json
from pathlib import Path
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(parent for parent in HERE.parents if (parent/"project.godot").exists())
SOURCE="assets/art/motion_v3/hero/walk/left/04.png"
IDLE="assets/art/motion_v3/hero/idle/left/00.png"
RUN="assets/art/motion_v3/hero/dash/left/07.png"
EXPECTED={SOURCE:"f614d7d4f68043399968780d22e7d9a5742e747371d98b56be4b2ce3b9514ac9",
          IDLE:"9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e",
          RUN:"be32a31cb532e32dc8e37688f333a17f1348ea4c99fd42ee312c25f67e53b38e"}
digest=lambda path:sha256(Path(path).read_bytes()).hexdigest()
for path,pin in EXPECTED.items():assert digest(ROOT/path)==pin
source=np.array(Image.open(ROOT/SOURCE).convert("RGBA"))
assert source.shape==(64,64,4) and not np.any(source[62:]!=0)
registered=np.zeros_like(source)
registered[2:]=source[:62]
rgba_sha=sha256(registered.tobytes()).hexdigest()
assert rgba_sha=="2d10359252952954ea681295107fcdff238699b32cdfc6d04fba0b16ee358d32"
opaque=registered[:,:,3]>0
floor=int(np.argwhere(opaque)[:,0].max())
assert floor==59 and not np.any(registered[60:,:,3])
view="west-run7-w4-registered"
recipe={"job":{"canvas":[64,64],"frame_count":1,"durations_ms":[100],
    "views":[{"id":view,"offset":[0,0]}],"source_bookends_exact":False,
    "body_palette_exact":True,"require_clear_border":True,"body_prefix":"Body","overview_scale":6},
    "scene":{"version":1,"template":"layered-drawing-v1","palette":{},
    "layers":[{"id":"body","name":"Body - literal W4 registration conversion"}],
    "views":{view:{"selections":{"whole":{}},"nodes":{"body":{"layer":"body","at":[0,2],
        "draw":[{"op":"copy","part":"whole","method":"nearest"}]}}}}}}
url="data:image/png;base64,"+base64.b64encode((ROOT/SOURCE).read_bytes()).decode("ascii")
sources={view:url}
call={"argv":["draw","--recipe",json.dumps(recipe,separators=(",",":")),
              "--sources",json.dumps(sources,separators=(",",":"))]}
assert base64.b64decode(url.split(",",1)[1])==(ROOT/SOURCE).read_bytes()
bookends={"scope":"One Run7/W4 terminal source preparation; no candidate/timing/coverage",
    "source_refs":EXPECTED,"entry_Run7":{"path":"res://"+RUN,"source_registration":[0,2],"used_in_native_copy":False},
    "W4_native_input":{"path":"res://"+SOURCE,"sha256":EXPECTED[SOURCE],"canvas":[64,64],"pivot":[32,60],
        "source_registration":[0,2],"source_opaque_pixels":int((source[:,:,3]>0).sum()),"source_last2_rows_RGBA_all_zero":True},
    "registered_W4_expected":{"canvas":[64,64],"pivot":[32,60],"runtime_registration":[0,0],
        "fixed_translation":[0,2],"formula":"dst[x,y]=source[x,y-2] for y>=2; otherwise RGBA0",
        "all4096_RGBA_expected_sha256":rgba_sha,"PNG_sha256_not_yet_available":None,
        "opaque_pixels":int(opaque.sum()),"bbox_exclusive":Image.fromarray(registered).getbbox(),
        "alpha_floor_y":floor,"alpha_floor_x":np.where(opaque[floor])[0].tolist(),"rows60_63_alpha_clear":True},
    "literal_idle":{"path":"res://"+IDLE,"sha256":EXPECTED[IDLE],"canvas":[64,64],"pivot":[32,60],"registration":[0,0],"alpha_floor_y":59},
    "native_output_guards":["Actual PNG/NPZ verbatim downloaded, output hashes from real bytes",
        "4096RGBA exactly equal fixed +2 formula, no alpha clipping or color change",
        "NPZ body layer recomposes exact PNG, own71-color visible palette retained",
        "Original W4/R7/idle sources unchanged; no fitting/scale/manual pixels",
        "Native/CPU equivalence does not certify fractional GPU seam"],
    "AI_preparation_gate":"Only after root downloads and verifies native registered RGBA2d103...; no AIrequest prepared yet",
    "future_AI_budget":{"jobs":1,"generated_frames":4,"included_generations_estimate":1,"USD_expected":0,
        "balance_reported_by_root":794,"balance_independently_queried_here":False,"automatic_retry":False},
    "prior_W0_AI1_AI4_used_as_sources":False,"native_operations_executed":0,"AI_jobs_executed":0,
    "local_PNG_written":False,"engine_calls":0,"publication":False}
for path,obj in ((HERE/"normalization_recipe01.json",recipe),(HERE/"normalization_call01.json",call),
                 (HERE/"bookends01.json",bookends)):
    with path.open("x",encoding="utf-8",newline="\n")as file:file.write(json.dumps(obj,indent=2)+"\n")
for path,pin in EXPECTED.items():assert digest(ROOT/path)==pin
receipt={"scope":"Prepared one native normalization only; no service result or generated source",
    "normalization_recipe01_sha256":digest(HERE/"normalization_recipe01.json"),
    "normalization_call01_sha256":digest(HERE/"normalization_call01.json"),
    "bookends01_sha256":digest(HERE/"bookends01.json"),"source_refs_before_after":EXPECTED,
    "source_dataURL_decoded_bytes_match_W4":True,"expected_registered_RGBA_sha256":rgba_sha,
    "native_operations_planned":1,"native_operations_executed":0,"AI_request_prepared":False,
    "AI_jobs_executed":0,"USD_actual":0,"local_PNG_written":False,"engine_calls":0,"publication":False}
with(HERE/"normalization_preflight01.json").open("x",encoding="utf-8",newline="\n")as file:
    file.write(json.dumps(receipt,indent=2)+"\n")
print(json.dumps({key:value for key,value in receipt.items()if key.endswith("sha256")},indent=2))
