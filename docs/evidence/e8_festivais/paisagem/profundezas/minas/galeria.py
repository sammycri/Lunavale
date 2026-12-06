"""Contact sheets and texture / control evidence from the actual GL viewport."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np
import json,sys,shutil
HERE=Path(__file__).resolve().parent
OUT=HERE/'resultados'
HUES={
'aurora':[('01','Ardósia iluminada'),('06','Galeria de cobre'),('10','Rocha-mãe')],
'abismo':[('01','Cisternas Silenciosas'),('08','Câmara das Raízes'),('24','Falhas de Cobre')]
}
BG='#171b21'
INK='#efdeb8'
def txt():
    for path in ['C:/Windows/Fonts/segoeui.ttf','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf']:
        if Path(path).is_file():return ImageFont.truetype(path,15)
    return ImageFont.load_default()
def spread(label,left,right):
    cards=Image.new('RGB',(976,922),BG)
    text=ImageDraw.Draw(cards)
    for row,(floor,desc) in enumerate(HUES[label]):
        y=4+306*row
        for c,folder in enumerate((left,right)):
            p=Image.open(folder/(label+'-'+floor+'.png')).convert('RGB')
            x=c*489+4
            if c:p.save(OUT/(label+'-'+floor+'.webp'),quality=95,method=5)
            text.text((x+8,y+5),('Antes' if not c else 'Agora')+' · Piso '+floor+' · '+desc,fill=INK,font=txt())
            cards.paste(p.resize((480,270),Image.Resampling.LANCZOS),(x,y+29))
    cards.save(OUT/(label+'.webp'),quality=94,method=5)

def facets(folder,rows,file):
    board=Image.new('RGB',(684,len(rows)*190+5),BG)
    text=ImageDraw.Draw(board)
    for i,row in enumerate(rows):
        for j,(key,label) in enumerate(row):
            cut=Image.open(folder/(key+'.png')).convert('RGB')
            x,y=4+j*227,5+i*190
            text.text((x+3,y+1),label,fill=INK,font=txt())
            board.paste(cut,(x,y+26))
    board.save(OUT/file,lossless=True)
def stages(folder):
    rows=[]
    for region in ['aurora-01','aurora-06','aurora-10']:
        rows.append([(region+'-'+t,{'repouso':'Repouso','aviso':'Aviso','descarga':'Impacto'}[t]) for t in ('repouso','aviso','descarga')])
    facets(folder,rows,'perigos.webp')
    panels=[
        [('aurora-04-selo','4 · Plataforma de trilhos'),('aurora-08-selo','8 · Regulador de pressão'),('aurora-12-selo','12 · Anéis da raiz')],
        [('aurora-08-portao','Guincho fechado'),('aurora-08-clovis','Clóvis na cabine'),('aurora-08-guincho','Durante o resgate')],
        [('aurora-08-resgate','Cabine recolhida'),('aurora-12-dormente','Primeiro encaixe'),('aurora-12-circuito','Raiz reconectada')],
        [('escada','Acesso de uma célula'),('contraste','Contraste ampliado'),('abismo-24-memoria','Marco final do Abismo')]
    ]
    facets(folder,panels,'instrumentos.webp')
def movement(folder):
    pairs=[('luz-a','luz-b'),('quieto-a','quieto-b'),('escada','contraste'),
           ('aurora-12-dormente','aurora-12-circuito')]
    hoist=['aurora-08-'+s for s in ('portao','clovis','guincho','resgate')]
    pairs.extend(zip(hoist,hoist[1:]))
    for n in ('01','06','10'):
        a,b,c=['aurora-'+n+'-'+p for p in ('repouso','aviso','descarga')]
        pairs+=[(a,b),(b,c)]
    def pixel(key):return np.asarray(Image.open(folder/(key+'.png')).convert('RGB'))
    values={}
    for a,b in pairs:
        changed=int((pixel(a)!=pixel(b)).any(axis=2).sum())
        if (a=='quieto-a')!=(changed==0):raise ValueError(f'Unexpected motion {a}: {changed}')
        values[a+' → '+b]=changed
    (OUT/'sinais.json').write_text(json.dumps(values,ensure_ascii=False,indent=2),encoding='utf8')
if __name__=='__main__':
    before,after,stills=map(Path,sys.argv[1:])
    OUT.mkdir(exist_ok=True)
    for label in HUES:spread(label,before,after)
    stages(stills)
    movement(stills)
