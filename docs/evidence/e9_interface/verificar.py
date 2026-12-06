"""Run the common interface and household checks with isolated user data on Windows.

Launch from project root. System Python with pywin32, Pillow and Godot console.
There is no shared save between tests. Default is the release scene.
"""
import argparse, datetime, hashlib, json, os, re, subprocess, sys, time
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
WHERE=Path(__file__).parent.relative_to(ROOT).as_posix()
CAPTURE=ROOT/'docs/evidence/e8_festivais/base/capturar_windows.py'
FILES=['project.godot','scripts/main.gd','scripts/game_state.gd','scripts/release_campaign.gd',
       'scripts/vertical_slice_main.gd','scripts/interface.gd','scripts/vertical_slice_controls.gd','scenes/release.tscn']
FILES+=sorted(f.relative_to(ROOT).as_posix() for f in (ROOT/'scripts/interface').rglob('*.gd'))
def derivatives():
    return {f:hashlib.sha256((ROOT/f).read_bytes()).hexdigest() for f in FILES}
def checks():
    prefix='res://'+WHERE+'/'
    return [
      ('tipos',False,prefix+'atelier/leitura.gd',[],'Missing 0'),
      ('postais',False,prefix+'opcoes/postais.gd',[],' cases '),
      ('controles',True,prefix+'opcoes/controles.gd',['--e3-preview'],'PASS'),
      ('tela',True,prefix+'opcoes/tela.gd',['--e3-preview'],'PASS'),
      ('casa',True,prefix+'casa/percurso.gd',[],'House'),
      ('casa-menor',True,prefix+'casa/percurso.gd',['--compact'],'House'),
      ('trocas',True,prefix+'longevidade/trocas.gd',['--rounds=16','--rapid'],'480 menus'),
      ('vista',True,prefix+'levantamento/telas.gd',[],'31 telas'),
      ('vista-compacto',True,prefix+'levantamento/telas.gd',['--size=640x360'],'31 telas'),
      ('vista-letra',True,prefix+'levantamento/telas.gd',['--size=640x360','--large'],'31 telas'),
    ]

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('engine',type=Path)
    parser.add_argument('destination',type=Path)
    parser.add_argument('--study',action='store_true')
    parser.add_argument('--only',nargs='*',choices=[q[0] for q in checks()])
    args=parser.parse_args()
    engine=str(args.engine.resolve())
    dst=args.destination.resolve()
    dst.mkdir(exist_ok=False,parents=True)
    report={'started':datetime.datetime.now(datetime.timezone.utc).isoformat(),'study':args.study,
        'engine':subprocess.check_output([engine,'--version']).decode('ascii').strip(),
        'sources':derivatives(),'runs':[]}
    for name,draw,script,options,marker in checks():
        if args.only and name not in args.only:continue
        folder=dst/name
        env=os.environ.copy()
        options=options+(['--study'] if args.study else [])
        if draw:
            cmd=[sys.executable,'-X','utf8',str(CAPTURE),'--timeout','420',engine,script,str(folder),*options]
        else:
            folder.mkdir()
            profile=folder/'profile'
            profile.mkdir()
            env.update(APPDATA=str(profile),LUNAVALE_E8_PROFILE=str(profile),LUNAVALE_E8_OUTPUT=str(folder))
            cmd=[engine,'--headless','--path','.','--fixed-fps','60','--script',script,'--',*options]
        then=time.monotonic()
        proc=subprocess.run(cmd,cwd=ROOT,env=env,timeout=450,capture_output=True)
        log=proc.stdout.decode('utf8','replace')+proc.stderr.decode('utf8','replace')
        (folder/'execucao.txt').write_text(log,encoding='utf8')
        issues=re.findall(r'(?:ERROR:|WARNING:|CrashHandler|FAILED:).*',log)
        passed=proc.returncode==0 and not issues and marker in log
        report['runs'].append({'name':name,'passed':passed,'seconds':round(time.monotonic()-then,3),
            'issues':issues,'exit':proc.returncode,
            'output':[line for line in log.splitlines() if marker in line][-1:]})
        print(name,passed,flush=True)
        (dst/'parcial.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
    after=derivatives()
    report.update(changed=[k for k,x in report['sources'].items() if after.get(k)!=x],
                  finished=datetime.datetime.now(datetime.timezone.utc).isoformat())
    report['success']=all(r['passed'] for r in report['runs']) and (args.study or not report['changed'])
    (dst/'resultado.json').write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
    return int(not report['success'])

if __name__=='__main__':sys.exit(main())
