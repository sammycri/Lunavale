from pathlib import Path
import json,re
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
paths=set()
def add(p):
    value='res://'+p.relative_to(ROOT).as_posix();paths.add(value)
def walk(value):
    if isinstance(value,dict):
        for v in value.values():walk(v)
    elif isinstance(value,list):
        for v in value:walk(v)
    elif isinstance(value,str)and value.startswith('res://')and(ROOT/value[6:]).is_file():paths.add(value)
for path in (ROOT/'scripts').glob('*.gd'):add(path)
for path in HERE.glob('*'):
    if path.is_file()and path.suffix in['.gd','.json','.py','.md']:add(path)
fixture=json.loads((HERE/'fixture.json').read_text());walk(fixture)
for rel in['project.godot','assets/art/action_v5/manifest.json','assets/art/motion_v3/catalog.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json','assets/art/manifest.json']:
    path=ROOT/rel;add(path)
    if path.suffix=='.json':
        value=json.loads(path.read_text());walk(value.get('actors',{}).get('hero',{}))
for p in list(paths):
    if p.endswith('.png'):
        imported=ROOT/(p[6:]+'.import')
        if imported.exists():
            add(imported)
            for v in re.findall(r'"(res://[^"\n]+\.ctex)"',imported.read_text()):
                if(ROOT/v[6:]).exists():paths.add(v)
(HERE/'observed_paths.json').write_text(json.dumps(sorted(paths),indent=2)+'\n',encoding='utf8')
print(json.dumps({'watched_paths':len(paths),'source_pngs':sum(p.endswith('.png')for p in paths),'native_ctex':sum(p.endswith('.ctex')for p in paths),'native_import_settings':sum(p.endswith('.import')for p in paths)}))
