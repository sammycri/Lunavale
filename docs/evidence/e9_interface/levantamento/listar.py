"""Inventory UI builders and outgoing pages from game scripts. This describes
source call sites, including those retained by historical scenes. The gallery
and input journeys establish where each binding appears in a playable scene.
"""
from pathlib import Path
from collections import Counter
import argparse, json, re

call=re.compile(r'(?<![\w.])(?:self\.)?ui\.(open(?:_\w+)?|show_\w+|_open_shell|_begin_panel|_open_fullscreen)\(')
fn=re.compile(r'^(?:static )?func (\w+)\(')

def collect(root):
    found=[]
    for f in sorted((root/'scripts').rglob('*.gd')):
        method=''
        for number,line in enumerate(f.read_text(encoding='utf8').splitlines(),1):
            m=fn.search(line)
            if m:method=m.group(1)
            if line.lstrip().startswith('#'):continue
            for m in call.finditer(line):
                found.append(dict(script=f.relative_to(root).as_posix(),function=method,line=number,
                    api=m.group(1),source=line.strip()))
    return found

if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('project',type=Path)
    ap.add_argument('destination',type=Path)
    arg=ap.parse_args()
    rows=collect(arg.project)
    assert len(rows)>50
    arg.destination.write_text(json.dumps(rows,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    print(len(rows),Counter(a['api'] for a in rows))
