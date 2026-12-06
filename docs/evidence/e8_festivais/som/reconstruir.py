"""Rebuild the sixty-three new runtime sound files from the studio inputs.
First prepare the source directory via preparar_notas.py --estacoes.
Writes into a fresh scratch directory and checks production bytes.
"""
from pathlib import Path
import shutil, argparse, hashlib, json
from partituras import main as music
from oficios_som import build
from ar import BEDS
from tradicoes import CASES
import registrar

def main(notes,out):
    # Rebuild in an empty location. Do not touch production files.
    out.mkdir(parents=True,exist_ok=False)
    folder=out/'audio'
    music(notes,folder)
    for _,(fn,title) in BEDS.items():fn().save(folder,title)
    build(folder,out/'oficios_som.json')
    build(folder,out/'tradicoes.json',CASES)
    expected=Path('assets/audio/festivals')
    result=[]
    for name in sorted(expected.iterdir()):
        if name.suffix not in ('.ogg','.wav') or name.name.startswith('post_') or name.name=='dois_enderecos.ogg':
            continue
        new=(folder/name.name).read_bytes()
        old=name.read_bytes()
        assert old==new,name
        result.append(dict(file=name.name,bytes=len(old),sha256=hashlib.sha256(new).hexdigest()))
    assert len(result)==63
    assert registrar.REGISTRY.read_text(encoding='utf8')==registrar.render()
    print('Mesmos arquivos',len(result))
    (out/'reconstrucao.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('notes',type=Path)
    p.add_argument('out',type=Path)
    args=p.parse_args()
    main(args.notes,args.out)

