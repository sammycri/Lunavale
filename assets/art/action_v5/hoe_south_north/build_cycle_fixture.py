"""Build metadata from untouched source/Workbench pixels; never paint bitmaps."""
from pathlib import Path
import hashlib
import json
import math
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
south=HERE/"south/cycle_01"
overlay_path=south/"hands_atlas.png"
if not overlay_path.exists():
    response=requests.get("https://api.pixellab.ai/mcp/pixel-tools/93bf17c9-11f6-4fcb-a6f6-7be92a886a02/frames.png",timeout=(10,60))
    response.raise_for_status();overlay_path.write_bytes(response.content)
overlay=Image.open(overlay_path).convert("RGBA")
assert overlay.width%96==0 and overlay.height%112==0
columns=overlay.width//96
assert columns*(overlay.height//112)>=15

def resource(path):return "res://"+path.relative_to(ROOT).as_posix()

for direction,top in [("south",12),("north",14)]:
    folder=HERE/direction/"cycle_01"
    guide=json.loads((folder/"guide.json").read_text())
    probe=json.loads((HERE/direction/"contact_probe_01/fixture.json").read_text())
    dataset=f"hoe_{direction}_cycle01_pending"
    equipment=probe["equipment"]["hoe"]["starter"][direction]
    equipment["dataset_id"]=dataset
    audit=[];frames=[]
    for index,item in enumerate(guide["frames"]):
        path=folder/"source_frames"/f"{index:02}.png"
        source=Image.open(path).convert("RGBA")
        bbox=source.getchannel("A").getbbox()
        assert bbox and bbox[0]>=16 and bbox[1]>=top and bbox[2]<=80 and bbox[3]<=top+64,(direction,index,"common crop cuts opaque pixels")
        # Reuse the registered original neutral at both ends. Returned0/14
        # remain intact for source review; tools are invisible at those ends.
        body=HERE/direction/"contact_probe_01/reference_native.png" if index in [0,14] else path
        layers=[{"path":resource(body),"rect":[16,top,64,64],"depth":0}]
        if direction=="south":
            left=(index%columns)*96;upper=(index//columns)*112
            cell=overlay.crop((left,upper,left+96,upper+112));count=0
            for y in range(112):
                for x in range(96):
                    pixel=cell.getpixel((x,y))
                    if pixel[3]:
                        assert pixel==source.getpixel((x,y)),(direction,index,x,y,"overlay changed source RGBA")
                        assert 6<=index<=13,"anticipation/idle overlay must remain transparent"
                        count+=1
            assert count<250,(index,count)
            layers.append({"path":resource(overlay_path),"rect":[left+16,upper+top,64,64],"depth":20})
        else:count=0
        primary=[item["primary_hand"][0]-16,item["primary_hand"][1]-top]
        secondary=[item["secondary_hand"][0]-16,item["secondary_hand"][1]-top]
        for point in [primary,secondary]:assert 0<=point[0]<64 and 0<=point[1]<64,(direction,index,"socket outside common crop",point)
        frames.append({"start_phase":min(index/14,.99),"layers":layers,"sockets":{"primary_hand":primary,"secondary_hand":secondary,"secondary_active":bool(item["tool_visible"])},"tool":{"view_id":direction,"visible":item["tool_visible"],"origin":primary,"rotation":math.radians(item["angle_degrees"]),"depth":item["tool_depth"]}})
        audit.append({"frame":index,"body":resource(body),"original_source_sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"common_crop":[16,top,64,64],"overlay_exact_subset":True,"overlay_opaque_pixels":count})
    contact=[guide["contact_native"][0]-16,guide["contact_native"][1]-top]
    clip={"revision":1,"dataset_id":dataset,"review_status":"candidate_sequence_review_pending","contact_phase":.5,"contact_frame":7,"canvas":[64,64],"pivot":[32,72-top],"scale_height":56,"contact_native":contact,"frames":frames}
    fixture={"schema_version":1,"scope":"Full S/N authoring fixture only. One common64px transparent crop per view; registered original neutral at ends, untouched generated bodies, rigid separate tool and exact S foreground hand extraction. No production, artwork or input approval.","actors":{"hero":{"families":{"hoe":{"directions":{"down" if direction=="south" else "up":clip}}}}},"equipment":{"hoe":{"starter":{direction:equipment}}}}
    (folder/"fixture.json").write_text(json.dumps(fixture,indent=2)+"\n",encoding="utf-8")
    (folder/"derivation_audit.json").write_text(json.dumps({"pixel_operations":"none in Python; original response PNGs and Workbench mask output unchanged","crop_policy":"Same region across all15 frames, all opaque pixels enclosed; no bbox alignment or per-frame scale/offset. N pivot32,58 preserves the normal idle's declared offset0,2 in the common64px canvas.","overlay_canvas":list(overlay.size) if direction=="south" else None,"frames":audit},indent=2)+"\n",encoding="utf-8")
    print(json.dumps({"direction":direction,"frames":len(frames),"pivot":clip["pivot"],"overlay_opaque_pixels":sum(f["overlay_opaque_pixels"] for f in audit)}))
