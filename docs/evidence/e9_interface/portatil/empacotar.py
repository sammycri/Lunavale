"""Build a previously staged, private game. Results never overwrite a previous build."""
import argparse,hashlib,json,shutil,subprocess,time,re,sys,os
from pathlib import Path
from contextlib import contextmanager
ap=argparse.ArgumentParser(description=__doc__)
ap.add_argument('editor',type=Path)
ap.add_argument('clone',type=Path)
ap.add_argument('out',type=Path)
formats={'natural':('Android','Lunavale.apk'),'web':('Web','index.html'),'android':('Android','Lunavale.apk'),'linux':('Linux','Lunavale.x86_64'),'windows':('Windows Desktop','Lunavale.exe')}
ap.add_argument('formats',nargs='+',choices=formats)
ap.add_argument('--skip-import',action='store_true')
args=ap.parse_args()
clone=args.clone.resolve(strict=True)
assert 'config/name="Lunavale Interface QA"' in (clone/'project.godot').read_text(encoding='utf8')
out=args.out.resolve()
assert not out.is_relative_to(clone)
out.mkdir(parents=True)
editor=args.editor.resolve(strict=True)
assert editor.is_file()
temporary=out/'temp'
temporary.mkdir()
env=dict(os.environ, TMP=str(temporary),TEMP=str(temporary),TMPDIR=str(temporary))
def call(name,*extra):
    start=time.monotonic()
    print(name,flush=True)
    log=out/(name+'.log')
    with log.open('wb') as stream:
        p=subprocess.run([editor,'--headless','--path',str(clone),*extra],stdin=subprocess.DEVNULL,stdout=stream,stderr=subprocess.STDOUT,timeout=1800,env=env)
    text=re.sub(r'\x1b\[[0-9;]*m','',log.read_text(encoding='utf8',errors='replace'))
    fails=re.findall('^.*ERROR:.*',text,flags=re.M)
    if p.returncode or fails:raise RuntimeError((p.returncode,fails[:3],str(log)))
    return round(time.monotonic()-start,2)
if not args.skip_import:call('import','--editor','--import')
if (clone/'tests/test_e9_mobile_presentation.gd').is_file():
    call('geometry','--script','res://tests/test_e9_mobile_presentation.gd')
def catalogue(name):
    call(name,'--script','res://e9_list.gd')
    return json.loads((clone/'scripts/e9_catalogue.gd').read_text(encoding='utf8').split(' := ',1)[1])

scene=clone/'scenes/release.tscn'
original=scene.read_bytes()
try:
    scene.write_bytes((clone.parent/'production-scene.txt').read_bytes())
    clean=catalogue('production')
finally:
    scene.write_bytes(original)
instrumented=catalogue('catalogue')
assert clean==instrumented, sorted(set(clean)^set(instrumented))
assets=clone/'assets'
art={}
for root in ('art/interface','fonts/atelier'):
    for child in sorted((assets/root).rglob('*')):
        if not child.is_file() or child.suffix in ('.import','.uid','.md'): continue
        rel=child.relative_to(assets).as_posix()
        assert rel in clean, rel
        art[rel]={'bytes':child.stat().st_size, 'sha256':hashlib.sha256(child.read_bytes()).hexdigest()}
inventory=dict(production_equals_probe=True, count=len(clean),sha256=hashlib.sha256('\n'.join(clean).encode('utf8')).hexdigest(),art=art)
(out/'inventory.json').write_text(json.dumps(inventory,indent=2)+'\n',encoding='utf8')
shutil.copyfile(clone.parent/'revisao.json',out/'source.json')
@contextmanager
def layout(name):
    if name!='natural':
        yield
        return
    # Android receives a unique package id for uninstrumented verification.
    preset=clone/'export_presets.cfg'
    options=preset.read_bytes()
    excludes=b'scripts/e9_probe.gd,scripts/e9_catalogue.gd,e9_list.gd,'
    native=options.replace(b'org.lunavale.qa.interface"',b'org.lunavale.qa.interface.natural"').replace(b'exclude_filter="',b'exclude_filter="'+excludes)
    try:
        preset.write_bytes(native)
        scene.write_bytes((clone.parent/'production-scene.txt').read_bytes())
        yield
    finally:
        preset.write_bytes(options)
        scene.write_bytes(original)
manifest={}
errors={}
for name in args.formats:
    preset,exe=formats[name]
    folder=out/name
    folder.mkdir()
    mode='--export-debug' if name in ('android','natural') else '--export-release'
    try:
        with layout(name):took=call(name,mode,preset,str(folder/exe))
        assert (folder/exe).stat().st_size
        files=[]
        for f in sorted(folder.rglob('*')):
            if f.is_file():
                sha=hashlib.sha256()
                with f.open('rb') as stream:
                    for chunk in iter(lambda:stream.read(1048576),b''):sha.update(chunk)
                files.append(dict(path=f.relative_to(folder).as_posix(),sha256=sha.hexdigest(),bytes=f.stat().st_size))
        manifest[name]=dict(preset=preset,mode=mode,files=files,seconds=took)
        (out/'exports.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf8')
        print(f'{name} ready ({took} s)',flush=True)
    except Exception as err:
        errors[name]=str(err)
        print(name,err,file=sys.stderr,flush=True)
if errors:raise SystemExit(1)
