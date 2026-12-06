"""Verify the delivery MP4s as received, including every encoded sound and frame."""
import argparse,hashlib,json,subprocess
from pathlib import Path
import numpy as np
from montar_filmes import sample_y

HERE=Path(__file__).parent

def verify(row):
    path=HERE/'filmes'/row['video']['file']
    assert hashlib.sha256(path.read_bytes()).hexdigest()==row['video']['sha256']
    cmd=['ffmpeg','-v','error','-i',str(path),'-vn','-ac','2','-ar','48000','-f','f32le','-']
    y=np.frombuffer(subprocess.check_output(cmd),dtype='<f4').reshape(-1,2)
    n=len(y)
    assert abs(n-(row['frames']/30)*48000)<1025 and np.all(np.isfinite(y))
    found=[]
    for cue in row['marks']:
        if cue['merged']:continue
        c,t=sample_y(y,48000,cue['take'],cue['frame'],30)
        assert c>.36 and abs(t)<33.333,(row['id'],cue['take'],c,t)
        found.append((c,t))
    assert len(found)==row['count']
    return dict(contacts=len(found),min_corr=min(m[0] for m in found),
                worst_ms=max(abs(m[1]) for m in found),peak=round(float(np.max(abs(y))),4))

if __name__=='__main__':
    rows=json.loads((HERE/'filmes.json').read_text(encoding='utf8'))
    result={r['id']:verify(r) for r in rows}
    print(result)
    (HERE/'codificacao.json').write_text(json.dumps(result,indent=2)+'\n')

