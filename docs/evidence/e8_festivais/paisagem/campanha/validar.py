"""Run reproducible E8 story and household journeys on the actual release scene."""
import argparse, hashlib, json, os, subprocess, tempfile, time, re
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed

HERE=Path(__file__).resolve().parent
PROJECT=next(folder for folder in HERE.parents if (folder/"project.godot").exists())
STORY='res://'+(HERE/'percurso.gd').relative_to(PROJECT).as_posix()
CASES={
    "campanha":["--campaign-sequence"],
    "campanha_alternativa":["--campaign-sequence","--campaign-continuity"],
    "campanha_abismo":["--campaign-sequence","--deep-postgame"],
    "toque_aventura":["--campaign-sequence","--deep-postgame"],
    "vinte_dias":[],
    "toque":[], "controle":[], "controle_aventura":["--campaign-sequence","--deep-postgame"],
    "acervo":["--field-exhibits"], "decoracao":["--home-decor"], "mercado":["--e4-market-craft"],
    "fornecimento":["--farm-supplies"], "pedidos":["--request-guards"],
    "vila":["--resident-personal"], "conversas":["--resident-dialogue"],
    "convivio":["--resident-downtime"], "moradores":["--resident-market"],
    "trabalho":["--resident-post-route"], "leitura":["--resident-survey-route"],
    "companheiro":["--lume"],"mina":["--aurora-guardian-battles"],"abismo":["--abyss-complete-descent"],
    "pomar":["--orchard"],"galinha":["--farm-hen"],"equipamento":["--independent-gear"],
    "horta":["--open-farm-soil"],"pesca":["--fishing-conditions"],"insetos":["--insect-escape"],
}

def resume_at(root):
    last=0
    for i in range(1,21):
        path=root/f'dia-{i:02d}.json'
        if not path.is_file():
            break
        state=json.loads(path.read_text('utf8'))
        checksum=hashlib.sha256((root/f'manha-{i+1:02d}.save').read_bytes()).hexdigest()
        if state['save_sha256']!=checksum or state['manha_seguinte']['dia']!=i+1:
            raise ValueError(f'Arquivo da manhã {i+1} diferente do diário')
        last=i
    if not 3<=last<20:
        raise ValueError('É necessário ter completado de 3 a 19 dias')
    return last+1

def one(exe,name,dest,seconds,resume):
    script='res://tests/play_e7_twenty_days.gd' if name=='vinte_dias' else STORY
    if name in ('toque','controle','controle_aventura','toque_aventura'):
        script=STORY.replace('percurso.gd',name+'.gd')
    args=CASES[name]
    root=dest/name
    root.mkdir(parents=True,exist_ok=True)
    log=root/'Godot.log'
    start_day=0
    previous=[]
    if resume:
        start_day=resume_at(root)
        file=root/'ensaio.json'
        checked=hashlib.sha256(log.read_bytes()).hexdigest()
        if file.exists():
            saved=json.loads(file.read_text('utf8'))
        else:
            # A host shutdown or an exception in subprocess cleanup may leave
            # the daily records intact, with no final process status.
            lines=log.read_text(encoding='utf8',errors='replace').splitlines()
            saved={'exit_code':None,'reason':'interrupted_before_report','log_sha256':checked,
                   'errors':[s for s in lines if re.search(r'(ERROR:|WARNING:|^FAIL:)',s)],
                   'messages':[s for s in lines if s.startswith("PLAY20")]}
        if saved['exit_code'] not in (124,None) or saved['errors']:
            raise ValueError('Retomada apenas após interrupção sem falha apontada no jogo')
        if checked!=saved['log_sha256']:
            raise ValueError('Registro anterior da sessão foi alterado')
        previous=saved.pop('previous_runs',[])
        saved['last_morning']=start_day
        previous.append(saved)
        (root/f'ate-a-manha-{start_day}.log').write_bytes(log.read_bytes())
    with tempfile.TemporaryDirectory(prefix="LunavaleCampanha",ignore_cleanup_errors=True) as profile, log.open("wb") as out:
        env=dict(os.environ,APPDATA=profile,XDG_DATA_HOME=profile,XDG_CACHE_HOME=profile,XDG_CONFIG_HOME=profile,
          LUNAVALE_E8_PROFILE=profile,LUNAVALE_E8_OUTPUT=str(root),LUNAVALE_E3_TEST_APPDATA=profile,LUNAVALE_PLAY20_PROFILE=profile,
          LUNAVALE_PLAY20_OUT=str(root),LUNAVALE_PLAY20_RESUME=str(start_day))
        env.pop('LUNAVALE_E3_PHOTOS',None)
        env.update(LUNAVALE_E2_TEST_APPDATA=profile,LUNAVALE_E5_CONTROLS_APPDATA=profile)
        cmd=[exe,'--headless','--path',str(PROJECT),'--fixed-fps','60','--script',script,'--','--e3-preview',*args]
        start=time.monotonic()
        try:
            code=subprocess.run(cmd,cwd=PROJECT,env=env,stdout=out,stderr=subprocess.STDOUT,timeout=seconds).returncode
        except subprocess.TimeoutExpired:
            code=124
    lines=log.read_text(encoding='utf8',errors='replace').splitlines()
    problems=[l for l in lines if re.search(r"(ERROR:|WARNING:|^FAIL:)",l)]
    result={'pass':code==0 and not problems, 'errors':problems[:20],
            'messages':[s for s in lines if re.match(r"^(?:PASS|PLAY20|CAMPAIGN|CONTINUITY|GUARDIAN|ABYSS|ACT_|CHAPTER)",s)],
            'duration_seconds':round(time.monotonic()-start,1),'exit_code':code,
            'log_sha256':hashlib.sha256(log.read_bytes()).hexdigest(),'args':args}
    if previous:
        result.update(resume_day=start_day,previous_runs=previous)
    (root/'ensaio.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    print(name,'passou' if result['pass'] else 'revisar',result['duration_seconds'],flush=True)
    return result

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('godot')
    parser.add_argument('dest',type=Path)
    parser.add_argument('--only',default=','.join(CASES))
    parser.add_argument('--jobs',type=int,default=1)
    parser.add_argument('--timeout',type=int,default=5400)
    parser.add_argument('--resume',action='store_true')
    opts=parser.parse_args()
    if opts.resume and opts.only!='vinte_dias':
        parser.error('A retomada pertence ao ensaio --only vinte_dias')
    selections=opts.only.split(',')
    if len(set(selections))!=len(selections) or set(selections)-set(CASES):
        parser.error('Seleção inválida')
    with ThreadPoolExecutor(max_workers=opts.jobs) as pool:
        futures={pool.submit(one,opts.godot,name,opts.dest.resolve(),opts.timeout,opts.resume):name for name in selections}
        result={futures[t]:t.result() for t in as_completed(futures)}
    merged={name:json.loads(file.read_text(encoding='utf8')) for name in CASES if (file:=opts.dest/name/'ensaio.json').exists()}
    (opts.dest/'jornadas.json').write_text(json.dumps(merged,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
    return int(any(not v['pass'] for v in result.values()))

if __name__=='__main__':
    raise SystemExit(main())
