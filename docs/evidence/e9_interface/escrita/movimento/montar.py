"""Package the engine's actual portraits with the durations defined by the game."""
from pathlib import Path
from PIL import Image, ImageChops
import argparse
import bisect
import collections
import hashlib
import itertools
import json

def pack(source, dest):
    raw = json.loads((source/"poses.json").read_text(encoding="utf-8"))
    log = (source/"godot.log").read_text(encoding="utf-8")
    assert not raw["defects"] and "PASS quadro" in log and "ERROR:" not in log
    assert len(raw["entries"])==29
    dest.mkdir(exist_ok=True,parents=True)
    report={"trial":raw["trial"],"pages":[],"gestures":{},"total_frames":0,"adjacent_changes":0,"static_sequences":[]}
    seen=collections.defaultdict(set)
    for i in range(0,len(raw["entries"]),6):
        timelines=[]
        keys=[]
        marks=set([0])
        end=0
        for actor in raw["entries"][i:i+6]:
            key=actor["key"]
            poses=raw["shots"][key]
            images=[]
            crops=[]
            durations=[]
            for n in range(len(poses)):
                pose=poses[str(n)]
                with Image.open(source/pose["photo"]) as frame:
                    pic=frame.convert("RGB")
                images.append(pic)
                x,y,w,h=pose["box"]
                crops.append(pic.crop((x,y,x+w,y+h)))
                durations.append(round(pose["seconds"]*1000))
            lengths=list(itertools.accumulate(durations))
            fingerprints=[hashlib.sha256(p.tobytes()).hexdigest() for p in crops]
            seen[tuple(fingerprints)].add(actor["speaker"])
            changes=[]
            for a,b in zip(crops,crops[1:]):
                delta=ImageChops.difference(a,b)
                bands=delta.split()
                diff=ImageChops.lighter(bands[0],ImageChops.lighter(bands[1],bands[2]))
                changes.append(w*h-diff.histogram()[0])
            if len(set(fingerprints))==1:report["static_sequences"].append(key)
            report["adjacent_changes"]+=sum(n>0 for n in changes)
            report["total_frames"]+=len(poses)
            report["gestures"][key]={"changed_px":changes,"unique":len(set(fingerprints)),"duration_ms":durations,
                                      "captured_ms":[poses[str(s)]["time_ms"] for s in range(len(poses))],
                                      "size":[w,h]}
            marks.update(lengths[:-1])
            timelines.append((lengths[:-1],images))
            keys.append(key)
            end=max(end,lengths[-1])
        marks=sorted(marks)+[end+450]
        stack=[]
        lengths=[]
        for begin,stop in zip(marks,marks[1:]):
            out=Image.new("RGB",(482,424),(43,29,26))
            for n,(ticks,shots) in enumerate(timelines):
                out.paste(shots[bisect.bisect_right(ticks,begin)],(4+159*(n%3),4+210*(n//3)))
            stack.append(out)
            lengths.append(stop-begin)
        target=dest/f"folha-{i//6+1}.webp"
        stack[0].save(target,save_all=True,append_images=stack[1:],duration=lengths,loop=0,lossless=True,method=2)
        with Image.open(target) as movie:
            assert movie.n_frames > 1
            duration=0
            for frame in range(movie.n_frames):
                movie.seek(frame)
                movie.load()
                duration+=movie.info["duration"]
            assert sum(lengths)==duration
        report["pages"].append({"name":target.name,"keys":keys,"period_ms":duration})
    report["identical_between_people"]=[sorted(ids) for ids in seen.values() if len(ids)>1]
    (dest/"resumo.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(report["total_frames"],report["adjacent_changes"],report["static_sequences"],report["identical_between_people"])

if __name__=="__main__":
    cli=argparse.ArgumentParser()
    cli.add_argument("source",type=Path)
    cli.add_argument("destination",type=Path)
    args=cli.parse_args()
    pack(args.source,args.destination)
