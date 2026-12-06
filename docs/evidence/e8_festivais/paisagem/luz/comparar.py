"""Compare pixel measurements for every paired lighting capture."""
from pathlib import Path
import sys,json
from PIL import Image
import numpy as np

def load(image):
    return np.asarray(Image.open(image),dtype=np.int16)

def compare(folder):
    report={}
    for picture in sorted(folder.glob("*-raw.png")):
        key=picture.stem.removesuffix("-raw")
        reference=load(picture)[:,:,:3]
        current=load(folder/(key+"-atlas.png"))[:,:,:3]
        delta=np.abs(reference-current)
        first=load(folder/(key+"-raw-field.png"))
        last=load(folder/(key+"-atlas-field.png"))
        if first.shape!=last.shape:
            # Filter each packed channel independently. Treating the
            # fourth channel as ordinary alpha would destroy shadow data.
            new=tuple(first.shape[1::-1]);last=np.stack([np.array(Image.fromarray(x).resize(new,Image.Resampling.BILINEAR)) for x in last.astype(np.uint8).transpose(2,0,1)],-1).astype(np.int16)
        fields=first-last
        report[key]=dict(size=list(reference.shape[:2]),mae=float(delta.mean()),p99=int(np.quantile(delta,.99)),
            max=int(delta.max()),identical=float(np.mean(delta.max(axis=2)==0)),
            p1max=int(np.quantile(delta.max(axis=-1),.99)),
            shadow_error=float(np.abs(fields[:,:,0]).mean()),
            contact_error=float(np.abs(fields[:,:,1]).mean()),
            source_error=float(np.abs(fields[:,:,2]).mean()),
            aperture_error=float(np.abs(fields[:,:,3]).mean()))
    return report

if __name__=="__main__":
    report=compare(Path(sys.argv[1]))
    print(json.dumps(report,indent=2))
