"""Replay focused campaign regressions with a fresh profile per case.
Run from project root. No pixel captures or desktop focus in this mode.
"""
import argparse,subprocess,os,sys,re,json,hashlib,time,tempfile
from pathlib import Path
from datetime import datetime,timezone

p=argparse.ArgumentParser()
p.add_argument('engine',type=Path)
p.add_argument('output',type=Path)
p.add_argument('tests',nargs='*',default=['test_e7_*.gd'])
args=p.parse_args()
suite=sorted({test for g in args.tests for test in Path('tests').glob(g)})
if not Path('project.godot').exists() or not suite:p.error('Inicie na raiz do projeto.')
dest=args.output.resolve()
dest.mkdir(exist_ok=True,parents=True)
items=[]
report={'time':datetime.now(timezone.utc).isoformat(),
        'engine':subprocess.check_output([str(args.engine),'--version'],encoding='ascii').strip(),
        'results':items}
for test in suite:
    with tempfile.TemporaryDirectory(dir=dest) as profile:
        env={k:v for k,v in os.environ.items() if not k.startswith('LUNAVALE_')}
        for key in re.findall(r'OS.get_environment\("(LUNAVALE_[A-Z\d_]+)"',test.read_text(encoding='utf8')):
            if key.endswith(('PROFILE','QA','APPDATA')):env[key]=profile
        env.update(APPDATA=profile,XDG_DATA_HOME=profile,LUNAVALE_E8_PROFILE=profile)
        slots=['campanha-a','campanha-b','campanha-c','vida-livre','descoberta','fatia']
        names=(slots+slots[::-1]) if test.stem=='test_e7_playtest_slots' else ['']
        for i,slot in enumerate(names):
            name=test.stem+(f'-{slot}-{i}' if slot else '')
            stamp=time.perf_counter()
            command=[str(args.engine),'--path','.','--headless','--audio-driver','Dummy','--script','res://'+test.as_posix()]+(['--',slot] if slot else [])
            try:
                run=subprocess.run(command,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=260)
                status=run.returncode
                output=run.stdout.decode('utf8','replace')
            except subprocess.TimeoutExpired as e:
                status=124
                output=(e.output or b'').decode('utf8','replace')+'\nTempo esgotado.'
            duration=time.perf_counter()-stamp
            (dest/(name+'.log')).write_text(output.replace('\r\n','\n'),encoding='utf8')
            failures=[l for l in output.splitlines() if re.search('SCRIPT ERROR|^ERROR:|^FAIL|^FALHA',l)]
            warning=[l for l in output.splitlines() if re.search('WARNING:|leaked',l)]
            final=[l for l in output.splitlines() if not l.startswith(('Godot',' ')) and len(l)>8]
            item={'name':name+'.gd','sha':hashlib.sha256(test.read_bytes()).hexdigest(),
                  'exit':status,'issues':failures[:8],'warnings':warning[:3],
                  'output':final[-1][:180] if final else '', 'duration':round(duration,2)}
            print(test.stem,status,round(duration,2),str(failures[:1])[:110],flush=True)
            items.append(item)
            (dest/'campanha.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
sys.exit(1 if any(v['exit'] or v['issues'] for v in items) else 0)
