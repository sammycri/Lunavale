"""Save original native PixelLab outputs verbatim, once, with file receipts.

No rendering, editing, art generation or approval. One already-produced drawing
per authored direction. Parallel HTTP reads only; existing files refuse.
"""
from pathlib import Path
import argparse,concurrent.futures,hashlib,json,urllib.request

ROOT=Path(__file__).resolve().parent.parent

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--bindings',required=True);p.add_argument('--direction',required=True)
    p.add_argument('--drawing',required=True);args=p.parse_args()
    bindings=ROOT/args.bindings.removeprefix('res://')
    data=json.loads(bindings.read_text(encoding='utf-8'))
    matches=[s for s in data['sources'] if s['direction']==args.direction]
    assert len(matches)==1
    source=matches[0];folder=bindings.parent/args.direction
    assert folder.resolve().is_relative_to((ROOT/'assets/art/action_v6').resolve())
    assert len(args.drawing)==36 and all(c in '0123456789abcdef-' for c in args.drawing)
    tasks=[('recipe.json',folder/'recipe_native01.json')]
    for material in source['intended_material_sources']:
        for name in ['full.png','layers.npz','animation.gif']:
            tasks.append((f'assets/{material["native_view_id"]}/{name}',(ROOT/material['expected_source_path']).parent/name))
    assert len(tasks)==10 and all(not path.exists() for _,path in tasks)
    target=folder/'download_receipt01.json';assert not target.exists()
    def download(row):
        fragment,path=row
        url=f'https://api.pixellab.ai/mcp/pixel-tools/{args.drawing}/{fragment}'
        with urllib.request.urlopen(url,timeout=90) as response:
            content=response.read();status=response.status;ctype=response.headers.get('Content-Type')
        assert status==200
        path.parent.mkdir(parents=True,exist_ok=True)
        with path.open('xb') as stream:stream.write(content)
        return dict(url=url,path=path.relative_to(ROOT).as_posix(),sha256=hashlib.sha256(content).hexdigest(),bytes=len(content),HTTP_status=status,content_type=ctype,saved_verbatim=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:rows=list(pool.map(download,tasks))
    with target.open('x',encoding='utf-8',newline='\n') as stream:
        json.dump(dict(direction=args.direction,drawing_id=args.drawing,downloads=rows,native_operations=1,AI_generations=0,publication=False),stream,indent=2)
    print(json.dumps(dict(files=len(rows),receipt=target.relative_to(ROOT).as_posix(),receipt_sha256=hashlib.sha256(target.read_bytes()).hexdigest())))

if __name__=='__main__':main()
