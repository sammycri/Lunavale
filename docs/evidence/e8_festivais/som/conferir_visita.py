"""Find each paper or stamp waveform in the actual game's stereo mix.

Run in the project root with one or more capture directories. Only numeric
results are written to the output. The start time is measured relative to
the first sample that was still pending when the UI emitted its signal.
This is NOT input-to-speaker latency on a physical device.
"""
import argparse
import json
import math
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.io import wavfile


def match(wet, dry, at, hz, band, cut):
    n = int(hz * cut)
    lo = max(0, at - int(.073*hz))
    hi = min(len(wet), at + int(.154*hz) + n)
    clip = signal.sosfilt(band, wet[lo:hi])
    clean = signal.sosfilt(band, dry[:n])
    assert len(clip) >= len(clean)
    energy = np.convolve(clean, [1]) @ clean
    cross = signal.correlate(clip, clean, mode="valid")
    best = np.argmax(cross)
    area = clip[best:best+len(clean)]
    corr = cross[best] / (np.sqrt(energy*(area@area)) + 1e-14)
    return round(corr,4), round(1000*(lo+best-at)/hz,2)


def read(d):
    r = json.loads((d/'visita.json').read_text(encoding='utf8'))
    assert not r['failures']
    hz = int(r['rate'])
    y = np.fromfile(d/'mistura.f32', dtype='<f4').reshape(-1,2)
    assert np.isfinite(y).all() and y.shape[0] > 5*hz
    pcm = y.mean(axis=1)
    frames = r.pop('frames_ms')
    events = r.pop('events')
    assert len(events)==17
    r['frame'] = dict(count=len(frames),median_ms=round(np.median(frames),2),
        p95_ms=round(np.percentile(frames,95),2),p99_ms=round(np.percentile(frames,99),2),
        worst_ms=round(max(frames),2),mean_fps=round(1000/np.mean(frames),1))
    zero = np.max(np.abs(y),axis=1)==0
    edges = np.flatnonzero(np.diff(np.r_[False,zero,False]))
    pairs = [(a,b) for a,b in edges.reshape(-1,2) if b-a>hz*.08]
    r['mix'] = dict(seconds=round(len(pcm)/hz,2),peak=round(float(abs(y).max()),5),
        silence_s=[[round(a/hz,3),round(b/hz,3)] for a,b in pairs])
    band=signal.butter(2,[750,8600],fs=hz,btype='bandpass',output='sos')
    matches=[]
    for i,event in enumerate(events):
        fs,x=wavfile.read(Path('assets/audio/festivals')/event['take'])
        div=math.gcd(hz,fs)
        raw=signal.resample_poly(x.astype(float)/32768,hz//div,fs//div)
        cut=.049 if i==1 else .16
        coeff,delay = match(pcm,raw,event['sample'],hz,band,cut)
        matches.append(dict(take=event['take'], at_s=round(event['sample']/hz,3),
                         corr=coeff, pending_ms=delay))
        if coeff < .20:
            r['failures'].append(event['take']+' not confirmed in mix')
    if not (len(pairs)==1 and .30 < (pairs[0][1]-pairs[0][0])/hz < .70):
        r['failures'].append("Unexpected silence outside focus test")
    r["waveforms"]=matches
    print(d, r['frame'], r['mix'])
    print("Matched",len(matches)-len(r['failures']), "/",len(matches),"worst",min(m['corr'] for m in matches))
    return r


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument('report',type=Path)
    p.add_argument('takes',nargs='+',type=Path)
    args=p.parse_args()
    rows=[read(s) for s in args.takes]
    args.report.write_text(json.dumps(rows,indent=2)+'\n',encoding='utf8')
    if any(r['failures'] for r in rows):
        raise SystemExit(1)

