"""Frozen capture audit and original-pixel review crops; no working-art edits."""
from pathlib import Path
from collections import Counter
import hashlib
import json
import re
import subprocess
from PIL import Image, ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[5]


def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()


def crop(file,col):
    return Image.open(file).convert("RGB").crop((112+320*col,165,208+320*col,245))


def main():
    r=json.loads((HERE/"result.json").read_text(encoding="utf-8"))
    assert r["checks"]==198 and r["failures"]==[]
    assert r["sources_before"]==r["sources_after"] and len(r["sources_before"])==17
    current_changes=[]
    for resource,expected in r["sources_before"].items():
        rel=resource.removeprefix("res://")
        assert sha(HERE/"source_snapshot"/rel)==expected
        if sha(ROOT/rel)!=expected:current_changes.append(rel)
    allowed_changes={"assets/art/action_v5/pickaxe_east/trajectory_feasibility/rig_guide03/gallery.gd",
                     "assets/art/action_v5/pickaxe_east/trajectory_feasibility/rig_guide03/render.gd"}
    assert set(current_changes).issubset(allowed_changes),current_changes
    frames=sorted((HERE/"frames").glob("*.png"))
    assert len(frames)==len(r["frames"])==180
    assert all(f["focused"] for f in r["frames"])
    assert all(abs(b["seconds"]-a["seconds"]-1/30)<1e-12 for a,b in zip(r["frames"],r["frames"][1:]))
    for file in frames+sorted((HERE/"stills").glob("*.png")):
        with Image.open(file) as im:assert im.size==(960,540)
    log=(HERE/"capture_attempt01.log").read_text(encoding="utf-8-sig")
    assert not re.search(r"(?im)\b(?:SCRIPT ERROR|ERROR|WARNING|FAIL)\b",log)
    phases=[0,.08,.16,.18,.2,.3,.35,.5]
    sheet=Image.new("RGB",(96*8,100*3),(27,38,32));draw=ImageDraw.Draw(sheet)
    for col,phase in enumerate(phases):
        item=next(s for s in r["stills"] if abs(s["phase"]-phase)<1e-9)
        for row in range(3):
            sheet.paste(crop(HERE/item["path"],row),(96*col,100*row+20))
            draw.text((96*col+2,100*row+2),f'{["empty","near","rig"][row]} p{phase:.2f}',fill="white")
    sheet.save(HERE/"key_phases_1x.png")
    selected=list(range(7,23))
    timeline=Image.new("RGB",(96*8,100*4),(27,38,32));draw=ImageDraw.Draw(timeline)
    for index,frame in enumerate(selected):
        item=r["frames"][frame]
        for mode,column in enumerate((0,1)):
            row=mode*2+index//8;col=index%8
            timeline.paste(crop(HERE/"frames"/f"{frame:05d}.png",column),(96*col,100*row+20))
            draw.text((96*col+1,100*row+2),f'f{frame} p{item["samples"][column]["phase"]:.3f}',fill="white")
    timeline.save(HERE/"temporal_1x.png")
    movie=HERE/"review_attempt01.mp4"
    media=json.loads(subprocess.check_output(["C:/ffmpeg/bin/ffprobe.exe","-v","error","-select_streams","v:0",
        "-show_entries","stream=width,height,nb_frames,r_frame_rate","-of","json",str(movie)],text=True))["streams"][0]
    assert media=={"width":960,"height":540,"r_frame_rate":"30/1","nb_frames":"180"}
    tip_error=max(float(s["tip_rounding_error"]) for f in r["frames"] for s in f["samples"])
    assert tip_error<=.708
    audit={"scope":"Rigid hypothesis03 guide only; body arms not authored, no gameplay/input/damage proof.",
        "watched_snapshots":17,"stable_during_capture":True,"frames":180,"stills":8,"checks":198,
        "maximum_tip_origin_rounding_error":tip_error,"current_crop_only_harness_changes":current_changes,
        "native_review_crop":[112,165,96,80],"other_columns_x_offsets":[320,640],
        "movie":media,"movie_sha256":sha(movie),
        "presentation_limit":"Initial3x panels include lower caption pixels. Original1x pixels and frame timing valid; no retake was run. Current harness crop fixed only for a future bench.",
        "no_new_working_bitmaps":True,"normal_profile_or_runtime_edits_by_this_agent":False}
    (HERE/"audit.json").write_text(json.dumps(audit,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps(audit,ensure_ascii=False))


if __name__=="__main__":main()
