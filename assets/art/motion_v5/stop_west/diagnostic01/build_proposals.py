"""CPU proposals from existing west sprites. Creates no game-art pixels."""
from pathlib import Path
from copy import deepcopy
import json,hashlib,math
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
data=json.loads((HERE/'resolved.json').read_text(encoding='utf-8'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,x):p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
def info(key):
    state='idle' if key=='Idle' else {'R':'run','W':'walk'}[key[0]]
    i=0 if key=='Idle' else int(key[1:])
    return state,i,deepcopy(data['states'][state]['frames'][i])
def draw_board(keys,labels,out):
    cw,ch=80,108
    board=Image.new('RGB',(cw*len(keys),ch),'#1b3029');d=ImageDraw.Draw(board)
    for i,(key,label) in enumerate(zip(keys,labels)):
        _,_,f=info(key);r=f['rect'];pivot=f['pivot'];reg=f.get('registration_offset',[0,0])
        im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA').crop((r[0],r[1],r[0]+r[2],r[1]+r[3]))
        feet=(i*cw+40,ch-9)
        board.paste(im,(round(feet[0]-pivot[0]+reg[0]),round(feet[1]-pivot[1]+reg[1])),im)
        d.text((i*cw+2,2),key,fill='#ead7a8');d.text((i*cw+2,15),label,fill='#c1cdb0')
        d.line((i*cw+2,feet[1],(i+1)*cw-3,feet[1]),fill='#426049')
    board.save(out.with_name(out.name+'_1x.png'))
    board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(out.with_name(out.name+'_3x.png'))
plans=[
    (0,['R0','W7','W4','Idle'],[30,45,55,70],
     'R0 termina com a bota posterior à direita mais baixa e a outra recolhida. W7 mantém essa leitura de apoio posterior, recolhe o braço alto e não exige completar R1. W4 aproxima as botas antes do idle.',
     'R7 anterior já troca o apoio; R1 seguinte alonga a perna dianteira e sustenta o braço em propulsão. Não foram acrescentados como novo passo.',
     'W7→W4 baixa a bota livre de forma concentrada; se parecer troca instantânea de apoio, falta um assentamento próprio desta entrada. A rotação/elevação final da cabeça também permanece.'),
    (1,['R1','W1','W0','Idle'],[35,40,55,70],
     'R1 já leva a bota dianteira à esquerda para baixo. W1 conserva a perna dianteira baixa, abre menos o braço e reduz a inclinação; W0 recolhe o passo antes do idle.',
     'R0 anterior retoma a fase recolhida. R2 seguinte estende a perna traseira e roda a ponta dianteira para saída de apoio: não é necessário para parar.',
     'W1→W0 é recolha deliberada, contrária ao avanço normal do walk; precisa revisão para não ler como arrasto da bota. A subida/virada final da cabeça não está resolvida.'),
    (2,['R2','R3','W0','Idle'],[30,40,55,75],
     'R2 acaba sobre a ponta dianteira. O próprio R3 seguinte baixa os braços, recolhe a passada e endireita o tronco, sem o contragolpe de R4. W0 faz o último recolhimento antes do idle.',
     'R1 anterior prolonga a extensão. R4 depois de R3 reabre braços e lança a outra perna: foi excluído por renovar o impulso.',
     'A troca R2→R3 concentra o endireitamento; o contato desenhado da ponta não prova uma frenagem. W0→idle ainda muda a vista da cabeça.'),
    (3,['R3','W0','Idle'],[40,65,75],
     'R3 já tem braços baixos e passada recolhida. W0 é o neutro de caminhada mais próximo para terminar o assentamento sem acrescentar outra fase de corrida.',
     'R2 anterior reabre a passada; R4 seguinte reinicia a fase de braço/perna opostos. Nenhum é uma desaceleração útil desta entrada.',
     'Mesmo a entrada mais recolhida possui uma emenda de cabeça/ombro até o idle. Não é um novo idle nem prova de dupla plantada física.'),
    (4,['R4','W5','W4','Idle'],[35,45,55,75],
     'R4 traz a perna posterior/direita estendida para baixo e o braço dianteiro baixo. W5 conserva a bota de trás baixa, recolhe o contrabraço e mantém a bota livre antes de W4.',
     'R3 anterior é outro apoio; R5 seguinte alonga ainda mais a passada traseira. Inserir R5 prolongaria o movimento em vez de encurtá-lo.',
     'W5→W4 fecha a passada em uma única troca e o torso sobe. Pode precisar pose própria entre a perna livre e o assentamento; alongar o hold não resolve a lacuna de desenho.'),
    (5,['R5','W5','W4','Idle'],[30,50,55,75],
     'R5 mantém a bota posterior bem à direita e baixa. W5 reduz a extensão posterior e recolhe os braços; foi preferido a W6/W7 por avançar menos a bota livre. W4 termina a recolha.',
     'R4 anterior retorna à fase já passada; R6 seguinte projeta a bota dianteira e sobe o limite inferior do desenho. Não se acrescenta esse novo avanço.',
     'Esta entrada tem a maior retração horizontal da bota de apoio até W5. O encaixe é uma hipótese retida para revisão, não uma frenagem visualmente certificada; pode exigir assentamento próprio.'),
    (6,['R6','R7','W4','Idle'],[35,40,55,75],
     'R6 tem ambas as botas desenhadas acima da linha final. R7 seguinte recolhe braços e pernas sem novo impulso; W4 continua a descida visual da bota dianteira e chega ao stance do idle.',
     'R5 anterior retoma extensão traseira; R0 depois de R7 ergue o braço e volta à corrida. Não foram usados.',
     'A descida R6→R7→W4 precisa ter peso convincente, pois o alpha inferior sobe/desce em etapas e a continuidade de chão não foi simulada. Cabeça muda no idle.'),
    (7,['R7','W4','Idle'],[45,65,75],
     'R7 já baixa os braços e recolhe a passada do segundo apoio. W4 é a recolha próxima desta metade, sem voltar a R0; idle é o terminal literal.',
     'R6 anterior tem perna dianteira ainda lançada; R0 seguinte recompõe os braços da primeira metade da corrida. Nenhum é inserido por mera adjacência.',
     'W4→idle eleva o topo da cabeça em três pixels nativos registrados e amplia o rosto. A rapidez dessa mudança é gate explícito, mesmo com botas próximas.'),
]
samples=[]
for n,keys,holds,reason,rejected,gap in plans:
    folder=HERE/f'source{n}_proposal01';folder.mkdir(exist_ok=True)
    assert not (folder/'candidate.json').exists(),'Do not replace an existing proposal'
    total=sum(holds)/1000;start=[];elapsed=0
    for ms in holds:start.append(elapsed/(total*1000));elapsed+=ms
    candidate={'schema_version':1,'dataset_id':f'hero_west_source{n}_CPU_proposal01','direction':'left','source_frame':n,'duration_seconds':total,
        'clip':{'fps':30,'frames':[info(k)[2] for k in keys],'phase_starts':start,'transition_from':{'state':'run','frames':[n]}},
        'selection':{'route':keys,'holds_ms':holds,'source_keys':[{'state':info(k)[0],'index':info(k)[1]} for k in keys],
            'reason':reason,'rejected_adjacent':rejected,'open_visual_gate':gap,
            'scope':'CPU literal-source proposal only; no controller/cadence/art acceptance','new_game_pixels':0,'new_jobs':0,'registration_changes':0,'flipped':False,'approval_inherited':False}}
    dump(folder/'candidate.json',candidate)
    draw_board(keys,[f'{x}ms' for x in holds],HERE/f'source{n}_keys')
    # Include an explicitly labelled end sample, outside the stop duration,
    # so the settled literal idle can be read without changing timing.
    times=[i/30 for i in range(math.ceil(total*30)+1)]
    skeys=[];labels=[];seq=[]
    for t in times:
        phase=min(t/total,1.0);index=max(i for i,s in enumerate(start) if s<=phase)
        key=keys[index];end=t>=total
        skeys.append(key);labels.append(f'{round(t*1000)}ms'+(' end' if end else ''))
        seq.append({'time_seconds':t,'phase':phase,'key':key,'key_index':index,'end_display_only':end})
    draw_board(skeys,labels,HERE/f'source{n}_timeline30hz')
    compared=[f'R{(n-1)%8}',f'R{n}',f'R{(n+1)%8}']+list(dict.fromkeys(keys[1:-1]+(['W6','W7'] if n==5 else [])))+['Idle']
    draw_board(compared,['compare']*len(compared),HERE/f'source{n}_selection_comparison')
    samples.append({'source_frame':n,'duration_seconds':total,'samples':seq})
dump(HERE/'timeline_samples.json',samples)
print(json.dumps({'proposals':len(plans),'durations_ms':[sum(p[2]) for p in plans],'engine':False,'new_game_pixels':0}))
