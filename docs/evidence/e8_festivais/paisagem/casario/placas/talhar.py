"""Emblems painted one cell at a time for the actual 26×12 post faces.
Threshold orientation and material height remain with the painted board.
Each motif is authored at its stored pixel size, without resampling.
"""
from pathlib import Path
from PIL import Image
import json

ROOT=Path(__file__).resolve().parents[6]
ART=ROOT/'assets/art/landscape/settlement/emblems'
CODE=ROOT/'scripts/landscape/settlement/emblems'
CELLS={
 'vale':('o','......##../....##..#./...##...#./...###..../....####../##....#..#/.##....##./..##..##../...####...'),
 'barn':('o','....ii..../..iiiiii../.ii....ii./ii..##..ii/.########./.###..###./.#i#..#i#./.###..###./.########.'),
 'house':('o','....ii..i./...iiii.i./..ii..iii./.ii....ii./ii######ii/.###ii###./.###..###./.###..###.'),
 'apple':('r','.....ii../...i.i.../....i..../.###.###./#########/#########/.#######./..##.##..'),
 'leaf':('g','......######/....#######./..#####.###./.#####.###../.###..###.../.##..###..../.i#####...../ii..........'),
 'pine':('g','....#..../...###.../..#####../...###.../..#####../.#######./..#####../#########/....i..../...iii...'),
 'reed':('g','...##...#./...##..##./i..##..#.i/ii..i...ii/.ii.i..ii./..iii.ii../...iiii.../..######../.###..###.'),
 'herb':('g','.........ii./...##...ii../...##..ii#../....#.ii.##./.###.ii..#../.##.ii####../...ii..###../.iii........'),
 'jar':('t','..######../...#..#.../..######../.##.#####./.##.ii###./.##iiii##./.########./..######..'),
 'compass':('t','....#..##/..####ii./.#...ii#./.#..ii.#./#..ii...#/.#ii...#./.ii...#../ii####.../....#....'),
 'bee':('y','..ii..ii../..iii.iii./...ii.ii../..##.##.##/###.##.###/.##.##.###/..##.#.##./....####..'),
 'seed':('g','.......###./......####./###..###.../####.##..../.###.i...../...iii...../....i....../..iiiiiii..'),
 'bloom':('r','...##..##./...##.###./.######.../##.ii.###./.###..###./...###..../...##.##../......##..'),
 'net':('t','.....####./....##..##/...##.#..#/...#.#..##/...##..##./...i####../..ii....../.ii......./ii........'),
 'star':('y','....#...i./....#...../...###..../.#######../..#####.../...###..../i...#...../....#.....'),
 'sail':('b','....i...../...#i.#.../..##i.##../.###i.###./####i.###./....i...../iiiiiiiiii/.iiiiiiii./..######..'),
 'pier':('o','.i......i./.########./.i......i./.########./.i......i./.########./.#......#./..ii..ii..'),
 'drop':('b','.....#..../....##..../...####.../..######../.##.#####./.#i######./.########./..######../...####...'),
 'pot':('r','..ii..ii../..i..ii.../...i..i.../..ii.ii.../........../##########/.########./..######../...iiii...'),
 'lamp':('y','...iii.../...i.i.../..iiiii../.i#####i./.i#####i./.i#####i./..i###i../..iiiii../.iiiiiii.'),
 'gauge':('b','..iiii..../..i....#../..iii.##../..i..###../..ii##.##./..i..###../..ii..#.../..i......./.#####.###'),
 'cap':('t','.....####./..######../.########./..######../.###.##.../##..ii..../...ii...../..ii......'),
 'fish':('b','.....##.../....##...i/..######.i/.#.#####ii/########ii/..######.i/....##...i/.....##...'),
 'heart':('r','.###..###./##########/##i#######/##########/.########./..######../...####.../....##....'),
 'crate':('o','##########/#ii....ii#/#.ii..ii.#/#..iiii..#/#..iiii..#/#.ii..ii.#/#ii....ii#/##########'),
 'pick':('t','.#####..../....####../.....i.##./....ii..##/...ii....#/..ii....../.ii......./ii........'),
 'wrench':('t','......##../.....##..#/.....##.##/.....####./....ii..../...ii...../.iii....../i.i......./.i........'),
 'echo':('b','...##...../..####..../..#i##..##/.##i##.###/.##i##.###/..####.##./..###.##../...####...'),
 'bed':('t','i........./i.ii....../i.ii.#####/i....#####/iiiiiiiiii/iiiiiiiiii/i........i/i........i'),
 'book':('y','###...###./####.####./#..#.#..#./####.####./#..#.#..#./####.####./i###.###i./...iii....'),
 'mail':('r','iiiiiiiiii/i..iiii..i/ii..ii..ii/i.i.##.i.i/ii..##..ii/iii....iii/iiiiiiiiii'),
 'bell':('y','....ii..../...####.../..######../..######../..######../.########./##########/........../....ii....'),
 'hill':('t','...##...../..####..#./.##.##.###/.#...##.##/##....####/##.....###/##########'),
 'wax':('r','..##....../..##..#.../...i.##.../..iii.i.../.iiii.ii../.ii.iiii../.iiii.ii../iiiiiiiiii'),
 'mine':('y','..iiiiii../.ii....ii./.i..##..i./.i.####.i./.i.####.i./.i......i./.i.####.i./ii.i..i.ii')
}
LABELS={
 'Lunavale':'vale','Pomar':'apple','Brejo Manso':'reed','Verdelume':'leaf','Sala de Lia':'jar','Abrigo de Sol':'compass','Apiário':'bee','Bosque':'pine','Viveiro de Verdelume':'seed','Santuário das Folhas':'leaf','Casa de Inês':'bloom','Banca de Iara':'net','Casa de Iara e Nara':'house','Observatório de Sora':'star','Oficina de barcos e redes':'sail','Píer':'pier','Santuário das Águas':'drop','Taverna do Lago':'pot','Abrigo de Rony':'lamp','Bosque dos Sussurros':'pine','Casa das Marés':'house','Oficina de Davi':'gauge','Patrulha de Rony':'lamp','Posto de Joana':'cap','Remanso':'fish','Casa de Ema':'herb','Ateliê de Mara':'wax','Depósito de Rui':'crate','Mina da Aurora':'pick','Oficina de reparos':'wrench','Santuário dos Ecos':'echo','Pensão':'bed','Posto dos mineiros':'mine','Arquivo de Amélia':'book','Casa de Amélia':'house','Correio':'mail','Cozinha de Dora':'pot','Escola Comunitária':'bell','Fazenda':'barn','Lago Sereno':'sail','Pedra Clara':'hill','Sementes':'seed'}
COLORS={'t':('c4d4ca','ffe0ac'),'y':('fcc654','ffefd2'),'g':('a7da87','efda9a'),
        'r':('ff9a74','ffeac5'),'o':('edc38e','ffc178'),'b':('87cede','ffe0a6')}
def rgb(text):return tuple(bytes.fromhex(text))
def put(icon,ink,pattern):
    rows=pattern.split('/')
    w=max(map(len,rows));h=len(rows)
    assert w<=12 and h<=10
    x0=(14-w)//2
    y0=(12-h)//2
    keys={}
    for y,row in enumerate(rows):
        for x,t in enumerate(row):
            if t!='.':keys[x0+x,y0+y]=rgb(COLORS[ink][int(t=='i')])
    for x,y in keys:icon.putpixel((x,y+1),(52,31,30,154))
    for (x,y),c in keys.items():
        if (x,y-1) not in keys and (x-1,y) not in keys:
            color=tuple(int(a*.45+b*.55) for a,b in zip(c,(255,246,214)))
        elif (x,y+1) not in keys and (x,y-1) in keys:
            color=tuple(int(a*.78) for a in c)
        else:color=c
        icon.putpixel((x,y),(*color,255))
if __name__=='__main__':
    ART.mkdir(exist_ok=True)
    CODE.mkdir(exist_ok=True)
    out=Image.new('RGBA',(14*8,12*5))
    lookup={}
    for i,(shape,pair) in enumerate(CELLS.items()):
        stamp=Image.new('RGBA',(14,12))
        put(stamp,*pair)
        x,y=i%8*14,i//8*12
        out.paste(stamp,(x,y))
        lookup[shape]=[x,y]
    out.save(ART/'enamel.png')
    gd='extends RefCounted\n## Native engraved motifs. See talhar.py.\nconst SIGNS:={\n'
    for k,v in LABELS.items():gd+='\t'+json.dumps(k,ensure_ascii=False)+':Vector2'+str(tuple(lookup[v]))+',\n'
    (CODE/'motifs.gd').write_text(gd+'}\n',encoding='utf8',newline='\n')
