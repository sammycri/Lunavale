"""Prepare, but do not submit, the one authorized W4-to-idle AI request."""
import base64
from hashlib import sha256
import json
from pathlib import Path
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=next(parent for parent in HERE.parents if (parent/"project.godot").exists())
first=HERE/"registered_W4_native01.png"
last=ROOT/"assets/art/motion_v3/hero/idle/left/00.png"
original=ROOT/"assets/art/motion_v3/hero/walk/left/04.png"
run=ROOT/"assets/art/motion_v3/hero/dash/left/07.png"
sha=lambda path:sha256(Path(path).read_bytes()).hexdigest()
pins={first:"e53cea09d269a1a545fa3be56339c0da155b06f0c4fb217c5a91b5941e63e2f4",
      last:"9ee1831dc84a72e2b516f56bd5394abed034eb805e9075646a754f0673681b1e",
      original:"f614d7d4f68043399968780d22e7d9a5742e747371d98b56be4b2ce3b9514ac9",
      run:"be32a31cb532e32dc8e37688f333a17f1348ea4c99fd42ee312c25f67e53b38e"}
for path,pin in pins.items():assert sha(path)==pin
arrays={path:np.array(Image.open(path).convert("RGBA"))for path in pins}
assert all(array.shape==(64,64,4)for array in arrays.values())
expected=np.zeros_like(arrays[original]);expected[2:]=arrays[original][:62]
assert np.array_equal(arrays[first],expected)
assert sha256(arrays[first].tobytes()).hexdigest()=="2d10359252952954ea681295107fcdff238699b32cdfc6d04fba0b16ee358d32"
npz_path=HERE/"normalization_layers01.npz"
npz=np.load(npz_path,allow_pickle=False)
assert npz.files==["body"] and npz["body"].shape==(1,64,64,4)
assert np.array_equal(npz["body"][0],arrays[first])

action=("Make a short planted recovery from this left-profile receiving pose to the supplied three-quarter idle. "
"Both images share64x64 canvas and ground row59. Settle the free boot without a new stride, hop, slide, travel or camera move. "
"Turn head, shoulder, chest, diagonal strap and pelvis together, never more frontally than the ending image. "
"Straighten the bent posture subtly; do not elongate the body or inflate the head. "
"Keep upper arm, elbow, forearm, cuff and hand connected through the whole turn, without a last-frame snap or cape-shaped sleeve. "
"Preserve this boy's hair, face, teal jacket, olive front planes, brown leather, boots, proportions and native crisp pixels. "
"Reveal existing front cloth as the body turns; no outfit change or global jacket tint. "
"No new accessory, step, blur, smear, floating limb, shadow, glow or background. Finish gently into the supplied idle.")
assert len(action)<=1000
data_url=lambda path:"data:image/png;base64,"+base64.b64encode(path.read_bytes()).decode("ascii")
request={"action":action,"first_frame_url":data_url(first),"last_frame_url":data_url(last),
         "frame_count":4,"no_background":True,"seed":23102307}
for field,path in (("first_frame_url",first),("last_frame_url",last)):
    assert base64.b64decode(request[field].split(",",1)[1])==path.read_bytes()
with(HERE/"AI_request01.json").open("x",encoding="utf-8",newline="\n")as file:
    file.write(json.dumps(request,indent=2)+"\n")
with(HERE/"AI_action01.txt").open("x",encoding="utf-8",newline="\n")as file:file.write(action+"\n")
contract={"scope":"One unsubmitted W4-native-to-literal-idle whole-body interpolation request, not Run7 candidate or acceptance",
    "first_source":{"path":first.relative_to(ROOT).as_posix(),"sha256":pins[first],
        "RGBA_sha256":sha256(arrays[first].tobytes()).hexdigest(),"canvas":[64,64],"pivot":[32,60],"registration":[0,0]},
    "last_source":{"path":last.relative_to(ROOT).as_posix(),"sha256":pins[last],"canvas":[64,64],"pivot":[32,60],"registration":[0,0]},
    "normalization_independent_readback":{"native_drawing_id":"9d70212b-6f4f-4913-a318-c939189e454c",
        "all4096_RGBA_equal_W4_plus0_2":True,"NPZ_body_recomposes_PNG":True,
        "NPZ_sha256":sha(npz_path),"original_W4_unchanged":True,"GPU_seam_not_proven":True},
    "AI_request01_sha256":sha(HERE/"AI_request01.json"),"action_characters":len(action),
    "action_sha256":sha(HERE/"AI_action01.txt"),"dataURLs_decoded_bytes_equal_pinned_sources":True,
    "frame_count":4,"output_files_expected":5,"output_index0_expected":"Input source; compare actual bytes/RGBA after return",
    "last_generated_not_guaranteed_equal_endpoint":True,"transparent_background_requested":True,
    "whole_body_turn_constraints_are_prompt_intent_not_pixel_guarantees":True,
    "postreturn_checks":["All5 original files/hash/canvas/alpha, input0 equals real native first source",
        "Ground59 and boot support, head/chest not overshooting ending three-quarter angle",
        "Shoulder/arm/cuff/hand/pelvis chain, no extra stride/cloth swap/volume pop at1x47px",
        "Visible last-generated vs literal-idle differences separated from RGB-under-alpha0 differences",
        "Read every generated frame before any explicit source selection or timing decision",
        "Retain if weak; no automatic retry, controller, candidate or old W0 bridge reuse"],
    "native_operations_actual_by_root":1,"AI_jobs_planned":1,"AI_jobs_submitted":0,
    "AI_included_generations_estimate":1,"USD_expected":0,"USD_actual_so_far":0,
    "balance_reported_by_root_before_job":794,"balance_queried_by_this_author":False,"automatic_retry":False,
    "prior_W0_AI1_AI4_used_as_sources":False,"new_candidate_or_timing":False,
    "local_PNG_written":False,"engine_calls":0,"publication":False}
for path,pin in pins.items():assert sha(path)==pin
with(HERE/"AI_preflight01.json").open("x",encoding="utf-8",newline="\n")as file:
    file.write(json.dumps(contract,indent=2)+"\n")
print(json.dumps({"AI_request01_sha256":contract["AI_request01_sha256"],"AI_action01_sha256":contract["action_sha256"],
    "AI_preflight01_sha256":sha(HERE/"AI_preflight01.json"),"action_characters":len(action),
    "NPZ_body_recomposes_PNG":True,"AI_submitted":False},indent=2))
