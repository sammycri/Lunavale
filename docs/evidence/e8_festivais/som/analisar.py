"""Compare sound *texture over time*, retaining numeric observations only.

Mean cosine similarity of consecutive spectral fingerprints over a ten-second
window. Absolute and relative level is measured separately. The PCM is never
embedded in this report, nor are pitches or notation of the reference.
"""
from pathlib import Path
import argparse
import json
import numpy as np
from scipy import signal

HZ=20
WIDTH=4096
SEGMENT=slice(3*HZ,13*HZ)
BASES=['entrada','tentInside','danceMain1','stageMain','robotCombat','leap6']

def acoustic(a,rate):
    x=a.astype('f4').mean(axis=1)/32768.
    hop=round(rate/HZ)
    freq=np.fft.rfftfreq(WIDTH,1/rate)
    frames=np.lib.stride_tricks.sliding_window_view(x,WIDTH)[::hop]
    bins=np.geomspace(44,9000,95)
    rows=[]
    for offset in range(0,len(frames),250):
        power=np.abs(np.fft.rfft(frames[offset:offset+250]*np.hanning(WIDTH)))**2
        bands=np.stack([power[:, (freq>=p)&(freq<q)].sum(axis=1) for p,q in zip(bins,bins[1:])],axis=1)
        v=np.power(bands,0.35)
        norm=(np.linalg.norm(v,axis=1)+1e-9)
        v/=norm[:,None]
        rows.extend(v)
    return np.array(rows,dtype='f4')

def matches(query,full):
    return signal.fftconvolve(full,query[::-1],axes=0,mode='valid').sum(axis=1)/len(query)

def best(query,ref):
    curve=matches(query,ref)
    idx=int(curve.argmax())
    return {'cosine':round(float(curve[idx]),4),'offset_s':idx/HZ}

def peaks(v):
    full=signal.fftconvolve(v,v[::-1],mode='full',axes=0).sum(axis=1)[len(v)-1:]
    full=full[:len(v)*3//4]/(len(v)-np.arange(len(v)*3//4))
    indices,_=signal.find_peaks(full,distance=4*HZ)
    indices=sorted((x for x in indices if x>=8*HZ),key=lambda i:full[i],reverse=True)
    return [{'lag_s':i/HZ,'cosine':round(float(full[i]),4)} for i in indices[:5]]

def diff(x,y,rate):
    # Checkpoint replay can vary by one mix sample. Align short comparisons
    # before declaring a change. Exact identity is always checked without shift.
    common=min(len(x),len(y))
    first=np.flatnonzero(np.any(x[:common]!=y[:common],axis=1))
    first_time=float(first[0])/rate if len(first) else None
    # For divergent audio, normalized difference after sliding up to 32 samples.
    hop=round(rate*.20)
    localized=[]
    step=64
    for pos in range(step,common-hop-step,hop):
        b=x[pos:pos+hop].mean(axis=1)
        base=y[pos-step:pos+hop+step].mean(axis=1)
        k=int(signal.correlate(base,b,mode='valid',method='fft').argmax())
        delta=np.sqrt(((b-base[k:k+hop])**2).mean())
        if delta>100:
            localized.append(round(pos/rate,2))
    return {'samples_delta':len(x)-len(y),'seconds':round(common/rate,3),
            'identical_common':not len(first),'first_difference_s':None if first_time is None else round(first_time,3),
            'intervals_over_100pcm_rms':localized}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('scratch',type=Path)
    p.add_argument('output',type=Path)
    args=p.parse_args()
    meta=json.loads((args.scratch/'summary.json').read_text())
    rate=meta['rate']
    report={key:val for key,val in meta.items() if key!='segments'}
    report['windows']={}
    report['contrasts']={}
    report['recurrences']={}
    f={}
    for key in meta['segments']:
        if not key.startswith('idle_'):
            continue
        data=np.load(args.scratch/(key+'.npy'))
        f[key[5:]]=acoustic(data,rate)
    for key,feats in f.items():
        m={name:best(feats[SEGMENT],f[name]) for name in BASES}
        report['windows'][key]=m
        print(key,'praça',m['entrada']['cosine'],'tenda',m['tentInside']['cosine'],'melhor',max(m,key=lambda q:m[q]['cosine']))
    for ref in BASES:
        report['recurrences'][ref]=peaks(f[ref])
    for name in meta['segments']:
        if not name.startswith('key_'): continue
        key=name[4:]
        a,b,c=[np.load(args.scratch/(label+'_'+key+'.npy')) for label in ('key','again','control')]
        aa=diff(a,b,rate)
        ab=diff(a,c,rate)
        report['contrasts'][key]=dict(same_input=aa,no_input=ab)
    args.output.write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    main()
