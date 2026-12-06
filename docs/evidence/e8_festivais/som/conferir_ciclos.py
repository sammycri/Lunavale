"""Review the native 44.1 kHz decoding of each imported Ogg around its two wraps."""
import argparse,json
from pathlib import Path
import numpy as np
from scipy import signal

def main(folder,report):
    rec=json.loads((folder/'ciclos.json').read_text())
    hz=rec['rate']
    worst=0
    for key,track in rec['tracks'].items():
        x=np.fromfile(folder/(key+'.f32'),dtype='<f4').reshape(-1,2)
        frame=hz*track['seconds']
        assert np.isfinite(x).all() and np.max(abs(x))<.99
        track['peak']=round(float(np.max(abs(x))),5)
        edge=int(.12*hz)
        slopes=[]
        loops=[]
        for loop,at in enumerate(track['wraps'],start=1):
            # Decoder's playback position may lead the external clock by
            # one resample block. Check the actual material on either side.
            expected=round(loop*frame)
            assert abs(at-expected)<4096
            local=x[expected-edge:expected+edge]
            assert np.std(local[:edge])>1.e-6 and np.std(local[edge:])>1.e-6
            slopes.append(round(float(np.max(abs(np.diff(local,axis=0)))),6))
            # Compare exactly the same interval, including the last upbeat.
            loops.append(local.mean(axis=1))
        a=loops[0][2048:-2048].astype(float)
        b=loops[1].astype(float)
        m=signal.correlate(b,a,mode='valid')
        offsets=np.arange(len(m))
        q=np.cumsum(np.r_[0,b*b])
        coeff=m/np.sqrt((a@a)*np.maximum(1.e-10,q[offsets+len(a)]-q[offsets]))
        loc=int(np.argmax(coeff))
        track['wrap_cmp']=round(float(coeff[loc]),5)
        track['second_shift_ms']=round(1000*(loc-2048)/hz,3)
        track['wrap_max_step']=slopes
        track['p999_step']=round(float(np.percentile(abs(np.diff(x,axis=0)),99.9)),6)
        assert max(slopes) < max(.055,track['p999_step']*2.8),(key,slopes)
        assert track['wrap_cmp']>.94,(key,track['wrap_cmp'])
        worst=max(worst,track['p95_us'])
        print(key,track['wrap_cmp'],slopes,track['p999_step'])
    report.write_text(json.dumps(rec,indent=2)+'\n')
    print(len(rec['tracks']),'streams · worst p95',worst,'us')

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('folder',type=Path)
    ap.add_argument('report',type=Path)
    p=ap.parse_args()
    main(p.folder,p.report)

