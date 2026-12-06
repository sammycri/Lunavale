"""Rebuild and audit production festival atlases. No changes to project outputs."""
from __future__ import annotations
import argparse, hashlib, json, re, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
import numpy as np

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
ART=ROOT/'assets/art/festivals'
INDEX=ROOT/'scripts/festivals/atlas.gd'

def digest(data):
    return hashlib.sha256(data).hexdigest()

def verify():
    specs=json.loads((HERE/'atlas.json').read_text(encoding='utf8'))
    sheets={}
    sources={}
    count=0
    with tempfile.TemporaryDirectory() as directory:
        tmp=Path(directory)
        run=subprocess.run([sys.executable,'-X','utf8',str(HERE/'preparar.py'),str(tmp),
                            '--index',str(tmp/'atlas.gd')],capture_output=True,encoding='utf8')
        assert run.returncode==0,run.stderr
        actual=INDEX.read_text(encoding='utf8')
        assert (tmp/'atlas.gd').read_text(encoding='utf8')==actual,'Regiões ou máscaras divergentes'
        for name,sp in specs.items():
            path=ART/(name+'.png')
            for part in sp.get('sprites',[{}]):
                source=part.get('source',sp.get('source'))
                if source and source not in sources:
                    original=HERE/'originais'/(source+'.png')
                    prompt=original.with_suffix('.txt')
                    assert prompt.exists() and len(prompt.read_text(encoding='utf8').strip())>20,original.name
                    sources[source]={'image_sha256':digest(original.read_bytes()),
                         'prompt_sha256':digest(prompt.read_text(encoding='utf8').encode())}
            with Image.open(path) as img, Image.open(tmp/path.name) as recreated:
                assert img.mode==recreated.mode=='RGBA',name
                assert img.size==recreated.size and img.tobytes()==recreated.tobytes(),name+' alterado'
                alpha=np.array(img.getchannel('A'))
                assert set(np.unique(alpha).tolist())<={0,255},name+' transparência intermediária'
                if 'backdrop' in sp:
                    assert np.all(alpha==255),name+' fundo incompleto'
                else:
                    assert 0 in alpha,name+' margem ausente'
                    for edge in (alpha[:2],alpha[-2:],alpha[:,:2],alpha[:,-2:]):
                        assert not edge.any(),name+' toca o limite da folha'
                colors=img.getcolors(256)
                assert colors and len(colors)<=sp['palette']+1,name+' excede a paleta'
                imported=path.with_suffix('.png.import').read_text(encoding='utf8')
                assert 'source_file="res://assets/art/festivals/'+path.name+'"' in imported,name+' origem do import'
                assert 'mipmaps/generate=false' in imported,name+' mipmaps'
                parts=len(sp.get('sprites',[name]))
                count+=parts
                sheets[name]={'size':img.size,'sprites':parts,'file_bytes':path.stat().st_size,
                    'uncompressed_rgba_bytes':4*img.width*img.height,'opaque_pixels':int(np.count_nonzero(alpha)),
                    'color_count':len(colors),'pixel_sha256':digest(img.tobytes())}
        names=re.findall(r'"([^"]+)": \["[^"]+", Rect2i',actual)
        assert len(names)==count and len(set(names))==count,names
    return dict(sources=sources, sheets=sheets, sprites=count,
        file_bytes=sum(v['file_bytes'] for v in sheets.values()),
        max_rgba_bytes=sum(v['uncompressed_rgba_bytes'] for v in sheets.values()))

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--output',type=Path)
    args=p.parse_args()
    out=verify()
    if args.output:
        args.output.parent.mkdir(parents=True,exist_ok=True)
        args.output.write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print('%d originais, %d folhas, %d regiões, %d bytes no projeto, %.2f MiB em RGBA'%
          (len(out['sources']),len(out['sheets']),out['sprites'],out['file_bytes'],out['max_rgba_bytes']/2**20))

if __name__=='__main__':
    main()
