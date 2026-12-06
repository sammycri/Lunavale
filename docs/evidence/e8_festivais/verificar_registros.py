"""Check the E8 evidence in place. Requires Pillow for pixel verification."""
from pathlib import Path
import hashlib
import json
import re
from urllib.parse import unquote
from PIL import Image

ROOT=Path(__file__).resolve().parent
BASE=ROOT/'base'


def read(path):
    return json.loads(path.read_text(encoding='utf8'))


def main():
    broken=[]
    links=images=0
    for page in ROOT.rglob('*.md'):
        for url in re.findall(r'\]\(([^)]+)\)',page.read_text(encoding='utf8')):
            path=unquote(url.strip('<>').split('#')[0])
            if not path or path.startswith(('https://','http://','mailto:')):
                continue
            links+=1
            if not (page.parent/path).exists():
                broken.append(str(page.relative_to(ROOT))+' -> '+path)
    if broken:
        raise ValueError('Links locais ausentes\n'+'\n'.join(broken))
    for doc in BASE.rglob('quadros.json'):
        for record in read(doc):
            path=doc.parent/record['file']
            with Image.open(path) as im:
                assert list(im.size)==record['size'], path
                digest=hashlib.sha256(im.convert('RGBA').tobytes()).hexdigest()
                assert digest==record['rgba_sha256'],path
            images+=1
    for record in ['percursos','percursos_graficos']:
        routes=read(BASE/(record+'.json'))
        assert len(routes)==5 and all(entry['exit']==0 and 'PASS:' in entry['log'] for _,entry in routes)
    matrix=read(BASE/'largos_em_jogo.json')
    rooms=matrix.pop('farm_house')
    assert len(rooms)==3 and all(room['spots']==42 and not room['competing'] for room in rooms)
    cells=[p for region in matrix.values() for case in region['fixtures'] for p in case['probes']]
    assert all(p['blocked']==0 and not p['competing'] for p in cells)
    assert len(cells)==180
    assert sum(p['samples'] for p in cells)==44460 and sum(p['spots'] for p in cells)==7560
    print(f'{links} links locais válidos, {images} imagens verificadas por pixel, 10 percursos, 180 estudos de postos e 3 casas.')


if __name__=='__main__':
    main()
