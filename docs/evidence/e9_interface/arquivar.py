"""Archive completed public core checks. Reject partial runs and candidate images."""
from pathlib import Path
import json, argparse, shutil, gzip, subprocess, sys
from PIL import Image
ap=argparse.ArgumentParser()
ap.add_argument('results',type=Path)
src=ap.parse_args().results.resolve()
dest=Path(__file__).parent
r=json.loads((src/'resultado.json').read_text(encoding='utf8'))
assert r['success'] and not r['study'] and len(r['runs'])==10
shutil.copyfile(src/'resultado.json',dest/'resultado.json')
shutil.copyfile(src/'postais/postais.json',dest/'opcoes/postais.json')
for name in ['controles','tela']:
    shutil.copyfile(src/name/'execucao.txt',dest/'opcoes'/(name+'.txt'))
for name,dim in [('casa','grande'),('casa-menor','menor')]:
    target=dest/'casa'/dim
    target.mkdir(exist_ok=True)
    shutil.copyfile(src/name/'prova.json',target/'prova.json')
    for photo in (src/name).glob('*.png'):
        with Image.open(photo) as im:im.save(target/(photo.stem+'.webp'),quality=94,method=5)
for f in ['trocas.json','pulso.jsonl']:
    path=src/'trocas'/f
    (dest/'longevidade'/(f+'.gz')).write_bytes(gzip.compress(path.read_bytes(),mtime=0))
gallery=dest/'levantamento'
cmd=[sys.executable,'-X','utf8',str(gallery/'arquivar.py')]
subprocess.run([*cmd,str(gallery/'depois'),str(src/'vista'),str(src/'vista-compacto')],check=True)
subprocess.run([*cmd,str(gallery/'depois/leitura'),str(src/'vista-letra')],check=True)
