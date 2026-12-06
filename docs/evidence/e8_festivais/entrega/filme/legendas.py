"""Optional Portuguese descriptions for the wordless score and material sounds.
Each note begins with an actual visible cue. Titles remain in the game itself.
"""
from roteiro import PLATES
def stamp(f):
    milliseconds=round(f/30*1000)
    seconds,rest=divmod(milliseconds,1000)
    m,s=divmod(seconds,60)
    return f'{m//60:02}:{m%60:02}:{s:02}.{rest:03}'
SOUND=[
 ('opening_lights','', 'A harpa abre a melodia do vale.'),
 ('post_walk','', 'Passos na praça molhada.'),
 ('post_sort5','post_stamp','Um carimbo bate no papel.'),
 ('post_invite','post_write','O lápis corre sobre a folha.'),
 ('coffee_sugar','post_cups','Duas canecas tocam a mesa.'),
 ('coffee_sugar','post_two_spoons','A colher toca a louça duas vezes.'),
 ('linen_walk','', 'A kalimba retoma a melodia da flauta.'),
 ('linen_matrix2','linen_roll','O rolo passa sobre o linho.'),
 ('linen_matrix2','linen_open','O pano se desdobra.'),
 ('boats_walk','','Gaita e violino acompanham o vento do lago.'),
 ('boats_sail','boats_launch','O casco entra na água.'),
 ('boats_lap631','boats_gate','A água bate nas boias.'),
 ('stones_market','','A música passa a contar cinco tempos.'),
 ('stones_phrase','stones_1','Mara bate nas lajes. Há uma pausa entre os toques.'),
 ('stones_compose0','stones_1','A roda repete a frase inventada pelo visitante.'),
 ('broth_walk','','Uma valsa acompanha os passos na neve.'),
 ('broth_vessel2','broth_pour','O caldo cai na caneca, concha por concha.'),
 ('broth_vessel2','broth_seat','O banco de madeira range.'),
 ('home_walk','','Os passos soam no assoalho.'),
 ('home_page3','stones_bell','O sino da oficina fecha a cantoria.'),
 ('home_home','','A valsa chega ao fim.'),
]
def sidecar(edits,out):
    raw=[]
    for shot,key,words in SOUND:
        e=next(x for x in edits if x['start'].startswith(shot))
        at=e['first']
        if key:
            frames=[f for f,k in e['cues'] if k==key]
            if not frames:continue
            at=frames[0]
        raw.append([at,min(max(at+46,e['last']),at+90),words])
    lines=['WEBVTT','']
    for k,(a,b,s) in enumerate(raw):
        if k+1<len(raw):b=min(b,raw[k+1][0]-1)
        if b-a<30:continue
        lines.extend([f'{stamp(a)} --> {stamp(b)}',f'[{s}]',''])
    (out/'sons.pt-BR.vtt').write_text('\n'.join(lines)+'\n',encoding='utf8')
def chapters(edits,folder):
    units=[]
    lines=[';FFMETADATA1']
    for e in edits:
        pos=e['plate']
        if pos is None or pos==7:continue
        title=PLATES[pos][0] if pos else 'Um ano de festas'
        units.append((title,e['first']))
    for j,(title,start) in enumerate(units):
        end=units[j+1][1] if j+1<len(units) else edits[-1]['last']
        lines.extend(['[CHAPTER]','TIMEBASE=1/30',f'START={start}',f'END={end}','title='+title])
    p=folder/'capitulos.txt'
    p.write_text('\n'.join(lines)+'\n',encoding='utf8')
    return p
