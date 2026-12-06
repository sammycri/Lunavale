"""Identify the campaign files in the package fixture or compare to the main project.
python revisao.py <project_root> <probe_paths.gd> <revision.json>
Inputs exclude the generated probe, modified release entry scene and project settings.
Scripts are normalized to LF before hashing. Asset files are hashed byte for byte.
"""
from pathlib import Path
import hashlib,json,sys

def digest(data):
    return hashlib.sha256(data).hexdigest()

def manifest(records):
    data=json.dumps(records,sort_keys=True).encode('utf8')
    return {'files':len(records),'sha256':digest(data)}

def report(project,listing,out):
    scripts={}
    for folder in ('scripts','addons/lunavale_export','scenes'):
        for path in (project/folder).rglob('*'):
            if path.suffix not in {'.gd','.gdshader','.tscn','.gdshaderinc'}:
                continue
            key=path.relative_to(project).as_posix()
            if key in {'scripts/probe_paths.gd','scripts/medir_portatil.gd','scenes/release.tscn'}:
                continue
            scripts[key]=digest(path.read_bytes().replace(b'\r\n',b'\n'))
    names=json.loads(listing.read_text().split(':= ',1)[1])
    assets={}
    for name in names:
        path=(project/'assets'/name).resolve()
        if not path.is_relative_to((project/'assets').resolve()):
            raise ValueError(name)
        assets[name]=digest(path.read_bytes())
    result={'scripts':manifest(scripts),'assets':manifest(assets)}
    out.write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    print(result)

if __name__=='__main__':
    report(*map(Path,sys.argv[1:4]))
