"""Confirm that the frozen application still matches the runnable source tree."""
from pathlib import Path
import argparse, os, json, hashlib

ROOT=Path(__file__).resolve().parents[4]

def names(base):
    listing=set()
    for key in ('project.godot','export_presets.cfg'):
        if (base/key).is_file():listing.add(key)
    for family in ('scripts','scenes','assets','addons','tools/festival_tour'):
        for folder,dirs,files in os.walk(base/family):
            if family=='assets' and '.gdignore' in files:
                dirs.clear()
                continue
            for item in files:
                listing.add((Path(folder)/item).relative_to(base).as_posix())
    return listing

def sha(path):
    with path.open('rb') as fp:return hashlib.file_digest(fp,'sha256').digest()

def verify(frozen):
    if not (frozen/'longevidade-fixture.json').is_file():raise ValueError(frozen)
    digest=hashlib.sha256()
    mismatch=[]
    files=names(ROOT)|names(frozen)
    for name in sorted(files):
        actual=ROOT/name
        prior=frozen/name
        if not actual.is_file() or not prior.is_file():
            mismatch.append(name)
            continue
        code=sha(actual)
        if sha(prior)!=code:mismatch.append(name)
        digest.update(name.encode('utf8')+b'\0'+code)
    return dict(files=len(files),content=digest.hexdigest(),differences=mismatch)

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('snapshot',type=Path)
    ap.add_argument('result',type=Path)
    args=ap.parse_args()
    result=verify(args.snapshot)
    args.result.parent.mkdir(exist_ok=True,parents=True)
    args.result.write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    print(len(result['differences']),'diferenças entre',result['files'],'arquivos')
    if result['differences']:raise SystemExit(1)
