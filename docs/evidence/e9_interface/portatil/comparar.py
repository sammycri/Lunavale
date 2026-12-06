"""Optional paired CPU study in a staged project, after exporting."""
import json,hashlib,re,sys
from pathlib import Path
sys.dont_write_bytecode=True
from windows import run

if len(sys.argv)!=4:raise SystemExit('Usage: comparar.py editor clone dest')
editor,clone,out=map(lambda a: Path(a).resolve(),sys.argv[1:])
assert 'config/name="Lunavale Interface QA"' in (clone/'project.godot').read_text(encoding='utf8')
assert not out.is_relative_to(clone)
assert (clone/'scripts/e9_probe.gd').is_file()
out.mkdir(parents=True)
path=clone/'scripts/release_campaign.gd'
raw=path.read_bytes()
legacy,n=re.subn(rb'(func uses_crafted_interface\(\)\s*->\s*bool:\s*return\s+)true\b',rb'\1false',raw)
assert n==1,'Activation not found'
hashes=dict(legacy=hashlib.sha256(legacy).hexdigest(),candidate=hashlib.sha256(raw).hexdigest())
(out/'pair.json').write_text(json.dumps(hashes,indent=2)+'\n',encoding='utf8')
try:
    for i,is_new in enumerate((False,True,True,False)):
        path.write_bytes(raw if is_new else legacy)
        folder=out/str(i)
        run(editor,folder,clone,compare=True)
        result=json.loads((folder/'phase0.json').read_text(encoding='utf8'))
        assert bool(result['crafted'])==is_new and result['repeat_us']
finally:path.write_bytes(raw)
