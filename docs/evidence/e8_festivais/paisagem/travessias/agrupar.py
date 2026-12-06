"""Stage a compact optional hint list for background reads.
Inputs come from the live renderer via visiveis.gd. Indexing here has no
bearing on the files' reachability through the games' own loaders.
"""
import json,sys
from pathlib import Path
info=json.loads(Path(sys.argv[1]).read_text(encoding='utf8'))
scopes=info['scopes']
flags={'post':'town0','linen':'grove0','boats':'lake1','stones':'stone2','broth':'marsh3'}
for key,base in flags.items():
    scopes[key]=[p for p in scopes[key] if p not in scopes[base]]
cost=info['cost']
urls=sorted(cost)
rank=dict(zip(urls,range(len(urls))))
src=Path(__file__).resolve().parents[5]
out=src/'scripts/landscape/streaming/routes.gd'
out.parent.mkdir(parents=True,exist_ok=True)
defs=['extends RefCounted','## Preload hints. Created by observar and agrupar in the traversal studies.','const PATHS := [']
defs += ['\t'+json.dumps(p)+',' for p in urls]
defs += [']','const BYTES := '+str([cost[p] for p in urls]),'const AREAS := {']
for k,v in scopes.items():
    ordered=sorted(set(v),key=lambda p:(-cost[p],p))
    defs.append('\t'+json.dumps(k)+': '+str([rank[p] for p in ordered])+',')
    print(f'{k} {len(ordered)} refs {sum(cost[p] for p in ordered)/2**20:.1f} MiB')
defs.append('}')
out.write_text('\n'.join(defs)+'\n',encoding='utf8',newline='\n')
