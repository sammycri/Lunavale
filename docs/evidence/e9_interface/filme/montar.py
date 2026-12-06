"""Assemble the matched-camera documentary, preserving gameplay at 30 fps."""
from pathlib import Path
import argparse
import hashlib
import json
import platform
from importlib.metadata import version
import re
import subprocess
import struct
import tempfile
import textwrap

import numpy as np
from PIL import Image
from scipy.signal import resample_poly
import soundfile as sf

from roteiro import DETAILS, NEW, OLD, PLATES, STORY
from imagem import FPS, SIZE, ROOT, VIEW, WIPE, frame, reveal, title, TOOL, TITLE, GESTURE

RATE=48000
SAMPLES=RATE//FPS
BYTES=VIEW[0]*VIEW[1]*3
NAME="cinco_para_a_praca"
SCORE=ROOT/"assets/audio/opening/tema_do_regresso.ogg"
FADE_OUT=17


def digest(file):
    h=hashlib.sha256()
    with Path(file).open("rb") as f:
        for piece in iter(lambda:f.read(8<<20),b""):
            h.update(piece)
    return h.hexdigest()


def call(*args):
    r=subprocess.run(list(map(str,args)),capture_output=True)
    if r.returncode:
        raise RuntimeError(r.stderr.decode(errors="replace")[-1000:])
    return r


class Session:
    def __init__(self,place,period):
        self.base=place
        r=self.report=json.loads((place/"origem.json").read_text(encoding="utf8"))
        assert r["period"]==period and r["ok"] and not r["stills"] and not r["errors"]
        assert r["complete_garden"] and r["plant_day"]==3 and r["day"]==5
        assert r["receipts"]==["story:e2:farm_chest","story:e2:celia_field_kit","quest:0","quest:1","side:s01"]
        assert r["fps"]==FPS and r["size"]==list(VIEW)
        r["files"]=json.loads((place/"fontes.json").read_text(encoding="utf8"))
        self.takes=r["shots"]
        self.files={}
        self.avi=place/"frames/frame.avi"
        self.pcm=place/"origem.wav"
        if not self.pcm.exists() or self.pcm.stat().st_mtime<self.avi.stat().st_mtime:
            call("ffmpeg","-nostdin","-v","error","-y","-i",self.avi,"-vn","-c:a","copy",self.pcm)
        info=sf.info(self.pcm)
        assert info.channels==2 and info.samplerate==RATE
        self.delta=self.sync()

    def rgb(self,shot,n):
        m=self.takes[shot]
        assert m["record"] and 0<=n<m["duration"],(shot,n)
        if shot not in self.files:
            fname=self.base/(shot+".rgb")
            assert fname.stat().st_size==m["duration"]*BYTES
            self.files[shot]=fname.open("rb")
        f=self.files[shot]
        f.seek(n*BYTES)
        raw=f.read(BYTES)
        return Image.frombytes("RGB",VIEW,raw)

    def sync(self):
        """Match the pause opening in the RGB master to the AVI's first changed frame.
        Check again at the bag and receipt, where desynchronization would be visible.
        """
        deltas=[]
        errors={}
        for label,act in [("pausa",4),("mochila",4),("recibo",5)]:
            index=self.takes[label]["first"]+act
            refs=np.stack([np.array(self.rgb(label,q).resize((64,36),Image.Resampling.BOX),np.float32)
                           for q in range(act-2,act+6)])
            start=index-6
            end=index+9
            buf=call("ffmpeg","-v","error","-threads","1","-i",self.avi,"-filter_threads","1",
                      "-vf",f"select=between(n\\,{start}\\,{end}),scale=64:36:flags=area",
                      "-frames:v","16","-fps_mode","passthrough","-f","rawvideo","-pix_fmt","rgb24","-").stdout
            trial=np.frombuffer(buf,np.uint8).reshape(16,36,64,3).astype(np.float32)
            error=[float(np.mean(np.abs(trial[i:i+8]-refs))) for i in range(9)]
            offset=int(np.argmin(error))-4
            assert min(error)<6,(label,error)
            if np.max(np.mean(np.abs(np.diff(refs,axis=0)),axis=(1,2,3)))>1.0:
                deltas.append(offset)
            errors[label]=dict(delta=offset,mae=round(min(error),3))
        assert len(deltas)>=2 and len(set(deltas))==1,errors
        self.report["sync"]=errors
        return deltas[0]

    def sound(self,cut):
        where=self.takes[cut.shot]["first"]+cut.start+self.delta
        data,sr=sf.read(self.pcm,start=where*SAMPLES,frames=cut.length*SAMPLES,dtype="float32")
        assert len(data)==cut.length*SAMPLES and sr==RATE
        return data


def gain(x,fade_in=0,fade_out=0):
    if fade_in:
        x[:fade_in]*=np.linspace(0,1,fade_in,dtype=np.float32)[:,None]
    if fade_out:
        x[-fade_out:]*=np.linspace(1,0,fade_out,dtype=np.float32)[:,None]
    return x


def measure(file):
    trace=call("ffmpeg","-nostdin","-hide_banner","-nostats","-i",file,"-vn","-af",
          "loudnorm=I=-19:TP=-1.8:LRA=9:print_format=json","-f","null","-").stderr.decode(errors="replace")
    report=json.loads(re.search(r'\{\s*"input_i".+?\}',trace,re.S)[0])
    return {k:float(v) for k,v in report.items() if k in ("input_i","input_tp","input_lra")}


def mix(sessions,log,tmp):
    fields=[]
    for cut,entry in zip(STORY,log):
        field=sessions[cut.period].sound(cut)
        entry["rms"]=round(float(np.mean(field*field))**0.5,5)
        fields.append(gain(field,450,650))
    assert max(e["rms"] for e in log)>.005
    sound=np.concatenate(fields)
    score,sr=sf.read(SCORE,dtype="float32")
    score=resample_poly(score,3,2,axis=0) if sr==32000 else score
    assert len(score)==206*RATE
    # Carry the tune of the family computer from the opening of the score.
    # The phrase for Célia's key returns when the seeds reach the field.
    offset=164*RATE
    switch=len(sound)-(len(score)-offset)
    overlap=round(1.45*RATE)
    music=np.zeros_like(sound)
    music[:switch+overlap]+=gain(score[:switch+overlap].copy(),0,overlap)
    music[switch:]+=gain(score[offset:].copy(),overlap,0)
    # Quieter music in the tool and harvest shots keeps each contact audible.
    levels=np.concatenate([np.full(c.length,0.63 if c.plate in ("gesto","nabo") else 1.0) for c in STORY])
    kernel=np.hanning(29)
    smooth=np.convolve(np.pad(levels,14,mode="edge"),kernel/kernel.sum(),mode="valid")
    music*=np.interp(np.arange(len(music)),np.arange(len(smooth))*SAMPLES,smooth)[:,None]
    volume_music=.36
    volume_fx=1.12
    sound=gain(sound*volume_fx+music*volume_music,5500,round(.60*RATE))
    assert abs(sound).max()<0.95
    wav=tmp/"mix.wav"
    sf.write(wav,sound,RATE,"PCM_24")
    return wav,dict(score=SCORE.relative_to(ROOT).as_posix(),sha256=digest(SCORE),
                    from_beginning_until=(switch+overlap)/RATE,coda_at=switch/RATE,
                    coda_source=offset/RATE,music=volume_music,original_effects=volume_fx)


def tc(n):
    ms=round(n*1000/FPS)
    return f"{ms//3600000:02d}:{ms//60000%60:02d}:{ms//1000%60:02d}.{ms%1000:03d}"


def caption(dest,log):
    # Include the editorial captions, actions and crucial visible dialogue.
    # The movie has no speech. These cues also stand alone as a timed outline.
    cues=[]
    text=""
    for cut,entry in zip(STORY,log):
        key=cut.shot
        if cut.format=="titulo":key="titulo"
        if cut.plate in ("um","tres","cinco"):key=cut.plate
        text=DETAILS.get((cut.period,key),text)
        if cues and cues[-1][2]==text:
            cues[-1]=(cues[-1][0],entry["end"],text)
        else:
            cues.append((entry["begin"],entry["end"],text))
    out="WEBVTT\n\n"
    for a,b,line in cues:
        out+=f"{tc(a)} --> {tc(b)}\n"+textwrap.fill(line,width=43,break_long_words=False)+"\n\n"
    dest.write_text(out,encoding="utf8",newline="\n")
    return len(cues)


def captions_off(mp4):
    """Leave the QuickTime subtitle track selectable, with Track_enabled clear.

    FFmpeg's MP4 muxer enables the first subtitle even with -disposition 0.
    Change only its track-header flag. The chapter, audio and video headers
    and every media sample keep their original bytes.
    """
    data=bytearray(mp4.read_bytes())
    def atoms(a,b):
        while a<b:
            length,key=struct.unpack_from(">I4s",data,a)
            assert length>=8 and a+length<=b,(key,length)
            yield key,(a+8,a+length)
            a+=length
    moov=dict(atoms(0,len(data)))[b"moov"]
    tracks=[]
    for kind,region in atoms(*moov):
        if kind!=b"trak":continue
        children=dict(atoms(*region))
        handler=dict(atoms(*children[b"mdia"]))[b"hdlr"][0]
        if data[handler+8:handler+12] in (b"sbtl",b"subt"):
            tracks.append(children[b"tkhd"][0]+3)
    assert len(tracks)==1,tracks
    off=tracks[0]
    with mp4.open('r+b') as file:
        file.seek(off)
        file.write(bytes([data[off]&~1]))


def chapters(dest,plan):
    labels={"casa":"I · Voltar","praca":"II · Reconhecer",
            "convite":"III · Aceitar","gesto":"IV · Cultivar","entrega":"V · Partilhar"}
    starts=[]
    for s in plan:
        if s["plate"] in labels:
            starts.append((s["begin"] if starts else 0,labels.pop(s["plate"])))
    assert not labels and len(starts)==5
    bounds=[]
    lines=[";FFMETADATA1"]
    for (a,label),(b,_) in zip(starts,starts[1:]+[(plan[-1]["end"],"")]):
        bounds.append(dict(start=a,end=b,title=label))
        lines+=["[CHAPTER]",f"TIMEBASE=1/{FPS}",f"START={a}",f"END={b}",f"title={label}"]
    dest.write_text("\n".join(lines)+"\n",encoding="utf8",newline="\n")
    return bounds


def render(sessions,video,log):
    command=["ffmpeg","-nostdin","-v","error","-y","-f","rawvideo","-pix_fmt","rgb24","-s",
             f"{SIZE[0]}x{SIZE[1]}","-framerate",str(FPS),"-i","-","-filter_threads","1",
             "-c:v","libx264","-crf","16","-preset","medium","-threads","2","-pix_fmt","yuv420p",
             "-vf","scale=in_range=full:out_range=limited:out_color_matrix=bt709","-colorspace","bt709",
             "-color_trc","bt709","-color_primaries","bt709","-an",str(video)]
    total=log[-1]["end"]
    black=Image.new("RGB",SIZE)
    prev=None
    with subprocess.Popen(command,stdin=subprocess.PIPE) as ff:
        for shot,entry in zip(STORY,log):
            source=sessions[shot.period]
            for local in range(shot.length):
                now=entry["begin"]+local
                pic=frame(source.rgb(shot.shot,shot.start+local),shot,now)
                if shot.join and local<WIPE:
                    previous=sessions[prev.period].rgb(prev.shot,prev.start+prev.length+local)
                    pic=reveal(pic,frame(previous,prev,now),local)
                if total-now<=FADE_OUT:
                    pic=Image.blend(black,pic,(total-1-now)/FADE_OUT)
                ff.stdin.write(pic.tobytes())
            print(f"{entry['end']:4} {shot.period} {shot.shot}",flush=True)
            prev=shot
        ff.stdin.close()
        if ff.wait()!=0:raise RuntimeError("Video encoding failed")


def main(args):
    out=args.dest
    out.mkdir(parents=True,exist_ok=True)
    sessions={OLD:Session(args.antes,OLD),NEW:Session(args.depois,NEW)}
    plan=[]
    clock=0
    for shot in STORY:
        source=sessions[shot.period]
        assert shot.start+shot.length<=source.takes[shot.shot]["duration"]
        crop={"inteira":(0,0,*VIEW),"titulo":TITLE,"canteiro":TOOL,"gesto":GESTURE}[shot.format]
        plan.append(dict(**shot._asdict(),begin=clock,end=clock+shot.length,crop=crop))
        clock+=shot.length
    target=out/(NAME+".mp4")
    vtt=out/(NAME+".pt-BR.vtt")
    ncc=caption(vtt,plan)
    title(sessions[NEW].rgb("madura_parada",20)).save(out/"capa.png",optimize=True)
    with tempfile.TemporaryDirectory(dir=args.depois) as d:
        tmp=Path(d)
        video=tmp/"view.mp4"
        ffmeta=tmp/"capitulos.ffmetadata"
        acts=chapters(ffmeta,plan)
        render(sessions,video,plan)
        wav,music=mix(sessions,plan,tmp)
        call("ffmpeg","-nostdin","-v","error","-y","-i",video,"-i",wav,"-i",vtt,
             "-f","ffmetadata","-i",ffmeta,"-map_chapters","3","-map","0:v:0","-map","1:a:0","-map","2:s:0","-c:v","copy",
             "-af",f"loudnorm=I=-19:TP=-1.8:LRA=9,aresample=48000,atrim=end_sample={clock*SAMPLES}","-c:a","aac","-b:a","160k","-ar","48000",
             "-c:s","mov_text","-metadata:s:s:0","language=por","-disposition:s:0","0",
             "-metadata","title=Lunavale · Cinco para a praça","-metadata","artist=Lunavale",
             "-movflags","+faststart",target)
    captions_off(target)
    env={k:version(k) for k in ("Pillow","numpy","scipy","soundfile")}
    env["python"]=platform.python_version()
    env["ffmpeg"]=call("ffmpeg","-version").stdout.decode(errors="replace").splitlines()[0].split(" Copyright")[0]
    env["files"]={k:digest(Path(__file__).resolve().with_name(k)) for k in ("roteiro.py","imagem.py","montar.py")}
    report={"editing":env,"file":target.name,"sha256":digest(target),"fps":FPS,"size":SIZE,"frames":clock,
            "duration_seconds":clock/FPS,"captions":ncc,"loudness":measure(target),
            "score":music,"chapters":acts,"captures":{k:s.report for k,s in sessions.items()},"plan":plan}
    (out/"registro.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf8",newline="\n")
    print(f"{target} {clock} frames, {clock/FPS:.1f} s")


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("antes",type=Path)
    p.add_argument("depois",type=Path)
    p.add_argument("dest",type=Path)
    main(p.parse_args())
