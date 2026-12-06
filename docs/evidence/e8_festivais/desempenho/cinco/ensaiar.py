"""Paired residency and festival probes, Windows GPU on isolated desktops.

From a project already imported by the specified engine. Never runs an editor
on shared assets. The reverse patch recreates the control in the temporary
copy of the code. One unique profile per visit; no keys sent to the desktop.
"""
import argparse
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import statistics
import subprocess
import sys
import tempfile

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent))
from laboratorio import PROJECT, BASE, setup

REL=HERE.relative_to(PROJECT)
IDS=['post','linen','boats','stones','broth']
PHASES=['estrada','chegada','jogo','banca','fim','retorno','fechamento']
PATCH=HERE/'proposta.diff'


def project(base, name, trace=False):
    dst=base/name
    setup(dst, True)
    if name=='controle':
        # run outside a git checkout; project has copied scripts
        subprocess.run(['git','apply','--reverse',str(PATCH)],cwd=dst,check=True)
    if trace:
        from temporizar import instrument
        instrument(dst)
    (dst/REL).mkdir(parents=True,exist_ok=True)
    for f in HERE.glob('*.gd'):
        shutil.copy2(f,dst/REL/f.name)
    # Render a complete draw for every simulated activity tick, including the
    # boat's journey and the pauses between notes. The original driver uses
    # 30 Hz; this test uses 60 Hz, with a longer safety cap on boat ticks.
    text=(PROJECT/'tests/fixtures/festival_player.gd').read_text('utf8')
    text=text.replace('for i in 1500:', 'for i in 4500:').replace('time%30==0','time%50==0')
    text=re.sub(r'(?<!func )tick\(\)','await tick()',text)
    text=text.replace('panel.activity.advance_time(driver.dt)','panel.activity.advance_time(driver.dt)\n\tawait driver.settle(1)')
    (dst/'jogador.gd').write_text(text,encoding='utf8',newline='\n')
    return dst


def run(engine, src, case, output):
    filename='visita' if case in IDS else case
    script='res://'+REL.as_posix()+'/'+filename+'.gd'
    args=['--visita='+case] if case in IDS else []
    subprocess.run([sys.executable,'-X','utf8',str(PROJECT/BASE/'capturar_windows.py'),str(engine),script,str(output),*args],cwd=src,check=True)
    return read(output/(case+'.json'))


def read(p):
    return json.loads(p.read_text('utf8'))


def dump(path, value):
    path.parent.mkdir(parents=True,exist_ok=True)
    if path.name.endswith('.gz'):
        with gzip.open(path,'wt',encoding='utf8') as f:
            json.dump(value,f,ensure_ascii=False,sort_keys=True)
    else:
        path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf8',newline='\n')


def poses(a,b):
    if set(a)!=set(b) or len(a)!=24:
        raise ValueError('Roster mismatch')
    n=0; fixed=0; same=0
    for key,x in a.items():
        y=b[key]
        if len(x['images'])!=16 or len(set(x['images']))<4 or x['images']!=y['images']:
            raise ValueError('Pixel mismatch on '+key)
        if len(y['pause_images'])!=8 or y['pause_images']!=y['images'][8:]:
            raise ValueError('Step changed while paused on '+key)
        n+=16
        fixed+=sum(u!=v for u,v in zip(x['pause_images'],x['images'][8:]))
        same+=len(y['pause_images'])
    fields={}
    for tag,src in (('antes',a),('depois',b)):
        durations=[x['prepare_us']+x['first_us'] for x in src.values()]
        paused=[x['pause_us'] for x in src.values()]
        fields[tag]={'prepare_plus_first_ms':{'median':statistics.median(durations)/1000,'max':max(durations)/1000},
                     'pause_ms':{'median':statistics.median(paused)/1000,'max':max(paused)/1000}}
    return {'actors':len(a),'normal_match':n,'paused_match':same,'corrected':fixed,**fields}


def visit(a,b):
    if not a['accepted'] or not b['accepted'] or a['failures'] or b['failures']:
        raise ValueError('Incomplete visit')
    if a['work']!=b['work'] or a['keys']!=b['keys'] or a['signatures']!=b['signatures']:
        raise ValueError('Simulation mismatch on '+a['festival'])
    out={}
    for tag,src in (('antes',a),('depois',b)):
        phases=src['phases']
        music=phases['chegada']['changes'][-1]['music']
        if not music:raise ValueError('No music while the fair is open')
        play=['chegada','jogo','banca','fim','fechamento']
        out[tag]={
            'frames':sum(phases[s]['frames'] for s in PHASES),
            'music':music,'keys':src['keys'],'cast':phases['chegada']['changes'][-1]['reached'],
            'entry_ms':phases['estrada']['frame_ms']['max'],
            'return_ms':phases['retorno']['frame_ms']['max'],
            'max_p95_play_ms':max(phases[s]['frame_ms']['p95'] for s in play),
            'worst_play_ms':max(phases[s]['frame_ms']['max'] for s in play),
            'over_play_60hz':sum(phases[s]['frame_ms']['over_60hz'] for s in play),
            'texture_mib_close':phases['fechamento']['texture_mib']['max'],
        }
    return out


def entries(values):
    result={}
    for key, report in values.items():
        out={'residents':report['expected']}
        for old in (True,False):
            trials=[r for r in report['runs'] if r['old']==old]
            if len(trials)!=4:
                raise ValueError('Incomplete interleaved test')
            fields=['configure_ms','first_ms','entry_ms','later_max_ms','texture_mib']
            out['antes' if old else 'depois']={field:round(statistics.median(r[field] for r in trials),2) for field in fields}
        result[key]=out
    return result


def signature(src):
    stamp=hashlib.sha256()
    for name in ('scenes','scripts'):
        for f in sorted((src/name).rglob('*')):
            if f.suffix.lower() in ('.gd','.tscn','.tres'):
                stamp.update(f.relative_to(src).as_posix().encode()+b'\0'+hashlib.sha256(f.read_bytes()).digest())
    return stamp.hexdigest()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('godot',type=Path)
    parser.add_argument('out',type=Path)
    parser.add_argument('--only',choices=['poses','entradas',*IDS])
    parser.add_argument('--trace',action='store_true')
    args=parser.parse_args()
    engine=args.godot.resolve()
    if not engine.is_file():parser.error('Godot binary unavailable.')
    output=args.out.resolve()
    output.mkdir(parents=True,exist_ok=False)
    summary={}; raw={}
    with tempfile.TemporaryDirectory(prefix='LunavaleFiveFairLab') as tmp:
        base=Path(tmp)
        sources=[project(base,name,args.trace) for name in ('controle','proposta')]
        summary['fingerprints']={p.name:signature(p) for p in sources}
        for case in ([args.only] if args.only else ['poses','entradas',*IDS]):
            sample=[]
            for src in sources:
                if case=='entradas' and src.name=='controle': continue
                value=run(engine,src,case,base/'output'/case/src.name)
                sample.append(value)
                raw[case+'/'+src.name]=value
                dump(output/'dados.json.gz',raw)
            verify={'poses':poses,'entradas':entries}.get(case,visit)
            summary[case]=verify(*sample)
            dump(output/'resumo.json',summary)
            print(case,'OK',flush=True)


if __name__=='__main__':
    main()
