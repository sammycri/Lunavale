"""Collect exact campaign outputs. Refuse failed or partial runs."""
from pathlib import Path
import argparse
import hashlib
import json
import os
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).parent
PROJECT=ROOT.parents[4]
DEST=ROOT/'prova'
MODERN=['linen','boats','stones','broth']
LEGACY=['return_fair','light_night','marsh_vigil','root_celebration']
NAME={'joana_sentada':'Joana à mesa', 'clovis':'Clóvis','ines':'Inês','otavio':'Otávio','celia':'Célia'}
def person(actor):
    return NAME.get(actor, NAME.get(actor.split('_')[0], actor.split('_')[0].title()))
def parse(file):
    data=json.loads(file.read_text(encoding='utf8'))
    assert not data['errors'] and not data['failures'], file
    log=(file.parent/'godot.log').read_text(encoding='utf8',errors='replace')
    assert 'SCRIPT ERROR' not in log and '\nERROR:' not in log, file
    return data
def store(file,data):
    file.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
def photo(file,dest):
    Image.open(file).convert('RGB').save(dest,format='WEBP',lossless=True)
def montage(folder,moves,dest):
    clock={item['id']:[round(1000*t) for t in item['timing']] for item in moves}
    end=max(map(sum,clock.values()))
    keys={0,end}
    raw={}
    for actor,times in clock.items():
        t=0
        for k,part in enumerate(times):
            raw[actor,k]=Image.open(folder/f'{actor}_{k}.png').convert('RGB').resize((160,160),Image.Resampling.NEAREST)
            keys.add(t)
            t+=part
        keys.add(t)
    captions=[]
    try:font=ImageFont.truetype('segoeuib.ttf',15)
    except OSError:font=ImageFont.load_default()
    for actor in clock: captions.append(person(actor))
    matrix=[]
    durations=[]
    keys=sorted(keys)
    for t,next_t in zip(keys,keys[1:]):
        sheet=Image.new('RGB',(160*len(clock),194),(36,43,43))
        draw=ImageDraw.Draw(sheet)
        for column,(actor,times) in enumerate(clock.items()):
            timer=t
            frame=0
            for i,d in enumerate(times):
                if timer<d:
                    frame=i
                    break
                timer-=d
            x=column*160
            sheet.paste(raw[actor,frame],(x,34))
            draw.text((x+80,16),captions[column],anchor='mm',font=font,fill=(251,234,203))
            if column:
                draw.line((x,0,x,193),fill=(50,55,52))
        matrix.append(sheet)
        durations.append(next_t-t)
    matrix[0].save(dest,format='WEBP',lossless=True,save_all=True,append_images=matrix[1:],duration=durations,loop=0)
def collect(directory,id_):
    source=directory/f'lv_praça_108_{id_}'
    old=id_ in LEGACY
    raw=parse(source/('tradicoes.json' if old else 'conversa.json'))
    assert raw['screen'], 'No GPU frame'
    dest=DEST/id_
    dest.mkdir(exist_ok=True,parents=True)
    moves=[r for r in raw['pages'] if r.get('kind')=='motion']
    assert len(moves)>= (2 if old else 4),id_
    assert min(s['poses'] for s in moves)==6, id_
    montage(source/'quadros',moves,dest/'gestos.webp')
    photo(source/'grupo_obra.png',dest/'grupo.webp')
    if id_=='stones':
        photo(source/'grupo_clovis.png',dest/'primeira_roda.webp')
    if id_=='broth':
        photo(source/'grupo_rony.png',dest/'antes_de_servir.webp')
    if not old:
        photo(source/'peca_no_postigo.png',dest/'obra.webp')
    summary={'id':id_, 'release':raw['pages'][0].get('reach'),
        'scene':raw['scene'],'engine':raw['engine'],'checks':len(raw['checks']),
        'events':raw['input_events'],'poses':len(moves)*6,
        'dialogue_pages':[r for r in raw['pages'] if r.get('kind') not in ['motion','scene']],
        'groups':[r for r in raw['pages'] if r.get('kind')=='scene'],'motion':moves}
    trips=parse(directory/f'lv_travel_{id_}'/'trajetos.json')
    assert len(trips['pages'])==9
    store(dest/'trajetos.json',trips['pages'])
    summary.update(trip_checks=len(trips['checks']),slots=sum(len(p['slots']) for p in trips['pages']),
                   disk_reload=sum(1+d['checks_after_region_change'] for d in trips['pages'] if d['saved_to_disk']),
                   closest=min(p['distance'] for p in trips['pages']))
    assets=PROJECT/'assets/art/festivals'
    sheet=assets/f"people_{'traditions' if old else id_}.png"
    summary['atlas_sha256']=hashlib.sha256(sheet.read_bytes()).hexdigest()
    store(dest/'conversa.json',summary)
    print(id_, summary['release'],summary['checks'],summary.get('trip_checks',0))
    return summary
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('folder',type=Path)
    parser.add_argument('id',nargs='*')
    args=parser.parse_args()
    for name in args.id or MODERN+LEGACY:
        collect(args.folder,name)
