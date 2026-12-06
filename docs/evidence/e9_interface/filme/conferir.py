"""Verify the archived documentary. Add both take folders for pixel verification."""
from pathlib import Path
import argparse
import json
import re
import subprocess
from statistics import median

import numpy as np
from PIL import Image

from imagem import FPS, SIZE, VIEW, frame
from montar import NAME, BYTES, FADE_OUT, WIPE, call, digest, measure
from roteiro import NEW, OLD, STORY


def timestamps(movie):
    raw=call("ffprobe","-v","error","-select_streams","v","-show_entries",
             "frame=best_effort_timestamp_time","-of","json",movie)
    return np.array([float(f["best_effort_timestamp_time"]) for f in json.loads(raw.stdout)["frames"]])


def seconds(tc):
    hh,mm,ss=tc.split(":")
    return int(hh)*3600+int(mm)*60+float(ss)


def vtt_check(file):
    cues=re.findall(r"(\d\d:\d\d:\d\d\.\d+) --> (\d\d:\d\d:\d\d\.\d+)\n(.+?)(?:\n\n|$)",file.read_text(encoding="utf8"),re.S)
    assert cues
    last=0
    speed=[]
    for a,b,t in cues:
        start=seconds(a)
        end=seconds(b)
        assert abs(start-last)<.001 and end>start and len(t.splitlines())<=2
        speed.append(len(t)/(end-start))
        last=end
    return dict(cues=len(cues),end=last,max_characters_second=round(max(speed),1))


def matched(report):
    shots={k:r["shots"] for k,r in report["captures"].items()}
    pairs=[]
    for cut in STORY:
        if not cut.join: continue
        a,b=[shots[p][cut.shot] for p in (OLD,NEW)]
        checked=["day","world","start","end"]
        if cut.shot=="bau":
            assert (a["screen"],a["final_screen"])==("generic","generic")
            assert (b["screen"],b["final_screen"])==("starter_chest","starter_chest")
        else:
            checked+=["screen","final_screen"]
        assert all(a[k]==b[k] for k in checked), (cut.shot,a,b)
        pairs.append(cut.shot)
    assert len(pairs)==5
    return pairs


def raw(folder,shot,index):
    with (folder/(shot+".rgb")).open("rb") as file:
        file.seek(index*BYTES)
        return Image.frombytes("RGB", VIEW, file.read(BYTES))


def both_sources(archive,report,folders):
    for where,folder in folders.items():
        meta=json.loads((folder/"origem.json").read_text(encoding="utf8"))
        expected=report["captures"][where]
        assert all(expected[k]==v for k,v in meta.items())
    refs={}
    for i,(cut,seq) in enumerate(zip(STORY,report['plan'])):
        lo=WIPE if cut.join else 3
        hi=cut.length-(FADE_OUT+1 if i==len(STORY)-1 else 2)
        for dx in [lo,(lo+hi)//2,hi]:
            refs[seq["begin"]+dx]=cut,cut.start+dx
    expr="select="+"+".join(f"eq(n\\,{n})" for n in refs)
    command=["ffmpeg","-nostdin","-v","error","-threads","2","-i",str(archive),
             "-filter_threads","1","-vf",expr,"-fps_mode","passthrough",
             "-pix_fmt","rgb24","-f","rawvideo","-"]
    size=SIZE[0]*SIZE[1]*3
    mae={}
    with subprocess.Popen(command,stdout=subprocess.PIPE) as proc:
        for n,(cut,index) in refs.items():
            buf=proc.stdout.read(size)
            assert len(buf)==size
            actual=np.frombuffer(buf,dtype=np.uint8).reshape(SIZE[1],SIZE[0],3)
            source=raw(folders[cut.period],cut.shot,index)
            expect=np.asarray(frame(source,cut,n))
            error=float(np.mean(np.abs(actual.astype(np.int16)-expect)))
            mae[n]=error
        assert not proc.stdout.read()
        assert proc.wait()==0
    assert max(mae.values())<10, (max(mae.values()),max(mae,key=mae.get))
    refs_motion={}
    for label in ["vazia","arar","semear","regar","mochila","arredores","colheita"]:
        count=report["captures"][NEW]["shots"][label]["duration"]
        # Evaluate the originals at reduced resolution, using a stable crop
        # for small actions. Static menus are expected to settle after the change.
        box=(407,205,515,319) if label in ("arar","semear","regar","colheita") else (0,0,*VIEW)
        changes=[]
        prev=None
        for k in range(0,count,3):
            img=raw(folders[NEW],label,k).crop(box).resize((64,40),Image.Resampling.BOX)
            pic=np.asarray(img,dtype=np.float32)
            if prev is not None:
                changes.append(float(np.mean(np.abs(pic-prev))))
            prev=pic
        assert max(changes)>.65,(label,max(changes))
        refs_motion[label]=round(max(changes),2)
    return dict(samples=len(refs),median_mae_rgb=round(median(mae.values()),2),
                max_mae_rgb=round(max(mae.values()),2),motion_difference=refs_motion)


def check(args):
    file=args.dest/(NAME+".mp4")
    report=json.loads((args.dest/"registro.json").read_text(encoding="utf8"))
    sha=digest(file)
    assert sha==report['sha256']
    assert report['file']==file.name and report['fps']==FPS and report['size']==list(SIZE)
    assert len(report['plan'])==len(STORY)
    n=0
    for cut,step in zip(STORY,report["plan"]):
        assert all(step[k]==v for k,v in cut._asdict().items())
        assert step["begin"]==n
        n+=cut.length
        assert step["end"]==n
    assert report["frames"]==n
    stream=json.loads(call("ffprobe","-v","error","-show_format","-show_streams","-show_chapters","-of","json",file).stdout)
    video,audio,subs=[s for s in stream["streams"] if s["codec_type"]!="data"]
    assert len(stream["chapters"])==len(report["chapters"])==5
    for actual,act in zip(stream["chapters"],report["chapters"]):
        assert actual["tags"]["title"]==act["title"] and abs(float(actual["start_time"])-act["start"]/FPS)<.001
    assert video["codec_name"]=="h264" and video["r_frame_rate"]==f"{FPS}/1"
    assert (video["width"],video["height"])==SIZE and video["pix_fmt"]=="yuv420p"
    assert audio["codec_name"]=="aac" and int(audio['sample_rate'])==48000 and audio['channels']==2
    assert abs(float(video["duration"])-float(audio["duration"]))<.002
    assert subs["codec_name"]=="mov_text" and subs["tags"]["language"]=="por"
    assert subs["disposition"]["default"]==0
    cc=vtt_check(args.dest/(NAME+".pt-BR.vtt"))
    assert cc["cues"]==report["captions"] and abs(cc["end"]-n/FPS)<.001 and cc["max_characters_second"]<=21
    loud=measure(file)
    assert -21<=loud["input_i"]<=-16 and loud["input_tp"]<=-1.0,loud
    stamped=timestamps(file)
    assert len(stamped)==n and np.max(np.abs(stamped-np.arange(n)/FPS))<1e-5
    for r in report["captures"].values():
        assert r["ok"] and not r["errors"] and not r["stills"]
        assert r["files"]["camera"]==digest(Path(__file__).resolve().with_name("filmar.gd"))
        assert r["complete_garden"] and r["day"]==5 and r["plant_day"]==3
        assert len(set(s["delta"] for s in r["sync"].values()))==1
        row=r["shots"]["colheita"]
        assert row["day"]==3 and 122<row["end"][1]-row["start"][1]<139
        events=[e["frame"] for e in row["events"] if e.get("key")=="E"]
        assert events==[12,43,74,105,136]
    select=report["captures"][NEW]["shots"]["trajeto"]
    assert any("click" in e for e in select["events"])
    pairs=matched(report)
    out=dict(sha256=sha,frames=len(stamped),fps=FPS,duration=n/FPS,bytes=file.stat().st_size,
             loudness=loud,captions=cc,chapters=len(report["chapters"]),matched=pairs)
    assert (args.antes is None)==(args.depois is None)
    if args.antes:
        out["pixels"]=both_sources(file,report,{OLD:args.antes, NEW:args.depois})
    if args.write:
        assert "pixels" in out,"Supply both originals for an archived verification."
        (args.dest/"verificacao.json").write_text(json.dumps(out,indent=2,ensure_ascii=False)+"\n",encoding="utf8",newline="\n")
    print(json.dumps(out,indent=2))


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("dest",type=Path,nargs="?",default=Path(__file__).resolve().parent)
    p.add_argument("--antes",type=Path)
    p.add_argument("--depois",type=Path)
    p.add_argument("--write",action="store_true")
    check(p.parse_args())
