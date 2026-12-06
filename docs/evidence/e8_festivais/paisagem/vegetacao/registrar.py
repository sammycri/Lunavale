"""Compact the placements accepted by the composition test into the published garden."""
from pathlib import Path
import json,sys
folder=Path(sys.argv[1]); destination=Path(sys.argv[2])
layouts=json.loads((folder/"arranjos.json").read_text(encoding="utf-8"))
assert set(layouts)=={"farm","town","forest","grove","lake","stone","marsh"}
source={}
flora=json.loads((destination/"flora.json").read_text(encoding="utf8"))
for region,items in layouts.items():
    assert items, region
    compiled={}
    for item in items:
        kind=item["name"]
        assert kind in flora,kind
        key=item['group']
        at=[round(v) for v in item['pos']]
        compiled.setdefault(key,[]).append([kind,*at])
    source[region]=compiled
(destination/"gardens.json").write_text(json.dumps(source,separators=(',',':'))+'\n',encoding="utf8")
