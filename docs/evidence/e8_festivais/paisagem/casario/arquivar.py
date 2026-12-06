"""Keep representative contact views and the matching 7 full region surveys at native scale."""
from PIL import Image,ImageChops
from pathlib import Path
import sys,json,hashlib,shutil
src=Path(sys.argv[1])
dst=Path(__file__).parent/'validacao'
dst.mkdir(exist_ok=True)
data=json.loads((src/'casario.json').read_text(encoding='utf8'))
assert not data['failures'] and data['models']==39 and data['rounds']==31
images=list(src.glob('*-mapa.png'))
assert len(images)==7
for i in ['house','forge','celia','glass','shipyard','tides','study','archive','school','seeds','aurora','abyss','house_studio','garden','tavern','iris']:
    images.extend([x for x in src.glob(i+'-*.png') if x.stem.endswith(('frente','verso'))])
sha={}
for file in images:
    im=Image.open(file).convert('RGB')
    name=dst/(file.stem+'.webp')
    im.save(name,lossless=True,method=1)
    original=hashlib.sha256(im.tobytes()).hexdigest()
    decoded=Image.open(name).convert('RGB')
    assert hashlib.sha256(decoded.tobytes()).hexdigest()==original
    sha[name.name]=original
shutil.copyfile(src/'casario.json',dst/'casario.json')
(dst/'rgb.json').write_text(json.dumps(sha,sort_keys=True,indent=2)+'\n',encoding='utf8')
print(len(images),'vistas')
